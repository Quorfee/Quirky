class_name SpeciesTrap
extends Area2D
## Spy-vs-Spy style hidden species trap with 4 distinct species-unique behaviors:
## - Dogs (Squeaky Bone Pit): subtle squeak lure + long dizzy bonk stun
## - Cats (Yarn Tripwire): wide rival-territory wipe + lingering Yarn Tangle Slow
## - Rabbits (Spring Burrow): Looney-Tunes sky-high coil-spring launch
## - Guinea Pigs (Rolling Hay-Ball): launches a live rolling hay-ball across the room
## Always harmless to the owning species pair, and inevitably triggered by the Human Denizen!

signal trap_sprung(trap: SpeciesTrap, victim: Node, is_human: bool)

var owner_species: int = SpeciesData.Species.DOGS
var owner_pet_name: String = ""
var trap_behavior: String = "lure_pit"
var armed: bool = false
var sprung: bool = false
var visible_to_human_players: bool = true
var extra_stealth: bool = false

var _arm_timer: float = 0.35
var _pulse: float = 0.0
var _sprung_timer: float = 0.0


func _ready() -> void:
	collision_layer = 8   # layer 4: traps
	collision_mask = 6    # layer 2 (pets) + layer 3 (human)
	monitoring = true
	monitorable = true

	var shape := CollisionShape2D.new()
	var rect_shape := RectangleShape2D.new()
	rect_shape.size = Vector2(36.0, 20.0)
	shape.shape = rect_shape
	shape.position = Vector2(0.0, -6.0)
	add_child(shape)
	queue_redraw()


func setup(species: int, planter_name: String, show_to_local_players: bool, p_extra_stealth: bool = false) -> void:
	owner_species = species
	owner_pet_name = planter_name
	trap_behavior = String(SpeciesData.get_species_info(species).get("trap_behavior", "lure_pit"))
	visible_to_human_players = show_to_local_players
	extra_stealth = p_extra_stealth
	armed = false
	sprung = false
	_arm_timer = 0.35
	queue_redraw()


func force_arm() -> void:
	armed = true
	_arm_timer = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	_pulse += delta * 4.5
	if not armed and not sprung:
		_arm_timer -= delta
		if _arm_timer <= 0.0:
			armed = true
	if sprung:
		_sprung_timer -= delta
		if _sprung_timer <= 0.0:
			queue_free()
	queue_redraw()


func get_lure_pull_for(target_pos: Vector2, target_species: int) -> float:
	if sprung or not armed or trap_behavior != "lure_pit":
		return 0.0
	# Never lure own species pair teammates!
	if target_species == owner_species:
		return 0.0
	var lure_r: float = float(SpeciesData.get_species_info(owner_species).get("trap_lure_radius", 120.0))
	var dx := global_position.x - target_pos.x
	var dy := absf(global_position.y - target_pos.y)
	if dy > 42.0 or absf(dx) > lure_r or absf(dx) < 8.0:
		return 0.0
	var strength := (1.0 - absf(dx) / lure_r) * 72.0
	return signf(dx) * strength


func can_trigger_for_pet(pet: Node) -> bool:
	if sprung or not armed:
		return false
	if pet == null:
		return false
	# Cooperative species pair rule: teammates NEVER trigger their own pair's trap!
	if pet.get("species") == owner_species:
		return false
	if pet.has_method("is_trap_immune") and pet.is_trap_immune():
		return false
	return true


func can_trigger_for_human(human: Node) -> bool:
	if sprung or not armed or human == null:
		return false
	if human.has_method("is_stumbling") and human.is_stumbling():
		return false
	return true


func trigger_on_pet(pet: Node, room: Node) -> bool:
	if not can_trigger_for_pet(pet):
		return false
	sprung = true
	_sprung_timer = 0.45

	# Rubber Ducky Shield absorbs & defuses the rival trap harmlessly with a cartoon squeak!
	if pet.has_method("try_block_with_ducky_shield") and pet.try_block_with_ducky_shield(global_position, room):
		trap_sprung.emit(self, pet, false)
		queue_redraw()
		return true

	var info := SpeciesData.get_species_info(owner_species)
	var stun_dur: float = float(info["trap_stun_duration"])
	var wipe_radius: float = float(info["trap_wipe_radius"])
	var callout: String = String(info["trap_callout"])

	match trap_behavior:
		"spring_launch":
			var launch_vy: float = float(info.get("trap_launch_vy", -760.0))
			if pet.has_method("apply_spring_launch"):
				pet.apply_spring_launch(stun_dur, launch_vy, global_position)
			elif pet.has_method("apply_trap_stun"):
				pet.apply_trap_stun(stun_dur, global_position)
		"yarn_snare":
			if pet.has_method("apply_trap_stun"):
				pet.apply_trap_stun(stun_dur, global_position)
			var tangle_dur: float = float(info.get("trap_tangle_duration", 3.5))
			if pet.has_method("apply_yarn_tangle"):
				pet.apply_yarn_tangle(tangle_dur)
		"rolling_hayball":
			if pet.has_method("apply_trap_stun"):
				pet.apply_trap_stun(stun_dur, global_position)
			if room != null and room.has_method("spawn_rolling_hayball"):
				var roll_dir := signf(pet.global_position.x - global_position.x)
				if is_zero_approx(roll_dir):
					roll_dir = 1.0
				room.spawn_rolling_hayball(global_position, owner_species, roll_dir)
		_:
			if pet.has_method("apply_trap_stun"):
				pet.apply_trap_stun(stun_dur, global_position)

	if room != null and room.has_method("on_trap_triggered_by_pet"):
		room.on_trap_triggered_by_pet(self, pet, wipe_radius, callout)
	trap_sprung.emit(self, pet, false)
	queue_redraw()
	return true


func trigger_on_human(human: Node, room: Node) -> bool:
	if not can_trigger_for_human(human):
		return false
	sprung = true
	_sprung_timer = 0.55
	var info := SpeciesData.get_species_info(owner_species)
	if human.has_method("trigger_trap_blunder"):
		human.trigger_trap_blunder(self, String(info["trap_name"]), trap_behavior)
	if trap_behavior == "rolling_hayball" and room != null and room.has_method("spawn_rolling_hayball"):
		var roll_dir: float = float(human.get("patrol_dir"))
		if is_zero_approx(roll_dir):
			roll_dir = 1.0
		room.spawn_rolling_hayball(global_position, owner_species, roll_dir)
	if room != null and room.has_method("on_trap_triggered_by_human"):
		room.on_trap_triggered_by_human(self, human)
	trap_sprung.emit(self, human, true)
	queue_redraw()
	return true


func _draw() -> void:
	var sp_color := SpeciesData.get_color(owner_species)

	if sprung:
		var burst_r := 26.0 + (0.55 - _sprung_timer) * 28.0
		draw_circle(Vector2(0.0, -8.0), burst_r, Color(BrandPalette.SLAPSTICK_RED, 0.7))
		draw_circle(Vector2(0.0, -8.0), burst_r * 0.6, BrandPalette.SUNSHINE_YELLOW)
		draw_arc(Vector2(0.0, -8.0), burst_r, 0.0, TAU, 16, BrandPalette.INK_BLACK, 3.0)
		return

	# Subtle cartoon squeak lure ripple on armed Dog Squeaky Bone Pit
	if armed and trap_behavior == "lure_pit":
		var ripple_r := 10.0 + fposmod(_pulse * 7.0, 22.0)
		var ripple_a := (1.0 - (ripple_r - 10.0) / 22.0) * 0.35
		draw_arc(Vector2(0.0, -10.0), ripple_r, 0.0, TAU, 16, Color(BrandPalette.DOGS_AMBER, ripple_a), 2.0)

	if visible_to_human_players:
		var bob := sin(_pulse) * 1.5
		var base_rect := Rect2(Vector2(-16.0, -10.0 + bob), Vector2(32.0, 10.0))
		draw_rect(base_rect, Color(sp_color, 0.58), true)
		draw_rect(base_rect, BrandPalette.INK_BLACK, false, 2.0)

		# Signature visual icon per species trap so teammates recognize it instantly
		match trap_behavior:
			"lure_pit":
				# Tiny cartoon bone
				draw_line(Vector2(-8.0, -13.0 + bob), Vector2(8.0, -13.0 + bob), BrandPalette.PAPER_WHITE, 4.0)
				draw_circle(Vector2(-8.0, -13.0 + bob), 3.0, BrandPalette.PAPER_WHITE)
				draw_circle(Vector2(8.0, -13.0 + bob), 3.0, BrandPalette.PAPER_WHITE)
			"yarn_snare":
				# Purple yarn spool & tripwire line
				draw_line(Vector2(-18.0, -7.0), Vector2(18.0, -7.0), BrandPalette.CATS_PURPLE, 2.5)
				draw_circle(Vector2(0.0, -13.0 + bob), 5.5, BrandPalette.CATS_PURPLE)
				draw_arc(Vector2(0.0, -13.0 + bob), 5.5, 0.0, TAU, 10, BrandPalette.INK_BLACK, 1.8)
			"spring_launch":
				# Mini bouncing coil spring
				draw_polyline(
					PackedVector2Array([
						Vector2(-7.0, -10.0),
						Vector2(7.0, -14.0 + bob),
						Vector2(-7.0, -18.0 + bob),
						Vector2(7.0, -21.0 + bob),
					]),
					BrandPalette.INK_BLACK,
					2.5
				)
			"rolling_hayball":
				# Coiled golden hay-ball waiting to roll!
				draw_circle(Vector2(0.0, -13.0 + bob), 6.0, BrandPalette.SUNSHINE_YELLOW)
				draw_arc(Vector2(0.0, -13.0 + bob), 6.0, 0.0, TAU, 10, BrandPalette.INK_BLACK, 2.0)
			_:
				draw_circle(Vector2(0.0, -12.0 + bob), 5.0, BrandPalette.SLAPSTICK_RED if armed else BrandPalette.SUNSHINE_YELLOW)
				draw_arc(Vector2(0.0, -12.0 + bob), 5.0, 0.0, TAU, 12, BrandPalette.INK_BLACK, 2.0)
	elif extra_stealth:
		# Autumn / Midnight stealth cover: ultra-sneaky for rivals!
		draw_circle(Vector2(-5.0, -3.0), 4.0, Color(BrandPalette.GARDEN_AUTUMN_EARTH, 0.55))
		draw_circle(Vector2(4.0, -2.5), 3.5, Color(BrandPalette.DOGS_AMBER, 0.45))
	else:
		# Hidden from rivals: only a subtle Spy-vs-Spy shimmer speck
		var alpha := 0.16 + 0.10 * sin(_pulse)
		draw_circle(Vector2(0.0, -3.0), 4.0, Color(BrandPalette.INK_BLACK, alpha))
		draw_circle(Vector2(-8.0, -2.0), 2.5, Color(sp_color, alpha * 0.8))
		draw_circle(Vector2(8.0, -2.0), 2.5, Color(sp_color, alpha * 0.8))

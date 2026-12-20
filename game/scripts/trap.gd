class_name SpeciesTrap
extends Area2D
## Spy-vs-Spy style hidden species trap.
## - Visible & completely harmless to the owning species pair (teammate immunity).
## - Concealed from rival species; stuns rival pets & wipes a patch of rival territory.
## - Inevitably triggered whenever the Human Denizen walks over it!

signal trap_sprung(trap: SpeciesTrap, victim: Node, is_human: bool)

var owner_species: int = SpeciesData.Species.DOGS
var owner_pet_name: String = ""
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
	var info := SpeciesData.get_species_info(owner_species)
	var stun_dur: float = info["trap_stun_duration"]
	var wipe_radius: float = info["trap_wipe_radius"]
	var callout: String = info["trap_callout"]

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
		human.trigger_trap_blunder(self, info["trap_name"])
	if room != null and room.has_method("on_trap_triggered_by_human"):
		room.on_trap_triggered_by_human(self, human)
	trap_sprung.emit(self, human, true)
	queue_redraw()
	return true


func _draw() -> void:
	var sp_color := SpeciesData.get_color(owner_species)

	if sprung:
		# Classic cartoon star-burst explosion when sprung
		var burst_r := 26.0 + (0.55 - _sprung_timer) * 28.0
		draw_circle(Vector2(0.0, -8.0), burst_r, Color(BrandPalette.SLAPSTICK_RED, 0.7))
		draw_circle(Vector2(0.0, -8.0), burst_r * 0.6, BrandPalette.SUNSHINE_YELLOW)
		draw_arc(Vector2(0.0, -8.0), burst_r, 0.0, TAU, 16, BrandPalette.INK_BLACK, 3.0)
		return

	if visible_to_human_players:
		# Friendly species pair sees their concealed trap clearly as a dashed cartoon marker
		var bob := sin(_pulse) * 1.5
		var base_rect := Rect2(Vector2(-16.0, -10.0 + bob), Vector2(32.0, 10.0))
		draw_rect(base_rect, Color(sp_color, 0.55), true)
		draw_rect(base_rect, BrandPalette.INK_BLACK, false, 2.0)
		# Small cartoon warning spring/coil on top
		draw_circle(Vector2(0.0, -12.0 + bob), 5.0, BrandPalette.SLAPSTICK_RED if armed else BrandPalette.SUNSHINE_YELLOW)
		draw_arc(Vector2(0.0, -12.0 + bob), 5.0, 0.0, TAU, 12, BrandPalette.INK_BLACK, 2.0)
	elif extra_stealth:
		# Autumn Leaf Cover: buried under fallen leaves, ultra-sneaky for rivals!
		draw_circle(Vector2(-5.0, -3.0), 4.0, Color(BrandPalette.GARDEN_AUTUMN_EARTH, 0.55))
		draw_circle(Vector2(4.0, -2.5), 3.5, Color(BrandPalette.DOGS_AMBER, 0.45))
	else:
		# Hidden from rivals: only a subtle Spy-vs-Spy shimmer speck
		var alpha := 0.16 + 0.10 * sin(_pulse)
		draw_circle(Vector2(0.0, -3.0), 4.0, Color(BrandPalette.INK_BLACK, alpha))
		draw_circle(Vector2(-8.0, -2.0), 2.5, Color(sp_color, alpha * 0.8))
		draw_circle(Vector2(8.0, -2.0), 2.5, Color(sp_color, alpha * 0.8))

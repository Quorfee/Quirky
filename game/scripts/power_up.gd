class_name HouseholdPowerUp
extends Area2D
## Bubble Bobble style household power-up that spawns dynamically across all 32 levels.
## Full 6-item lineup (FEAT-0006 / IDEA-004):
## - VACUUM_TURBO: Speed + jump surge
## - FEATHER_DUSTER: Instant radial territory sweep
## - TREAT_JAR: Instant Human Impression boost for species pair
## - DISH_SOAP: Slippery high-speed slide + Soapy Suds puddle hazard
## - RUBBER_DUCKY: Cartoon bubble shield absorbing 1 rival trap/hazard with a squeak
## - CATNIP_FRENZY: Cooperative pair-wide surge for BOTH teammates in the species pair

signal collected(power_up: HouseholdPowerUp, pet: Node)

enum Kind {
	VACUUM_TURBO = 0,     # Speed + jump surge
	FEATHER_DUSTER = 1,   # Instant territory claim burst around pet
	TREAT_JAR = 2,        # Instant Human Impression boost for species pair
	DISH_SOAP = 3,        # Slippery high-speed slide + leaves soapy suds puddles
	RUBBER_DUCKY = 4,     # Absorbs & defuses next rival trap / hay-ball / soap puddle
	CATNIP_FRENZY = 5,    # Cooperative pair-wide speed + wide claim + fast trap surge
}

const KIND_COUNT := 6

var kind: int = Kind.VACUUM_TURBO
var is_collected: bool = false
var _bob_time: float = 0.0


func _ready() -> void:
	collision_layer = 16  # layer 5: pickups
	collision_mask = 2    # layer 2: pets
	monitoring = true
	monitorable = true

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	shape.shape = circle
	add_child(shape)
	queue_redraw()


func setup(pickup_kind: int) -> void:
	kind = clampi(pickup_kind, 0, KIND_COUNT - 1)
	is_collected = false
	queue_redraw()


func _process(delta: float) -> void:
	_bob_time += delta * 4.0
	queue_redraw()


func get_display_name() -> String:
	match kind:
		Kind.VACUUM_TURBO:
			return "VACUUM TURBO!"
		Kind.FEATHER_DUSTER:
			return "DUSTER SWEEP!"
		Kind.TREAT_JAR:
			return "TREAT JAR! +CHARM"
		Kind.DISH_SOAP:
			return "SOAPY SPEED SLIDE!"
		Kind.RUBBER_DUCKY:
			return "RUBBER DUCKY SHIELD!"
		Kind.CATNIP_FRENZY:
			return "PAIR FRENZY!"
		_:
			return "POWER-UP!"


func collect_by(pet: Node, room: Node) -> bool:
	if is_collected or pet == null:
		return false
	is_collected = true
	var callout_bg := BrandPalette.SKY_BLUE
	var callout_fg := BrandPalette.PAPER_WHITE

	match kind:
		Kind.VACUUM_TURBO:
			if pet.has_method("apply_speed_boost"):
				pet.apply_speed_boost(5.5)
		Kind.FEATHER_DUSTER:
			if room != null and room.has_method("claim_territory_burst"):
				room.claim_territory_burst(global_position, pet.species, 145.0)
		Kind.TREAT_JAR:
			if room != null and room.has_method("boost_human_impression"):
				room.boost_human_impression(pet.species, 45.0, global_position)
		Kind.DISH_SOAP:
			if pet.has_method("apply_soap_slide"):
				pet.apply_soap_slide(5.5)
			if room != null and room.has_method("spawn_soap_puddle"):
				room.spawn_soap_puddle(pet.global_position, pet.species)
			if room != null and room.has_method("spawn_slapstick_burst"):
				room.spawn_slapstick_burst(global_position, SlapstickBurst.Kind.SOAP_BUBBLES, BrandPalette.SKY_BLUE)
		Kind.RUBBER_DUCKY:
			callout_bg = BrandPalette.SUNSHINE_YELLOW
			callout_fg = BrandPalette.INK_BLACK
			if pet.has_method("apply_ducky_shield"):
				pet.apply_ducky_shield(10.0)
			if room != null and room.has_method("spawn_slapstick_burst"):
				room.spawn_slapstick_burst(global_position, SlapstickBurst.Kind.SOAP_BUBBLES, BrandPalette.SUNSHINE_YELLOW)
		Kind.CATNIP_FRENZY:
			callout_bg = SpeciesData.get_color(pet.species)
			callout_fg = BrandPalette.PAPER_WHITE
			if room != null and room.has_method("activate_pair_frenzy"):
				room.activate_pair_frenzy(pet.species, 6.0)
			elif pet.has_method("apply_pair_frenzy"):
				pet.apply_pair_frenzy(6.0)

	if room != null and room.has_method("spawn_callout"):
		room.spawn_callout(global_position + Vector2(0.0, -24.0), get_display_name(), callout_bg, callout_fg)
	collected.emit(self, pet)
	queue_free()
	return true


func _draw() -> void:
	var y_off := sin(_bob_time) * 5.0
	var center := Vector2(0.0, y_off)

	# Outer cartoon bubble halo
	var halo_col := BrandPalette.SKY_BLUE
	var fill_col := BrandPalette.SUNSHINE_YELLOW
	if kind == Kind.CATNIP_FRENZY:
		halo_col = BrandPalette.RABBITS_GREEN
		fill_col = BrandPalette.SUNSHINE_YELLOW
	elif kind == Kind.RUBBER_DUCKY:
		halo_col = BrandPalette.SUNSHINE_YELLOW
		fill_col = BrandPalette.SKY_BLUE

	draw_circle(center, 18.5, Color(halo_col, 0.30))
	draw_circle(center, 14.5, fill_col)
	draw_arc(center, 14.5, 0.0, TAU, 18, BrandPalette.INK_BLACK, 3.0)

	# Distinct Saturday-morning cartoon household prop silhouette
	match kind:
		Kind.VACUUM_TURBO:
			# Lightning / vacuum zoom bolt
			draw_polyline(
				PackedVector2Array([
					center + Vector2(2.0, -8.0),
					center + Vector2(-4.0, 0.0),
					center + Vector2(2.0, 0.0),
					center + Vector2(-3.0, 8.0),
				]),
				BrandPalette.SLAPSTICK_RED,
				3.0
			)
		Kind.FEATHER_DUSTER:
			# Duster puff + stick
			draw_line(center + Vector2(-6.0, 7.0), center + Vector2(3.0, -2.0), BrandPalette.INK_BLACK, 3.0)
			draw_circle(center + Vector2(4.0, -4.0), 6.0, BrandPalette.SKY_BLUE)
			draw_arc(center + Vector2(4.0, -4.0), 6.0, 0.0, TAU, 10, BrandPalette.INK_BLACK, 2.0)
		Kind.TREAT_JAR:
			# Treat jar with heart
			var jar := Rect2(center + Vector2(-6.0, -5.0), Vector2(12.0, 12.0))
			draw_rect(jar, BrandPalette.PAPER_WHITE, true)
			draw_rect(jar, BrandPalette.INK_BLACK, false, 2.0)
			draw_rect(Rect2(center + Vector2(-7.0, -8.0), Vector2(14.0, 4.0)), BrandPalette.SLAPSTICK_RED, true)
			draw_circle(center + Vector2(0.0, 1.0), 3.0, BrandPalette.SLAPSTICK_RED)
		Kind.DISH_SOAP:
			# Sky-blue dish-soap squeeze bottle + frothy soap bubbles
			var bottle := Rect2(center + Vector2(-5.0, -3.0), Vector2(10.0, 11.0))
			draw_rect(bottle, BrandPalette.SKY_BLUE, true)
			draw_rect(bottle, BrandPalette.INK_BLACK, false, 2.0)
			draw_rect(Rect2(center + Vector2(-2.5, -7.5), Vector2(5.0, 4.5)), BrandPalette.PAPER_WHITE, true)
			draw_rect(Rect2(center + Vector2(-2.5, -7.5), Vector2(5.0, 4.5)), BrandPalette.INK_BLACK, false, 1.6)
			draw_circle(center + Vector2(6.5, -7.0), 3.0, BrandPalette.PAPER_WHITE)
			draw_arc(center + Vector2(6.5, -7.0), 3.0, 0.0, TAU, 8, BrandPalette.INK_BLACK, 1.5)
		Kind.RUBBER_DUCKY:
			# Iconic Sunshine Yellow rubber ducky with bright red/orange bill!
			draw_circle(center + Vector2(-1.0, 3.5), 6.2, BrandPalette.SUNSHINE_YELLOW)
			draw_arc(center + Vector2(-1.0, 3.5), 6.2, 0.0, TAU, 12, BrandPalette.INK_BLACK, 2.0)
			draw_circle(center + Vector2(3.5, -3.5), 4.6, BrandPalette.SUNSHINE_YELLOW)
			draw_arc(center + Vector2(3.5, -3.5), 4.6, 0.0, TAU, 10, BrandPalette.INK_BLACK, 2.0)
			var bill := PackedVector2Array([
				center + Vector2(7.5, -4.5),
				center + Vector2(11.5, -3.0),
				center + Vector2(7.5, -1.5),
			])
			draw_colored_polygon(bill, BrandPalette.SLAPSTICK_RED)
			draw_circle(center + Vector2(4.6, -4.4), 1.3, BrandPalette.INK_BLACK)
		Kind.CATNIP_FRENZY:
			# Vibrant green twin-leaf catnip / frenzy treat emblem with sparkles
			var leaf_l := PackedVector2Array([
				center + Vector2(0.0, 7.0),
				center + Vector2(-8.0, -1.0),
				center + Vector2(-2.0, -7.5),
				center + Vector2(1.0, 1.0),
			])
			var leaf_r := PackedVector2Array([
				center + Vector2(0.0, 7.0),
				center + Vector2(8.0, -1.0),
				center + Vector2(2.0, -7.5),
				center + Vector2(-1.0, 1.0),
			])
			draw_colored_polygon(leaf_l, BrandPalette.RABBITS_GREEN)
			draw_polyline(leaf_l, BrandPalette.INK_BLACK, 1.8)
			draw_colored_polygon(leaf_r, BrandPalette.RABBITS_GREEN)
			draw_polyline(leaf_r, BrandPalette.INK_BLACK, 1.8)
			draw_circle(center + Vector2(0.0, -8.5), 2.5, BrandPalette.SLAPSTICK_RED)

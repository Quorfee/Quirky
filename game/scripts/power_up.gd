class_name HouseholdPowerUp
extends Area2D
## Bubble Bobble style household power-up that spawns on Living Room platforms.

signal collected(power_up: HouseholdPowerUp, pet: Node)

enum Kind {
	VACUUM_TURBO = 0,     # Speed + jump surge
	FEATHER_DUSTER = 1,   # Instant territory claim burst around pet
	TREAT_JAR = 2,        # Instant Human Impression boost for species pair
}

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
	kind = pickup_kind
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
		_:
			return "POWER-UP!"


func collect_by(pet: Node, room: Node) -> bool:
	if is_collected or pet == null:
		return false
	is_collected = true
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

	if room != null and room.has_method("spawn_callout"):
		room.spawn_callout(global_position + Vector2(0.0, -24.0), get_display_name(), BrandPalette.SKY_BLUE, BrandPalette.PAPER_WHITE)
	collected.emit(self, pet)
	queue_free()
	return true


func _draw() -> void:
	var y_off := sin(_bob_time) * 5.0
	var center := Vector2(0.0, y_off)

	# Outer cartoon bubble halo
	draw_circle(center, 18.0, Color(BrandPalette.SKY_BLUE, 0.28))
	draw_circle(center, 14.0, BrandPalette.SUNSHINE_YELLOW)
	draw_arc(center, 14.0, 0.0, TAU, 18, BrandPalette.INK_BLACK, 3.0)

	# Distinct household prop silhouette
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

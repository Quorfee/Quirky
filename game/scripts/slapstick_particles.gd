class_name SlapstickBurst
extends Node2D
## Lightweight procedural cartoon particle burst (dust puffs, comic stars,
## floating charm hearts, yarn bursts, and Looney-Tunes spring coils) drawn
## with thick INK_BLACK outlines and BrandPalette RGB colors.

enum Kind {
	DUST_PUFF = 0,
	COMIC_STARS = 1,
	HEARTS = 2,
	YARN_BURST = 3,
	SPRING_COIL = 4,
	SOAP_BUBBLES = 5,
}

var kind: int = Kind.COMIC_STARS
var primary_color: Color = BrandPalette.SUNSHINE_YELLOW
var lifetime: float = 0.55

var _elapsed: float = 0.0
var _particles: Array[Dictionary] = []


func setup(p_kind: int, p_color: Color = BrandPalette.SUNSHINE_YELLOW, p_lifetime: float = 0.55) -> void:
	kind = p_kind
	primary_color = p_color
	lifetime = p_lifetime
	_elapsed = 0.0
	_particles.clear()
	z_index = 35

	var count := 6 if kind == Kind.DUST_PUFF else 9
	if kind == Kind.SPRING_COIL:
		count = 7
	for i in range(count):
		var angle := (TAU * float(i) / float(count)) + randf_range(-0.25, 0.25)
		var spd := randf_range(65.0, 175.0)
		var vel := Vector2(cos(angle) * spd, sin(angle) * spd - 65.0)
		if kind == Kind.DUST_PUFF:
			vel = Vector2(randf_range(-70.0, 70.0), randf_range(-45.0, -10.0))
		elif kind == Kind.HEARTS:
			vel = Vector2(randf_range(-55.0, 55.0), randf_range(-125.0, -65.0))
		elif kind == Kind.SPRING_COIL:
			vel = Vector2(randf_range(-90.0, 90.0), randf_range(-240.0, -120.0))
		elif kind == Kind.SOAP_BUBBLES:
			vel = Vector2(randf_range(-95.0, 95.0), randf_range(-135.0, -55.0))
		_particles.append({
			"pos": Vector2.ZERO,
			"vel": vel,
			"radius": randf_range(4.5, 8.5),
			"rot": randf_range(0.0, TAU),
		})
	queue_redraw()


func _process(delta: float) -> void:
	_elapsed += delta
	var grav := 280.0 if (kind != Kind.HEARTS and kind != Kind.SOAP_BUBBLES) else -45.0
	if kind == Kind.DUST_PUFF:
		grav = 40.0
	for p in _particles:
		var vel: Vector2 = p["vel"]
		vel.y += grav * delta
		p["vel"] = vel
		p["pos"] = p["pos"] + vel * delta
		p["rot"] = float(p["rot"]) + delta * 6.0

	queue_redraw()
	if _elapsed >= lifetime:
		queue_free()


func _draw() -> void:
	var t := clampf(_elapsed / maxf(0.01, lifetime), 0.0, 1.0)
	var alpha := 1.0 - maxf(0.0, (t - 0.45) / 0.55)

	if kind == Kind.SPRING_COIL:
		# Classic bouncing cartoon coil zig-zag stretching upward!
		var coil_h := lerpf(12.0, 58.0, minf(t * 2.5, 1.0))
		var pts := PackedVector2Array()
		for step in range(7):
			var frac := float(step) / 6.0
			var sx := (-14.0 if step % 2 == 0 else 14.0) * (1.0 - frac * 0.25)
			pts.append(Vector2(sx, -coil_h * frac))
		draw_polyline(pts, Color(BrandPalette.INK_BLACK, alpha), 6.0)
		draw_polyline(pts, Color(BrandPalette.PAPER_WHITE, alpha), 3.0)

	for p in _particles:
		var pos: Vector2 = p["pos"]
		var r: float = float(p["radius"]) * (1.0 - t * 0.35)
		match kind:
			Kind.DUST_PUFF:
				draw_circle(pos, r, Color(BrandPalette.PAPER_WHITE, alpha * 0.8))
				draw_arc(pos, r, 0.0, TAU, 10, Color(BrandPalette.INK_BLACK, alpha * 0.55), 1.6)
			Kind.HEARTS:
				var c := Color(BrandPalette.SLAPSTICK_RED, alpha)
				draw_circle(pos + Vector2(-r * 0.38, -r * 0.15), r * 0.48, c)
				draw_circle(pos + Vector2(r * 0.38, -r * 0.15), r * 0.48, c)
				var tri := PackedVector2Array([
					pos + Vector2(-r * 0.82, 0.0),
					pos + Vector2(r * 0.82, 0.0),
					pos + Vector2(0.0, r * 0.9),
				])
				draw_colored_polygon(tri, c)
			Kind.YARN_BURST:
				draw_circle(pos, r, Color(BrandPalette.CATS_PURPLE, alpha))
				draw_arc(pos, r, 0.0, TAU, 10, Color(BrandPalette.INK_BLACK, alpha), 2.0)
				draw_line(pos + Vector2(-r, 0.0), pos + Vector2(r, 0.0), Color(BrandPalette.PAPER_WHITE, alpha * 0.7), 1.5)
			Kind.SOAP_BUBBLES:
				draw_circle(pos, r, Color(primary_color, alpha * 0.42))
				draw_arc(pos, r, 0.0, TAU, 12, Color(BrandPalette.INK_BLACK, alpha * 0.85), 1.8)
				draw_circle(pos + Vector2(-r * 0.3, -r * 0.3), r * 0.28, Color(BrandPalette.PAPER_WHITE, alpha * 0.95))
			_:
				# Crisp cartoon star / impact burst dot
				draw_circle(pos, r, Color(primary_color, alpha))
				draw_arc(pos, r, 0.0, TAU, 10, Color(BrandPalette.INK_BLACK, alpha), 2.0)

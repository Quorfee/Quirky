class_name ComicCallout
extends Node2D
## Snappy cartoon comic-book callout ("BOING!", "BONK!", "WHOA!") that pops up
## and floats away with bold INK_BLACK outline readability.

var text: String = "BONK!"
var bubble_color: Color = BrandPalette.SUNSHINE_YELLOW
var text_color: Color = BrandPalette.INK_BLACK
var lifetime: float = 0.95
var _elapsed: float = 0.0
var _label: Label = null


func _ready() -> void:
	z_index = 40
	_label = Label.new()
	_label.text = text
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_color", text_color)
	_label.add_theme_color_override("font_outline_color", BrandPalette.PAPER_WHITE)
	_label.add_theme_constant_override("outline_size", 4)
	_label.position = Vector2(-110.0, -16.0)
	_label.size = Vector2(220.0, 32.0)
	add_child(_label)
	queue_redraw()


func _process(delta: float) -> void:
	_elapsed += delta
	position.y -= 42.0 * delta
	var t := clampf(_elapsed / lifetime, 0.0, 1.0)
	var pop := 1.0 + sin(minf(t * 4.0, 1.0) * PI) * 0.22
	scale = Vector2(pop, pop)
	modulate.a = 1.0 - maxf(0.0, (t - 0.55) / 0.45)
	if _elapsed >= lifetime:
		queue_free()


func _draw() -> void:
	var half_w := maxf(54.0, float(text.length()) * 5.6 + 16.0)
	var rect := Rect2(Vector2(-half_w, -16.0), Vector2(half_w * 2.0, 30.0))
	draw_rect(rect, bubble_color, true)
	draw_rect(rect, BrandPalette.INK_BLACK, false, 3.0)

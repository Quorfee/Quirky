class_name TouchControls
extends Control
## Android / touch-friendly virtual controls for Player 1.
## Auto-shown on touchscreens and toggleable on desktop for testing.

signal virtual_input_updated(move_x: float, jump: bool, drop: bool, trap: bool, charm: bool)

var _left_held: bool = false
var _right_held: bool = false
var _drop_held: bool = false
var _jump_queued: bool = false
var _trap_queued: bool = false
var _charm_queued: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_buttons()
	visible = DisplayServer.is_touchscreen_available()


func _build_buttons() -> void:
	# Left side: Movement pad (<, DROP, >)
	var left_btn := _make_pad_button("<", Vector2(28.0, 590.0), Vector2(78.0, 78.0), BrandPalette.SKY_BLUE)
	left_btn.button_down.connect(func(): _left_held = true)
	left_btn.button_up.connect(func(): _left_held = false)
	add_child(left_btn)

	var drop_btn := _make_pad_button("v", Vector2(114.0, 616.0), Vector2(64.0, 52.0), BrandPalette.LIVING_ROOM_CREAM)
	drop_btn.button_down.connect(func(): _drop_held = true)
	drop_btn.button_up.connect(func(): _drop_held = false)
	add_child(drop_btn)

	var right_btn := _make_pad_button(">", Vector2(186.0, 590.0), Vector2(78.0, 78.0), BrandPalette.SKY_BLUE)
	right_btn.button_down.connect(func(): _right_held = true)
	right_btn.button_up.connect(func(): _right_held = false)
	add_child(right_btn)

	# Right side: Action buttons (JUMP, TRAP, CHARM)
	var trap_btn := _make_pad_button("TRAP", Vector2(970.0, 600.0), Vector2(88.0, 68.0), BrandPalette.SLAPSTICK_RED)
	trap_btn.button_down.connect(func(): _trap_queued = true)
	add_child(trap_btn)

	var charm_btn := _make_pad_button("CHARM", Vector2(1066.0, 600.0), Vector2(92.0, 68.0), BrandPalette.SUNSHINE_YELLOW)
	charm_btn.button_down.connect(func(): _charm_queued = true)
	add_child(charm_btn)

	var jump_btn := _make_pad_button("JUMP", Vector2(1166.0, 580.0), Vector2(88.0, 88.0), BrandPalette.SKY_BLUE)
	jump_btn.button_down.connect(func(): _jump_queued = true)
	add_child(jump_btn)


func _make_pad_button(label_text: String, pos: Vector2, btn_size: Vector2, fill: Color) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.position = pos
	btn.size = btn_size
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", BrandPalette.INK_BLACK)

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(fill, 0.78)
	normal.border_color = BrandPalette.INK_BLACK
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(14)

	var pressed := normal.duplicate()
	pressed.bg_color = Color(fill, 0.96)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", normal)
	btn.add_theme_stylebox_override("pressed", pressed)
	return btn


func _process(_delta: float) -> void:
	if not visible:
		return
	var mx := 0.0
	if _left_held:
		mx -= 1.0
	if _right_held:
		mx += 1.0
	virtual_input_updated.emit(mx, _jump_queued, _drop_held, _trap_queued, _charm_queued)
	_jump_queued = false
	_trap_queued = false
	_charm_queued = false

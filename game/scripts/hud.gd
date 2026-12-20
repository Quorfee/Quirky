class_name GameHUD
extends CanvasLayer
## Cartoon scoreboard HUD, quick Pet Pair / 1P-2P picker, and Round Victory screen.
## Uses exact RGB values from branding/BRAND.md.

signal start_match_requested(p1_species: int, p2_enabled: bool, p2_species: int)
signal restart_requested()
signal toggle_touch_requested()

var _timer_label: Label = null
var _status_label: Label = null
var _species_labels: Dictionary = {}
var _species_bars: Dictionary = {}
var _setup_panel: PanelContainer = null
var _victory_panel: PanelContainer = null
var _victory_title: Label = null
var _victory_body: Label = null

var _selected_p1_species: int = SpeciesData.Species.DOGS
var _selected_p2_enabled: bool = false
var _selected_p2_species: int = SpeciesData.Species.DOGS
var _p1_buttons: Dictionary = {}
var _p2_buttons: Dictionary = {}
var _p2_toggle_btn: Button = null


func _ready() -> void:
	layer = 10
	_build_top_bar()
	_build_bottom_hint_bar()
	_build_setup_overlay()
	_build_victory_overlay()


func _make_cartoon_box(bg: Color, border_w: int = 3, radius: int = 10) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = BrandPalette.INK_BLACK
	box.set_border_width_all(border_w)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	return box


func _build_top_bar() -> void:
	var top := PanelContainer.new()
	top.position = Vector2(16.0, 10.0)
	top.size = Vector2(1248.0, 62.0)
	top.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.LIVING_ROOM_CREAM, 3, 12))
	add_child(top)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	top.add_child(hbox)

	# Room title + Timer badge
	var timer_box := PanelContainer.new()
	timer_box.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.SUNSHINE_YELLOW, 3, 8))
	hbox.add_child(timer_box)

	_timer_label = Label.new()
	_timer_label.text = "LIVING ROOM  01:30"
	_timer_label.add_theme_font_size_override("font_size", 18)
	_timer_label.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	timer_box.add_child(_timer_label)

	# Four cooperative species pair dominance meters
	for sp in SpeciesData.ALL_SPECIES:
		var sp_panel := PanelContainer.new()
		sp_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp_panel.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.PAPER_WHITE, 2, 8))
		hbox.add_child(sp_panel)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 2)
		sp_panel.add_child(vbox)

		var lbl := Label.new()
		lbl.text = "%s: 0%%" % SpeciesData.get_species_name(sp)
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
		vbox.add_child(lbl)
		_species_labels[sp] = lbl

		var bar := ProgressBar.new()
		bar.max_value = 100.0
		bar.value = 0.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0.0, 12.0)
		var fill_style := StyleBoxFlat.new()
		fill_style.bg_color = SpeciesData.get_color(sp)
		fill_style.border_color = BrandPalette.INK_BLACK
		fill_style.set_border_width_all(1)
		fill_style.set_corner_radius_all(4)
		var bg_style := StyleBoxFlat.new()
		bg_style.bg_color = BrandPalette.NEUTRAL_TILE_FILL
		bg_style.border_color = BrandPalette.INK_BLACK
		bg_style.set_border_width_all(1)
		bg_style.set_corner_radius_all(4)
		bar.add_theme_stylebox_override("fill", fill_style)
		bar.add_theme_stylebox_override("background", bg_style)
		vbox.add_child(bar)
		_species_bars[sp] = bar

	# Human status pill
	var status_box := PanelContainer.new()
	status_box.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.HUMAN_DENIM_BLUE, 2, 8))
	hbox.add_child(status_box)

	_status_label = Label.new()
	_status_label.text = "Human Trips: 0"
	_status_label.add_theme_font_size_override("font_size", 14)
	_status_label.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	status_box.add_child(_status_label)


func _build_bottom_hint_bar() -> void:
	var bar := PanelContainer.new()
	bar.position = Vector2(16.0, 682.0)
	bar.size = Vector2(1248.0, 32.0)
	bar.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.INK_BLACK, 2, 8))
	add_child(bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	bar.add_child(hbox)

	var hint := Label.new()
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.text = "P1: WASD/Arrows Move+Jump | E/F Trap | Q/G Charm Human   ||   P2 (2P Mode): Arrows + / Trap + . Charm   ||   Goal: Cooperative species pair wins 75% room or leads at 0:00!"
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	hbox.add_child(hint)

	var touch_btn := Button.new()
	touch_btn.text = "Touch UI"
	touch_btn.focus_mode = Control.FOCUS_NONE
	touch_btn.add_theme_font_size_override("font_size", 12)
	touch_btn.pressed.connect(func(): toggle_touch_requested.emit())
	hbox.add_child(touch_btn)

	var pets_btn := Button.new()
	pets_btn.text = "Change Pets / 2P"
	pets_btn.focus_mode = Control.FOCUS_NONE
	pets_btn.add_theme_font_size_override("font_size", 12)
	pets_btn.pressed.connect(show_setup_overlay)
	hbox.add_child(pets_btn)


func _build_setup_overlay() -> void:
	_setup_panel = PanelContainer.new()
	_setup_panel.position = Vector2(270.0, 118.0)
	_setup_panel.size = Vector2(740.0, 470.0)
	_setup_panel.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.LIVING_ROOM_CREAM, 4, 16))
	add_child(_setup_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	_setup_panel.add_child(vbox)

	var title := Label.new()
	title.text = "QUIRKY — THE LIVING ROOM"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Work together with your species partner to defeat the other 3 cooperative species pairs for Human Privileges and total house & garden dominance!"
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	vbox.add_child(subtitle)

	# Player 1 species row
	var p1_lbl := Label.new()
	p1_lbl.text = "Player 1 Species Pair (paired with AI or P2 teammate):"
	p1_lbl.add_theme_font_size_override("font_size", 16)
	p1_lbl.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	vbox.add_child(p1_lbl)

	var p1_row := HBoxContainer.new()
	p1_row.add_theme_constant_override("separation", 10)
	vbox.add_child(p1_row)
	for sp in SpeciesData.ALL_SPECIES:
		var info := SpeciesData.get_species_info(sp)
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = "%s\n(%s & %s)" % [info["name"], info["pair_names"][0], info["pair_names"][1]]
		btn.pressed.connect(func():
			_selected_p1_species = sp
			_refresh_setup_buttons()
		)
		p1_row.add_child(btn)
		_p1_buttons[sp] = btn

	# Player 2 local multiplayer toggle & row
	_p2_toggle_btn = Button.new()
	_p2_toggle_btn.text = "Local 2-Player Mode: OFF (1 Human + 7 AI Pets)"
	_p2_toggle_btn.pressed.connect(func():
		_selected_p2_enabled = not _selected_p2_enabled
		_refresh_setup_buttons()
	)
	vbox.add_child(_p2_toggle_btn)

	var p2_row := HBoxContainer.new()
	p2_row.add_theme_constant_override("separation", 10)
	vbox.add_child(p2_row)
	for sp in SpeciesData.ALL_SPECIES:
		var info := SpeciesData.get_species_info(sp)
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = "P2: %s" % info["name"]
		btn.pressed.connect(func():
			_selected_p2_enabled = true
			_selected_p2_species = sp
			_refresh_setup_buttons()
		)
		p2_row.add_child(btn)
		_p2_buttons[sp] = btn

	var start_btn := Button.new()
	start_btn.text = "START ROOM BATTLE!"
	start_btn.custom_minimum_size = Vector2(0.0, 54.0)
	start_btn.add_theme_font_size_override("font_size", 22)
	start_btn.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	start_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.SUNSHINE_YELLOW, 3, 12))
	start_btn.add_theme_stylebox_override("hover", _make_cartoon_box(BrandPalette.SUNSHINE_YELLOW.lightened(0.15), 3, 12))
	start_btn.pressed.connect(func():
		_setup_panel.visible = false
		_victory_panel.visible = false
		start_match_requested.emit(_selected_p1_species, _selected_p2_enabled, _selected_p2_species)
	)
	vbox.add_child(start_btn)

	_refresh_setup_buttons()
	_setup_panel.visible = true


func _refresh_setup_buttons() -> void:
	for sp in SpeciesData.ALL_SPECIES:
		var col := SpeciesData.get_color(sp)
		var p1_btn: Button = _p1_buttons[sp]
		var p1_selected := sp == _selected_p1_species
		p1_btn.add_theme_stylebox_override("normal", _make_cartoon_box(col if p1_selected else Color(col, 0.32), 4 if p1_selected else 2, 10))
		p1_btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE if p1_selected else BrandPalette.INK_BLACK)

		var p2_btn: Button = _p2_buttons[sp]
		var p2_selected := _selected_p2_enabled and sp == _selected_p2_species
		p2_btn.disabled = not _selected_p2_enabled
		p2_btn.add_theme_stylebox_override("normal", _make_cartoon_box(col if p2_selected else Color(col, 0.28), 4 if p2_selected else 2, 10))
		p2_btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE if p2_selected else BrandPalette.INK_BLACK)

	if _selected_p2_enabled:
		var mode_note := "CO-OP PAIR!" if _selected_p2_species == _selected_p1_species else "RIVAL PAIRS!"
		_p2_toggle_btn.text = "Local 2-Player Mode: ON (%s — pick P2 species below)" % mode_note
	else:
		_p2_toggle_btn.text = "Local 2-Player Mode: OFF (click to add local P2 on Arrows/Gamepad 2)"


func _build_victory_overlay() -> void:
	_victory_panel = PanelContainer.new()
	_victory_panel.position = Vector2(310.0, 165.0)
	_victory_panel.size = Vector2(660.0, 360.0)
	_victory_panel.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.LIVING_ROOM_CREAM, 4, 16))
	_victory_panel.visible = false
	add_child(_victory_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	_victory_panel.add_child(vbox)

	_victory_title = Label.new()
	_victory_title.text = "DOGS DOMINATE THE LIVING ROOM!"
	_victory_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_victory_title.add_theme_font_size_override("font_size", 28)
	_victory_title.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	vbox.add_child(_victory_title)

	_victory_body = Label.new()
	_victory_body.text = ""
	_victory_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_victory_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_victory_body.add_theme_font_size_override("font_size", 17)
	_victory_body.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	vbox.add_child(_victory_body)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	vbox.add_child(btn_row)

	var again_btn := Button.new()
	again_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	again_btn.custom_minimum_size = Vector2(0.0, 48.0)
	again_btn.text = "PLAY AGAIN"
	again_btn.add_theme_font_size_override("font_size", 20)
	again_btn.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	again_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.SUNSHINE_YELLOW, 3, 12))
	again_btn.pressed.connect(func():
		_victory_panel.visible = false
		restart_requested.emit()
	)
	btn_row.add_child(again_btn)

	var change_btn := Button.new()
	change_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	change_btn.custom_minimum_size = Vector2(0.0, 48.0)
	change_btn.text = "CHANGE PETS"
	change_btn.add_theme_font_size_override("font_size", 20)
	change_btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	change_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.SKY_BLUE, 3, 12))
	change_btn.pressed.connect(show_setup_overlay)
	btn_row.add_child(change_btn)


func show_setup_overlay() -> void:
	_victory_panel.visible = false
	_setup_panel.visible = true


func hide_overlays() -> void:
	_setup_panel.visible = false
	_victory_panel.visible = false


func update_state(state: Dictionary) -> void:
	var sec := int(ceil(state.get("time_remaining", 0.0)))
	var mins := sec / 60
	var rem := sec % 60
	_timer_label.text = "LIVING ROOM  %02d:%02d" % [mins, rem]

	var ratios: Dictionary = state.get("ratios", {})
	var stars: Dictionary = state.get("privilege_stars", {})
	var favored: int = state.get("favored_species", SpeciesData.Species.NONE)

	for sp in SpeciesData.ALL_SPECIES:
		var pct := int(round(ratios.get(sp, 0.0) * 100.0))
		var star_count: int = stars.get(sp, 0)
		var star_txt := " *%d" % star_count if star_count > 0 else ""
		var crown := " [PRIVILEGED!]" if favored == sp else ""
		_species_labels[sp].text = "%s: %d%%%s%s" % [SpeciesData.get_species_name(sp), pct, star_txt, crown]
		_species_bars[sp].value = float(pct)

	var trips: int = state.get("humans_tripped", 0)
	_status_label.text = "Human Trips: %d" % trips


func show_victory(summary: Dictionary) -> void:
	var winner_name: String = summary.get("winner_name", "Pets").to_upper()
	var pair: Array = summary.get("winner_pair", [])
	var pair_str := "%s & %s" % [pair[0], pair[1]] if pair.size() >= 2 else winner_name
	var reason: String = summary.get("reason", "ROUND COMPLETE")
	var ratios: Dictionary = summary.get("ratios", {})
	var stars: Dictionary = summary.get("privilege_stars", {})
	var trips: int = summary.get("humans_tripped", 0)

	_victory_title.text = "%s WIN THE LIVING ROOM!" % winner_name
	var lines: PackedStringArray = [
		"%s — %s claim Human Privileges!" % [reason, pair_str],
		"",
	]
	for sp in SpeciesData.ALL_SPECIES:
		var pct := int(round(ratios.get(sp, 0.0) * 100.0))
		lines.append("%s: %d%% territory  |  %d Human Privilege stars" % [
			SpeciesData.get_species_name(sp),
			pct,
			stars.get(sp, 0),
		])
	lines.append("")
	lines.append("Clumsy Human tripped into traps %d time(s)!" % trips)

	_victory_body.text = "\n".join(lines)
	_victory_panel.visible = true

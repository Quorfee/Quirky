class_name GameHUD
extends CanvasLayer
## Cartoon scoreboard HUD, 8 Core Zones x 4 Variants (32-level) picker,
## House & Garden Dominance Map overlay, Pet Pair / 1P-2P selector,
## and Round Victory screen with official Quirky spy-emblem logo (ADR-0002).
## Uses exact RGB values from branding/BRAND.md.

const LOGO_TEXTURE_PATH := "res://assets/branding/quirky-logo-badge.png"

signal start_match_requested(p1_species: int, p2_enabled: bool, p2_species: int, variant_id: String)
signal restart_requested()
signal next_level_requested()
signal preview_variant_requested(variant_id: String)
signal select_campaign_level_requested(variant_id: String)
signal reset_campaign_requested()
signal toggle_touch_requested()
signal toggle_sfx_requested()

var _timer_label: Label = null
var _status_label: Label = null
var _sfx_btn: Button = null
var _species_labels: Dictionary = {}
var _species_bars: Dictionary = {}
var _setup_panel: PanelContainer = null
var _victory_panel: PanelContainer = null
var _campaign_panel: PanelContainer = null
var _campaign_summary_label: Label = null
var _campaign_grid: GridContainer = null
var _victory_title: Label = null
var _victory_body: Label = null
var _logo_texture: Texture2D = null
var _logo_rect: TextureRect = null

var _campaign_progress: CampaignProgress = null
var _selected_zone_id: String = RoomVariantCatalog.ZONE_LIVING_ROOM
var _selected_variant_id: String = RoomVariantCatalog.DEFAULT_VARIANT_ID
var _selected_p1_species: int = SpeciesData.Species.DOGS
var _selected_p2_enabled: bool = false
var _selected_p2_species: int = SpeciesData.Species.DOGS

var _zone_buttons: Dictionary = {}
var _variant_row: HBoxContainer = null
var _variant_buttons: Dictionary = {}
var _modifier_hint: Label = null
var _p1_buttons: Dictionary = {}
var _p2_buttons: Dictionary = {}
var _p2_toggle_btn: Button = null


func _ready() -> void:
	layer = 10
	_build_top_bar()
	_build_bottom_hint_bar()
	_build_setup_overlay()
	_build_victory_overlay()
	_build_campaign_overlay()


func _load_logo_texture() -> Texture2D:
	if _logo_texture != null:
		return _logo_texture
	var loaded := ResourceLoader.load(LOGO_TEXTURE_PATH)
	if loaded is Texture2D:
		_logo_texture = loaded
		return _logo_texture
	var abs_path := ProjectSettings.globalize_path(LOGO_TEXTURE_PATH)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			_logo_texture = ImageTexture.create_from_image(img)
	return _logo_texture


func get_logo_texture() -> Texture2D:
	return _load_logo_texture()


func set_campaign_progress(progress: CampaignProgress) -> void:
	_campaign_progress = progress
	_refresh_setup_buttons()
	_refresh_campaign_overlay()


func _make_cartoon_box(bg: Color, border_w: int = 3, radius: int = 10, border_col: Color = BrandPalette.INK_BLACK) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border_col
	box.set_border_width_all(border_w)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 8
	box.content_margin_right = 8
	box.content_margin_top = 5
	box.content_margin_bottom = 5
	return box


func _build_top_bar() -> void:
	var top := PanelContainer.new()
	top.position = Vector2(16.0, 10.0)
	top.size = Vector2(1248.0, 62.0)
	top.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.LIVING_ROOM_CREAM, 3, 12))
	add_child(top)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	top.add_child(hbox)

	var timer_box := PanelContainer.new()
	timer_box.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.SUNSHINE_YELLOW, 3, 8))
	hbox.add_child(timer_box)

	_timer_label = Label.new()
	_timer_label.text = "LIVING ROOM: EVERYDAY  01:30"
	_timer_label.add_theme_font_size_override("font_size", 15)
	_timer_label.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	timer_box.add_child(_timer_label)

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
		lbl.add_theme_font_size_override("font_size", 13)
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

	var status_box := PanelContainer.new()
	status_box.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.HUMAN_DENIM_BLUE, 2, 8))
	hbox.add_child(status_box)

	_status_label = Label.new()
	_status_label.text = "Human Trips: 0"
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	status_box.add_child(_status_label)


func _build_bottom_hint_bar() -> void:
	var bar := PanelContainer.new()
	bar.position = Vector2(16.0, 682.0)
	bar.size = Vector2(1248.0, 32.0)
	bar.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.INK_BLACK, 2, 8))
	add_child(bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	bar.add_child(hbox)

	var hint := Label.new()
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.text = "P1: WASD/Arrows Move+Jump | E/F Trap | Q/G Charm   ||   P2: Arrows + / Trap + . Charm   ||   M: Mute SFX"
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	hbox.add_child(hint)

	var map_btn := Button.new()
	map_btn.text = "Dominance Map"
	map_btn.focus_mode = Control.FOCUS_NONE
	map_btn.add_theme_font_size_override("font_size", 12)
	map_btn.pressed.connect(show_campaign_overlay)
	hbox.add_child(map_btn)

	_sfx_btn = Button.new()
	_sfx_btn.text = "SFX: ON"
	_sfx_btn.focus_mode = Control.FOCUS_NONE
	_sfx_btn.add_theme_font_size_override("font_size", 12)
	_sfx_btn.pressed.connect(func(): toggle_sfx_requested.emit())
	hbox.add_child(_sfx_btn)

	var touch_btn := Button.new()
	touch_btn.text = "Touch UI"
	touch_btn.focus_mode = Control.FOCUS_NONE
	touch_btn.add_theme_font_size_override("font_size", 12)
	touch_btn.pressed.connect(func(): toggle_touch_requested.emit())
	hbox.add_child(touch_btn)

	var pets_btn := Button.new()
	pets_btn.text = "Level / Pets / 2P"
	pets_btn.focus_mode = Control.FOCUS_NONE
	pets_btn.add_theme_font_size_override("font_size", 12)
	pets_btn.pressed.connect(show_setup_overlay)
	hbox.add_child(pets_btn)


func set_sfx_muted(is_muted: bool) -> void:
	if _sfx_btn != null:
		_sfx_btn.text = "SFX: MUTE" if is_muted else "SFX: ON"


func _build_setup_overlay() -> void:
	_setup_panel = PanelContainer.new()
	_setup_panel.position = Vector2(180.0, 76.0)
	_setup_panel.size = Vector2(920.0, 600.0)
	_setup_panel.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.LIVING_ROOM_CREAM, 4, 16))
	add_child(_setup_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_setup_panel.add_child(vbox)

	var header := HBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_theme_constant_override("separation", 14)
	vbox.add_child(header)

	_logo_rect = TextureRect.new()
	_logo_rect.texture = _load_logo_texture()
	_logo_rect.custom_minimum_size = Vector2(74.0, 74.0)
	_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(_logo_rect)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.add_theme_constant_override("separation", 2)
	header.add_child(title_box)

	var title := Label.new()
	title.text = "QUIRKY — HOUSE & GARDEN DOMINANCE (32 LEVELS)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.add_theme_font_size_override("font_size", 23)
	title.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	title_box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Cooperative species pairs battle rival species for Human Privileges across 4 rearranged indoor rooms and 4 seasonal garden zones!"
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	title_box.add_child(subtitle)

	var map_quick_btn := Button.new()
	map_quick_btn.text = "Dominance\nMap"
	map_quick_btn.custom_minimum_size = Vector2(108.0, 56.0)
	map_quick_btn.add_theme_font_size_override("font_size", 13)
	map_quick_btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	map_quick_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.HUMAN_DENIM_BLUE, 3, 10))
	map_quick_btn.pressed.connect(show_campaign_overlay)
	header.add_child(map_quick_btn)

	# Core Zone picker (2 x 4 grid = 8 Core Zones x 4 Variants = 32 playable levels)
	var zone_lbl := Label.new()
	zone_lbl.text = "1. Pick Core Zone & Variant (Row 1: 4 Indoor Rooms x 4 | Row 2: 4 Garden Zones x 4 Seasons):"
	zone_lbl.add_theme_font_size_override("font_size", 14)
	zone_lbl.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	vbox.add_child(zone_lbl)

	var zone_grid := GridContainer.new()
	zone_grid.columns = 4
	zone_grid.add_theme_constant_override("h_separation", 8)
	zone_grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(zone_grid)
	for z in RoomVariantCatalog.get_zones():
		var zid: String = z["zone_id"]
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 13)
		btn.text = "%s (%s)" % [z["zone_name"], z["category"]]
		btn.pressed.connect(func():
			_selected_zone_id = zid
			var variants := RoomVariantCatalog.get_variants_for_zone(zid)
			if not variants.is_empty():
				_selected_variant_id = variants[0]["id"]
				preview_variant_requested.emit(_selected_variant_id)
			_rebuild_variant_buttons()
			_refresh_setup_buttons()
		)
		zone_grid.add_child(btn)
		_zone_buttons[zid] = btn

	_variant_row = HBoxContainer.new()
	_variant_row.add_theme_constant_override("separation", 8)
	vbox.add_child(_variant_row)

	_modifier_hint = Label.new()
	_modifier_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modifier_hint.add_theme_font_size_override("font_size", 13)
	_modifier_hint.add_theme_color_override("font_color", BrandPalette.HUMAN_DENIM_BLUE)
	vbox.add_child(_modifier_hint)

	# Player 1 species row
	var p1_lbl := Label.new()
	p1_lbl.text = "2. Pick Player 1 Species Pair (paired with AI or P2 teammate):"
	p1_lbl.add_theme_font_size_override("font_size", 14)
	p1_lbl.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	vbox.add_child(p1_lbl)

	var p1_row := HBoxContainer.new()
	p1_row.add_theme_constant_override("separation", 8)
	vbox.add_child(p1_row)
	for sp in SpeciesData.ALL_SPECIES:
		var info := SpeciesData.get_species_info(sp)
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 13)
		btn.text = "%s\n(%s & %s)" % [info["name"], info["pair_names"][0], info["pair_names"][1]]
		btn.pressed.connect(func():
			_selected_p1_species = sp
			_refresh_setup_buttons()
		)
		p1_row.add_child(btn)
		_p1_buttons[sp] = btn

	# Player 2 local multiplayer toggle & row
	_p2_toggle_btn = Button.new()
	_p2_toggle_btn.add_theme_font_size_override("font_size", 13)
	_p2_toggle_btn.text = "Local 2-Player Mode: OFF (1 Human + 7 AI Pets)"
	_p2_toggle_btn.pressed.connect(func():
		_selected_p2_enabled = not _selected_p2_enabled
		_refresh_setup_buttons()
	)
	vbox.add_child(_p2_toggle_btn)

	var p2_row := HBoxContainer.new()
	p2_row.add_theme_constant_override("separation", 8)
	vbox.add_child(p2_row)
	for sp in SpeciesData.ALL_SPECIES:
		var info := SpeciesData.get_species_info(sp)
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 13)
		btn.text = "P2: %s" % info["name"]
		btn.pressed.connect(func():
			_selected_p2_enabled = true
			_selected_p2_species = sp
			_refresh_setup_buttons()
		)
		p2_row.add_child(btn)
		_p2_buttons[sp] = btn

	var start_btn := Button.new()
	start_btn.text = "START LEVEL BATTLE!"
	start_btn.custom_minimum_size = Vector2(0.0, 44.0)
	start_btn.add_theme_font_size_override("font_size", 20)
	start_btn.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	start_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.SUNSHINE_YELLOW, 3, 12))
	start_btn.add_theme_stylebox_override("hover", _make_cartoon_box(BrandPalette.SUNSHINE_YELLOW.lightened(0.15), 3, 12))
	start_btn.pressed.connect(func():
		hide_overlays()
		start_match_requested.emit(_selected_p1_species, _selected_p2_enabled, _selected_p2_species, _selected_variant_id)
	)
	vbox.add_child(start_btn)

	_rebuild_variant_buttons()
	_refresh_setup_buttons()
	_setup_panel.visible = true


func _rebuild_variant_buttons() -> void:
	for child in _variant_row.get_children():
		child.queue_free()
	_variant_buttons.clear()

	for v in RoomVariantCatalog.get_variants_for_zone(_selected_zone_id):
		var vid: String = v["id"]
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 13)
		btn.text = v["variant_name"]
		btn.pressed.connect(func():
			_selected_variant_id = vid
			preview_variant_requested.emit(vid)
			_refresh_setup_buttons()
		)
		_variant_row.add_child(btn)
		_variant_buttons[vid] = btn


func _refresh_setup_buttons() -> void:
	for z in RoomVariantCatalog.get_zones():
		var zid: String = z["zone_id"]
		if not _zone_buttons.has(zid):
			continue
		var btn: Button = _zone_buttons[zid]
		var active: bool = zid == _selected_zone_id
		var owner := _campaign_progress.get_zone_owner(zid) if _campaign_progress != null else SpeciesData.Species.NONE
		var owner_tag := " [%s]" % SpeciesData.get_species_name(owner) if owner != SpeciesData.Species.NONE else ""
		btn.text = "%s%s" % [z["zone_name"], owner_tag]
		var col := BrandPalette.SKY_BLUE if active else BrandPalette.PAPER_WHITE
		var border_col := SpeciesData.get_color(owner) if (owner != SpeciesData.Species.NONE and not active) else BrandPalette.INK_BLACK
		btn.add_theme_stylebox_override("normal", _make_cartoon_box(col, 4 if active else 3, 8, border_col))
		btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE if active else BrandPalette.INK_BLACK)

	for vid in _variant_buttons.keys():
		var vbtn: Button = _variant_buttons[vid]
		var vactive: bool = vid == _selected_variant_id
		var v_data := RoomVariantCatalog.get_variant(vid)
		var owner := _campaign_progress.get_level_owner(vid) if _campaign_progress != null else SpeciesData.Species.NONE
		var tag := " (%s)" % SpeciesData.get_species_name(owner).left(3) if owner != SpeciesData.Species.NONE else ""
		vbtn.text = "%s%s" % [v_data["variant_name"], tag]
		var vcol := BrandPalette.SUNSHINE_YELLOW if vactive else BrandPalette.PAPER_WHITE
		var border_col := SpeciesData.get_color(owner) if (owner != SpeciesData.Species.NONE and not vactive) else BrandPalette.INK_BLACK
		vbtn.add_theme_stylebox_override("normal", _make_cartoon_box(vcol, 4 if vactive else 3, 8, border_col))
		vbtn.add_theme_color_override("font_color", BrandPalette.INK_BLACK)

	var current_v := RoomVariantCatalog.get_variant(_selected_variant_id)
	_modifier_hint.text = "Selected: %s  —  Twist: %s" % [current_v["full_title"], current_v["modifier_label"]]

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


func _build_campaign_overlay() -> void:
	_campaign_panel = PanelContainer.new()
	_campaign_panel.position = Vector2(140.0, 82.0)
	_campaign_panel.size = Vector2(1000.0, 588.0)
	_campaign_panel.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.LIVING_ROOM_CREAM, 4, 16))
	_campaign_panel.visible = false
	add_child(_campaign_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_campaign_panel.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr.add_theme_constant_override("separation", 12)
	vbox.add_child(hdr)

	var c_logo := TextureRect.new()
	c_logo.texture = _load_logo_texture()
	c_logo.custom_minimum_size = Vector2(52.0, 52.0)
	c_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr.add_child(c_logo)

	var c_title := Label.new()
	c_title.text = "HOUSE & GARDEN DOMINANCE MAP (32 LEVELS)"
	c_title.add_theme_font_size_override("font_size", 24)
	c_title.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	hdr.add_child(c_title)

	_campaign_summary_label = Label.new()
	_campaign_summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_campaign_summary_label.add_theme_font_size_override("font_size", 14)
	_campaign_summary_label.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	vbox.add_child(_campaign_summary_label)

	_campaign_grid = GridContainer.new()
	_campaign_grid.columns = 5
	_campaign_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_campaign_grid.add_theme_constant_override("h_separation", 6)
	_campaign_grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(_campaign_grid)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	vbox.add_child(footer)

	var reset_btn := Button.new()
	reset_btn.text = "Reset Campaign"
	reset_btn.custom_minimum_size = Vector2(180.0, 40.0)
	reset_btn.add_theme_font_size_override("font_size", 15)
	reset_btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	reset_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.SLAPSTICK_RED, 3, 10))
	reset_btn.pressed.connect(func(): reset_campaign_requested.emit())
	footer.add_child(reset_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)

	var close_btn := Button.new()
	close_btn.text = "Back to Setup"
	close_btn.custom_minimum_size = Vector2(200.0, 40.0)
	close_btn.add_theme_font_size_override("font_size", 16)
	close_btn.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	close_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.SUNSHINE_YELLOW, 3, 10))
	close_btn.pressed.connect(show_setup_overlay)
	footer.add_child(close_btn)


func _refresh_campaign_overlay() -> void:
	if _campaign_grid == null:
		return
	for child in _campaign_grid.get_children():
		child.queue_free()

	var parts: PackedStringArray = []
	for sp in SpeciesData.ALL_SPECIES:
		var lvl_c := _campaign_progress.get_species_level_count(sp) if _campaign_progress != null else 0
		var zone_c := _campaign_progress.get_species_zone_count(sp) if _campaign_progress != null else 0
		parts.append("%s: %d/32 (%d zones)" % [SpeciesData.get_species_name(sp), lvl_c, zone_c])
	var conquered := _campaign_progress.get_total_conquered_levels() if _campaign_progress != null else 0
	_campaign_summary_label.text = "Conquered: %d/32  |  %s" % [conquered, "   ".join(parts)]

	for z in RoomVariantCatalog.get_zones():
		var zid: String = z["zone_id"]
		var z_owner := _campaign_progress.get_zone_owner(zid) if _campaign_progress != null else SpeciesData.Species.NONE
		var z_lbl := Label.new()
		z_lbl.text = "%s\n(%s)" % [z["zone_name"], SpeciesData.get_species_name(z_owner) if z_owner != SpeciesData.Species.NONE else "Contested"]
		z_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		z_lbl.add_theme_font_size_override("font_size", 13)
		z_lbl.add_theme_color_override("font_color", SpeciesData.get_color(z_owner) if z_owner != SpeciesData.Species.NONE else BrandPalette.INK_BLACK)
		_campaign_grid.add_child(z_lbl)

		for v in RoomVariantCatalog.get_variants_for_zone(zid):
			var vid: String = v["id"]
			var owner := _campaign_progress.get_level_owner(vid) if _campaign_progress != null else SpeciesData.Species.NONE
			var btn := Button.new()
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			btn.add_theme_font_size_override("font_size", 12)
			var owner_txt := SpeciesData.get_species_name(owner) if owner != SpeciesData.Species.NONE else "Open"
			btn.text = "%s\n[%s]" % [v["variant_name"], owner_txt]
			var bg := SpeciesData.get_color(owner) if owner != SpeciesData.Species.NONE else BrandPalette.PAPER_WHITE
			btn.add_theme_stylebox_override("normal", _make_cartoon_box(bg, 2, 8))
			btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE if owner != SpeciesData.Species.NONE else BrandPalette.INK_BLACK)
			btn.pressed.connect(func():
				select_campaign_level_requested.emit(vid)
			)
			_campaign_grid.add_child(btn)


func _build_victory_overlay() -> void:
	_victory_panel = PanelContainer.new()
	_victory_panel.position = Vector2(260.0, 136.0)
	_victory_panel.size = Vector2(760.0, 420.0)
	_victory_panel.add_theme_stylebox_override("panel", _make_cartoon_box(BrandPalette.LIVING_ROOM_CREAM, 4, 16))
	_victory_panel.visible = false
	add_child(_victory_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_victory_panel.add_child(vbox)

	var v_header := HBoxContainer.new()
	v_header.alignment = BoxContainer.ALIGNMENT_CENTER
	v_header.add_theme_constant_override("separation", 12)
	vbox.add_child(v_header)

	var v_logo := TextureRect.new()
	v_logo.texture = _load_logo_texture()
	v_logo.custom_minimum_size = Vector2(54.0, 54.0)
	v_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v_header.add_child(v_logo)

	_victory_title = Label.new()
	_victory_title.text = "DOGS DOMINATE THE LEVEL!"
	_victory_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_victory_title.add_theme_font_size_override("font_size", 24)
	_victory_title.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	v_header.add_child(_victory_title)

	_victory_body = Label.new()
	_victory_body.text = ""
	_victory_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_victory_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_victory_body.add_theme_font_size_override("font_size", 15)
	_victory_body.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	vbox.add_child(_victory_body)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	vbox.add_child(btn_row)

	var next_btn := Button.new()
	next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_btn.custom_minimum_size = Vector2(0.0, 48.0)
	next_btn.text = "NEXT LEVEL >>"
	next_btn.add_theme_font_size_override("font_size", 17)
	next_btn.add_theme_color_override("font_color", BrandPalette.INK_BLACK)
	next_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.SUNSHINE_YELLOW, 3, 12))
	next_btn.pressed.connect(func():
		_victory_panel.visible = false
		next_level_requested.emit()
	)
	btn_row.add_child(next_btn)

	var again_btn := Button.new()
	again_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	again_btn.custom_minimum_size = Vector2(0.0, 48.0)
	again_btn.text = "REPLAY"
	again_btn.add_theme_font_size_override("font_size", 17)
	again_btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	again_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.RABBITS_GREEN, 3, 12))
	again_btn.pressed.connect(func():
		_victory_panel.visible = false
		restart_requested.emit()
	)
	btn_row.add_child(again_btn)

	var map_btn := Button.new()
	map_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_btn.custom_minimum_size = Vector2(0.0, 48.0)
	map_btn.text = "DOMINANCE MAP"
	map_btn.add_theme_font_size_override("font_size", 16)
	map_btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	map_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.HUMAN_DENIM_BLUE, 3, 12))
	map_btn.pressed.connect(show_campaign_overlay)
	btn_row.add_child(map_btn)

	var change_btn := Button.new()
	change_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	change_btn.custom_minimum_size = Vector2(0.0, 48.0)
	change_btn.text = "LEVEL / PETS"
	change_btn.add_theme_font_size_override("font_size", 16)
	change_btn.add_theme_color_override("font_color", BrandPalette.PAPER_WHITE)
	change_btn.add_theme_stylebox_override("normal", _make_cartoon_box(BrandPalette.SKY_BLUE, 3, 12))
	change_btn.pressed.connect(show_setup_overlay)
	btn_row.add_child(change_btn)


func sync_selected_variant(variant_id: String) -> void:
	var v := RoomVariantCatalog.get_variant(variant_id)
	_selected_zone_id = v["zone_id"]
	_selected_variant_id = v["id"]
	_rebuild_variant_buttons()
	_refresh_setup_buttons()


func show_setup_overlay() -> void:
	_victory_panel.visible = false
	_campaign_panel.visible = false
	_refresh_setup_buttons()
	_setup_panel.visible = true


func show_campaign_overlay() -> void:
	_setup_panel.visible = false
	_victory_panel.visible = false
	_refresh_campaign_overlay()
	_campaign_panel.visible = true


func hide_overlays() -> void:
	_setup_panel.visible = false
	_victory_panel.visible = false
	_campaign_panel.visible = false


func update_state(state: Dictionary) -> void:
	var sec := int(ceil(state.get("time_remaining", 0.0)))
	var mins := sec / 60
	var rem := sec % 60
	var title_txt: String = String(state.get("full_title", "LIVING ROOM"))
	_timer_label.text = "%s  %02d:%02d" % [title_txt, mins, rem]

	var ratios: Dictionary = state.get("ratios", {})
	var stars: Dictionary = state.get("privilege_stars", {})
	var favored: int = state.get("favored_species", SpeciesData.Species.NONE)

	for sp in SpeciesData.ALL_SPECIES:
		var pct := int(round(ratios.get(sp, 0.0) * 100.0))
		var star_count: int = int(stars.get(sp, 0))
		var star_txt := " *%d" % star_count if star_count > 0 else ""
		var crown := " [PRIVILEGED!]" if favored == sp else ""
		_species_labels[sp].text = "%s: %d%%%s%s" % [SpeciesData.get_species_name(sp), pct, star_txt, crown]
		_species_bars[sp].value = float(pct)

	var trips: int = int(state.get("humans_tripped", 0))
	_status_label.text = "Human Trips: %d" % trips


func show_victory(summary: Dictionary) -> void:
	var winner_sp: int = int(summary.get("winner_species", SpeciesData.Species.DOGS))
	var winner_name: String = String(summary.get("winner_name", "Pets")).to_upper()
	var full_title: String = String(summary.get("full_title", "THE ROOM"))
	var pair: Array = summary.get("winner_pair", [])
	var pair_str := "%s & %s" % [pair[0], pair[1]] if pair.size() >= 2 else winner_name
	var reason: String = String(summary.get("reason", "ROUND COMPLETE"))
	var ratios: Dictionary = summary.get("ratios", {})
	var stars: Dictionary = summary.get("privilege_stars", {})
	var trips: int = int(summary.get("humans_tripped", 0))

	_victory_title.text = "%s WIN %s!" % [winner_name, full_title]
	var lines: PackedStringArray = [
		"%s — %s claim Human Privileges!" % [reason, pair_str],
		"",
	]
	for sp in SpeciesData.ALL_SPECIES:
		var pct := int(round(ratios.get(sp, 0.0) * 100.0))
		lines.append("%s: %d%% territory  |  %d Human Privilege stars" % [
			SpeciesData.get_species_name(sp),
			pct,
			int(stars.get(sp, 0)),
		])
	lines.append("")
	lines.append("Clumsy Human tripped into traps %d time(s)!" % trips)

	if _campaign_progress != null:
		var lvls := _campaign_progress.get_species_level_count(winner_sp)
		var zones := _campaign_progress.get_species_zone_count(winner_sp)
		if _campaign_progress.has_total_house_and_garden_dominance(winner_sp):
			lines.append("GRAND VICTORY: %s ACHIEVED TOTAL HOUSE & GARDEN DOMINANCE (32/32)!" % winner_name)
		else:
			lines.append("House & Garden Campaign: %s hold %d/32 levels (%d/8 core zones dominated)" % [winner_name, lvls, zones])

	_victory_body.text = "\n".join(lines)
	_victory_panel.visible = true

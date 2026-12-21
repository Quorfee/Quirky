class_name Main
extends Node
## Root orchestrator connecting LivingRoom (reusable arena), GameHUD, CartoonSFX,
## CampaignProgress (32-level House & Garden Dominance), and Android TouchControls.

@onready var living_room: LivingRoom = $LivingRoom
@onready var hud: GameHUD = $GameHUD
@onready var sfx: CartoonSFX = $CartoonSFX
@onready var touch_controls: TouchControls = $TouchLayer/TouchControls

var campaign: CampaignProgress = CampaignProgress.new()
var _last_p1_species: int = SpeciesData.Species.DOGS
var _last_p2_enabled: bool = false
var _last_p2_species: int = SpeciesData.Species.DOGS
var _current_variant_id: String = RoomVariantCatalog.DEFAULT_VARIANT_ID


func _ready() -> void:
	campaign.load_from_disk()
	living_room.set_sfx(sfx)
	hud.set_campaign_progress(campaign)

	living_room.hud_state_changed.connect(hud.update_state)
	living_room.round_finished.connect(_on_round_finished)
	hud.start_match_requested.connect(_on_start_match_requested)
	hud.restart_requested.connect(_on_restart_requested)
	hud.next_level_requested.connect(_on_next_level_requested)
	hud.preview_variant_requested.connect(_on_preview_variant_requested)
	hud.select_campaign_level_requested.connect(_on_select_campaign_level_requested)
	hud.reset_campaign_requested.connect(_on_reset_campaign_requested)
	hud.toggle_touch_requested.connect(_on_toggle_touch_requested)
	hud.toggle_sfx_requested.connect(_on_toggle_sfx_requested)
	touch_controls.virtual_input_updated.connect(_on_virtual_input_updated)

	# Pause room simulation while the initial level/pet-pair selector is shown
	living_room.round_active = false
	living_room.process_mode = Node.PROCESS_MODE_DISABLED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_T:
			_on_toggle_touch_requested()
		elif event.keycode == KEY_M:
			_on_toggle_sfx_requested()
		elif event.keycode == KEY_R and not living_room.round_active:
			_on_restart_requested()


func _on_preview_variant_requested(variant_id: String) -> void:
	_current_variant_id = variant_id
	living_room.load_variant(variant_id)


func _on_select_campaign_level_requested(variant_id: String) -> void:
	_current_variant_id = variant_id
	living_room.load_variant(variant_id)
	hud.sync_selected_variant(variant_id)
	hud.show_setup_overlay()


func _on_reset_campaign_requested() -> void:
	campaign.reset_progress(true)
	hud.set_campaign_progress(campaign)


func _on_start_match_requested(p1_species: int, p2_enabled: bool, p2_species: int, variant_id: String) -> void:
	_last_p1_species = p1_species
	_last_p2_enabled = p2_enabled
	_last_p2_species = p2_species
	_current_variant_id = variant_id
	living_room.process_mode = Node.PROCESS_MODE_INHERIT
	living_room.start_round(p1_species, p2_enabled, p2_species, variant_id)
	hud.hide_overlays()


func _on_restart_requested() -> void:
	living_room.process_mode = Node.PROCESS_MODE_INHERIT
	living_room.start_round(_last_p1_species, _last_p2_enabled, _last_p2_species, _current_variant_id)
	hud.hide_overlays()


func _on_next_level_requested() -> void:
	_current_variant_id = RoomVariantCatalog.get_next_variant_id(_current_variant_id)
	hud.sync_selected_variant(_current_variant_id)
	living_room.process_mode = Node.PROCESS_MODE_INHERIT
	living_room.start_round(_last_p1_species, _last_p2_enabled, _last_p2_species, _current_variant_id)
	hud.hide_overlays()


func _on_round_finished(summary: Dictionary) -> void:
	campaign.record_round_result(summary, true)
	hud.set_campaign_progress(campaign)
	hud.show_victory(summary)


func _on_toggle_touch_requested() -> void:
	touch_controls.visible = not touch_controls.visible


func _on_toggle_sfx_requested() -> void:
	var muted := sfx.toggle_muted()
	hud.set_sfx_muted(muted)


func _on_virtual_input_updated(move_x: float, jump: bool, drop: bool, trap: bool, charm: bool) -> void:
	var p1 := living_room.get_player_one()
	if p1 != null:
		p1.set_virtual_input(move_x, jump, drop, trap, charm)

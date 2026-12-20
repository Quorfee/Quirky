class_name LivingRoom
extends Node2D
## First playable home room: "The Living Room" (FEAT-0001).
## Multi-tier Bubble-Bobble-style furniture platforms with Bounty-Bob claimable tiles,
## 4 cooperative pet species pairs (8 characters), hidden Spy-vs-Spy traps,
## periodic household power-ups, and a patrolling clumsy Human Denizen.

signal hud_state_changed(state: Dictionary)
signal round_finished(summary: Dictionary)

const ROUND_DURATION_SEC := 90.0
const DOMINANCE_WIN_RATIO := 0.75
const MAX_TRAPS_PER_SPECIES := 2
const POWERUP_SPAWN_INTERVAL := 9.0

# Multi-tier Living Room platforms: { id, label, x1, x2, y, one_way, color }
const PLATFORMS: Array[Dictionary] = [
	{"id": 0, "label": "Living Room Rug", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
	{"id": 1, "label": "Left Sofa", "x1": 80.0, "x2": 368.0, "y": 518.0, "one_way": true},
	{"id": 2, "label": "Coffee Table", "x1": 496.0, "x2": 784.0, "y": 532.0, "one_way": true},
	{"id": 3, "label": "Right Armchair", "x1": 912.0, "x2": 1200.0, "y": 518.0, "one_way": true},
	{"id": 4, "label": "Left Bookshelf", "x1": 144.0, "x2": 432.0, "y": 382.0, "one_way": true},
	{"id": 5, "label": "Fireplace Mantle", "x1": 512.0, "x2": 768.0, "y": 366.0, "one_way": true},
	{"id": 6, "label": "Right Sideboard", "x1": 848.0, "x2": 1136.0, "y": 382.0, "one_way": true},
	{"id": 7, "label": "Curtain Pelmet", "x1": 360.0, "x2": 920.0, "y": 236.0, "one_way": true},
]

var territory_grid: TerritoryGrid = null
var human: HumanDenizen = null
var pets: Array[PetController] = []
var active_traps: Array[SpeciesTrap] = []
var active_power_ups: Array[HouseholdPowerUp] = []

var round_active: bool = false
var time_remaining: float = ROUND_DURATION_SEC
var privilege_stars: Dictionary = {}
var traps_sprung_by_species: Dictionary = {}
var humans_tripped_total: int = 0

var _p1_species: int = SpeciesData.Species.DOGS
var _p2_enabled: bool = false
var _p2_species: int = SpeciesData.Species.DOGS  # Default 2P = co-op pair! Can also pick rival species
var _powerup_timer: float = 4.0
var _hud_sync_timer: float = 0.0
var _platforms_root: Node2D = null
var _actors_root: Node2D = null
var _fx_root: Node2D = null


func _ready() -> void:
	_build_room_geometry()
	if pets.is_empty():
		start_round(SpeciesData.Species.DOGS, false, SpeciesData.Species.DOGS)


func _build_room_geometry() -> void:
	if _actors_root != null:
		return
	_platforms_root = Node2D.new()
	_platforms_root.name = "Platforms"
	add_child(_platforms_root)

	territory_grid = TerritoryGrid.new()
	territory_grid.name = "TerritoryGrid"
	territory_grid.dominance_updated.connect(_on_dominance_updated)
	add_child(territory_grid)

	_actors_root = Node2D.new()
	_actors_root.name = "Actors"
	add_child(_actors_root)

	_fx_root = Node2D.new()
	_fx_root.name = "FX"
	add_child(_fx_root)

	# Build collision bodies + claimable tile strips for every Living Room platform
	for plat in PLATFORMS:
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		var width: float = plat["x2"] - plat["x1"]
		rect.size = Vector2(width, 20.0)
		shape.shape = rect
		shape.one_way_collision = plat["one_way"]
		body.position = Vector2((plat["x1"] + plat["x2"]) * 0.5, plat["y"] + 10.0)
		body.add_child(shape)
		_platforms_root.add_child(body)

		territory_grid.add_platform_strip(plat["x1"], plat["x2"], plat["y"], plat["id"], 48.0)

	# Ceiling cap so pets can't fly off the top of the Living Room
	var ceiling := StaticBody2D.new()
	ceiling.collision_layer = 1
	var ceil_shape := CollisionShape2D.new()
	var ceil_rect := RectangleShape2D.new()
	ceil_rect.size = Vector2(1320.0, 24.0)
	ceil_shape.shape = ceil_rect
	ceiling.position = Vector2(640.0, 74.0)
	ceiling.add_child(ceil_shape)
	_platforms_root.add_child(ceiling)
	queue_redraw()


func start_round(p1_species: int = SpeciesData.Species.DOGS, p2_enabled: bool = false, p2_species: int = SpeciesData.Species.DOGS) -> void:
	_build_room_geometry()
	_p1_species = p1_species
	_p2_enabled = p2_enabled
	_p2_species = p2_species

	# Clear previous actors, traps, pickups, callouts
	for child in _actors_root.get_children():
		child.queue_free()
	for child in _fx_root.get_children():
		child.queue_free()
	pets.clear()
	active_traps.clear()
	active_power_ups.clear()

	territory_grid.reset_ownership()
	time_remaining = ROUND_DURATION_SEC
	humans_tripped_total = 0
	_powerup_timer = 4.5
	for sp in SpeciesData.ALL_SPECIES:
		privilege_stars[sp] = 0
		traps_sprung_by_species[sp] = 0

	# Spawn all 8 main characters (4 cooperative species pairs)
	var spawn_points: Dictionary = {
		SpeciesData.Species.DOGS: [Vector2(150.0, 635.0), Vector2(220.0, 505.0)],
		SpeciesData.Species.CATS: [Vector2(1130.0, 635.0), Vector2(1060.0, 505.0)],
		SpeciesData.Species.RABBITS: [Vector2(260.0, 368.0), Vector2(560.0, 222.0)],
		SpeciesData.Species.GUINEA_PIGS: [Vector2(1010.0, 368.0), Vector2(720.0, 222.0)],
	}

	var p1_assigned := false
	var p2_assigned := false

	for sp in SpeciesData.ALL_SPECIES:
		var pts: Array = spawn_points[sp]
		for pair_idx in range(2):
			var slot := 0
			if not p1_assigned and sp == _p1_species and pair_idx == 0:
				slot = 1
				p1_assigned = true
			elif _p2_enabled and not p2_assigned and sp == _p2_species:
				if slot == 0:
					slot = 2
					p2_assigned = true

			var pet := PetController.new()
			pet.position = pts[pair_idx]
			_actors_root.add_child(pet)
			pet.setup(sp, pair_idx, slot, self)
			pets.append(pet)

	# Spawn the patrolling Human Denizen
	human = HumanDenizen.new()
	human.position = Vector2(640.0, 646.0)
	human.privileges_awarded.connect(_on_human_privileges_awarded)
	human.blundered_into_trap.connect(_on_human_blundered)
	_actors_root.add_child(human)
	human.setup(self)

	round_active = true
	_emit_hud_state()


func is_two_player_mode() -> bool:
	return _p2_enabled


func get_player_one() -> PetController:
	for pet in pets:
		if is_instance_valid(pet) and pet.player_slot == 1:
			return pet
	return null


func get_partner_for(pet: Node) -> PetController:
	for candidate in pets:
		if is_instance_valid(candidate) and candidate != pet and candidate.species == pet.species:
			return candidate
	return null


func get_human_controlled_species() -> Array[int]:
	var out: Array[int] = [_p1_species]
	if _p2_enabled and not out.has(_p2_species):
		out.append(_p2_species)
	return out


func _physics_process(delta: float) -> void:
	if not round_active:
		return

	time_remaining = maxf(0.0, time_remaining - delta)
	_powerup_timer -= delta
	if _powerup_timer <= 0.0:
		_powerup_timer = POWERUP_SPAWN_INTERVAL
		if _count_valid_power_ups() < 2:
			spawn_random_power_up()

	_check_trap_overlaps()
	_check_power_up_overlaps()

	_hud_sync_timer += delta
	if _hud_sync_timer >= 0.1:
		_hud_sync_timer = 0.0
		_emit_hud_state()

	if time_remaining <= 0.0:
		finish_round("TIME UP!")


func _check_trap_overlaps() -> void:
	var valid_traps: Array[SpeciesTrap] = []
	for trap in active_traps:
		if is_instance_valid(trap) and not trap.sprung:
			valid_traps.append(trap)
	active_traps = valid_traps

	for trap in active_traps:
		if not trap.armed or trap.sprung:
			continue

		# Inevitable cartoon rule: Human Denizen walks straight into EVERY trap!
		if is_instance_valid(human) and trap.can_trigger_for_human(human):
			if human.global_position.distance_to(trap.global_position) <= 34.0:
				trap.trigger_on_human(human, self)
				continue

		# Rival pets trigger the trap; owning species partner is completely immune!
		for pet in pets:
			if not is_instance_valid(pet):
				continue
			if trap.can_trigger_for_pet(pet):
				if pet.global_position.distance_to(trap.global_position) <= 28.0:
					trap.trigger_on_pet(pet, self)
					break


func _check_power_up_overlaps() -> void:
	var valid_pickups: Array[HouseholdPowerUp] = []
	for pu in active_power_ups:
		if is_instance_valid(pu) and not pu.is_collected:
			valid_pickups.append(pu)
	active_power_ups = valid_pickups

	for pu in active_power_ups:
		for pet in pets:
			if not is_instance_valid(pet):
				continue
			if pet.global_position.distance_to(pu.global_position) <= 30.0:
				pu.collect_by(pet, self)
				break


func claim_territory_under_pet(pet: PetController, radius: float = 20.0) -> int:
	if territory_grid == null or not round_active:
		return 0
	return territory_grid.claim_at_position(pet.global_position + Vector2(0.0, 6.0), pet.species, radius)


func claim_territory_burst(world_pos: Vector2, species: int, radius: float = 140.0) -> int:
	if territory_grid == null:
		return 0
	return territory_grid.claim_burst(world_pos, species, radius)


func boost_human_impression(species: int, amount: float, world_pos: Vector2) -> bool:
	if not is_instance_valid(human):
		return false
	var awarded := human.add_impression(species, amount)
	if not awarded:
		spawn_callout(world_pos + Vector2(0.0, -34.0), "+CHARM!", SpeciesData.get_color(species), BrandPalette.PAPER_WHITE)
	return awarded


func perform_pet_charm(pet: PetController) -> bool:
	if not is_instance_valid(human):
		return false
	var dist := pet.global_position.distance_to(human.global_position)
	if dist <= 135.0:
		var awarded := human.add_impression(pet.species, 36.0)
		if not awarded:
			spawn_callout(pet.global_position + Vector2(0.0, -40.0), "CUTE TRICK!", BrandPalette.SUNSHINE_YELLOW, BrandPalette.INK_BLACK)
		return true
	return false


func plant_trap_for_pet(pet: PetController) -> SpeciesTrap:
	# Enforce per-species trap limit so traps stay strategic and readable
	var existing_for_species: Array[SpeciesTrap] = []
	for t in active_traps:
		if is_instance_valid(t) and not t.sprung and t.owner_species == pet.species:
			existing_for_species.append(t)
	if existing_for_species.size() >= MAX_TRAPS_PER_SPECIES:
		var oldest := existing_for_species[0]
		active_traps.erase(oldest)
		oldest.queue_free()

	var trap := SpeciesTrap.new()
	trap.position = pet.global_position
	var show_to_local := get_human_controlled_species().has(pet.species)
	_actors_root.add_child(trap)
	trap.setup(pet.species, pet.pet_name, show_to_local)
	active_traps.append(trap)

	if show_to_local:
		spawn_callout(pet.global_position + Vector2(0.0, -36.0), "TRAP HIDDEN!", SpeciesData.get_color(pet.species), BrandPalette.PAPER_WHITE)
	return trap


func should_ai_plant_trap(pet: PetController, partner_pos: Vector2) -> bool:
	# Cooperative AI: don't stack traps on top of partner or existing friendly traps
	if pet.global_position.distance_to(partner_pos) < 110.0:
		return false
	var count := 0
	for t in active_traps:
		if is_instance_valid(t) and not t.sprung and t.owner_species == pet.species:
			count += 1
			if t.global_position.distance_to(pet.global_position) < 160.0:
				return false
	if count >= MAX_TRAPS_PER_SPECIES:
		return false
	# Prefer planting near rival territory or along the Human's path
	if territory_grid != null:
		for tile in territory_grid.tiles:
			if tile.owner_species != SpeciesData.Species.NONE and tile.owner_species != pet.species:
				if tile.global_position.distance_to(pet.global_position) < 42.0:
					return randf() < 0.08
	return randf() < 0.012


func on_trap_triggered_by_pet(trap: SpeciesTrap, victim: Node, wipe_radius: float, callout: String) -> void:
	traps_sprung_by_species[trap.owner_species] = traps_sprung_by_species.get(trap.owner_species, 0) + 1
	if territory_grid != null:
		territory_grid.wipe_rival_tiles(trap.global_position, trap.owner_species, wipe_radius)
	spawn_callout(
		victim.global_position + Vector2(0.0, -44.0),
		callout,
		BrandPalette.SLAPSTICK_RED,
		BrandPalette.PAPER_WHITE
	)


func on_trap_triggered_by_human(trap: SpeciesTrap, _human_node: Node) -> void:
	humans_tripped_total += 1
	if territory_grid != null:
		territory_grid.wipe_any_tiles(trap.global_position, 84.0)
	# If the human tripped on the favored species' trap, revoke their surge!
	if is_instance_valid(human) and human.favored_species == SpeciesData.Species.NONE:
		for pet in pets:
			if is_instance_valid(pet) and pet.species == trap.owner_species:
				pet.clear_human_privileges()
	# Slapstick bonus: clumsy human drops a household power-up!
	if _count_valid_power_ups() < 3:
		spawn_power_up_at(trap.global_position + Vector2(0.0, -28.0), randi() % 3)


func spawn_random_power_up() -> HouseholdPowerUp:
	var plat: Dictionary = PLATFORMS[1 + (randi() % (PLATFORMS.size() - 1))]
	var px := randf_range(plat["x1"] + 32.0, plat["x2"] - 32.0)
	var py: float = plat["y"] - 24.0
	return spawn_power_up_at(Vector2(px, py), randi() % 3)


func spawn_power_up_at(world_pos: Vector2, kind: int) -> HouseholdPowerUp:
	var pu := HouseholdPowerUp.new()
	pu.position = world_pos
	_actors_root.add_child(pu)
	pu.setup(kind)
	active_power_ups.append(pu)
	return pu


func find_nearest_power_up(from_pos: Vector2) -> HouseholdPowerUp:
	var best: HouseholdPowerUp = null
	var best_d := INF
	for pu in active_power_ups:
		if is_instance_valid(pu) and not pu.is_collected:
			var d := from_pos.distance_to(pu.global_position)
			if d < best_d:
				best_d = d
				best = pu
	return best


func _count_valid_power_ups() -> int:
	var n := 0
	for pu in active_power_ups:
		if is_instance_valid(pu) and not pu.is_collected:
			n += 1
	return n


func spawn_callout(world_pos: Vector2, msg: String, bg: Color, fg: Color) -> void:
	var callout := ComicCallout.new()
	callout.position = world_pos
	callout.text = msg
	callout.bubble_color = bg
	callout.text_color = fg
	_fx_root.add_child(callout)


func _on_human_privileges_awarded(species: int, _human_node: HumanDenizen) -> void:
	privilege_stars[species] = privilege_stars.get(species, 0) + 1
	# Cooperative species pair reward: BOTH pets in the winning species pair get the Power-Pill surge!
	for pet in pets:
		if is_instance_valid(pet) and pet.species == species:
			pet.apply_human_privileges(HumanDenizen.PRIVILEGE_DURATION)
	_emit_hud_state()


func _on_human_blundered(_trap: SpeciesTrap, _human_node: HumanDenizen) -> void:
	_emit_hud_state()


func _on_dominance_updated(_counts: Dictionary, _total: int) -> void:
	if not round_active:
		return
	for sp in SpeciesData.ALL_SPECIES:
		if territory_grid.get_species_ratio(sp) >= DOMINANCE_WIN_RATIO:
			finish_round("TOTAL ROOM DOMINANCE!")
			return


func finish_round(reason: String) -> void:
	if not round_active:
		return
	round_active = false

	# Winner determined by territory count (+ tie-break by Human Privileges stars)
	var winner := SpeciesData.Species.DOGS
	var best_score := -1
	for sp in SpeciesData.ALL_SPECIES:
		var tiles_owned: int = territory_grid.get_species_count(sp)
		var priv_count: int = int(privilege_stars.get(sp, 0))
		var score: int = tiles_owned * 10 + priv_count * 15
		if score > best_score:
			best_score = score
			winner = sp

	var ratios: Dictionary = {}
	for sp in SpeciesData.ALL_SPECIES:
		ratios[sp] = territory_grid.get_species_ratio(sp)

	var summary := {
		"winner_species": winner,
		"winner_name": SpeciesData.get_species_name(winner),
		"winner_pair": SpeciesData.get_species_info(winner)["pair_names"],
		"reason": reason,
		"ratios": ratios,
		"privilege_stars": privilege_stars.duplicate(),
		"traps_sprung": traps_sprung_by_species.duplicate(),
		"humans_tripped": humans_tripped_total,
	}
	_emit_hud_state()
	round_finished.emit(summary)


func _emit_hud_state() -> void:
	var ratios: Dictionary = {}
	for sp in SpeciesData.ALL_SPECIES:
		ratios[sp] = territory_grid.get_species_ratio(sp) if territory_grid != null else 0.0
	var state := {
		"time_remaining": time_remaining,
		"ratios": ratios,
		"privilege_stars": privilege_stars.duplicate(),
		"favored_species": human.favored_species if is_instance_valid(human) else SpeciesData.Species.NONE,
		"humans_tripped": humans_tripped_total,
		"p1_species": _p1_species,
		"p2_enabled": _p2_enabled,
		"p2_species": _p2_species,
	}
	hud_state_changed.emit(state)


func _draw() -> void:
	# Warm Living Room Cream wallpaper with subtle classic cartoon vertical stripes
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), BrandPalette.LIVING_ROOM_CREAM, true)
	for x in range(0, 1280, 64):
		draw_rect(Rect2(Vector2(float(x), 80.0), Vector2(32.0, 570.0)), BrandPalette.WALLPAPER_STRIPE, true)

	# Cozy Living Room cartoon window & framed pet painting in background
	var win_rect := Rect2(Vector2(540.0, 118.0), Vector2(200.0, 110.0))
	draw_rect(win_rect, Color(BrandPalette.SKY_BLUE, 0.32), true)
	draw_rect(win_rect, BrandPalette.INK_BLACK, false, 3.5)
	draw_line(Vector2(640.0, 118.0), Vector2(640.0, 228.0), BrandPalette.INK_BLACK, 3.0)
	draw_line(Vector2(540.0, 173.0), Vector2(740.0, 173.0), BrandPalette.INK_BLACK, 3.0)

	# Side wrap-around cartoon doorway arches (left & right)
	for arch_x in [0.0, 1252.0]:
		var arch := Rect2(Vector2(arch_x, 540.0), Vector2(28.0, 110.0))
		draw_rect(arch, Color(BrandPalette.INK_BLACK, 0.14), true)
		draw_rect(arch, BrandPalette.INK_BLACK, false, 2.5)

	# Living Room furniture bases beneath the claimable territory tiles
	for plat in PLATFORMS:
		var x1: float = plat["x1"]
		var x2: float = plat["x2"]
		var y: float = plat["y"]
		var w := x2 - x1
		var body_h := 54.0 if plat["id"] == 0 else 18.0
		var furn_rect := Rect2(Vector2(x1, y + 14.0), Vector2(w, body_h))
		draw_rect(furn_rect, BrandPalette.FURNITURE_WOOD, true)
		draw_rect(furn_rect, BrandPalette.INK_BLACK, false, 3.0)

		# Cartoon furniture legs on elevated pieces
		if plat["id"] > 0 and plat["id"] < 7:
			draw_rect(Rect2(Vector2(x1 + 14.0, y + 32.0), Vector2(10.0, 16.0)), BrandPalette.FURNITURE_WOOD.darkened(0.25), true)
			draw_rect(Rect2(Vector2(x1 + 14.0, y + 32.0), Vector2(10.0, 16.0)), BrandPalette.INK_BLACK, false, 2.0)
			draw_rect(Rect2(Vector2(x2 - 24.0, y + 32.0), Vector2(10.0, 16.0)), BrandPalette.FURNITURE_WOOD.darkened(0.25), true)
			draw_rect(Rect2(Vector2(x2 - 24.0, y + 32.0), Vector2(10.0, 16.0)), BrandPalette.INK_BLACK, false, 2.0)

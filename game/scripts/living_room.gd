class_name LivingRoom
extends Node2D
## Data-driven reusable arena powering indoor core rooms (x 4 human rearrangements)
## and outdoor garden zones (x 4 seasons) per ADR-0002.
## Multi-tier Bubble-Bobble-style platforms with Bounty-Bob claimable tiles,
## 4 cooperative pet species pairs (8 characters), hidden Spy-vs-Spy traps,
## periodic household power-ups, and a patrolling clumsy Human Denizen.

signal hud_state_changed(state: Dictionary)
signal round_finished(summary: Dictionary)

const ROUND_DURATION_SEC := 90.0
const DOMINANCE_WIN_RATIO := 0.75
const MAX_TRAPS_PER_SPECIES := 2
const MAX_SOAP_PUDDLES_PER_SPECIES := 3
const POWERUP_SPAWN_INTERVAL := 9.0

var current_variant: Dictionary = RoomVariantCatalog.get_variant(RoomVariantCatalog.DEFAULT_VARIANT_ID)
var territory_grid: TerritoryGrid = null
var sfx: CartoonSFX = null
var human: HumanDenizen = null
var pets: Array[PetController] = []
var active_traps: Array[SpeciesTrap] = []
var active_hayballs: Array[RollingHayBall] = []
var active_soap_puddles: Array[SoapPuddle] = []
var active_power_ups: Array[HouseholdPowerUp] = []

var round_active: bool = false
var time_remaining: float = ROUND_DURATION_SEC
var privilege_stars: Dictionary = {}
var traps_sprung_by_species: Dictionary = {}
var humans_tripped_total: int = 0

var _p1_species: int = SpeciesData.Species.DOGS
var _p2_enabled: bool = false
var _p2_species: int = SpeciesData.Species.DOGS
var _powerup_timer: float = 4.0
var _hud_sync_timer: float = 0.0
var _ambient_time: float = 0.0
var _platforms_root: Node2D = null
var _actors_root: Node2D = null
var _fx_root: Node2D = null


func _ready() -> void:
	_ensure_containers()
	if territory_grid.get_total_tiles() == 0:
		load_variant(RoomVariantCatalog.DEFAULT_VARIANT_ID)
	if pets.is_empty():
		start_round(SpeciesData.Species.DOGS, false, SpeciesData.Species.DOGS, current_variant["id"])


func _ensure_containers() -> void:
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


func load_variant(variant_id: String) -> Dictionary:
	_ensure_containers()
	current_variant = RoomVariantCatalog.get_variant(variant_id)

	# Clear old static platforms & claimable tile strips
	for child in _platforms_root.get_children():
		child.queue_free()
	territory_grid.clear_tiles()

	# Build collision bodies + claimable tile strips from variant preset
	var platforms: Array = current_variant["platforms"]
	for plat in platforms:
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		var width: float = float(plat["x2"]) - float(plat["x1"])
		rect.size = Vector2(width, 20.0)
		shape.shape = rect
		shape.one_way_collision = bool(plat["one_way"])
		body.position = Vector2((float(plat["x1"]) + float(plat["x2"])) * 0.5, float(plat["y"]) + 10.0)
		body.add_child(shape)
		_platforms_root.add_child(body)

		territory_grid.add_platform_strip(
			float(plat["x1"]),
			float(plat["x2"]),
			float(plat["y"]),
			int(plat["id"]),
			48.0
		)

	# Ceiling cap so pets can't fly off the top of the arena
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
	return current_variant


func get_current_variant_id() -> String:
	return String(current_variant.get("id", RoomVariantCatalog.DEFAULT_VARIANT_ID))


func get_friction_mult() -> float:
	return float(current_variant.get("friction_mult", 1.0))


func get_jump_mult() -> float:
	return float(current_variant.get("jump_mult", 1.0))


func has_trap_stealth_bonus() -> bool:
	return bool(current_variant.get("trap_stealth_bonus", false))


func start_round(
	p1_species: int = SpeciesData.Species.DOGS,
	p2_enabled: bool = false,
	p2_species: int = SpeciesData.Species.DOGS,
	variant_id: String = ""
) -> void:
	_ensure_containers()
	if variant_id != "" and (variant_id != get_current_variant_id() or territory_grid.get_total_tiles() == 0):
		load_variant(variant_id)
	elif territory_grid.get_total_tiles() == 0:
		load_variant(RoomVariantCatalog.DEFAULT_VARIANT_ID)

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
	active_hayballs.clear()
	active_soap_puddles.clear()
	active_power_ups.clear()

	territory_grid.reset_ownership()
	time_remaining = ROUND_DURATION_SEC
	humans_tripped_total = 0
	_powerup_timer = 4.5
	for sp in SpeciesData.ALL_SPECIES:
		privilege_stars[sp] = 0
		traps_sprung_by_species[sp] = 0

	# Spawn all 8 main characters (4 cooperative species pairs) using variant spawn layout
	var spawn_points: Dictionary = current_variant["spawn_points"]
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
	human.position = current_variant.get("human_spawn", Vector2(640.0, 646.0))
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
	_ambient_time += delta
	if bool(current_variant.get("is_outdoor", false)):
		queue_redraw()

	if not round_active:
		return

	time_remaining = maxf(0.0, time_remaining - delta)
	_powerup_timer -= delta
	if _powerup_timer <= 0.0:
		_powerup_timer = POWERUP_SPAWN_INTERVAL
		if _count_valid_power_ups() < 2:
			spawn_random_power_up()

	_check_trap_overlaps()
	_check_soap_puddle_overlaps()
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


func _check_soap_puddle_overlaps() -> void:
	var valid_puddles: Array[SoapPuddle] = []
	for puddle in active_soap_puddles:
		if is_instance_valid(puddle) and not puddle.consumed:
			valid_puddles.append(puddle)
	active_soap_puddles = valid_puddles

	for puddle in active_soap_puddles:
		if puddle.consumed:
			continue
		if is_instance_valid(human) and puddle.can_slip_human(human):
			if human.global_position.distance_to(puddle.global_position) <= 36.0:
				puddle.trigger_on_human(human, self)
				continue
		for pet in pets:
			if not is_instance_valid(pet):
				continue
			if pet.global_position.distance_to(puddle.global_position) <= 32.0:
				puddle.trigger_on_pet(pet, self)
				if puddle.consumed:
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
				var pu_kind := pu.kind
				if pu.collect_by(pet, self) and sfx != null:
					match pu_kind:
						HouseholdPowerUp.Kind.RUBBER_DUCKY:
							sfx.play_ducky_squeak()
						HouseholdPowerUp.Kind.CATNIP_FRENZY:
							sfx.play_frenzy_jingle()
						HouseholdPowerUp.Kind.DISH_SOAP:
							sfx.play_soap_slip()
						_:
							sfx.play_power_up()
				break


func set_sfx(p_sfx: CartoonSFX) -> void:
	sfx = p_sfx


func play_jump_sfx(pet: PetController) -> void:
	if sfx != null and pet != null and pet.player_slot > 0:
		sfx.play_jump()


func claim_territory_under_pet(pet: PetController, radius: float = 20.0) -> int:
	if territory_grid == null or not round_active:
		return 0
	var claimed := territory_grid.claim_at_position(pet.global_position + Vector2(0.0, 6.0), pet.species, radius)
	if claimed > 0 and sfx != null and pet.player_slot > 0:
		sfx.play_claim()
	return claimed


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
		spawn_slapstick_burst(pet.global_position + Vector2(0.0, -26.0), SlapstickBurst.Kind.HEARTS, BrandPalette.SLAPSTICK_RED)
		if not awarded:
			if sfx != null:
				sfx.play_charm()
			spawn_callout(pet.global_position + Vector2(0.0, -40.0), "CUTE TRICK!", BrandPalette.SUNSHINE_YELLOW, BrandPalette.INK_BLACK)
		return true
	return false


func plant_trap_for_pet(pet: PetController) -> SpeciesTrap:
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
	trap.setup(pet.species, pet.pet_name, show_to_local, has_trap_stealth_bonus())
	active_traps.append(trap)

	if show_to_local:
		if sfx != null:
			sfx.play_trap_plant()
		spawn_callout(pet.global_position + Vector2(0.0, -36.0), "TRAP HIDDEN!", SpeciesData.get_color(pet.species), BrandPalette.PAPER_WHITE)
	return trap


func get_lure_pull_for(target_pos: Vector2, target_species: int) -> float:
	var pull := 0.0
	for trap in active_traps:
		if is_instance_valid(trap) and not trap.sprung and trap.armed:
			pull += trap.get_lure_pull_for(target_pos, target_species)
	return clampf(pull, -85.0, 85.0)


func spawn_rolling_hayball(world_pos: Vector2, owner_species: int, roll_dir: float) -> RollingHayBall:
	var ball := RollingHayBall.new()
	ball.position = world_pos
	_actors_root.add_child(ball)
	ball.setup(owner_species, roll_dir, self)
	active_hayballs.append(ball)
	if sfx != null:
		sfx.play_hayball_roll()
	spawn_slapstick_burst(world_pos + Vector2(0.0, -14.0), SlapstickBurst.Kind.COMIC_STARS, BrandPalette.GUINEA_PIGS_PINK)
	return ball


func on_hayball_bowled_human(_hayball: RollingHayBall, human_node: Node) -> void:
	humans_tripped_total += 1
	if sfx != null:
		sfx.play_human_blunder()
	if is_instance_valid(human_node):
		spawn_slapstick_burst(human_node.global_position + Vector2(0.0, -28.0), SlapstickBurst.Kind.COMIC_STARS, BrandPalette.SLAPSTICK_RED)
	_emit_hud_state()


func spawn_soap_puddle(world_pos: Vector2, owner_species: int) -> SoapPuddle:
	var existing_for_species: Array[SoapPuddle] = []
	for p in active_soap_puddles:
		if is_instance_valid(p) and not p.consumed and p.owner_species == owner_species:
			existing_for_species.append(p)
	if existing_for_species.size() >= MAX_SOAP_PUDDLES_PER_SPECIES:
		var oldest := existing_for_species[0]
		active_soap_puddles.erase(oldest)
		oldest.consumed = true
		oldest.queue_free()

	var puddle := SoapPuddle.new()
	puddle.position = world_pos
	_actors_root.add_child(puddle)
	puddle.setup(owner_species)
	active_soap_puddles.append(puddle)
	return puddle


func on_soap_puddle_slipped_human(_puddle: SoapPuddle, human_node: Node) -> void:
	humans_tripped_total += 1
	if sfx != null:
		sfx.play_soap_slip()
	if is_instance_valid(human_node):
		spawn_slapstick_burst(human_node.global_position + Vector2(0.0, -24.0), SlapstickBurst.Kind.SOAP_BUBBLES, BrandPalette.SKY_BLUE)
	_emit_hud_state()


func activate_pair_frenzy(species: int, duration: float = 6.0) -> int:
	var buffed := 0
	for pet in pets:
		if is_instance_valid(pet) and pet.species == species:
			pet.apply_pair_frenzy(duration)
			spawn_slapstick_burst(pet.global_position + Vector2(0.0, -20.0), SlapstickBurst.Kind.COMIC_STARS, SpeciesData.get_color(species))
			buffed += 1
	if sfx != null:
		sfx.play_frenzy_jingle()
	return buffed


func play_ducky_squeak_sfx() -> void:
	if sfx != null:
		sfx.play_ducky_squeak()


func play_soap_slip_sfx() -> void:
	if sfx != null:
		sfx.play_soap_slip()


func should_ai_plant_trap(pet: PetController, partner_pos: Vector2) -> bool:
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
	if territory_grid != null:
		for tile in territory_grid.tiles:
			if tile.owner_species != SpeciesData.Species.NONE and tile.owner_species != pet.species:
				if tile.global_position.distance_to(pet.global_position) < 42.0:
					return randf() < 0.08
	return randf() < 0.012


func on_trap_triggered_by_pet(trap: SpeciesTrap, victim: Node, wipe_radius: float, callout: String) -> void:
	traps_sprung_by_species[trap.owner_species] = int(traps_sprung_by_species.get(trap.owner_species, 0)) + 1
	if sfx != null:
		if trap.trap_behavior == "spring_launch":
			sfx.play_spring_boing()
		elif trap.trap_behavior == "rolling_hayball":
			sfx.play_hayball_roll()
		else:
			sfx.play_trap_snap()

	var burst_kind := SlapstickBurst.Kind.COMIC_STARS
	if trap.trap_behavior == "spring_launch":
		burst_kind = SlapstickBurst.Kind.SPRING_COIL
	elif trap.trap_behavior == "yarn_snare":
		burst_kind = SlapstickBurst.Kind.YARN_BURST
	spawn_slapstick_burst(trap.global_position + Vector2(0.0, -10.0), burst_kind, SpeciesData.get_color(trap.owner_species))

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
	if sfx != null:
		if trap.trap_behavior == "spring_launch":
			sfx.play_spring_boing()
		else:
			sfx.play_human_blunder()

	var burst_kind := SlapstickBurst.Kind.SPRING_COIL if trap.trap_behavior == "spring_launch" else SlapstickBurst.Kind.COMIC_STARS
	if trap.trap_behavior == "yarn_snare":
		burst_kind = SlapstickBurst.Kind.YARN_BURST
	spawn_slapstick_burst(trap.global_position + Vector2(0.0, -14.0), burst_kind, BrandPalette.SLAPSTICK_RED)

	if territory_grid != null:
		territory_grid.wipe_any_tiles(trap.global_position, 84.0)
	if is_instance_valid(human) and human.favored_species == SpeciesData.Species.NONE:
		for pet in pets:
			if is_instance_valid(pet) and pet.species == trap.owner_species:
				pet.clear_human_privileges()
	if _count_valid_power_ups() < 3:
		spawn_power_up_at(trap.global_position + Vector2(0.0, -28.0), randi() % HouseholdPowerUp.KIND_COUNT)


func spawn_random_power_up() -> HouseholdPowerUp:
	var platforms: Array = current_variant["platforms"]
	var idx := 1 + (randi() % maxi(1, platforms.size() - 1))
	var plat: Dictionary = platforms[mini(idx, platforms.size() - 1)]
	var px := randf_range(float(plat["x1"]) + 32.0, float(plat["x2"]) - 32.0)
	var py: float = float(plat["y"]) - 24.0
	return spawn_power_up_at(Vector2(px, py), randi() % HouseholdPowerUp.KIND_COUNT)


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


func spawn_slapstick_burst(world_pos: Vector2, kind: int, color: Color = BrandPalette.SUNSHINE_YELLOW) -> SlapstickBurst:
	var burst := SlapstickBurst.new()
	burst.position = world_pos
	_fx_root.add_child(burst)
	burst.setup(kind, color)
	return burst


func _on_human_privileges_awarded(species: int, _human_node: HumanDenizen) -> void:
	privilege_stars[species] = int(privilege_stars.get(species, 0)) + 1
	if sfx != null:
		sfx.play_privileges()
	if is_instance_valid(human):
		spawn_slapstick_burst(human.global_position + Vector2(0.0, -36.0), SlapstickBurst.Kind.COMIC_STARS, BrandPalette.SUNSHINE_YELLOW)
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
			finish_round("TOTAL ZONE DOMINANCE!")
			return


func finish_round(reason: String) -> void:
	if not round_active:
		return
	round_active = false
	if sfx != null:
		sfx.play_victory()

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
		"variant_id": get_current_variant_id(),
		"full_title": String(current_variant.get("full_title", "LIVING ROOM")),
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
		"variant_id": get_current_variant_id(),
		"full_title": String(current_variant.get("full_title", "LIVING ROOM")),
		"modifier_label": String(current_variant.get("modifier_label", "")),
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
	var is_outdoor: bool = bool(current_variant.get("is_outdoor", false))
	var zone_id: String = String(current_variant.get("zone_id", RoomVariantCatalog.ZONE_LIVING_ROOM))
	var bg_col: Color = current_variant.get("bg_color", BrandPalette.LIVING_ROOM_CREAM)
	var accent_col: Color = current_variant.get("stripe_color", BrandPalette.WALLPAPER_STRIPE)
	var plat_col: Color = current_variant.get("platform_color", BrandPalette.FURNITURE_WOOD)

	# Background sky or indoor wallpaper
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280.0, 720.0)), bg_col, true)

	match zone_id:
		RoomVariantCatalog.ZONE_KITCHEN:
			_draw_kitchen_backdrop(accent_col)
		RoomVariantCatalog.ZONE_BEDROOM:
			_draw_bedroom_backdrop(accent_col)
		RoomVariantCatalog.ZONE_ATTIC_LAUNDRY:
			_draw_attic_backdrop(accent_col)
		RoomVariantCatalog.ZONE_PATIO:
			_draw_patio_backdrop(accent_col)
		RoomVariantCatalog.ZONE_VEG_PATCH:
			_draw_veg_patch_backdrop(accent_col)
		RoomVariantCatalog.ZONE_GARDEN_SHED:
			_draw_garden_shed_backdrop(accent_col)
		RoomVariantCatalog.ZONE_GARDEN_LAWN:
			_draw_outdoor_backdrop(accent_col)
		_:
			_draw_indoor_backdrop(accent_col)

	# Side wrap-around cartoon arches (indoor doorways or outdoor garden hedge gates)
	for arch_x in [0.0, 1252.0]:
		var arch := Rect2(Vector2(arch_x, 540.0), Vector2(28.0, 110.0))
		var arch_fill := Color(BrandPalette.RABBITS_GREEN, 0.35) if is_outdoor else Color(BrandPalette.INK_BLACK, 0.14)
		draw_rect(arch, arch_fill, true)
		draw_rect(arch, BrandPalette.INK_BLACK, false, 2.5)

	# Platforms / furniture / garden props beneath claimable territory tiles
	var platforms: Array = current_variant.get("platforms", [])
	for plat in platforms:
		var x1: float = float(plat["x1"])
		var x2: float = float(plat["x2"])
		var y: float = float(plat["y"])
		var w := x2 - x1
		var is_ground: bool = int(plat["id"]) == 0
		var body_h := 54.0 if is_ground else 18.0
		var fill := accent_col if (is_outdoor and is_ground) else plat_col
		var furn_rect := Rect2(Vector2(x1, y + 14.0), Vector2(w, body_h))
		draw_rect(furn_rect, fill, true)
		draw_rect(furn_rect, BrandPalette.INK_BLACK, false, 3.0)

		# Cartoon furniture legs / garden posts on elevated platforms
		if not is_ground and y > 290.0:
			draw_rect(Rect2(Vector2(x1 + 14.0, y + 32.0), Vector2(10.0, 16.0)), fill.darkened(0.22), true)
			draw_rect(Rect2(Vector2(x1 + 14.0, y + 32.0), Vector2(10.0, 16.0)), BrandPalette.INK_BLACK, false, 2.0)
			draw_rect(Rect2(Vector2(x2 - 24.0, y + 32.0), Vector2(10.0, 16.0)), fill.darkened(0.22), true)
			draw_rect(Rect2(Vector2(x2 - 24.0, y + 32.0), Vector2(10.0, 16.0)), BrandPalette.INK_BLACK, false, 2.0)


func _draw_indoor_backdrop(stripe_col: Color) -> void:
	for x in range(0, 1280, 64):
		draw_rect(Rect2(Vector2(float(x), 80.0), Vector2(32.0, 570.0)), stripe_col, true)

	# Cozy Living Room cartoon window
	var win_rect := Rect2(Vector2(540.0, 118.0), Vector2(200.0, 110.0))
	draw_rect(win_rect, Color(BrandPalette.SKY_BLUE, 0.32), true)
	draw_rect(win_rect, BrandPalette.INK_BLACK, false, 3.5)
	draw_line(Vector2(640.0, 118.0), Vector2(640.0, 228.0), BrandPalette.INK_BLACK, 3.0)
	draw_line(Vector2(540.0, 173.0), Vector2(740.0, 173.0), BrandPalette.INK_BLACK, 3.0)

	# Variant visual flair so each human rearrangement feels instantly recognizable!
	var vid := get_current_variant_id()
	if vid == "living_room_party" or vid == "living_room_holiday":
		var flag_cols: Array[Color] = [
			BrandPalette.SLAPSTICK_RED,
			BrandPalette.SUNSHINE_YELLOW,
			BrandPalette.SKY_BLUE,
			BrandPalette.RABBITS_GREEN,
		]
		for i in range(14):
			var fx := 90.0 + float(i) * 82.0
			var fy := 102.0 + sin(float(i) * 0.7) * 14.0
			var tri := PackedVector2Array([
				Vector2(fx - 16.0, fy),
				Vector2(fx + 16.0, fy),
				Vector2(fx, fy + 26.0),
			])
			draw_colored_polygon(tri, flag_cols[i % flag_cols.size()])
			draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), BrandPalette.INK_BLACK, 2.0)


func _draw_kitchen_backdrop(tile_accent: Color) -> void:
	var is_midnight := get_current_variant_id() == "kitchen_midnight"

	# Subway-tile kitchen backsplash grid
	for y in range(100, 560, 44):
		draw_line(Vector2(0.0, float(y)), Vector2(1280.0, float(y)), Color(tile_accent, 0.7), 2.0)
	for x in range(0, 1280, 88):
		draw_line(Vector2(float(x), 100.0), Vector2(float(x), 560.0), Color(tile_accent, 0.55), 2.0)

	# Classic cartoon checkerboard floor wainscot strip
	for i in range(32):
		var col := BrandPalette.INK_BLACK if i % 2 == 0 else BrandPalette.PAPER_WHITE
		draw_rect(Rect2(Vector2(float(i) * 40.0, 608.0), Vector2(40.0, 42.0)), Color(col, 0.22), true)

	# Cartoon retro fridge silhouette on the right
	var fridge := Rect2(Vector2(1080.0, 260.0), Vector2(120.0, 260.0))
	draw_rect(fridge, Color(BrandPalette.PAPER_WHITE, 0.55 if not is_midnight else 0.25), true)
	draw_rect(fridge, BrandPalette.INK_BLACK, false, 3.0)
	draw_line(Vector2(1080.0, 355.0), Vector2(1200.0, 355.0), BrandPalette.INK_BLACK, 2.5)
	draw_line(Vector2(1098.0, 290.0), Vector2(1098.0, 336.0), BrandPalette.INK_BLACK, 3.5)
	draw_line(Vector2(1098.0, 380.0), Vector2(1098.0, 440.0), BrandPalette.INK_BLACK, 3.5)

	# Kitchen window (sunny morning sky vs starry moonlit midnight raid!)
	var win_rect := Rect2(Vector2(520.0, 112.0), Vector2(240.0, 118.0))
	var sky_col := Color8(30, 36, 68) if is_midnight else Color(BrandPalette.SKY_BLUE, 0.42)
	draw_rect(win_rect, sky_col, true)
	if is_midnight:
		draw_circle(Vector2(704.0, 150.0), 18.0, BrandPalette.SUNSHINE_YELLOW)
		draw_circle(Vector2(564.0, 144.0), 3.0, BrandPalette.PAPER_WHITE)
		draw_circle(Vector2(616.0, 134.0), 2.5, BrandPalette.PAPER_WHITE)
		draw_circle(Vector2(656.0, 174.0), 3.0, BrandPalette.PAPER_WHITE)
	draw_rect(win_rect, BrandPalette.INK_BLACK, false, 3.5)
	draw_line(Vector2(640.0, 112.0), Vector2(640.0, 230.0), BrandPalette.INK_BLACK, 3.0)
	draw_line(Vector2(520.0, 171.0), Vector2(760.0, 171.0), BrandPalette.INK_BLACK, 3.0)

	# Hanging copper pots silhouette near top bar
	for px in [250.0, 320.0, 390.0, 890.0, 960.0]:
		draw_line(Vector2(px, 84.0), Vector2(px, 126.0), BrandPalette.INK_BLACK, 2.5)
		draw_circle(Vector2(px, 142.0), 16.0, BrandPalette.KITCHEN_COPPER)
		draw_arc(Vector2(px, 142.0), 16.0, 0.0, TAU, 14, BrandPalette.INK_BLACK, 2.5)


func _draw_outdoor_backdrop(earth_col: Color) -> void:
	var season: String = String(current_variant.get("season", "spring"))
	_draw_seasonal_sky_and_particles(season)

	# Rolling backyard hill & classic suburban picket fence
	draw_rect(Rect2(Vector2(0.0, 560.0), Vector2(1280.0, 160.0)), Color(earth_col, 0.42), true)
	for px in range(28, 1260, 44):
		var picket := Rect2(Vector2(float(px), 564.0), Vector2(20.0, 86.0))
		draw_rect(picket, BrandPalette.PAPER_WHITE, true)
		draw_rect(picket, BrandPalette.INK_BLACK, false, 2.0)


func _draw_patio_backdrop(stone_col: Color) -> void:
	var season: String = String(current_variant.get("season", "spring"))
	_draw_seasonal_sky_and_particles(season)

	# Warm suburban brick patio wall & wooden deck railing
	var wall := Rect2(Vector2(0.0, 496.0), Vector2(1280.0, 154.0))
	draw_rect(wall, Color(BrandPalette.PATIO_BRICK, 0.34), true)
	draw_line(Vector2(0.0, 496.0), Vector2(1280.0, 496.0), BrandPalette.INK_BLACK, 3.0)

	# Deck railing posts
	draw_rect(Rect2(Vector2(24.0, 552.0), Vector2(1232.0, 12.0)), BrandPalette.PATIO_DECK_WOOD, true)
	draw_rect(Rect2(Vector2(24.0, 552.0), Vector2(1232.0, 12.0)), BrandPalette.INK_BLACK, false, 2.0)
	for rx in range(56, 1240, 84):
		var post := Rect2(Vector2(float(rx), 564.0), Vector2(16.0, 86.0))
		draw_rect(post, BrandPalette.PATIO_DECK_WOOD, true)
		draw_rect(post, BrandPalette.INK_BLACK, false, 2.0)

	# Cozy patio string lights draped across top
	var bulb_cols: Array[Color] = [
		BrandPalette.SUNSHINE_YELLOW,
		BrandPalette.PAPER_WHITE,
		BrandPalette.DOGS_AMBER,
	]
	for i in range(13):
		var bx := 110.0 + float(i) * 88.0
		var by := 104.0 + sin(float(i) * 0.65) * 16.0
		draw_circle(Vector2(bx, by), 6.5, bulb_cols[i % bulb_cols.size()])
		draw_arc(Vector2(bx, by), 6.5, 0.0, TAU, 10, BrandPalette.INK_BLACK, 1.8)

	# Subtle flagstone trim at patio base
	draw_rect(Rect2(Vector2(0.0, 636.0), Vector2(1280.0, 14.0)), Color(stone_col, 0.5), true)


func _draw_seasonal_sky_and_particles(season: String) -> void:
	# Cartoon sun (Spring / Summer / Autumn)
	if season != "winter":
		var sun_pos := Vector2(1090.0, 146.0)
		var sun_r := 42.0 if season == "summer" else 34.0
		draw_circle(sun_pos, sun_r, BrandPalette.SUNSHINE_YELLOW)
		draw_arc(sun_pos, sun_r, 0.0, TAU, 20, BrandPalette.INK_BLACK, 3.0)

	# Fluffy cartoon clouds drifting gently
	for i in range(3):
		var cx := fposmod(180.0 + float(i) * 380.0 + _ambient_time * 12.0, 1360.0) - 40.0
		var cy := 132.0 + float(i % 2) * 32.0
		draw_circle(Vector2(cx, cy), 24.0, BrandPalette.PAPER_WHITE)
		draw_circle(Vector2(cx + 22.0, cy - 8.0), 28.0, BrandPalette.PAPER_WHITE)
		draw_circle(Vector2(cx + 46.0, cy), 22.0, BrandPalette.PAPER_WHITE)

	# Seasonal ambient particles (Spring blossoms, Autumn leaves, Winter snowflakes)
	if season == "spring":
		for i in range(8):
			var fx := 110.0 + float(i) * 150.0
			draw_circle(Vector2(fx, 634.0), 7.0, BrandPalette.GUINEA_PIGS_PINK if i % 2 == 0 else BrandPalette.SUNSHINE_YELLOW)
			draw_circle(Vector2(fx, 634.0), 3.0, BrandPalette.PAPER_WHITE)
	elif season == "autumn":
		for i in range(14):
			var lx := fposmod(float(i) * 97.0 + sin(_ambient_time * 1.4 + float(i)) * 34.0, 1280.0)
			var ly := fposmod(90.0 + float(i) * 43.0 + _ambient_time * 38.0, 560.0) + 80.0
			var leaf_col := BrandPalette.DOGS_AMBER if i % 2 == 0 else BrandPalette.SLAPSTICK_RED
			draw_circle(Vector2(lx, ly), 5.5, leaf_col)
			draw_arc(Vector2(lx, ly), 5.5, 0.0, TAU, 8, BrandPalette.INK_BLACK, 1.4)
	elif season == "winter":
		for i in range(20):
			var sx := fposmod(float(i) * 67.0 + sin(_ambient_time * 1.2 + float(i)) * 24.0, 1280.0)
			var sy := fposmod(80.0 + float(i) * 33.0 + _ambient_time * 42.0, 580.0) + 80.0
			draw_circle(Vector2(sx, sy), 4.0, BrandPalette.PAPER_WHITE)
			draw_arc(Vector2(sx, sy), 4.0, 0.0, TAU, 8, Color(BrandPalette.SKY_BLUE, 0.65), 1.2)


func _draw_bedroom_backdrop(stripe_col: Color) -> void:
	for x in range(0, 1280, 72):
		draw_rect(Rect2(Vector2(float(x), 80.0), Vector2(36.0, 570.0)), stripe_col, true)

	# Cozy headboard & quilt silhouette in background
	var headboard := Rect2(Vector2(450.0, 420.0), Vector2(380.0, 140.0))
	draw_rect(headboard, Color(BrandPalette.BEDROOM_QUILT_BLUE, 0.35), true)
	draw_rect(headboard, BrandPalette.INK_BLACK, false, 3.0)

	# Bedroom window with cartoon curtains
	var win_rect := Rect2(Vector2(540.0, 114.0), Vector2(200.0, 112.0))
	draw_rect(win_rect, Color(BrandPalette.SKY_BLUE, 0.32), true)
	draw_rect(win_rect, BrandPalette.INK_BLACK, false, 3.5)
	draw_line(Vector2(640.0, 114.0), Vector2(640.0, 226.0), BrandPalette.INK_BLACK, 2.5)
	draw_line(Vector2(540.0, 170.0), Vector2(740.0, 170.0), BrandPalette.INK_BLACK, 2.5)

	# Side cartoon curtains
	draw_rect(Rect2(Vector2(506.0, 110.0), Vector2(34.0, 130.0)), Color(BrandPalette.GUINEA_PIGS_PINK, 0.48), true)
	draw_rect(Rect2(Vector2(506.0, 110.0), Vector2(34.0, 130.0)), BrandPalette.INK_BLACK, false, 2.5)
	draw_rect(Rect2(Vector2(740.0, 110.0), Vector2(34.0, 130.0)), Color(BrandPalette.GUINEA_PIGS_PINK, 0.48), true)
	draw_rect(Rect2(Vector2(740.0, 110.0), Vector2(34.0, 130.0)), BrandPalette.INK_BLACK, false, 2.5)


func _draw_attic_backdrop(beam_accent: Color) -> void:
	# Sloped attic timber rafters
	draw_line(Vector2(0.0, 210.0), Vector2(640.0, 82.0), BrandPalette.ATTIC_WARM_TIMBER, 14.0)
	draw_line(Vector2(1280.0, 210.0), Vector2(640.0, 82.0), BrandPalette.ATTIC_WARM_TIMBER, 14.0)
	draw_line(Vector2(0.0, 210.0), Vector2(640.0, 82.0), BrandPalette.INK_BLACK, 3.0)
	draw_line(Vector2(1280.0, 210.0), Vector2(640.0, 82.0), BrandPalette.INK_BLACK, 3.0)

	# Vertical wood paneling lines
	for x in range(60, 1260, 90):
		draw_line(Vector2(float(x), 180.0), Vector2(float(x), 650.0), Color(beam_accent, 0.7), 2.0)

	# Round attic gable window
	var gable_pos := Vector2(640.0, 166.0)
	draw_circle(gable_pos, 46.0, Color(BrandPalette.SKY_BLUE, 0.35))
	draw_arc(gable_pos, 46.0, 0.0, TAU, 24, BrandPalette.INK_BLACK, 3.5)
	draw_line(gable_pos + Vector2(-46.0, 0.0), gable_pos + Vector2(46.0, 0.0), BrandPalette.INK_BLACK, 2.5)
	draw_line(gable_pos + Vector2(0.0, -46.0), gable_pos + Vector2(0.0, 46.0), BrandPalette.INK_BLACK, 2.5)

	# Laundry clothesline with cartoon socks & shirts
	draw_line(Vector2(110.0, 224.0), Vector2(1170.0, 224.0), BrandPalette.INK_BLACK, 2.0)
	var cloth_cols: Array[Color] = [
		BrandPalette.SUNSHINE_YELLOW,
		BrandPalette.SKY_BLUE,
		BrandPalette.SLAPSTICK_RED,
		BrandPalette.RABBITS_GREEN,
	]
	for i in range(6):
		var cx := 190.0 + float(i) * 180.0
		var shirt := Rect2(Vector2(cx - 14.0, 224.0), Vector2(28.0, 30.0))
		draw_rect(shirt, Color(cloth_cols[i % cloth_cols.size()], 0.65), true)
		draw_rect(shirt, BrandPalette.INK_BLACK, false, 2.0)


func _draw_veg_patch_backdrop(soil_col: Color) -> void:
	var season: String = String(current_variant.get("season", "spring"))
	_draw_seasonal_sky_and_particles(season)

	# Rich vegetable garden soil beds & rustic fence rail
	draw_rect(Rect2(Vector2(0.0, 560.0), Vector2(1280.0, 160.0)), Color(soil_col, 0.45), true)
	draw_rect(Rect2(Vector2(0.0, 540.0), Vector2(1280.0, 14.0)), BrandPalette.GARDEN_FENCE_WOOD, true)
	draw_rect(Rect2(Vector2(0.0, 540.0), Vector2(1280.0, 14.0)), BrandPalette.INK_BLACK, false, 2.0)

	# Friendly cartoon scarecrow silhouette in center background
	draw_line(Vector2(640.0, 410.0), Vector2(640.0, 560.0), BrandPalette.INK_BLACK, 5.0)
	draw_line(Vector2(586.0, 456.0), Vector2(694.0, 456.0), BrandPalette.INK_BLACK, 5.0)
	draw_circle(Vector2(640.0, 424.0), 16.0, BrandPalette.SUNSHINE_YELLOW)
	draw_arc(Vector2(640.0, 424.0), 16.0, 0.0, TAU, 14, BrandPalette.INK_BLACK, 2.5)
	var hat := PackedVector2Array([Vector2(620.0, 414.0), Vector2(660.0, 414.0), Vector2(640.0, 388.0)])
	draw_colored_polygon(hat, BrandPalette.DOGS_AMBER)
	draw_polyline(PackedVector2Array([hat[0], hat[1], hat[2], hat[0]]), BrandPalette.INK_BLACK, 2.0)

	# Seasonal veggies peeking from soil (carrots / tomatoes / pumpkins)
	var veg_col := BrandPalette.DOGS_AMBER if season != "summer" else BrandPalette.SLAPSTICK_RED
	if season != "winter":
		for i in range(9):
			var vx := 100.0 + float(i) * 135.0
			draw_circle(Vector2(vx, 636.0), 11.0, veg_col)
			draw_arc(Vector2(vx, 636.0), 11.0, 0.0, TAU, 12, BrandPalette.INK_BLACK, 2.0)


func _draw_garden_shed_backdrop(ground_col: Color) -> void:
	var season: String = String(current_variant.get("season", "spring"))
	_draw_seasonal_sky_and_particles(season)

	# Garden Shed clapboard facade in the center-back
	var shed_body := Rect2(Vector2(290.0, 310.0), Vector2(700.0, 340.0))
	draw_rect(shed_body, Color(BrandPalette.SHED_CLAPBOARD, 0.42), true)
	draw_rect(shed_body, BrandPalette.INK_BLACK, false, 3.0)
	for sy in range(340, 640, 28):
		draw_line(Vector2(290.0, float(sy)), Vector2(990.0, float(sy)), Color(BrandPalette.INK_BLACK, 0.2), 1.5)

	# Pitched shed roof gable outline
	var roof := PackedVector2Array([Vector2(250.0, 316.0), Vector2(640.0, 178.0), Vector2(1030.0, 316.0)])
	draw_colored_polygon(roof, Color(BrandPalette.PATIO_BRICK, 0.42 if season != "winter" else 0.15))
	draw_polyline(PackedVector2Array([roof[0], roof[1], roof[2], roof[0]]), BrandPalette.INK_BLACK, 3.5)

	# Shed window with flower box
	var swin := Rect2(Vector2(580.0, 360.0), Vector2(120.0, 88.0))
	draw_rect(swin, Color(BrandPalette.SKY_BLUE, 0.35), true)
	draw_rect(swin, BrandPalette.INK_BLACK, false, 3.0)
	draw_line(Vector2(640.0, 360.0), Vector2(640.0, 448.0), BrandPalette.INK_BLACK, 2.0)

	# Ground apron tint
	draw_rect(Rect2(Vector2(0.0, 600.0), Vector2(1280.0, 50.0)), Color(ground_col, 0.45), true)

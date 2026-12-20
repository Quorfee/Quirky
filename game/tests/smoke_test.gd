extends SceneTree
## Headless automated smoke test for Quirky FEAT-0001 (First Playable Slice).
## Run with: godot --headless --path game --script res://tests/smoke_test.gd

var _failures: PackedStringArray = []
var _passed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	print("=== Quirky FEAT-0001 Headless Smoke Test ===")
	_test_brand_palette_rgb()
	_test_living_room_gameplay()

	if _failures.is_empty() and _passed >= 24:
		print("ALL %d SMOKE CHECKS PASSED!" % _passed)
		quit(0)
	else:
		if _passed < 24:
			printerr("FAIL: Expected >= 24 smoke checks to execute, only ran %d" % _passed)
		for f in _failures:
			printerr("FAIL: ", f)
		quit(1)
	return true


func _expect(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
	else:
		_passed += 1
		print("  PASS: ", msg)


func _test_brand_palette_rgb() -> void:
	print("[1] Checking exact RGB values against branding/BRAND.md...")
	_expect(BrandPalette.SUNSHINE_YELLOW == Color8(255, 217, 15), "Sunshine Yellow rgb(255, 217, 15)")
	_expect(BrandPalette.SLAPSTICK_RED == Color8(230, 57, 70), "Slapstick Red rgb(230, 57, 70)")
	_expect(BrandPalette.SKY_BLUE == Color8(45, 156, 219), "Sky Blue rgb(45, 156, 219)")
	_expect(BrandPalette.LIVING_ROOM_CREAM == Color8(255, 245, 214), "Living Room Cream rgb(255, 245, 214)")
	_expect(BrandPalette.INK_BLACK == Color8(24, 20, 37), "Ink Black rgb(24, 20, 37)")
	_expect(BrandPalette.DOGS_AMBER == Color8(235, 149, 50), "Dogs Amber rgb(235, 149, 50)")
	_expect(BrandPalette.CATS_PURPLE == Color8(142, 68, 173), "Cats Purple rgb(142, 68, 173)")
	_expect(BrandPalette.RABBITS_GREEN == Color8(46, 204, 113), "Rabbits Green rgb(46, 204, 113)")
	_expect(BrandPalette.GUINEA_PIGS_PINK == Color8(240, 98, 146), "Guinea Pigs Pink rgb(240, 98, 146)")
	_expect(BrandPalette.HUMAN_DENIM_BLUE == Color8(68, 108, 179), "Human Denim Blue rgb(68, 108, 179)")


func _test_living_room_gameplay() -> void:
	print("[2] Instantiating Main.tscn & LivingRoom...")
	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	_expect(main_scene != null, "Main.tscn loads cleanly")
	if main_scene == null:
		return

	var main_inst := main_scene.instantiate()
	root.add_child(main_inst)

	var room: LivingRoom = main_inst.get_node("LivingRoom")
	_expect(room != null, "LivingRoom node present")
	room.start_round(SpeciesData.Species.DOGS, true, SpeciesData.Species.DOGS)

	# Verify 8 pets across 4 cooperative species pairs
	_expect(room.pets.size() == 8, "All 8 pets spawned (4 cooperative species pairs)")
	var dog_pets: Array[PetController] = []
	var cat_pets: Array[PetController] = []
	for p in room.pets:
		if p.species == SpeciesData.Species.DOGS:
			dog_pets.append(p)
		elif p.species == SpeciesData.Species.CATS:
			cat_pets.append(p)
	_expect(dog_pets.size() == 2 and cat_pets.size() == 2, "Dogs and Cats each spawn as a 2-pet pair")
	_expect(dog_pets[0].player_slot == 1 and dog_pets[1].player_slot == 2, "Local 2P co-op pair assigns P1 & P2 to same species pair")
	_expect(room.get_partner_for(dog_pets[0]) == dog_pets[1], "Partner lookup links cooperative pair teammates")

	# Verify territory claiming shares ownership across species pair & overwrites rival tiles
	var sample_tile := room.territory_grid.tiles[0]
	dog_pets[0].global_position = sample_tile.global_position - Vector2(0.0, 6.0)
	var claimed_by_dog1 := room.claim_territory_under_pet(dog_pets[0], 10.0)
	_expect(claimed_by_dog1 >= 1 and sample_tile.owner_species == SpeciesData.Species.DOGS, "Dog 1 claims tile for Dogs pair")

	var second_tile := room.territory_grid.tiles[4]
	dog_pets[1].global_position = second_tile.global_position - Vector2(0.0, 6.0)
	room.claim_territory_under_pet(dog_pets[1], 10.0)
	_expect(room.territory_grid.get_species_count(SpeciesData.Species.DOGS) >= 2, "Dog 2 adds to shared Dogs pair territory score")

	# Rival Cat claims over Dog tile
	cat_pets[0].global_position = sample_tile.global_position - Vector2(0.0, 6.0)
	room.claim_territory_under_pet(cat_pets[0], 10.0)
	_expect(sample_tile.owner_species == SpeciesData.Species.CATS, "Rival Cat overwrites Dog territory tile")

	# Verify hidden trap: teammate immunity vs. rival trigger & territory wipe
	dog_pets[0].global_position = sample_tile.global_position
	var dog_trap := room.plant_trap_for_pet(dog_pets[0])
	_expect(dog_trap != null, "Dog plants hidden Squeaky Bone Pit trap")
	dog_trap.force_arm()

	_expect(not dog_trap.can_trigger_for_pet(dog_pets[1]), "Teammate Dog 2 is immune to own pair's hidden trap")
	_expect(dog_trap.can_trigger_for_pet(cat_pets[0]), "Rival Cat can trigger Dog's hidden trap")
	var sprung_on_cat := dog_trap.trigger_on_pet(cat_pets[0], room)
	_expect(sprung_on_cat and cat_pets[0].stun_timer > 0.0, "Rival Cat is stunned when stepping on Dog trap")
	_expect(sample_tile.owner_species == SpeciesData.Species.NONE, "Springing Dog trap wipes nearby rival Cat territory")

	# Verify Human Denizen: impression awards Human Privileges to BOTH partners in species pair
	var dog_priv_before: int = room.privilege_stars[SpeciesData.Species.DOGS]
	room.human.add_impression(SpeciesData.Species.DOGS, 100.0)
	_expect(room.privilege_stars[SpeciesData.Species.DOGS] == dog_priv_before + 1, "Impressing Human awards Human Privileges star to Dogs pair")
	_expect(dog_pets[0].privilege_timer > 0.0 and dog_pets[1].privilege_timer > 0.0, "Human Privileges Power-Pill surge activates for BOTH Dogs in the pair")

	# Verify Human Denizen inevitably blunders into EVERY planted trap
	var cat_trap := room.plant_trap_for_pet(cat_pets[1])
	cat_trap.force_arm()
	var human_tripped := cat_trap.trigger_on_human(room.human, room)
	_expect(human_tripped and room.human.is_stumbling() and room.humans_tripped_total == 1, "Human Denizen inevitably blunders into planted trap")

	# Verify Household Power-Up collection
	var duster := room.spawn_power_up_at(dog_pets[1].global_position, HouseholdPowerUp.Kind.FEATHER_DUSTER)
	var before_dogs := room.territory_grid.get_species_count(SpeciesData.Species.DOGS)
	var collected := duster.collect_by(dog_pets[1], room)
	_expect(collected and room.territory_grid.get_species_count(SpeciesData.Species.DOGS) >= before_dogs, "Household power-up (Feather Duster) collects cleanly")

	# Verify round win condition fires and declares winning species pair
	var round_summaries: Array = []
	room.round_finished.connect(func(summary: Dictionary): round_summaries.append(summary))
	# Claim >= 75% of all tiles for Dogs to trigger total room dominance win
	var total := room.territory_grid.get_total_tiles()
	var target := int(ceil(float(total) * LivingRoom.DOMINANCE_WIN_RATIO))
	for i in range(target):
		room.territory_grid.tiles[i].claim(SpeciesData.Species.DOGS)
	_expect(not room.round_active and round_summaries.size() == 1, "Reaching 75% dominance finishes the round immediately")
	if not round_summaries.is_empty():
		_expect(round_summaries[0]["winner_species"] == SpeciesData.Species.DOGS, "Round victory summary declares Dogs pair as winner")

	main_inst.queue_free()

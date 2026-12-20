extends SceneTree
## Headless automated smoke test for Quirky (FEAT-0001 + FEAT-0002 RoomVariants & Garden Lawn).
## Run with: godot --headless --path game --script res://tests/smoke_test.gd

var _failures: PackedStringArray = []
var _passed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	print("=== Quirky Headless Smoke Test (FEAT-0001 + FEAT-0002) ===")
	_test_brand_palette_rgb()
	_test_room_variant_catalog()
	_test_living_room_and_garden_gameplay()

	if _failures.is_empty() and _passed >= 40:
		print("ALL %d SMOKE CHECKS PASSED!" % _passed)
		quit(0)
	else:
		if _passed < 40:
			printerr("FAIL: Expected >= 40 smoke checks to execute, only ran %d" % _passed)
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
	_expect(BrandPalette.SEAL_CREAM == Color8(242, 237, 223), "Logo Seal Cream rgb(242, 237, 223)")
	_expect(BrandPalette.SEAL_INK == Color8(20, 13, 12), "Logo Seal Ink rgb(20, 13, 12)")
	_expect(BrandPalette.SEAL_SEPIA == Color8(53, 38, 33), "Logo Seal Sepia rgb(53, 38, 33)")

	var icon_path := ProjectSettings.globalize_path("res://icon.png")
	var icon_img := Image.load_from_file(icon_path)
	_expect(icon_img != null and icon_img.get_width() == 512 and icon_img.get_height() == 512, "App icon res://icon.png loads as 512x512 PNG")
	var badge_path := ProjectSettings.globalize_path(GameHUD.LOGO_TEXTURE_PATH)
	var badge_img := Image.load_from_file(badge_path)
	_expect(badge_img != null and badge_img.get_width() == 440 and badge_img.get_height() == 440, "In-game logo badge res://assets/branding/quirky-logo-badge.png loads cleanly")


func _test_room_variant_catalog() -> void:
	print("[2] Checking ADR-0002 RoomVariantCatalog (2 Core Zones x 4 Variants = 8 levels)...")
	var all_variants := RoomVariantCatalog.get_all_variants()
	_expect(all_variants.size() == 8, "RoomVariantCatalog defines 8 playable level presets")

	var living := RoomVariantCatalog.get_variants_for_zone(RoomVariantCatalog.ZONE_LIVING_ROOM)
	var garden := RoomVariantCatalog.get_variants_for_zone(RoomVariantCatalog.ZONE_GARDEN_LAWN)
	_expect(living.size() == 4, "Living Room has 4 indoor human rearrangement variants")
	_expect(garden.size() == 4, "Garden Lawn has 4 outdoor seasonal variants")

	var seasons_seen: Array[String] = []
	for g in garden:
		seasons_seen.append(String(g["season"]))
	_expect(
		seasons_seen.has("spring") and seasons_seen.has("summer") and seasons_seen.has("autumn") and seasons_seen.has("winter"),
		"Garden Lawn covers all 4 seasons (Spring, Summer, Autumn, Winter)"
	)

	var winter := RoomVariantCatalog.get_variant("garden_lawn_winter")
	var spring := RoomVariantCatalog.get_variant("garden_lawn_spring")
	var autumn := RoomVariantCatalog.get_variant("garden_lawn_autumn")
	_expect(float(winter["friction_mult"]) < 0.5, "Winter Garden Lawn applies Icy Slide low friction modifier")
	_expect(float(spring["jump_mult"]) > 1.05, "Spring Garden Lawn applies Spring Bounce jump boost")
	_expect(bool(autumn["trap_stealth_bonus"]), "Autumn Garden Lawn enables Leaf Cover trap stealth bonus")

	# Cycling through Next Level wraps cleanly through all 8 variants
	var cursor := RoomVariantCatalog.DEFAULT_VARIANT_ID
	for _i in range(8):
		cursor = RoomVariantCatalog.get_next_variant_id(cursor)
	_expect(cursor == RoomVariantCatalog.DEFAULT_VARIANT_ID, "Next-level cycling wraps cleanly across all 8 presets")


func _test_living_room_and_garden_gameplay() -> void:
	print("[3] Instantiating Main.tscn & verifying indoor + outdoor gameplay...")
	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	_expect(main_scene != null, "Main.tscn loads cleanly")
	if main_scene == null:
		return

	var main_inst := main_scene.instantiate()
	root.add_child(main_inst)

	var room: LivingRoom = main_inst.get_node("LivingRoom")
	_expect(room != null, "LivingRoom reusable arena node present")
	var hud: GameHUD = main_inst.get_node("GameHUD")
	_expect(hud != null and hud.get_logo_texture() != null, "GameHUD loads official Quirky logo badge onto title screen")
	room.start_round(SpeciesData.Species.DOGS, true, SpeciesData.Species.DOGS, "living_room_everyday")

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
	var dog_priv_before: int = int(room.privilege_stars[SpeciesData.Species.DOGS])
	room.human.add_impression(SpeciesData.Species.DOGS, 100.0)
	_expect(int(room.privilege_stars[SpeciesData.Species.DOGS]) == dog_priv_before + 1, "Impressing Human awards Human Privileges star to Dogs pair")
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

	# Verify dynamic level loading across all 8 presets (rearrangements + seasons)
	var everyday_tiles := room.territory_grid.get_total_tiles()
	var distinct_tile_counts: Dictionary = {}
	for v in RoomVariantCatalog.get_all_variants():
		room.load_variant(String(v["id"]))
		var tcount := room.territory_grid.get_total_tiles()
		distinct_tile_counts[tcount] = true
		_expect(tcount >= 40, "Variant '%s' builds >= 40 claimable tiles (%d)" % [v["id"], tcount])
	_expect(distinct_tile_counts.size() >= 2 and everyday_tiles >= 40, "Rearrangements & seasons rebuild distinct platform layouts")

	# Verify Autumn Leaf Cover stealth & Winter Icy Slide outdoor round completion
	room.start_round(SpeciesData.Species.RABBITS, false, SpeciesData.Species.RABBITS, "garden_lawn_autumn")
	var autumn_trap := room.plant_trap_for_pet(room.pets[0])
	_expect(autumn_trap.extra_stealth, "Autumn Garden Lawn marks planted traps with Leaf Cover stealth")

	room.start_round(SpeciesData.Species.RABBITS, false, SpeciesData.Species.RABBITS, "garden_lawn_winter")
	_expect(room.get_friction_mult() < 0.5, "Winter Garden Lawn exposes low friction_mult to pets")

	var round_summaries: Array = []
	room.round_finished.connect(func(summary: Dictionary): round_summaries.append(summary))
	var total := room.territory_grid.get_total_tiles()
	var target := int(ceil(float(total) * LivingRoom.DOMINANCE_WIN_RATIO))
	for i in range(target):
		room.territory_grid.tiles[i].claim(SpeciesData.Species.RABBITS)
	_expect(not room.round_active and round_summaries.size() == 1, "Reaching 75% dominance finishes the Garden Lawn Winter round")
	if not round_summaries.is_empty():
		_expect(
			round_summaries[0]["winner_species"] == SpeciesData.Species.RABBITS
			and round_summaries[0]["variant_id"] == "garden_lawn_winter",
			"Victory summary declares Rabbits winner of Garden Lawn: Winter"
		)

	main_inst.queue_free()

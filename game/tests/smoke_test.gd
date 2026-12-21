extends SceneTree
## Headless automated smoke test for Quirky (Full 32-Level Campaign + CartoonSFX + Official Logo).
## Verifies exact RGB palette, 8 Core Zones x 4 Variants = 32 playable levels,
## CampaignProgress persistence & zone dominance, cooperative gameplay, traps,
## Human Denizen, and CartoonSFX synthesizer.
## Run with: godot --headless --path game --script res://tests/smoke_test.gd

var _failures: PackedStringArray = []
var _passed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	print("=== Quirky Headless Smoke Test (32 Levels + Dominance Tracker + SFX + Logo) ===")
	_test_brand_palette_rgb()
	_test_room_variant_catalog()
	_test_campaign_progress()
	_test_gameplay_and_sfx()

	if _failures.is_empty() and _passed >= 100:
		print("ALL %d SMOKE CHECKS PASSED!" % _passed)
		quit(0)
	else:
		if _passed < 100:
			printerr("FAIL: Expected >= 100 smoke checks to execute, only ran %d" % _passed)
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
	print("[1] Checking exact RGB values & official branding assets...")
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
	print("[2] Checking ADR-0002 RoomVariantCatalog (8 Core Zones x 4 Variants = 32 levels)...")
	var all_variants := RoomVariantCatalog.get_all_variants()
	var zones := RoomVariantCatalog.get_zones()
	_expect(all_variants.size() == 32, "RoomVariantCatalog defines all 32 playable level presets")
	_expect(zones.size() == 8, "RoomVariantCatalog exposes all 8 core zones (4 indoor + 4 outdoor)")

	var indoor_zones := 0
	var outdoor_zones := 0
	for z in zones:
		var zid: String = String(z["zone_id"])
		var variants := RoomVariantCatalog.get_variants_for_zone(zid)
		_expect(variants.size() == 4, "Zone '%s' defines exactly 4 variants" % zid)
		if bool(z["is_outdoor"]):
			outdoor_zones += 1
			var seasons_seen: Array[String] = []
			for v in variants:
				seasons_seen.append(String(v["season"]))
			_expect(
				seasons_seen.has("spring") and seasons_seen.has("summer") and seasons_seen.has("autumn") and seasons_seen.has("winter"),
				"Outdoor zone '%s' covers all 4 seasons" % zid
			)
		else:
			indoor_zones += 1
	_expect(indoor_zones == 4 and outdoor_zones == 4, "Exactly 4 indoor core rooms and 4 outdoor garden zones")

	# Verify signature modifiers across new zones
	var bedroom_fort := RoomVariantCatalog.get_variant("bedroom_fort")
	var attic_washday := RoomVariantCatalog.get_variant("attic_washday")
	var veg_autumn := RoomVariantCatalog.get_variant("veg_patch_autumn")
	var shed_winter := RoomVariantCatalog.get_variant("garden_shed_winter")
	_expect(float(bedroom_fort["jump_mult"]) > 1.1, "Bedroom: Pillow Fort applies Super Pillow Bounce")
	_expect(float(attic_washday["friction_mult"]) < 0.85, "Attic & Laundry: Wash Day applies Soapy Suds slide")
	_expect(bool(veg_autumn["trap_stealth_bonus"]), "Veg Patch: Autumn enables Harvest Leaves stealth")
	_expect(float(shed_winter["friction_mult"]) < 0.5, "Garden Shed: Winter applies Icicle Roof icy slide")

	# Cycling through Next Level wraps cleanly through all 32 variants
	var cursor := RoomVariantCatalog.DEFAULT_VARIANT_ID
	for _i in range(32):
		cursor = RoomVariantCatalog.get_next_variant_id(cursor)
	_expect(cursor == RoomVariantCatalog.DEFAULT_VARIANT_ID, "Next-level cycling wraps cleanly across all 32 presets")


func _test_campaign_progress() -> void:
	print("[3] Checking CampaignProgress persistence & House & Garden Dominance math...")
	var test_path := "user://quirky_smoke_campaign_test.json"
	var progress := CampaignProgress.new(test_path)
	progress.reset_progress(false)

	# Dogs conquer 2 of 4 Living Room variants -> should dominate Living Room zone
	progress.record_round_result({
		"variant_id": "living_room_everyday",
		"winner_species": SpeciesData.Species.DOGS,
		"privilege_stars": {SpeciesData.Species.DOGS: 2},
		"humans_tripped": 3,
	}, true)
	progress.record_round_result({
		"variant_id": "living_room_party",
		"winner_species": SpeciesData.Species.DOGS,
		"privilege_stars": {SpeciesData.Species.DOGS: 1},
		"humans_tripped": 2,
	}, true)

	_expect(progress.get_level_owner("living_room_everyday") == SpeciesData.Species.DOGS, "Campaign records level winner for Living Room: Everyday")
	_expect(progress.get_species_level_count(SpeciesData.Species.DOGS) == 2, "Dogs own 2/32 conquered levels")
	_expect(progress.get_zone_owner(RoomVariantCatalog.ZONE_LIVING_ROOM) == SpeciesData.Species.DOGS, "Owning 2/4 variants dominates Living Room core zone")
	_expect(progress.get_species_zone_count(SpeciesData.Species.DOGS) == 1, "Dogs dominate 1/8 core zones")
	_expect(progress.total_humans_tripped == 5, "Campaign tracks cumulative clumsy human trips (5)")

	# Reload from disk into a fresh instance
	var reloaded := CampaignProgress.new(test_path)
	_expect(reloaded.load_from_disk(), "CampaignProgress reloads cleanly from JSON")
	_expect(reloaded.get_species_level_count(SpeciesData.Species.DOGS) == 2, "Reloaded campaign preserves Dogs level count")
	_expect(reloaded.get_zone_owner(RoomVariantCatalog.ZONE_LIVING_ROOM) == SpeciesData.Species.DOGS, "Reloaded campaign preserves Living Room dominance")
	_expect(int(reloaded.total_privileges_earned[SpeciesData.Species.DOGS]) == 3, "Reloaded campaign preserves Human Privilege stars")

	# Conquer all 32 levels for Cats -> Total House & Garden Dominance!
	for v in RoomVariantCatalog.get_all_variants():
		reloaded.record_round_result({
			"variant_id": String(v["id"]),
			"winner_species": SpeciesData.Species.CATS,
			"privilege_stars": {},
			"humans_tripped": 0,
		}, false)
	_expect(reloaded.has_total_house_and_garden_dominance(SpeciesData.Species.CATS), "Owning all 32/32 levels grants Total House & Garden Dominance")
	_expect(reloaded.get_species_zone_count(SpeciesData.Species.CATS) == 8, "Owning all 32/32 levels dominates all 8/8 core zones")

	reloaded.reset_progress(false)
	_expect(reloaded.get_total_conquered_levels() == 0, "CampaignProgress reset_progress clears all ownership")

	# Remove temporary test file
	var abs_test := ProjectSettings.globalize_path(test_path)
	if FileAccess.file_exists(abs_test):
		DirAccess.remove_absolute(abs_test)


func _test_gameplay_and_sfx() -> void:
	print("[4] Instantiating Main.tscn & verifying gameplay across all 32 levels + CartoonSFX...")
	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	_expect(main_scene != null, "Main.tscn loads cleanly")
	if main_scene == null:
		return

	var main_inst: Main = main_scene.instantiate()
	root.add_child(main_inst)
	# Isolate campaign save path during smoke run so user's real save isn't modified
	main_inst.campaign.save_path = "user://quirky_smoke_main_test.json"
	main_inst.campaign.reset_progress(false)

	var room: LivingRoom = main_inst.get_node("LivingRoom")
	var hud: GameHUD = main_inst.get_node("GameHUD")
	var sfx: CartoonSFX = main_inst.get_node("CartoonSFX")
	_expect(room != null and sfx != null, "LivingRoom arena and CartoonSFX synthesizer nodes present")
	_expect(hud != null and hud.get_logo_texture() != null, "GameHUD loads official Quirky logo badge onto title screen")
	_expect(room.sfx == sfx, "Main wires CartoonSFX directly into LivingRoom")

	# Verify CartoonSFX synthesizes all 14 procedural cues & mute toggle
	var clips := sfx.get_clip_names()
	_expect(clips.size() >= 14, "CartoonSFX synthesized >= 14 procedural cartoon WAV clips (%d)" % clips.size())
	for cue in ["jump", "claim", "trap_plant", "trap_snap", "spring_boing", "hayball_roll", "human_blunder", "charm", "power_up", "privileges", "soap_slip", "ducky_squeak", "frenzy_jingle", "victory"]:
		_expect(sfx.play_cue(cue), "CartoonSFX cue '%s' plays cleanly" % cue)
	_expect(sfx.toggle_muted() == true and sfx.muted, "CartoonSFX toggle_muted mutes audio cleanly")
	_expect(sfx.toggle_muted() == false and not sfx.muted, "CartoonSFX toggle_muted unmutes audio cleanly")

	room.start_round(SpeciesData.Species.DOGS, true, SpeciesData.Species.DOGS, "living_room_everyday")

	# Verify 8 pets across 4 cooperative species pairs
	_expect(room.pets.size() == 8, "All 8 pets spawned (4 cooperative species pairs)")
	var dog_pets: Array[PetController] = []
	var cat_pets: Array[PetController] = []
	var rabbit_pets: Array[PetController] = []
	var gp_pets: Array[PetController] = []
	for p in room.pets:
		if p.species == SpeciesData.Species.DOGS:
			dog_pets.append(p)
		elif p.species == SpeciesData.Species.CATS:
			cat_pets.append(p)
		elif p.species == SpeciesData.Species.RABBITS:
			rabbit_pets.append(p)
		elif p.species == SpeciesData.Species.GUINEA_PIGS:
			gp_pets.append(p)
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

	# [Trap 1] Dogs — Squeaky Bone Pit: lure pull + teammate immunity + long dizzy bonk
	dog_pets[0].global_position = sample_tile.global_position
	var dog_trap := room.plant_trap_for_pet(dog_pets[0])
	_expect(dog_trap != null and dog_trap.trap_behavior == "lure_pit", "Dog plants hidden Squeaky Bone Pit (lure_pit)")
	dog_trap.force_arm()

	var lure_on_rival := dog_trap.get_lure_pull_for(dog_trap.global_position + Vector2(60.0, 0.0), SpeciesData.Species.CATS)
	var lure_on_teammate := dog_trap.get_lure_pull_for(dog_trap.global_position + Vector2(60.0, 0.0), SpeciesData.Species.DOGS)
	var lure_on_human := dog_trap.get_lure_pull_for(dog_trap.global_position + Vector2(60.0, 0.0), SpeciesData.Species.NONE)
	_expect(lure_on_rival < 0.0 and is_zero_approx(lure_on_teammate) and lure_on_human < 0.0, "Squeaky Bone Pit lures rival pets & Human while ignoring Dog teammates")

	_expect(not dog_trap.can_trigger_for_pet(dog_pets[1]), "Teammate Dog 2 is immune to own pair's hidden trap")
	_expect(dog_trap.can_trigger_for_pet(cat_pets[0]), "Rival Cat can trigger Dog's hidden trap")
	var sprung_on_cat := dog_trap.trigger_on_pet(cat_pets[0], room)
	_expect(sprung_on_cat and cat_pets[0].stun_timer >= 2.0, "Rival Cat receives long dizzy bonk stun from Dog trap")
	_expect(sample_tile.owner_species == SpeciesData.Species.NONE, "Springing Dog trap wipes nearby rival Cat territory")

	# [Trap 2] Cats — Yarn Tripwire: applies Yarn Tangle Slow + extended Human yarn stumble
	var cat_trap := room.plant_trap_for_pet(cat_pets[1])
	_expect(cat_trap != null and cat_trap.trap_behavior == "yarn_snare", "Cat plants Yarn Tripwire (yarn_snare)")
	cat_trap.force_arm()
	var yarn_hit_rabbit := cat_trap.trigger_on_pet(rabbit_pets[0], room)
	_expect(yarn_hit_rabbit and rabbit_pets[0].tangle_timer >= 3.0, "Cats' Yarn Tripwire applies lingering Yarn Tangle Slow to rival")

	# [Trap 3] Rabbits — Spring Burrow: catapults rival pet & Human sky-high!
	var rabbit_trap := room.plant_trap_for_pet(rabbit_pets[1])
	_expect(rabbit_trap != null and rabbit_trap.trap_behavior == "spring_launch", "Rabbit plants Spring Burrow (spring_launch)")
	rabbit_trap.force_arm()
	rabbit_trap.trigger_on_pet(gp_pets[0], room)
	_expect(gp_pets[0].velocity.y <= -700.0, "Rabbits' Spring Burrow catapults rival pet sky-high (vy <= -700)")

	var rabbit_trap_2 := room.plant_trap_for_pet(rabbit_pets[1])
	rabbit_trap_2.force_arm()
	var human_launched := rabbit_trap_2.trigger_on_human(room.human, room)
	_expect(human_launched and room.human.velocity.y <= -580.0 and room.humans_tripped_total == 1, "Rabbits' Spring Burrow launches Human Denizen sky-high")

	# [Trap 4] Guinea Pigs — Rolling Hay-Ball: spawns live rolling boulder harmless to teammate, bowls rivals & Human!
	room.human.stumble_timer = 0.0
	var gp_trap := room.plant_trap_for_pet(gp_pets[1])
	_expect(gp_trap != null and gp_trap.trap_behavior == "rolling_hayball", "Guinea Pig plants Rolling Hay-Ball trap")
	gp_trap.force_arm()
	var hay_before := room.active_hayballs.size()
	gp_trap.trigger_on_pet(dog_pets[0], room)
	_expect(room.active_hayballs.size() == hay_before + 1, "Springing Guinea Pig trap spawns a live RollingHayBall projectile")
	var hayball: RollingHayBall = room.active_hayballs[room.active_hayballs.size() - 1]
	hayball.global_position = gp_pets[0].global_position
	_expect(not hayball.check_hit_pet(gp_pets[0], room), "RollingHayBall rolls harmlessly past Guinea Pig teammate")
	hayball.global_position = cat_pets[1].global_position
	cat_pets[1].stun_timer = 0.0
	_expect(hayball.check_hit_pet(cat_pets[1], room) and cat_pets[1].stun_timer > 0.0, "RollingHayBall bowls over rival Cat in its path")
	hayball.global_position = room.human.global_position
	_expect(hayball.check_hit_human(room.human, room) and room.human.is_stumbling(), "RollingHayBall bowls over the Human Denizen")

	# Verify Human Denizen: impression awards Human Privileges to BOTH partners in species pair
	room.human.stumble_timer = 0.0
	var dog_priv_before: int = int(room.privilege_stars[SpeciesData.Species.DOGS])
	room.human.add_impression(SpeciesData.Species.DOGS, 100.0)
	_expect(int(room.privilege_stars[SpeciesData.Species.DOGS]) == dog_priv_before + 1, "Impressing Human awards Human Privileges star to Dogs pair")
	_expect(dog_pets[0].privilege_timer > 0.0 and dog_pets[1].privilege_timer > 0.0, "Human Privileges Power-Pill surge activates for BOTH Dogs in the pair")

	# Verify full 6-item FEAT-0006 Household Power-Up lineup
	_expect(HouseholdPowerUp.KIND_COUNT == 6, "HouseholdPowerUp exposes full 6-item lineup (FEAT-0006)")
	var duster := room.spawn_power_up_at(dog_pets[1].global_position, HouseholdPowerUp.Kind.FEATHER_DUSTER)
	var before_dogs := room.territory_grid.get_species_count(SpeciesData.Species.DOGS)
	var collected := duster.collect_by(dog_pets[1], room)
	_expect(collected and room.territory_grid.get_species_count(SpeciesData.Species.DOGS) >= before_dogs, "Household power-up (Feather Duster) collects cleanly")

	# [Power-Up 4] Spilled Dish-Soap: speed slide + SoapPuddle harmless to teammate, slippery to rivals & Human!
	dog_pets[0].privilege_timer = 0.0
	dog_pets[1].privilege_timer = 0.0
	var soap_pu := room.spawn_power_up_at(dog_pets[0].global_position, HouseholdPowerUp.Kind.DISH_SOAP)
	var puddles_before := room.active_soap_puddles.size()
	_expect(soap_pu.collect_by(dog_pets[0], room) and dog_pets[0].soap_slide_timer > 0.0, "Spilled Dish-Soap activates soapy speed slide on collector")
	_expect(room.active_soap_puddles.size() == puddles_before + 1, "Spilled Dish-Soap spawns a live SoapPuddle hazard")
	var puddle: SoapPuddle = room.active_soap_puddles[room.active_soap_puddles.size() - 1]
	dog_pets[1].soap_slide_timer = 0.0
	dog_pets[1].stun_timer = 0.0
	_expect(not puddle.trigger_on_pet(dog_pets[1], room) and dog_pets[1].stun_timer == 0.0 and dog_pets[1].soap_slide_timer > 0.0, "SoapPuddle boosts own-species teammate without stunning")
	cat_pets[0].stun_timer = 0.0
	_expect(puddle.trigger_on_pet(cat_pets[0], room) and cat_pets[0].stun_timer > 0.0, "SoapPuddle slips rival Cat with cartoon stun")
	var puddle_for_human := room.spawn_soap_puddle(room.human.global_position, SpeciesData.Species.DOGS)
	room.human.stumble_timer = 0.0
	var trips_before := room.humans_tripped_total
	_expect(puddle_for_human.trigger_on_human(room.human, room) and room.human.is_stumbling() and room.humans_tripped_total == trips_before + 1, "SoapPuddle sends clumsy Human Denizen into a soapy slip")

	# [Power-Up 5] Rubber Ducky Shield: blocks & defuses rival trap, hay-ball, and soap puddle cleanly!
	var ducky_pu := room.spawn_power_up_at(cat_pets[1].global_position, HouseholdPowerUp.Kind.RUBBER_DUCKY)
	cat_pets[1].stun_timer = 0.0
	_expect(ducky_pu.collect_by(cat_pets[1], room) and cat_pets[1].has_ducky_shield(), "Rubber Ducky Shield activates protective bubble on pet")
	var shield_test_trap := room.plant_trap_for_pet(dog_pets[0])
	shield_test_trap.force_arm()
	_expect(shield_test_trap.trigger_on_pet(cat_pets[1], room) and cat_pets[1].stun_timer == 0.0 and not cat_pets[1].has_ducky_shield(), "Rubber Ducky Shield absorbs and defuses rival trap without stunning")

	cat_pets[1].apply_ducky_shield(10.0)
	var shield_puddle := room.spawn_soap_puddle(cat_pets[1].global_position, SpeciesData.Species.DOGS)
	_expect(not shield_puddle.trigger_on_pet(cat_pets[1], room) and cat_pets[1].stun_timer == 0.0 and not cat_pets[1].has_ducky_shield(), "Rubber Ducky Shield blocks rival SoapPuddle without slipping")

	# [Power-Up 6] Catnip / Treat Frenzy: cooperative pair-wide surge activating on BOTH teammates!
	rabbit_pets[0].frenzy_timer = 0.0
	rabbit_pets[1].frenzy_timer = 0.0
	rabbit_pets[0].tangle_timer = 2.0
	var frenzy_pu := room.spawn_power_up_at(rabbit_pets[0].global_position, HouseholdPowerUp.Kind.CATNIP_FRENZY)
	_expect(frenzy_pu.collect_by(rabbit_pets[0], room), "Catnip/Treat Frenzy collects cleanly")
	_expect(rabbit_pets[0].frenzy_timer > 0.0 and rabbit_pets[1].frenzy_timer > 0.0 and rabbit_pets[0].tangle_timer == 0.0, "Catnip/Treat Frenzy buffs BOTH Rabbit teammates simultaneously and clears yarn tangle")

	# Verify dynamic level loading across ALL 32 presets (8 core zones x 4 variants)
	var distinct_tile_counts: Dictionary = {}
	for v in RoomVariantCatalog.get_all_variants():
		room.load_variant(String(v["id"]))
		var tcount := room.territory_grid.get_total_tiles()
		distinct_tile_counts[tcount] = true
		_expect(tcount >= 40, "Variant '%s' builds >= 40 claimable tiles (%d)" % [v["id"], tcount])
	_expect(distinct_tile_counts.size() >= 6, "32 presets rebuild distinct platform layouts (%d distinct tile counts)" % distinct_tile_counts.size())

	# Verify Garden Shed: Winter round victory automatically updates Main.campaign
	room.start_round(SpeciesData.Species.GUINEA_PIGS, false, SpeciesData.Species.GUINEA_PIGS, "garden_shed_winter")
	var total := room.territory_grid.get_total_tiles()
	var target := int(ceil(float(total) * LivingRoom.DOMINANCE_WIN_RATIO))
	for i in range(target):
		room.territory_grid.tiles[i].claim(SpeciesData.Species.GUINEA_PIGS)
	_expect(not room.round_active, "Reaching 75% dominance finishes Garden Shed: Winter round")
	_expect(
		main_inst.campaign.get_level_owner("garden_shed_winter") == SpeciesData.Species.GUINEA_PIGS,
		"Main automatically records Garden Shed: Winter victory into CampaignProgress"
	)

	# Clean up isolated smoke save file
	var abs_main_test := ProjectSettings.globalize_path(main_inst.campaign.save_path)
	if FileAccess.file_exists(abs_main_test):
		DirAccess.remove_absolute(abs_main_test)

	root.remove_child(main_inst)
	main_inst.free()

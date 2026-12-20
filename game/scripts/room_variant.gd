class_name RoomVariantCatalog
extends RefCounted
## Data-driven catalog of reusable Core Zones x 4 Variants (ADR-0002).
## Indoor core rooms are rearranged 4 times by the humans; outdoor garden zones
## cycle across 4 seasons (Spring, Summer, Autumn, Winter).
## Currently defines 2 core zones x 4 = 8 playable levels (scaling cleanly to 8 x 4 = 32).

const ZONE_LIVING_ROOM := "living_room"
const ZONE_GARDEN_LAWN := "garden_lawn"

const DEFAULT_VARIANT_ID := "living_room_everyday"


static func get_all_variants() -> Array[Dictionary]:
	return [
		# --- Core Zone 1: The Living Room (Indoor x 4 Human Rearrangements) ---
		_make_living_room_everyday(),
		_make_living_room_party(),
		_make_living_room_moving(),
		_make_living_room_holiday(),
		# --- Core Zone 2: The Garden Lawn (Outdoor x 4 Seasons) ---
		_make_garden_lawn_spring(),
		_make_garden_lawn_summer(),
		_make_garden_lawn_autumn(),
		_make_garden_lawn_winter(),
	]


static func get_zones() -> Array[Dictionary]:
	return [
		{
			"zone_id": ZONE_LIVING_ROOM,
			"zone_name": "The Living Room",
			"category": "Indoor (4 Human Rearrangements)",
			"is_outdoor": false,
		},
		{
			"zone_id": ZONE_GARDEN_LAWN,
			"zone_name": "The Garden Lawn",
			"category": "Outdoor (4 Seasons)",
			"is_outdoor": true,
		},
	]


static func get_variants_for_zone(zone_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for v in get_all_variants():
		if v["zone_id"] == zone_id:
			out.append(v)
	return out


static func get_variant(variant_id: String) -> Dictionary:
	for v in get_all_variants():
		if v["id"] == variant_id:
			return v
	return _make_living_room_everyday()


static func get_next_variant_id(current_id: String) -> String:
	var all := get_all_variants()
	for i in range(all.size()):
		if all[i]["id"] == current_id:
			return all[(i + 1) % all.size()]["id"]
	return DEFAULT_VARIANT_ID


static func _default_spawns() -> Dictionary:
	return {
		SpeciesData.Species.DOGS: [Vector2(140.0, 634.0), Vector2(230.0, 504.0)],
		SpeciesData.Species.CATS: [Vector2(1140.0, 634.0), Vector2(1050.0, 504.0)],
		SpeciesData.Species.RABBITS: [Vector2(270.0, 370.0), Vector2(540.0, 236.0)],
		SpeciesData.Species.GUINEA_PIGS: [Vector2(1010.0, 370.0), Vector2(740.0, 236.0)],
	}


static func _make_living_room_everyday() -> Dictionary:
	return {
		"id": "living_room_everyday",
		"zone_id": ZONE_LIVING_ROOM,
		"zone_name": "Living Room",
		"variant_name": "Everyday Setup",
		"full_title": "LIVING ROOM: EVERYDAY",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Balanced Classic",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.LIVING_ROOM_CREAM,
		"stripe_color": BrandPalette.WALLPAPER_STRIPE,
		"platform_color": BrandPalette.FURNITURE_WOOD,
		"platforms": [
			{"id": 0, "label": "Living Room Rug", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Sofa", "x1": 80.0, "x2": 368.0, "y": 522.0, "one_way": true},
			{"id": 2, "label": "Coffee Table", "x1": 496.0, "x2": 784.0, "y": 532.0, "one_way": true},
			{"id": 3, "label": "Right Armchair", "x1": 912.0, "x2": 1200.0, "y": 522.0, "one_way": true},
			{"id": 4, "label": "Left Bookshelf", "x1": 144.0, "x2": 432.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Fireplace Mantle", "x1": 512.0, "x2": 768.0, "y": 382.0, "one_way": true},
			{"id": 6, "label": "Right Sideboard", "x1": 848.0, "x2": 1136.0, "y": 392.0, "one_way": true},
			{"id": 7, "label": "Curtain Pelmet", "x1": 360.0, "x2": 920.0, "y": 258.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_living_room_party() -> Dictionary:
	return {
		"id": "living_room_party",
		"zone_id": ZONE_LIVING_ROOM,
		"zone_name": "Living Room",
		"variant_name": "House Party",
		"full_title": "LIVING ROOM: HOUSE PARTY",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Long Buffet Run!",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": Color8(255, 240, 206),
		"stripe_color": Color8(248, 224, 184),
		"platform_color": Color8(184, 96, 74),
		"platforms": [
			{"id": 0, "label": "Dance Floor", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Snack Buffet Table", "x1": 240.0, "x2": 1040.0, "y": 526.0, "one_way": true},
			{"id": 2, "label": "Left Party Chairs", "x1": 64.0, "x2": 288.0, "y": 400.0, "one_way": true},
			{"id": 3, "label": "Punch Bowl Stand", "x1": 512.0, "x2": 768.0, "y": 396.0, "one_way": true},
			{"id": 4, "label": "Right Party Chairs", "x1": 992.0, "x2": 1216.0, "y": 400.0, "one_way": true},
			{"id": 5, "label": "Left Balloon Shelf", "x1": 208.0, "x2": 528.0, "y": 268.0, "one_way": true},
			{"id": 6, "label": "Right Balloon Shelf", "x1": 752.0, "x2": 1072.0, "y": 268.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(120.0, 634.0), Vector2(340.0, 508.0)],
			SpeciesData.Species.CATS: [Vector2(1160.0, 634.0), Vector2(940.0, 508.0)],
			SpeciesData.Species.RABBITS: [Vector2(160.0, 382.0), Vector2(360.0, 250.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1120.0, 382.0), Vector2(920.0, 250.0)],
		},
		"human_spawn": Vector2(640.0, 508.0),
	}


static func _make_living_room_moving() -> Dictionary:
	return {
		"id": "living_room_moving",
		"zone_id": ZONE_LIVING_ROOM,
		"zone_name": "Living Room",
		"variant_name": "Moving Day",
		"full_title": "LIVING ROOM: MOVING DAY",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Box Tower Climb!",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": Color8(248, 240, 222),
		"stripe_color": Color8(236, 226, 202),
		"platform_color": Color8(196, 152, 92),
		"platforms": [
			{"id": 0, "label": "Drop Cloth Floor", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Box Stack", "x1": 80.0, "x2": 320.0, "y": 532.0, "one_way": true},
			{"id": 2, "label": "Mid-Left Crates", "x1": 368.0, "x2": 608.0, "y": 462.0, "one_way": true},
			{"id": 3, "label": "Mid-Right Crates", "x1": 672.0, "x2": 912.0, "y": 462.0, "one_way": true},
			{"id": 4, "label": "Right Box Stack", "x1": 960.0, "x2": 1200.0, "y": 532.0, "one_way": true},
			{"id": 5, "label": "High Left Books", "x1": 112.0, "x2": 400.0, "y": 334.0, "one_way": true},
			{"id": 6, "label": "High Right Lamp Boxes", "x1": 880.0, "x2": 1168.0, "y": 334.0, "one_way": true},
			{"id": 7, "label": "Top Wardrobe Plank", "x1": 448.0, "x2": 832.0, "y": 244.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(150.0, 634.0), Vector2(460.0, 444.0)],
			SpeciesData.Species.CATS: [Vector2(1130.0, 634.0), Vector2(820.0, 444.0)],
			SpeciesData.Species.RABBITS: [Vector2(220.0, 316.0), Vector2(540.0, 226.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1060.0, 316.0), Vector2(740.0, 226.0)],
		},
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_living_room_holiday() -> Dictionary:
	return {
		"id": "living_room_holiday",
		"zone_id": ZONE_LIVING_ROOM,
		"zone_name": "Living Room",
		"variant_name": "Holiday Chaos",
		"full_title": "LIVING ROOM: HOLIDAY CHAOS",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Gift Pyramid!",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": Color8(255, 242, 224),
		"stripe_color": Color8(246, 226, 210),
		"platform_color": Color8(162, 78, 72),
		"platforms": [
			{"id": 0, "label": "Festive Carpet", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Present Pile Base", "x1": 304.0, "x2": 976.0, "y": 532.0, "one_way": true},
			{"id": 2, "label": "Left Stocking Bench", "x1": 64.0, "x2": 256.0, "y": 468.0, "one_way": true},
			{"id": 3, "label": "Right Stocking Bench", "x1": 1024.0, "x2": 1216.0, "y": 468.0, "one_way": true},
			{"id": 4, "label": "Present Mid-Tier", "x1": 400.0, "x2": 880.0, "y": 402.0, "one_way": true},
			{"id": 5, "label": "Left Tinsel Shelf", "x1": 128.0, "x2": 368.0, "y": 304.0, "one_way": true},
			{"id": 6, "label": "Right Tinsel Shelf", "x1": 912.0, "x2": 1152.0, "y": 304.0, "one_way": true},
			{"id": 7, "label": "Tree-Top Garland", "x1": 496.0, "x2": 784.0, "y": 268.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(140.0, 634.0), Vector2(460.0, 514.0)],
			SpeciesData.Species.CATS: [Vector2(1140.0, 634.0), Vector2(820.0, 514.0)],
			SpeciesData.Species.RABBITS: [Vector2(240.0, 286.0), Vector2(560.0, 250.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1040.0, 286.0), Vector2(720.0, 250.0)],
		},
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_garden_lawn_spring() -> Dictionary:
	return {
		"id": "garden_lawn_spring",
		"zone_id": ZONE_GARDEN_LAWN,
		"zone_name": "Garden Lawn",
		"variant_name": "Spring",
		"full_title": "GARDEN LAWN: SPRING",
		"is_outdoor": true,
		"season": "spring",
		"modifier_label": "Spring Bounce (+10% Jump!)",
		"friction_mult": 1.0,
		"jump_mult": 1.10,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_SPRING_SKY,
		"stripe_color": BrandPalette.GARDEN_LAWN_EARTH,
		"platform_color": BrandPalette.GARDEN_FENCE_WOOD,
		"platforms": [
			{"id": 0, "label": "Clover Lawn", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Flower Box", "x1": 80.0, "x2": 368.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Potting Bench", "x1": 480.0, "x2": 800.0, "y": 514.0, "one_way": true},
			{"id": 3, "label": "Right Flower Box", "x1": 912.0, "x2": 1200.0, "y": 524.0, "one_way": true},
			{"id": 4, "label": "Left Garden Arch", "x1": 160.0, "x2": 448.0, "y": 388.0, "one_way": true},
			{"id": 5, "label": "Right Garden Arch", "x1": 832.0, "x2": 1120.0, "y": 388.0, "one_way": true},
			{"id": 6, "label": "Birdhouse Trellis", "x1": 416.0, "x2": 864.0, "y": 262.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_garden_lawn_summer() -> Dictionary:
	return {
		"id": "garden_lawn_summer",
		"zone_id": ZONE_GARDEN_LAWN,
		"zone_name": "Garden Lawn",
		"variant_name": "Summer",
		"full_title": "GARDEN LAWN: SUMMER",
		"is_outdoor": true,
		"season": "summer",
		"modifier_label": "Sun-Lounger Sprint!",
		"friction_mult": 1.0,
		"jump_mult": 1.04,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_SUMMER_SKY,
		"stripe_color": BrandPalette.GARDEN_LAWN_EARTH,
		"platform_color": Color8(224, 168, 92),
		"platforms": [
			{"id": 0, "label": "Sunny Grass", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Sun Lounger", "x1": 96.0, "x2": 432.0, "y": 532.0, "one_way": true},
			{"id": 2, "label": "Right Sun Lounger", "x1": 848.0, "x2": 1184.0, "y": 532.0, "one_way": true},
			{"id": 3, "label": "Picnic Table", "x1": 416.0, "x2": 864.0, "y": 424.0, "one_way": true},
			{"id": 4, "label": "BBQ Counter", "x1": 96.0, "x2": 336.0, "y": 356.0, "one_way": true},
			{"id": 5, "label": "Lemonade Cart", "x1": 944.0, "x2": 1184.0, "y": 356.0, "one_way": true},
			{"id": 6, "label": "Gazebo Canopy", "x1": 336.0, "x2": 944.0, "y": 288.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(140.0, 634.0), Vector2(260.0, 514.0)],
			SpeciesData.Species.CATS: [Vector2(1140.0, 634.0), Vector2(1020.0, 514.0)],
			SpeciesData.Species.RABBITS: [Vector2(210.0, 338.0), Vector2(520.0, 270.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1070.0, 338.0), Vector2(760.0, 270.0)],
		},
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_garden_lawn_autumn() -> Dictionary:
	return {
		"id": "garden_lawn_autumn",
		"zone_id": ZONE_GARDEN_LAWN,
		"zone_name": "Garden Lawn",
		"variant_name": "Autumn",
		"full_title": "GARDEN LAWN: AUTUMN",
		"is_outdoor": true,
		"season": "autumn",
		"modifier_label": "Leaf Cover (Sneakier Traps!)",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": true,
		"bg_color": BrandPalette.GARDEN_AUTUMN_SKY,
		"stripe_color": BrandPalette.GARDEN_AUTUMN_EARTH,
		"platform_color": Color8(166, 98, 52),
		"platforms": [
			{"id": 0, "label": "Leaf-Strewn Lawn", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Wheelbarrow", "x1": 144.0, "x2": 432.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Pumpkin Crate", "x1": 528.0, "x2": 752.0, "y": 532.0, "one_way": true},
			{"id": 3, "label": "Firewood Stack", "x1": 848.0, "x2": 1136.0, "y": 524.0, "one_way": true},
			{"id": 4, "label": "Left Pergola Beam", "x1": 80.0, "x2": 464.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Right Pergola Beam", "x1": 816.0, "x2": 1200.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Treehouse Branch", "x1": 368.0, "x2": 912.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_garden_lawn_winter() -> Dictionary:
	return {
		"id": "garden_lawn_winter",
		"zone_id": ZONE_GARDEN_LAWN,
		"zone_name": "Garden Lawn",
		"variant_name": "Winter",
		"full_title": "GARDEN LAWN: WINTER",
		"is_outdoor": true,
		"season": "winter",
		"modifier_label": "Icy Slide (Slippery Lawn!)",
		"friction_mult": 0.36,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_WINTER_SKY,
		"stripe_color": BrandPalette.GARDEN_WINTER_SNOW,
		"platform_color": Color8(178, 214, 240),
		"platforms": [
			{"id": 0, "label": "Frozen Pond Lawn", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Snowdrift", "x1": 96.0, "x2": 400.0, "y": 528.0, "one_way": true},
			{"id": 2, "label": "Frosted Bench", "x1": 496.0, "x2": 784.0, "y": 518.0, "one_way": true},
			{"id": 3, "label": "Right Snowdrift", "x1": 880.0, "x2": 1184.0, "y": 528.0, "one_way": true},
			{"id": 4, "label": "Snowman Ledge", "x1": 240.0, "x2": 576.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Sled Ramp", "x1": 704.0, "x2": 1040.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Icicle Shed Eaves", "x1": 384.0, "x2": 896.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}

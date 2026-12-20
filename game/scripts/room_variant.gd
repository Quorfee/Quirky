class_name RoomVariantCatalog
extends RefCounted
## Data-driven catalog of reusable Core Zones x 4 Variants (ADR-0002).
## Indoor core rooms are rearranged 4 times by the humans; outdoor garden zones
## cycle across 4 seasons (Spring, Summer, Autumn, Winter).
## Currently defines 4 core zones x 4 = 16 playable levels (scaling cleanly to 8 x 4 = 32).

const ZONE_LIVING_ROOM := "living_room"
const ZONE_KITCHEN := "kitchen"
const ZONE_GARDEN_LAWN := "garden_lawn"
const ZONE_PATIO := "patio"

const DEFAULT_VARIANT_ID := "living_room_everyday"


static func get_all_variants() -> Array[Dictionary]:
	return [
		# --- Core Zone 1: The Living Room (Indoor x 4 Human Rearrangements) ---
		_make_living_room_everyday(),
		_make_living_room_party(),
		_make_living_room_moving(),
		_make_living_room_holiday(),
		# --- Core Zone 2: The Kitchen (Indoor x 4 Human Rearrangements) ---
		_make_kitchen_breakfast(),
		_make_kitchen_baking(),
		_make_kitchen_dinner(),
		_make_kitchen_midnight(),
		# --- Core Zone 3: The Garden Lawn (Outdoor x 4 Seasons) ---
		_make_garden_lawn_spring(),
		_make_garden_lawn_summer(),
		_make_garden_lawn_autumn(),
		_make_garden_lawn_winter(),
		# --- Core Zone 4: The Patio (Outdoor x 4 Seasons) ---
		_make_patio_spring(),
		_make_patio_summer(),
		_make_patio_autumn(),
		_make_patio_winter(),
	]


static func get_zones() -> Array[Dictionary]:
	return [
		{
			"zone_id": ZONE_LIVING_ROOM,
			"zone_name": "Living Room",
			"category": "4 Indoor",
			"is_outdoor": false,
		},
		{
			"zone_id": ZONE_KITCHEN,
			"zone_name": "Kitchen",
			"category": "4 Indoor",
			"is_outdoor": false,
		},
		{
			"zone_id": ZONE_GARDEN_LAWN,
			"zone_name": "Garden Lawn",
			"category": "4 Seasons",
			"is_outdoor": true,
		},
		{
			"zone_id": ZONE_PATIO,
			"zone_name": "Patio",
			"category": "4 Seasons",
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


static func _make_kitchen_breakfast() -> Dictionary:
	return {
		"id": "kitchen_breakfast",
		"zone_id": ZONE_KITCHEN,
		"zone_name": "Kitchen",
		"variant_name": "Breakfast Rush",
		"full_title": "KITCHEN: BREAKFAST RUSH",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Fast Island Loops!",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.KITCHEN_MINT_WALL,
		"stripe_color": Color8(212, 236, 224),
		"platform_color": BrandPalette.KITCHEN_COUNTER_SLATE,
		"platforms": [
			{"id": 0, "label": "Checkerboard Floor", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Sink Counter", "x1": 64.0, "x2": 320.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Breakfast Island", "x1": 432.0, "x2": 848.0, "y": 524.0, "one_way": true},
			{"id": 3, "label": "Right Stove Counter", "x1": 960.0, "x2": 1216.0, "y": 524.0, "one_way": true},
			{"id": 4, "label": "Toaster Shelf", "x1": 160.0, "x2": 448.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Cereal Rack", "x1": 832.0, "x2": 1120.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Hanging Pot Rack", "x1": 400.0, "x2": 880.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_kitchen_baking() -> Dictionary:
	return {
		"id": "kitchen_baking",
		"zone_id": ZONE_KITCHEN,
		"zone_name": "Kitchen",
		"variant_name": "Baking Day",
		"full_title": "KITCHEN: BAKING DAY",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Flour Dusting (Light Slide!)",
		"friction_mult": 0.72,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": Color8(255, 248, 228),
		"stripe_color": Color8(245, 232, 206),
		"platform_color": BrandPalette.KITCHEN_COPPER,
		"platforms": [
			{"id": 0, "label": "Flour-Dusted Tiles", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Mixing Counter", "x1": 224.0, "x2": 1056.0, "y": 530.0, "one_way": true},
			{"id": 2, "label": "Left Cooling Rack", "x1": 64.0, "x2": 320.0, "y": 404.0, "one_way": true},
			{"id": 3, "label": "Cake Stand Tier", "x1": 496.0, "x2": 784.0, "y": 398.0, "one_way": true},
			{"id": 4, "label": "Right Cooling Rack", "x1": 960.0, "x2": 1216.0, "y": 404.0, "one_way": true},
			{"id": 5, "label": "Left Spice Shelf", "x1": 176.0, "x2": 496.0, "y": 274.0, "one_way": true},
			{"id": 6, "label": "Right Oven Hood", "x1": 784.0, "x2": 1104.0, "y": 274.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(140.0, 634.0), Vector2(360.0, 512.0)],
			SpeciesData.Species.CATS: [Vector2(1140.0, 634.0), Vector2(920.0, 512.0)],
			SpeciesData.Species.RABBITS: [Vector2(200.0, 386.0), Vector2(340.0, 256.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1080.0, 386.0), Vector2(940.0, 256.0)],
		},
		"human_spawn": Vector2(640.0, 512.0),
	}


static func _make_kitchen_dinner() -> Dictionary:
	return {
		"id": "kitchen_dinner",
		"zone_id": ZONE_KITCHEN,
		"zone_name": "Kitchen",
		"variant_name": "Dinner Party",
		"full_title": "KITCHEN: DINNER PARTY",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Wide Serving Lanes!",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": Color8(248, 236, 218),
		"stripe_color": Color8(236, 218, 198),
		"platform_color": Color8(148, 92, 68),
		"platforms": [
			{"id": 0, "label": "Kitchen Floor", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Serving Trolley", "x1": 80.0, "x2": 432.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Right Serving Trolley", "x1": 848.0, "x2": 1200.0, "y": 524.0, "one_way": true},
			{"id": 3, "label": "Long Carving Counter", "x1": 320.0, "x2": 960.0, "y": 402.0, "one_way": true},
			{"id": 4, "label": "Left Plate Cupboard", "x1": 64.0, "x2": 288.0, "y": 326.0, "one_way": true},
			{"id": 5, "label": "Right Wine Rack", "x1": 992.0, "x2": 1216.0, "y": 326.0, "one_way": true},
			{"id": 6, "label": "Grand Copper Rack", "x1": 368.0, "x2": 912.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(140.0, 634.0), Vector2(260.0, 506.0)],
			SpeciesData.Species.CATS: [Vector2(1140.0, 634.0), Vector2(1020.0, 506.0)],
			SpeciesData.Species.RABBITS: [Vector2(180.0, 308.0), Vector2(520.0, 248.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1100.0, 308.0), Vector2(760.0, 248.0)],
		},
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_kitchen_midnight() -> Dictionary:
	return {
		"id": "kitchen_midnight",
		"zone_id": ZONE_KITCHEN,
		"zone_name": "Kitchen",
		"variant_name": "Midnight Raid",
		"full_title": "KITCHEN: MIDNIGHT RAID",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Sneaky Midnight Traps!",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": true,
		"bg_color": BrandPalette.KITCHEN_MIDNIGHT_WALL,
		"stripe_color": Color8(46, 56, 88),
		"platform_color": Color8(118, 134, 162),
		"platforms": [
			{"id": 0, "label": "Moonlit Tiles", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Step Stool", "x1": 112.0, "x2": 336.0, "y": 532.0, "one_way": true},
			{"id": 2, "label": "Snack Counter", "x1": 448.0, "x2": 832.0, "y": 518.0, "one_way": true},
			{"id": 3, "label": "Trash Bin Ledge", "x1": 944.0, "x2": 1168.0, "y": 532.0, "one_way": true},
			{"id": 4, "label": "Pantry Shelf Left", "x1": 80.0, "x2": 400.0, "y": 396.0, "one_way": true},
			{"id": 5, "label": "Microwave Nook", "x1": 528.0, "x2": 752.0, "y": 388.0, "one_way": true},
			{"id": 6, "label": "Fridge Top Perch", "x1": 880.0, "x2": 1200.0, "y": 396.0, "one_way": true},
			{"id": 7, "label": "Cookie Jar Cabinet", "x1": 352.0, "x2": 928.0, "y": 264.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_patio_spring() -> Dictionary:
	return {
		"id": "patio_spring",
		"zone_id": ZONE_PATIO,
		"zone_name": "Patio",
		"variant_name": "Spring",
		"full_title": "PATIO: SPRING",
		"is_outdoor": true,
		"season": "spring",
		"modifier_label": "Spring Dew Hop (+10% Jump!)",
		"friction_mult": 1.0,
		"jump_mult": 1.10,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_SPRING_SKY,
		"stripe_color": BrandPalette.PATIO_STONE,
		"platform_color": BrandPalette.PATIO_DECK_WOOD,
		"platforms": [
			{"id": 0, "label": "Flagstone Patio", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Deck Step", "x1": 64.0, "x2": 352.0, "y": 528.0, "one_way": true},
			{"id": 2, "label": "Bistro Table", "x1": 480.0, "x2": 800.0, "y": 516.0, "one_way": true},
			{"id": 3, "label": "Right Deck Step", "x1": 928.0, "x2": 1216.0, "y": 528.0, "one_way": true},
			{"id": 4, "label": "Left Planter Stand", "x1": 144.0, "x2": 464.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Right Planter Stand", "x1": 816.0, "x2": 1136.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Vine Pergola Beam", "x1": 336.0, "x2": 944.0, "y": 264.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_patio_summer() -> Dictionary:
	return {
		"id": "patio_summer",
		"zone_id": ZONE_PATIO,
		"zone_name": "Patio",
		"variant_name": "Summer",
		"full_title": "PATIO: SUMMER",
		"is_outdoor": true,
		"season": "summer",
		"modifier_label": "BBQ Deck Sprint!",
		"friction_mult": 1.0,
		"jump_mult": 1.04,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_SUMMER_SKY,
		"stripe_color": BrandPalette.PATIO_DECK_WOOD,
		"platform_color": BrandPalette.PATIO_BRICK,
		"platforms": [
			{"id": 0, "label": "Sunlit Deck Planks", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "BBQ Grill Bar", "x1": 208.0, "x2": 608.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Cooler Bench", "x1": 672.0, "x2": 1072.0, "y": 524.0, "one_way": true},
			{"id": 3, "label": "Left Deck Chair", "x1": 64.0, "x2": 320.0, "y": 398.0, "one_way": true},
			{"id": 4, "label": "Patio Serving Table", "x1": 464.0, "x2": 816.0, "y": 394.0, "one_way": true},
			{"id": 5, "label": "Right Deck Chair", "x1": 960.0, "x2": 1216.0, "y": 398.0, "one_way": true},
			{"id": 6, "label": "Striped Umbrella Top", "x1": 368.0, "x2": 912.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_patio_autumn() -> Dictionary:
	return {
		"id": "patio_autumn",
		"zone_id": ZONE_PATIO,
		"zone_name": "Patio",
		"variant_name": "Autumn",
		"full_title": "PATIO: AUTUMN",
		"is_outdoor": true,
		"season": "autumn",
		"modifier_label": "Leaf Cover (Sneakier Traps!)",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": true,
		"bg_color": BrandPalette.GARDEN_AUTUMN_SKY,
		"stripe_color": BrandPalette.PATIO_STONE,
		"platform_color": Color8(168, 96, 56),
		"platforms": [
			{"id": 0, "label": "Leaf-Dusted Patio", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Firepit Bench", "x1": 96.0, "x2": 416.0, "y": 526.0, "one_way": true},
			{"id": 2, "label": "Right Firepit Bench", "x1": 864.0, "x2": 1184.0, "y": 526.0, "one_way": true},
			{"id": 3, "label": "Stacked Cushions", "x1": 432.0, "x2": 848.0, "y": 424.0, "one_way": true},
			{"id": 4, "label": "Left Lantern Rail", "x1": 80.0, "x2": 368.0, "y": 344.0, "one_way": true},
			{"id": 5, "label": "Right Lantern Rail", "x1": 912.0, "x2": 1200.0, "y": 344.0, "one_way": true},
			{"id": 6, "label": "Autumn String-Light Beam", "x1": 336.0, "x2": 944.0, "y": 274.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(150.0, 634.0), Vector2(260.0, 508.0)],
			SpeciesData.Species.CATS: [Vector2(1130.0, 634.0), Vector2(1020.0, 508.0)],
			SpeciesData.Species.RABBITS: [Vector2(200.0, 326.0), Vector2(520.0, 256.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1080.0, 326.0), Vector2(760.0, 256.0)],
		},
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_patio_winter() -> Dictionary:
	return {
		"id": "patio_winter",
		"zone_id": ZONE_PATIO,
		"zone_name": "Patio",
		"variant_name": "Winter",
		"full_title": "PATIO: WINTER",
		"is_outdoor": true,
		"season": "winter",
		"modifier_label": "Frosted Deck (Icy Slide!)",
		"friction_mult": 0.36,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_WINTER_SKY,
		"stripe_color": BrandPalette.GARDEN_WINTER_SNOW,
		"platform_color": Color8(170, 206, 232),
		"platforms": [
			{"id": 0, "label": "Frosted Deck Planks", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Snow-Capped Grill", "x1": 80.0, "x2": 368.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Frozen Hot-Cocoa Table", "x1": 480.0, "x2": 800.0, "y": 524.0, "one_way": true},
			{"id": 3, "label": "Snow-Capped Chest", "x1": 912.0, "x2": 1200.0, "y": 524.0, "one_way": true},
			{"id": 4, "label": "Left Frosted Rail", "x1": 176.0, "x2": 528.0, "y": 394.0, "one_way": true},
			{"id": 5, "label": "Right Frosted Rail", "x1": 752.0, "x2": 1104.0, "y": 394.0, "one_way": true},
			{"id": 6, "label": "Icicle Awning", "x1": 384.0, "x2": 896.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}

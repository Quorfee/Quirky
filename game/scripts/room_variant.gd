class_name RoomVariantCatalog
extends RefCounted
## Data-driven catalog of reusable Core Zones x 4 Variants (ADR-0002).
## Indoor core rooms are rearranged 4 times by the humans; outdoor garden zones
## cycle across 4 seasons (Spring, Summer, Autumn, Winter).
## Complete ADR-0002 roster: 8 core zones x 4 variants = 32 playable levels
## (4 indoor rooms x 4 human rearrangements + 4 outdoor garden zones x 4 seasons).

const ZONE_LIVING_ROOM := "living_room"
const ZONE_KITCHEN := "kitchen"
const ZONE_BEDROOM := "bedroom"
const ZONE_ATTIC_LAUNDRY := "attic_laundry"
const ZONE_GARDEN_LAWN := "garden_lawn"
const ZONE_PATIO := "patio"
const ZONE_VEG_PATCH := "veg_patch"
const ZONE_GARDEN_SHED := "garden_shed"

const DEFAULT_VARIANT_ID := "living_room_everyday"


static func get_all_variants() -> Array[Dictionary]:
	return [
		# --- Indoor Core Zone 1: The Living Room (x 4 Human Rearrangements) ---
		_make_living_room_everyday(),
		_make_living_room_party(),
		_make_living_room_moving(),
		_make_living_room_holiday(),
		# --- Indoor Core Zone 2: The Kitchen (x 4 Human Rearrangements) ---
		_make_kitchen_breakfast(),
		_make_kitchen_baking(),
		_make_kitchen_dinner(),
		_make_kitchen_midnight(),
		# --- Indoor Core Zone 3: The Bedroom (x 4 Human Rearrangements) ---
		_make_bedroom_tidy(),
		_make_bedroom_laundry(),
		_make_bedroom_fort(),
		_make_bedroom_redecorate(),
		# --- Indoor Core Zone 4: Attic & Laundry (x 4 Human Rearrangements) ---
		_make_attic_washday(),
		_make_attic_storage(),
		_make_attic_hobby(),
		_make_attic_clearout(),
		# --- Outdoor Core Zone 5: The Garden Lawn (x 4 Seasons) ---
		_make_garden_lawn_spring(),
		_make_garden_lawn_summer(),
		_make_garden_lawn_autumn(),
		_make_garden_lawn_winter(),
		# --- Outdoor Core Zone 6: The Patio (x 4 Seasons) ---
		_make_patio_spring(),
		_make_patio_summer(),
		_make_patio_autumn(),
		_make_patio_winter(),
		# --- Outdoor Core Zone 7: The Vegetable Patch (x 4 Seasons) ---
		_make_veg_patch_spring(),
		_make_veg_patch_summer(),
		_make_veg_patch_autumn(),
		_make_veg_patch_winter(),
		# --- Outdoor Core Zone 8: The Garden Shed (x 4 Seasons) ---
		_make_garden_shed_spring(),
		_make_garden_shed_summer(),
		_make_garden_shed_autumn(),
		_make_garden_shed_winter(),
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
			"zone_id": ZONE_BEDROOM,
			"zone_name": "Bedroom",
			"category": "4 Indoor",
			"is_outdoor": false,
		},
		{
			"zone_id": ZONE_ATTIC_LAUNDRY,
			"zone_name": "Attic & Laundry",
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
		{
			"zone_id": ZONE_VEG_PATCH,
			"zone_name": "Veg Patch",
			"category": "4 Seasons",
			"is_outdoor": true,
		},
		{
			"zone_id": ZONE_GARDEN_SHED,
			"zone_name": "Garden Shed",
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


static func _make_bedroom_tidy() -> Dictionary:
	return {
		"id": "bedroom_tidy",
		"zone_id": ZONE_BEDROOM,
		"zone_name": "Bedroom",
		"variant_name": "Tidy Morning",
		"full_title": "BEDROOM: TIDY MORNING",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Bouncy Mattress (+10% Jump!)",
		"friction_mult": 1.0,
		"jump_mult": 1.10,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.BEDROOM_SOFT_CREAM,
		"stripe_color": Color8(246, 228, 218),
		"platform_color": BrandPalette.BEDROOM_QUILT_BLUE,
		"platforms": [
			{"id": 0, "label": "Bedroom Carpet", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Nightstand", "x1": 80.0, "x2": 320.0, "y": 526.0, "one_way": true},
			{"id": 2, "label": "Bouncy Queen Mattress", "x1": 400.0, "x2": 880.0, "y": 518.0, "one_way": true},
			{"id": 3, "label": "Right Nightstand", "x1": 960.0, "x2": 1200.0, "y": 526.0, "one_way": true},
			{"id": 4, "label": "Dresser Top", "x1": 112.0, "x2": 432.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Vanity Desk", "x1": 848.0, "x2": 1168.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Wardrobe Crown", "x1": 368.0, "x2": 912.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_bedroom_laundry() -> Dictionary:
	return {
		"id": "bedroom_laundry",
		"zone_id": ZONE_BEDROOM,
		"zone_name": "Bedroom",
		"variant_name": "Laundry Mountain",
		"full_title": "BEDROOM: LAUNDRY MOUNTAIN",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Soft Sock Cover (Sneakier Traps!)",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": true,
		"bg_color": Color8(252, 236, 228),
		"stripe_color": Color8(242, 222, 212),
		"platform_color": Color8(168, 128, 184),
		"platforms": [
			{"id": 0, "label": "Sock-Strewn Rug", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Hamper Pile", "x1": 96.0, "x2": 416.0, "y": 528.0, "one_way": true},
			{"id": 2, "label": "Right Hamper Pile", "x1": 864.0, "x2": 1184.0, "y": 528.0, "one_way": true},
			{"id": 3, "label": "Blanket Mound", "x1": 432.0, "x2": 848.0, "y": 424.0, "one_way": true},
			{"id": 4, "label": "Closet Shelf Left", "x1": 64.0, "x2": 352.0, "y": 334.0, "one_way": true},
			{"id": 5, "label": "Closet Shelf Right", "x1": 928.0, "x2": 1216.0, "y": 334.0, "one_way": true},
			{"id": 6, "label": "Top Sweater Rack", "x1": 384.0, "x2": 896.0, "y": 264.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(140.0, 634.0), Vector2(260.0, 510.0)],
			SpeciesData.Species.CATS: [Vector2(1140.0, 634.0), Vector2(1020.0, 510.0)],
			SpeciesData.Species.RABBITS: [Vector2(200.0, 316.0), Vector2(520.0, 246.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1080.0, 316.0), Vector2(760.0, 246.0)],
		},
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_bedroom_fort() -> Dictionary:
	return {
		"id": "bedroom_fort",
		"zone_id": ZONE_BEDROOM,
		"zone_name": "Bedroom",
		"variant_name": "Pillow Fort",
		"full_title": "BEDROOM: PILLOW FORT",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Super Pillow Bounce (+12% Jump!)",
		"friction_mult": 1.0,
		"jump_mult": 1.12,
		"trap_stealth_bonus": false,
		"bg_color": Color8(248, 236, 246),
		"stripe_color": Color8(236, 220, 238),
		"platform_color": Color8(224, 146, 164),
		"platforms": [
			{"id": 0, "label": "Quilt Floor", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Fort Cushion Bridge", "x1": 240.0, "x2": 1040.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Left Bunk Step", "x1": 64.0, "x2": 288.0, "y": 398.0, "one_way": true},
			{"id": 3, "label": "Blanket Canopy", "x1": 448.0, "x2": 832.0, "y": 394.0, "one_way": true},
			{"id": 4, "label": "Right Bunk Step", "x1": 992.0, "x2": 1216.0, "y": 398.0, "one_way": true},
			{"id": 5, "label": "Curtain Rod Left", "x1": 160.0, "x2": 496.0, "y": 266.0, "one_way": true},
			{"id": 6, "label": "Curtain Rod Right", "x1": 784.0, "x2": 1120.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(140.0, 634.0), Vector2(360.0, 506.0)],
			SpeciesData.Species.CATS: [Vector2(1140.0, 634.0), Vector2(920.0, 506.0)],
			SpeciesData.Species.RABBITS: [Vector2(180.0, 380.0), Vector2(340.0, 248.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1100.0, 380.0), Vector2(940.0, 248.0)],
		},
		"human_spawn": Vector2(640.0, 506.0),
	}


static func _make_bedroom_redecorate() -> Dictionary:
	return {
		"id": "bedroom_redecorate",
		"zone_id": ZONE_BEDROOM,
		"zone_name": "Bedroom",
		"variant_name": "Redecorating Day",
		"full_title": "BEDROOM: REDECORATING DAY",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Fresh Layout Scramble!",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": Color8(255, 246, 224),
		"stripe_color": Color8(244, 232, 206),
		"platform_color": Color8(168, 124, 88),
		"platforms": [
			{"id": 0, "label": "Painter's Sheet", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Shifted Bed Frame", "x1": 80.0, "x2": 480.0, "y": 528.0, "one_way": true},
			{"id": 2, "label": "Paint Ladder Plank", "x1": 560.0, "x2": 848.0, "y": 482.0, "one_way": true},
			{"id": 3, "label": "Right Dresser Box", "x1": 928.0, "x2": 1200.0, "y": 528.0, "one_way": true},
			{"id": 4, "label": "Left Mirror Crate", "x1": 144.0, "x2": 464.0, "y": 388.0, "one_way": true},
			{"id": 5, "label": "Right Wardrobe Top", "x1": 816.0, "x2": 1136.0, "y": 388.0, "one_way": true},
			{"id": 6, "label": "High Cornice Beam", "x1": 384.0, "x2": 896.0, "y": 262.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_attic_washday() -> Dictionary:
	return {
		"id": "attic_washday",
		"zone_id": ZONE_ATTIC_LAUNDRY,
		"zone_name": "Attic & Laundry",
		"variant_name": "Wash Day",
		"full_title": "ATTIC & LAUNDRY: WASH DAY",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Soapy Suds (Light Slide!)",
		"friction_mult": 0.72,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.ATTIC_WALL,
		"stripe_color": Color8(230, 218, 198),
		"platform_color": Color8(146, 174, 196),
		"platforms": [
			{"id": 0, "label": "Laundry Floor", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Washer & Dryer Top", "x1": 80.0, "x2": 400.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Ironing Board", "x1": 480.0, "x2": 800.0, "y": 518.0, "one_way": true},
			{"id": 3, "label": "Folding Table", "x1": 880.0, "x2": 1200.0, "y": 524.0, "one_way": true},
			{"id": 4, "label": "Left Drying Rack", "x1": 160.0, "x2": 480.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Right Detergent Shelf", "x1": 800.0, "x2": 1120.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Clothesline Rafter", "x1": 352.0, "x2": 928.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_attic_storage() -> Dictionary:
	return {
		"id": "attic_storage",
		"zone_id": ZONE_ATTIC_LAUNDRY,
		"zone_name": "Attic & Laundry",
		"variant_name": "Storage Maze",
		"full_title": "ATTIC & LAUNDRY: STORAGE MAZE",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Dusty Alcoves (Sneakier Traps!)",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": true,
		"bg_color": Color8(232, 220, 200),
		"stripe_color": Color8(218, 204, 182),
		"platform_color": BrandPalette.ATTIC_WARM_TIMBER,
		"platforms": [
			{"id": 0, "label": "Attic Floorboards", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Steamer Trunk", "x1": 96.0, "x2": 368.0, "y": 532.0, "one_way": true},
			{"id": 2, "label": "Photo Crates", "x1": 432.0, "x2": 624.0, "y": 462.0, "one_way": true},
			{"id": 3, "label": "Holiday Bins", "x1": 656.0, "x2": 848.0, "y": 462.0, "one_way": true},
			{"id": 4, "label": "Cedar Chest", "x1": 912.0, "x2": 1184.0, "y": 532.0, "one_way": true},
			{"id": 5, "label": "Left Eave Shelf", "x1": 112.0, "x2": 432.0, "y": 338.0, "one_way": true},
			{"id": 6, "label": "Right Eave Shelf", "x1": 848.0, "x2": 1168.0, "y": 338.0, "one_way": true},
			{"id": 7, "label": "Ridge Beam Catwalk", "x1": 416.0, "x2": 864.0, "y": 252.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(150.0, 634.0), Vector2(510.0, 444.0)],
			SpeciesData.Species.CATS: [Vector2(1130.0, 634.0), Vector2(770.0, 444.0)],
			SpeciesData.Species.RABBITS: [Vector2(220.0, 320.0), Vector2(540.0, 234.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1060.0, 320.0), Vector2(740.0, 234.0)],
		},
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_attic_hobby() -> Dictionary:
	return {
		"id": "attic_hobby",
		"zone_id": ZONE_ATTIC_LAUNDRY,
		"zone_name": "Attic & Laundry",
		"variant_name": "Craft & Hobby",
		"full_title": "ATTIC & LAUNDRY: CRAFT & HOBBY",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Tight Workshop Jumps!",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": Color8(246, 238, 220),
		"stripe_color": Color8(234, 224, 202),
		"platform_color": Color8(176, 128, 86),
		"platforms": [
			{"id": 0, "label": "Sawdust Floor", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Sewing Table", "x1": 112.0, "x2": 464.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Model Train Bench", "x1": 816.0, "x2": 1168.0, "y": 524.0, "one_way": true},
			{"id": 3, "label": "Center Pegboard Ledge", "x1": 368.0, "x2": 912.0, "y": 400.0, "one_way": true},
			{"id": 4, "label": "Left Yarn Cubby", "x1": 64.0, "x2": 320.0, "y": 326.0, "one_way": true},
			{"id": 5, "label": "Right Paint Rack", "x1": 960.0, "x2": 1216.0, "y": 326.0, "one_way": true},
			{"id": 6, "label": "Upper Beam Shelf", "x1": 400.0, "x2": 880.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(150.0, 634.0), Vector2(280.0, 506.0)],
			SpeciesData.Species.CATS: [Vector2(1130.0, 634.0), Vector2(1000.0, 506.0)],
			SpeciesData.Species.RABBITS: [Vector2(180.0, 308.0), Vector2(520.0, 248.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1100.0, 308.0), Vector2(760.0, 248.0)],
		},
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_attic_clearout() -> Dictionary:
	return {
		"id": "attic_clearout",
		"zone_id": ZONE_ATTIC_LAUNDRY,
		"zone_name": "Attic & Laundry",
		"variant_name": "Clearout Day",
		"full_title": "ATTIC & LAUNDRY: CLEAROUT DAY",
		"is_outdoor": false,
		"season": "",
		"modifier_label": "Clearout Sprint (+5% Jump!)",
		"friction_mult": 1.0,
		"jump_mult": 1.05,
		"trap_stealth_bonus": false,
		"bg_color": Color8(248, 240, 226),
		"stripe_color": Color8(236, 226, 210),
		"platform_color": Color8(184, 138, 92),
		"platforms": [
			{"id": 0, "label": "Cleared Floorboards", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Long Bargain Table", "x1": 224.0, "x2": 1056.0, "y": 526.0, "one_way": true},
			{"id": 2, "label": "Left Donation Stack", "x1": 80.0, "x2": 368.0, "y": 398.0, "one_way": true},
			{"id": 3, "label": "Vintage Lamp Crate", "x1": 512.0, "x2": 768.0, "y": 392.0, "one_way": true},
			{"id": 4, "label": "Right Donation Stack", "x1": 912.0, "x2": 1200.0, "y": 398.0, "one_way": true},
			{"id": 5, "label": "High Loft Ledge", "x1": 320.0, "x2": 960.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(140.0, 634.0), Vector2(360.0, 508.0)],
			SpeciesData.Species.CATS: [Vector2(1140.0, 634.0), Vector2(920.0, 508.0)],
			SpeciesData.Species.RABBITS: [Vector2(220.0, 380.0), Vector2(520.0, 248.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1060.0, 380.0), Vector2(760.0, 248.0)],
		},
		"human_spawn": Vector2(640.0, 508.0),
	}


static func _make_veg_patch_spring() -> Dictionary:
	return {
		"id": "veg_patch_spring",
		"zone_id": ZONE_VEG_PATCH,
		"zone_name": "Veg Patch",
		"variant_name": "Spring",
		"full_title": "VEG PATCH: SPRING",
		"is_outdoor": true,
		"season": "spring",
		"modifier_label": "Spring Sprout (+10% Jump!)",
		"friction_mult": 1.0,
		"jump_mult": 1.10,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_SPRING_SKY,
		"stripe_color": BrandPalette.VEG_SOIL_BROWN,
		"platform_color": BrandPalette.GARDEN_FENCE_WOOD,
		"platforms": [
			{"id": 0, "label": "Carrot Furrows", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Raised Bed", "x1": 80.0, "x2": 400.0, "y": 526.0, "one_way": true},
			{"id": 2, "label": "Seedling Cold Frame", "x1": 480.0, "x2": 800.0, "y": 520.0, "one_way": true},
			{"id": 3, "label": "Right Raised Bed", "x1": 880.0, "x2": 1200.0, "y": 526.0, "one_way": true},
			{"id": 4, "label": "Left Bean Pole", "x1": 160.0, "x2": 480.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Right Bean Pole", "x1": 800.0, "x2": 1120.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Pea Trellis Arch", "x1": 368.0, "x2": 912.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_veg_patch_summer() -> Dictionary:
	return {
		"id": "veg_patch_summer",
		"zone_id": ZONE_VEG_PATCH,
		"zone_name": "Veg Patch",
		"variant_name": "Summer",
		"full_title": "VEG PATCH: SUMMER",
		"is_outdoor": true,
		"season": "summer",
		"modifier_label": "Sun-Ripened Sprint (+5% Jump!)",
		"friction_mult": 1.0,
		"jump_mult": 1.05,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_SUMMER_SKY,
		"stripe_color": BrandPalette.VEG_SOIL_BROWN,
		"platform_color": Color8(186, 134, 76),
		"platforms": [
			{"id": 0, "label": "Mulched Garden Path", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Left Tomato Cage", "x1": 96.0, "x2": 432.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Right Tomato Cage", "x1": 848.0, "x2": 1184.0, "y": 524.0, "one_way": true},
			{"id": 3, "label": "Compost Bin Deck", "x1": 400.0, "x2": 880.0, "y": 414.0, "one_way": true},
			{"id": 4, "label": "Watering Barrel", "x1": 80.0, "x2": 320.0, "y": 344.0, "one_way": true},
			{"id": 5, "label": "Herb Planter", "x1": 960.0, "x2": 1200.0, "y": 344.0, "one_way": true},
			{"id": 6, "label": "Mini Greenhouse Roof", "x1": 336.0, "x2": 944.0, "y": 274.0, "one_way": true},
		],
		"spawn_points": {
			SpeciesData.Species.DOGS: [Vector2(140.0, 634.0), Vector2(260.0, 506.0)],
			SpeciesData.Species.CATS: [Vector2(1140.0, 634.0), Vector2(1020.0, 506.0)],
			SpeciesData.Species.RABBITS: [Vector2(200.0, 326.0), Vector2(520.0, 256.0)],
			SpeciesData.Species.GUINEA_PIGS: [Vector2(1080.0, 326.0), Vector2(760.0, 256.0)],
		},
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_veg_patch_autumn() -> Dictionary:
	return {
		"id": "veg_patch_autumn",
		"zone_id": ZONE_VEG_PATCH,
		"zone_name": "Veg Patch",
		"variant_name": "Autumn",
		"full_title": "VEG PATCH: AUTUMN",
		"is_outdoor": true,
		"season": "autumn",
		"modifier_label": "Harvest Leaves (Sneakier Traps!)",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": true,
		"bg_color": BrandPalette.GARDEN_AUTUMN_SKY,
		"stripe_color": BrandPalette.GARDEN_AUTUMN_EARTH,
		"platform_color": Color8(178, 102, 52),
		"platforms": [
			{"id": 0, "label": "Pumpkin Patch Soil", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Harvest Crate Left", "x1": 112.0, "x2": 416.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Giant Prize Pumpkin", "x1": 496.0, "x2": 784.0, "y": 516.0, "one_way": true},
			{"id": 3, "label": "Harvest Crate Right", "x1": 864.0, "x2": 1168.0, "y": 524.0, "one_way": true},
			{"id": 4, "label": "Left Squash Frame", "x1": 80.0, "x2": 432.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Right Squash Frame", "x1": 848.0, "x2": 1200.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Scarecrow Crossbar", "x1": 352.0, "x2": 928.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_veg_patch_winter() -> Dictionary:
	return {
		"id": "veg_patch_winter",
		"zone_id": ZONE_VEG_PATCH,
		"zone_name": "Veg Patch",
		"variant_name": "Winter",
		"full_title": "VEG PATCH: WINTER",
		"is_outdoor": true,
		"season": "winter",
		"modifier_label": "Frozen Furrows (Icy Slide!)",
		"friction_mult": 0.36,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_WINTER_SKY,
		"stripe_color": BrandPalette.GARDEN_WINTER_SNOW,
		"platform_color": Color8(174, 210, 236),
		"platforms": [
			{"id": 0, "label": "Frosted Furrows", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Snow-Topped Bed Left", "x1": 80.0, "x2": 368.0, "y": 526.0, "one_way": true},
			{"id": 2, "label": "Glass Cloche Dome", "x1": 464.0, "x2": 816.0, "y": 520.0, "one_way": true},
			{"id": 3, "label": "Snow-Topped Bed Right", "x1": 912.0, "x2": 1200.0, "y": 526.0, "one_way": true},
			{"id": 4, "label": "Left Frost Frame", "x1": 192.0, "x2": 544.0, "y": 394.0, "one_way": true},
			{"id": 5, "label": "Right Frost Frame", "x1": 736.0, "x2": 1088.0, "y": 394.0, "one_way": true},
			{"id": 6, "label": "Icicle Trellis", "x1": 368.0, "x2": 912.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_garden_shed_spring() -> Dictionary:
	return {
		"id": "garden_shed_spring",
		"zone_id": ZONE_GARDEN_SHED,
		"zone_name": "Garden Shed",
		"variant_name": "Spring",
		"full_title": "GARDEN SHED: SPRING",
		"is_outdoor": true,
		"season": "spring",
		"modifier_label": "Spring Lawn Bounce (+10% Jump!)",
		"friction_mult": 1.0,
		"jump_mult": 1.10,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_SPRING_SKY,
		"stripe_color": BrandPalette.GARDEN_LAWN_EARTH,
		"platform_color": BrandPalette.SHED_CLAPBOARD,
		"platforms": [
			{"id": 0, "label": "Shed Gravel Path", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Potting Bench", "x1": 96.0, "x2": 432.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Seed Tray Stand", "x1": 512.0, "x2": 768.0, "y": 524.0, "one_way": true},
			{"id": 3, "label": "Flowerpot Shelf", "x1": 848.0, "x2": 1184.0, "y": 524.0, "one_way": true},
			{"id": 4, "label": "Left Tool Rack", "x1": 160.0, "x2": 496.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Right Watering Ledge", "x1": 784.0, "x2": 1120.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Shed Roof Eaves", "x1": 336.0, "x2": 944.0, "y": 264.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_garden_shed_summer() -> Dictionary:
	return {
		"id": "garden_shed_summer",
		"zone_id": ZONE_GARDEN_SHED,
		"zone_name": "Garden Shed",
		"variant_name": "Summer",
		"full_title": "GARDEN SHED: SUMMER",
		"is_outdoor": true,
		"season": "summer",
		"modifier_label": "Shed Roof Sprint (+5% Jump!)",
		"friction_mult": 1.0,
		"jump_mult": 1.05,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_SUMMER_SKY,
		"stripe_color": BrandPalette.GARDEN_LAWN_EARTH,
		"platform_color": Color8(186, 134, 86),
		"platforms": [
			{"id": 0, "label": "Mowed Shed Apron", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Lawnmower Deck", "x1": 176.0, "x2": 592.0, "y": 526.0, "one_way": true},
			{"id": 2, "label": "Hose Reel Box", "x1": 688.0, "x2": 1104.0, "y": 526.0, "one_way": true},
			{"id": 3, "label": "Left Paint-Tin Bench", "x1": 64.0, "x2": 320.0, "y": 398.0, "one_way": true},
			{"id": 4, "label": "Center Tool Chest", "x1": 448.0, "x2": 832.0, "y": 394.0, "one_way": true},
			{"id": 5, "label": "Right Bike Rack", "x1": 960.0, "x2": 1216.0, "y": 398.0, "one_way": true},
			{"id": 6, "label": "Sun-Warmed Roof Ridge", "x1": 368.0, "x2": 912.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_garden_shed_autumn() -> Dictionary:
	return {
		"id": "garden_shed_autumn",
		"zone_id": ZONE_GARDEN_SHED,
		"zone_name": "Garden Shed",
		"variant_name": "Autumn",
		"full_title": "GARDEN SHED: AUTUMN",
		"is_outdoor": true,
		"season": "autumn",
		"modifier_label": "Leaf Drift Cover (Sneakier Traps!)",
		"friction_mult": 1.0,
		"jump_mult": 1.0,
		"trap_stealth_bonus": true,
		"bg_color": BrandPalette.GARDEN_AUTUMN_SKY,
		"stripe_color": BrandPalette.GARDEN_AUTUMN_EARTH,
		"platform_color": Color8(162, 98, 56),
		"platforms": [
			{"id": 0, "label": "Leaf-Piled Path", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Rake & Shovel Bin", "x1": 80.0, "x2": 384.0, "y": 526.0, "one_way": true},
			{"id": 2, "label": "Leaf-Blower Crate", "x1": 480.0, "x2": 800.0, "y": 526.0, "one_way": true},
			{"id": 3, "label": "Apple Cider Barrel", "x1": 896.0, "x2": 1200.0, "y": 526.0, "one_way": true},
			{"id": 4, "label": "Left Firewood Loft", "x1": 128.0, "x2": 464.0, "y": 392.0, "one_way": true},
			{"id": 5, "label": "Right Kindling Shelf", "x1": 816.0, "x2": 1152.0, "y": 392.0, "one_way": true},
			{"id": 6, "label": "Autumn Gutter Eaves", "x1": 352.0, "x2": 928.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}


static func _make_garden_shed_winter() -> Dictionary:
	return {
		"id": "garden_shed_winter",
		"zone_id": ZONE_GARDEN_SHED,
		"zone_name": "Garden Shed",
		"variant_name": "Winter",
		"full_title": "GARDEN SHED: WINTER",
		"is_outdoor": true,
		"season": "winter",
		"modifier_label": "Icicle Roof (Icy Slide!)",
		"friction_mult": 0.36,
		"jump_mult": 1.0,
		"trap_stealth_bonus": false,
		"bg_color": BrandPalette.GARDEN_WINTER_SKY,
		"stripe_color": BrandPalette.GARDEN_WINTER_SNOW,
		"platform_color": Color8(168, 204, 232),
		"platforms": [
			{"id": 0, "label": "Snow-Packed Shed Yard", "x1": 40.0, "x2": 1240.0, "y": 650.0, "one_way": false},
			{"id": 1, "label": "Salt-Bag Bench", "x1": 96.0, "x2": 400.0, "y": 524.0, "one_way": true},
			{"id": 2, "label": "Snow-Shovel Crate", "x1": 496.0, "x2": 784.0, "y": 518.0, "one_way": true},
			{"id": 3, "label": "Sled Storage Rack", "x1": 880.0, "x2": 1184.0, "y": 524.0, "one_way": true},
			{"id": 4, "label": "Left Frosted Ledge", "x1": 176.0, "x2": 528.0, "y": 394.0, "one_way": true},
			{"id": 5, "label": "Right Frosted Ledge", "x1": 752.0, "x2": 1104.0, "y": 394.0, "one_way": true},
			{"id": 6, "label": "Icicle Shed Roof", "x1": 352.0, "x2": 928.0, "y": 266.0, "one_way": true},
		],
		"spawn_points": _default_spawns(),
		"human_spawn": Vector2(640.0, 646.0),
	}

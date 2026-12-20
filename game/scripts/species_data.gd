class_name SpeciesData
extends RefCounted
## Canonical roster of the 4 cooperative pet species pairs (8 main characters).
## Each species pair cooperates internally and competes against all other species
## for human privileges and total house and garden dominance.

enum Species {
	NONE = -1,
	DOGS = 0,
	CATS = 1,
	RABBITS = 2,
	GUINEA_PIGS = 3,
}

const ALL_SPECIES: Array[int] = [
	Species.DOGS,
	Species.CATS,
	Species.RABBITS,
	Species.GUINEA_PIGS,
]

static func get_species_info(species: int) -> Dictionary:
	match species:
		Species.DOGS:
			return {
				"id": Species.DOGS,
				"name": "Dogs",
				"pair_names": ["Biscuit", "Barnaby"],
				"color": BrandPalette.DOGS_AMBER,
				"trap_name": "Squeaky Bone Pit",
				"trap_effect": "stun",
				"trap_wipe_radius": 64.0,
				"trap_stun_duration": 2.1,
				"trap_callout": "SQUEAK! BONK!",
				"motif": "paw",
			}
		Species.CATS:
			return {
				"id": Species.CATS,
				"name": "Cats",
				"pair_names": ["Mittens", "Whiskers"],
				"color": BrandPalette.CATS_PURPLE,
				"trap_name": "Yarn Tripwire",
				"trap_effect": "wipe",
				"trap_wipe_radius": 135.0,
				"trap_stun_duration": 1.4,
				"trap_callout": "TANGLED!",
				"motif": "claw",
			}
		Species.RABBITS:
			return {
				"id": Species.RABBITS,
				"name": "Rabbits",
				"pair_names": ["Clover", "Thumper"],
				"color": BrandPalette.RABBITS_GREEN,
				"trap_name": "Spring Burrow",
				"trap_effect": "stun",
				"trap_wipe_radius": 78.0,
				"trap_stun_duration": 2.0,
				"trap_callout": "BOING!!",
				"motif": "chevron",
			}
		Species.GUINEA_PIGS:
			return {
				"id": Species.GUINEA_PIGS,
				"name": "Guinea Pigs",
				"pair_names": ["Pip", "Nugget"],
				"color": BrandPalette.GUINEA_PIGS_PINK,
				"trap_name": "Rolling Hay-Ball",
				"trap_effect": "wipe",
				"trap_wipe_radius": 140.0,
				"trap_stun_duration": 1.5,
				"trap_callout": "WHEEK! ROLL!",
				"motif": "dots",
			}
		_:
			return {
				"id": Species.NONE,
				"name": "Neutral",
				"pair_names": [],
				"color": BrandPalette.NEUTRAL_TILE_FILL,
				"trap_name": "",
				"trap_effect": "",
				"trap_wipe_radius": 0.0,
				"trap_stun_duration": 0.0,
				"trap_callout": "",
				"motif": "none",
			}

static func get_color(species: int) -> Color:
	return get_species_info(species)["color"]

static func get_species_name(species: int) -> String:
	return get_species_info(species)["name"]

static func get_character_name(species: int, pair_index: int) -> String:
	var names: Array = get_species_info(species)["pair_names"]
	if pair_index >= 0 and pair_index < names.size():
		return names[pair_index]
	return get_species_name(species)

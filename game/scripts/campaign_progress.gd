class_name CampaignProgress
extends RefCounted
## Persistent House & Garden Dominance campaign tracker across all 32 playable levels
## (8 core zones x 4 variants). Records which cooperative species pair conquered each
## level, tracks zone dominance and Human Privileges earned, and saves to JSON.

const DEFAULT_SAVE_PATH := "user://quirky_campaign.json"

var save_path: String = DEFAULT_SAVE_PATH
var level_winners: Dictionary = {}            # variant_id (String) -> SpeciesData.Species (int)
var total_privileges_earned: Dictionary = {}  # species (int) -> int
var total_humans_tripped: int = 0


func _init(p_save_path: String = DEFAULT_SAVE_PATH) -> void:
	save_path = p_save_path
	_init_empty_state()


func _init_empty_state() -> void:
	level_winners.clear()
	total_privileges_earned.clear()
	for sp in SpeciesData.ALL_SPECIES:
		total_privileges_earned[sp] = 0
	total_humans_tripped = 0


func record_round_result(summary: Dictionary, auto_save: bool = true) -> void:
	var vid: String = String(summary.get("variant_id", ""))
	var winner: int = int(summary.get("winner_species", SpeciesData.Species.NONE))
	if vid != "" and winner != SpeciesData.Species.NONE:
		level_winners[vid] = winner

	var round_stars: Dictionary = summary.get("privilege_stars", {})
	for sp in SpeciesData.ALL_SPECIES:
		total_privileges_earned[sp] = int(total_privileges_earned.get(sp, 0)) + int(round_stars.get(sp, 0))

	total_humans_tripped += int(summary.get("humans_tripped", 0))
	if auto_save:
		save_to_disk()


func get_level_owner(variant_id: String) -> int:
	return int(level_winners.get(variant_id, SpeciesData.Species.NONE))


func get_species_level_count(species: int) -> int:
	var count := 0
	for vid in level_winners.keys():
		if int(level_winners[vid]) == species:
			count += 1
	return count


func get_total_conquered_levels() -> int:
	return level_winners.size()


func get_zone_species_counts(zone_id: String) -> Dictionary:
	var counts: Dictionary = {}
	for sp in SpeciesData.ALL_SPECIES:
		counts[sp] = 0
	for v in RoomVariantCatalog.get_variants_for_zone(zone_id):
		var owner := get_level_owner(String(v["id"]))
		if owner != SpeciesData.Species.NONE and counts.has(owner):
			counts[owner] = int(counts[owner]) + 1
	return counts


func get_zone_owner(zone_id: String) -> int:
	# A species pair dominates a Core Zone when it holds >= 2 of its 4 variants
	# and strictly leads all other species pairs in that zone.
	var counts := get_zone_species_counts(zone_id)
	var best_sp: int = SpeciesData.Species.NONE
	var best_count := 0
	var tied := false
	for sp in SpeciesData.ALL_SPECIES:
		var c: int = int(counts.get(sp, 0))
		if c > best_count:
			best_count = c
			best_sp = sp
			tied = false
		elif c == best_count and c > 0:
			tied = true
	if best_count >= 2 and not tied:
		return best_sp
	return SpeciesData.Species.NONE


func get_species_zone_count(species: int) -> int:
	var dominated := 0
	for z in RoomVariantCatalog.get_zones():
		if get_zone_owner(String(z["zone_id"])) == species:
			dominated += 1
	return dominated


func get_leading_campaign_species() -> int:
	var best_sp: int = SpeciesData.Species.NONE
	var best_levels := 0
	for sp in SpeciesData.ALL_SPECIES:
		var c := get_species_level_count(sp)
		if c > best_levels:
			best_levels = c
			best_sp = sp
	return best_sp


func has_total_house_and_garden_dominance(species: int) -> bool:
	var total_levels := RoomVariantCatalog.get_all_variants().size()
	return total_levels > 0 and get_species_level_count(species) >= total_levels


func reset_progress(auto_save: bool = true) -> void:
	_init_empty_state()
	if auto_save:
		save_to_disk()


func save_to_disk() -> bool:
	var serialized_priv: Dictionary = {}
	for sp in SpeciesData.ALL_SPECIES:
		serialized_priv[str(sp)] = int(total_privileges_earned.get(sp, 0))
	var payload := {
		"version": 1,
		"level_winners": level_winners,
		"total_privileges_earned": serialized_priv,
		"total_humans_tripped": total_humans_tripped,
	}
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(payload, "  "))
	file.close()
	return true


func load_from_disk() -> bool:
	_init_empty_state()
	if not FileAccess.file_exists(save_path):
		return false
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return false
	var raw := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		return false

	var winners: Variant = parsed.get("level_winners", {})
	if winners is Dictionary:
		for vid in winners.keys():
			level_winners[String(vid)] = int(winners[vid])

	var priv: Variant = parsed.get("total_privileges_earned", {})
	if priv is Dictionary:
		for sp in SpeciesData.ALL_SPECIES:
			total_privileges_earned[sp] = int(priv.get(str(sp), 0))

	total_humans_tripped = int(parsed.get("total_humans_tripped", 0))
	return true

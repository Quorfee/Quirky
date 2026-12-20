class_name TerritoryGrid
extends Node2D
## Manages all claimable TerritoryTile segments across a room and tracks live
## dominance counts/percentages per cooperative species pair.

signal dominance_updated(counts: Dictionary, total_tiles: int)

var tiles: Array[TerritoryTile] = []
var species_counts: Dictionary = {
	SpeciesData.Species.DOGS: 0,
	SpeciesData.Species.CATS: 0,
	SpeciesData.Species.RABBITS: 0,
	SpeciesData.Species.GUINEA_PIGS: 0,
}


func clear_tiles() -> void:
	for tile in tiles:
		if is_instance_valid(tile):
			tile.queue_free()
	tiles.clear()
	reset_ownership()


func add_platform_strip(start_x: float, end_x: float, surface_y: float, platform_id: int, tile_width: float = 48.0) -> void:
	var span := end_x - start_x
	var count := maxi(1, int(floor(span / tile_width)))
	var actual_width := span / float(count)
	for i in range(count):
		var tile := TerritoryTile.new()
		tile.tile_id = tiles.size()
		tile.platform_id = platform_id
		tile.tile_size = Vector2(actual_width, 16.0)
		tile.position = Vector2(start_x + (float(i) + 0.5) * actual_width, surface_y + 8.0)
		tile.owner_changed.connect(_on_tile_owner_changed)
		add_child(tile)
		tiles.append(tile)
	dominance_updated.emit(species_counts.duplicate(), tiles.size())


func reset_ownership() -> void:
	for sp in SpeciesData.ALL_SPECIES:
		species_counts[sp] = 0
	for tile in tiles:
		if is_instance_valid(tile):
			tile.owner_species = SpeciesData.Species.NONE
			tile.queue_redraw()
	dominance_updated.emit(species_counts.duplicate(), tiles.size())


func claim_at_position(world_pos: Vector2, species: int, radius: float = 22.0) -> int:
	var claimed := 0
	for tile in tiles:
		if absf(tile.global_position.y - world_pos.y) <= 28.0:
			if absf(tile.global_position.x - world_pos.x) <= (tile.tile_size.x * 0.5 + radius):
				if tile.claim(species):
					claimed += 1
	return claimed


func claim_burst(world_pos: Vector2, species: int, radius: float = 130.0) -> int:
	var claimed := 0
	for tile in tiles:
		if tile.global_position.distance_to(world_pos) <= radius:
			if tile.claim(species):
				claimed += 1
	return claimed


func wipe_rival_tiles(world_pos: Vector2, exempt_species: int, radius: float = 120.0) -> int:
	var wiped := 0
	for tile in tiles:
		if tile.owner_species != SpeciesData.Species.NONE and tile.owner_species != exempt_species:
			if tile.global_position.distance_to(world_pos) <= radius:
				if tile.wipe_to_neutral():
					wiped += 1
	return wiped


func wipe_any_tiles(world_pos: Vector2, radius: float = 95.0) -> int:
	var wiped := 0
	for tile in tiles:
		if tile.owner_species != SpeciesData.Species.NONE:
			if tile.global_position.distance_to(world_pos) <= radius:
				if tile.wipe_to_neutral():
					wiped += 1
	return wiped


func get_total_tiles() -> int:
	return tiles.size()


func get_species_count(species: int) -> int:
	return species_counts.get(species, 0)


func get_species_ratio(species: int) -> float:
	if tiles.is_empty():
		return 0.0
	return float(get_species_count(species)) / float(tiles.size())


func get_leading_species() -> int:
	var best_species: int = SpeciesData.Species.DOGS
	var best_count: int = -1
	for sp in SpeciesData.ALL_SPECIES:
		var count: int = species_counts.get(sp, 0)
		if count > best_count:
			best_count = count
			best_species = sp
	return best_species


func find_best_unowned_tile(from_pos: Vector2, my_species: int, partner_pos: Vector2, prefer_species: int = SpeciesData.Species.NONE) -> TerritoryTile:
	var best_tile: TerritoryTile = null
	var best_score: float = -INF
	for tile in tiles:
		if tile.owner_species == my_species:
			continue
		var dist := from_pos.distance_to(tile.global_position)
		var partner_dist := partner_pos.distance_to(tile.global_position)
		var score := -dist * 1.0
		# Cooperative pair spacing: prefer tiles away from partner so pairs cover more room!
		score += minf(partner_dist, 360.0) * 0.55
		# Target leading rival's tiles harder
		if prefer_species != SpeciesData.Species.NONE and tile.owner_species == prefer_species:
			score += 140.0
		elif tile.owner_species != SpeciesData.Species.NONE:
			score += 55.0
		if score > best_score:
			best_score = score
			best_tile = tile
	return best_tile


func _on_tile_owner_changed(_tile: TerritoryTile, old_species: int, new_species: int) -> void:
	if old_species != SpeciesData.Species.NONE and species_counts.has(old_species):
		species_counts[old_species] = maxi(0, species_counts[old_species] - 1)
	if new_species != SpeciesData.Species.NONE and species_counts.has(new_species):
		species_counts[new_species] = species_counts[new_species] + 1
	dominance_updated.emit(species_counts.duplicate(), tiles.size())

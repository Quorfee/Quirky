class_name TerritoryTile
extends Node2D
## A single claimable platform tile (Bounty Bob Strikes Back style).
## Walking or landing on a tile paints it in your species pair's exact RGB color
## plus a distinct species motif for colorblind-friendly readability.

signal owner_changed(tile: TerritoryTile, old_species: int, new_species: int)

@export var tile_size: Vector2 = Vector2(48.0, 16.0)

var owner_species: int = SpeciesData.Species.NONE
var tile_id: int = -1
var platform_id: int = 0
var _pop_timer: float = 0.0


func _process(delta: float) -> void:
	if _pop_timer > 0.0:
		_pop_timer = maxf(0.0, _pop_timer - delta)
		queue_redraw()


func claim(species: int) -> bool:
	if species == owner_species:
		return false
	var previous := owner_species
	owner_species = species
	_pop_timer = 0.22
	queue_redraw()
	owner_changed.emit(self, previous, species)
	return true


func wipe_to_neutral() -> bool:
	if owner_species == SpeciesData.Species.NONE:
		return false
	var previous := owner_species
	owner_species = SpeciesData.Species.NONE
	_pop_timer = 0.25
	queue_redraw()
	owner_changed.emit(self, previous, SpeciesData.Species.NONE)
	return true


func get_world_rect() -> Rect2:
	return Rect2(global_position - Vector2(tile_size.x * 0.5, tile_size.y * 0.5), tile_size)


func _draw() -> void:
	var pop_lift := sin((_pop_timer / 0.22) * PI) * 4.0 if _pop_timer > 0.0 else 0.0
	var rect := Rect2(
		Vector2(-tile_size.x * 0.5, -tile_size.y * 0.5 - pop_lift),
		tile_size
	)
	var fill := BrandPalette.NEUTRAL_TILE_FILL
	if owner_species != SpeciesData.Species.NONE:
		fill = SpeciesData.get_color(owner_species)

	# Fill tile + thick cartoon ink outline
	draw_rect(rect, fill, true)
	draw_rect(rect, BrandPalette.INK_BLACK, false, 2.5)

	# Top cartoon highlight strip
	var hi_rect := Rect2(rect.position + Vector2(3.0, 2.0), Vector2(rect.size.x - 6.0, 3.0))
	draw_rect(hi_rect, Color(BrandPalette.PAPER_WHITE, 0.35), true)

	# Distinct species motif for accessibility and classic cartoon flair
	if owner_species != SpeciesData.Species.NONE:
		var center := rect.position + rect.size * 0.5 + Vector2(0.0, 1.0)
		var motif_color := Color(BrandPalette.PAPER_WHITE, 0.72)
		match owner_species:
			SpeciesData.Species.DOGS:
				# Tiny paw print
				draw_circle(center + Vector2(0, 1.5), 2.5, motif_color)
				draw_circle(center + Vector2(-4.0, -1.8), 1.4, motif_color)
				draw_circle(center + Vector2(0.0, -3.0), 1.4, motif_color)
				draw_circle(center + Vector2(4.0, -1.8), 1.4, motif_color)
			SpeciesData.Species.CATS:
				# Three diagonal claw slashes
				for offset in [-6.0, 0.0, 6.0]:
					draw_line(
						center + Vector2(offset - 2.0, 3.0),
						center + Vector2(offset + 2.0, -3.0),
						motif_color,
						1.8
					)
			SpeciesData.Species.RABBITS:
				# Bunny hop chevron
				draw_polyline(
					PackedVector2Array([
						center + Vector2(-6.0, 2.5),
						center + Vector2(0.0, -3.0),
						center + Vector2(6.0, 2.5),
					]),
					motif_color,
					2.0
				)
			SpeciesData.Species.GUINEA_PIGS:
				# Twin cute dots
				draw_circle(center + Vector2(-5.0, 0.0), 2.6, motif_color)
				draw_circle(center + Vector2(5.0, 0.0), 2.6, motif_color)

class_name PetAI
extends RefCounted
## Cooperative intra-species / competitive inter-species AI controller.
## Each AI pet coordinates with its species partner (human or AI) to spread out
## across the Living Room, contest rival territory, charm the Human Denizen for
## shared Human Privileges, grab power-ups, and plant sneaky hidden traps.

var _rethink_timer: float = 0.0
var _target_pos: Vector2 = Vector2(640.0, 500.0)
var _want_charm: bool = false
var _want_trap: bool = false
var _stuck_timer: float = 0.0
var _last_x: float = 0.0


func compute_inputs(pet: Node, room: Node, delta: float) -> Dictionary:
	var result := {
		"move_x": 0.0,
		"jump": false,
		"drop": false,
		"trap": false,
		"charm": false,
	}

	if pet == null or room == null:
		return result

	_rethink_timer -= delta
	_want_charm = false
	_want_trap = false

	var partner: Node = room.get_partner_for(pet)
	var partner_pos: Vector2 = partner.global_position if partner != null else Vector2(-999.0, -999.0)
	var human: Node = room.get("human")

	# High-priority cooperative move: impress the Human when close!
	if human != null and not human.is_stumbling() and human.favored_species != pet.species:
		var dist_to_human: float = pet.global_position.distance_to(human.global_position)
		if dist_to_human <= 92.0 and pet.charm_cooldown <= 0.0:
			result["charm"] = true
		elif dist_to_human <= 230.0 and partner_pos.distance_to(human.global_position) > 95.0:
			_target_pos = human.global_position
			_rethink_timer = minf(_rethink_timer, 0.25)

	if _rethink_timer <= 0.0:
		_rethink_timer = randf_range(0.32, 0.65)
		_choose_target(pet, room, partner_pos, human)

	# Horizontal steering toward target
	var dx: float = _target_pos.x - pet.global_position.x
	var dy: float = _target_pos.y - pet.global_position.y

	if absf(dx) > 14.0:
		result["move_x"] = signf(dx)

	# Jump if target is higher up, or if stuck against furniture/edge
	if dy < -42.0 and pet.is_on_floor():
		result["jump"] = true
	elif dy > 65.0 and absf(dx) < 120.0 and pet.is_on_floor() and pet.global_position.y < 610.0:
		result["drop"] = true

	# Stuck detection: hop to keep platforming lively
	if absf(pet.global_position.x - _last_x) < 4.0 and absf(result["move_x"]) > 0.1:
		_stuck_timer += delta
		if _stuck_timer > 0.45 and pet.is_on_floor():
			result["jump"] = true
			_stuck_timer = 0.0
	else:
		_stuck_timer = 0.0
	_last_x = pet.global_position.x

	# Opportunistic hidden trap placement when standing on rival territory
	if pet.is_on_floor() and pet.trap_cooldown <= 0.0:
		if room.should_ai_plant_trap(pet, partner_pos):
			result["trap"] = true

	return result


func _choose_target(pet: Node, room: Node, partner_pos: Vector2, human: Node) -> void:
	# 1. Nearby household power-up? Prioritize Pair Frenzy & Rubber Ducky Shield while coordinating with partner!
	var nearest_pickup: Node = room.find_nearest_power_up(pet.global_position)
	if nearest_pickup != null:
		var my_d: float = pet.global_position.distance_to(nearest_pickup.global_position)
		var partner_d: float = partner_pos.distance_to(nearest_pickup.global_position)
		var pickup_kind: int = int(nearest_pickup.get("kind"))
		var max_range := 340.0
		if pickup_kind == HouseholdPowerUp.Kind.CATNIP_FRENZY:
			max_range = 430.0
		elif pickup_kind == HouseholdPowerUp.Kind.RUBBER_DUCKY and (not pet.has_method("has_ducky_shield") or not pet.has_ducky_shield()):
			max_range = 400.0
		if my_d < max_range and my_d <= partner_d + 40.0:
			_target_pos = nearest_pickup.global_position
			return

	# 2. If a rival species is leading and Human isn't stumbling, chase Human to steal privileges
	var grid: TerritoryGrid = room.get("territory_grid")
	var leader: int = grid.get_leading_species() if grid != null else SpeciesData.Species.NONE
	if human != null and not human.is_stumbling() and human.favored_species != pet.species:
		if leader != pet.species and randf() < 0.28:
			_target_pos = human.global_position
			return

	# 3. Otherwise claim unowned or leading-rival territory spaced away from species partner
	if grid != null:
		var prefer_rival := leader if leader != pet.species else SpeciesData.Species.NONE
		var tile := grid.find_best_unowned_tile(pet.global_position, pet.species, partner_pos, prefer_rival)
		if tile != null:
			_target_pos = tile.global_position + Vector2(0.0, -14.0)
			return

	_target_pos = Vector2(randf_range(120.0, 1160.0), randf_range(220.0, 620.0))

class_name RollingHayBall
extends CharacterBody2D
## Guinea Pigs' signature Spy-vs-Spy trap projectile!
## Rolls across platforms (wrapping side doorways & dropping off ledges),
## wiping rival territory tiles along its entire path, bowling over rival pets
## and the Human Denizen — while rolling completely harmlessly past Guinea Pig teammates.

const ROLL_SPEED := 315.0
const GRAVITY := 980.0
const DEFAULT_LIFETIME := 3.2

var owner_species: int = SpeciesData.Species.GUINEA_PIGS
var roll_dir: float = 1.0
var lifetime: float = DEFAULT_LIFETIME
var tiles_wiped: int = 0
var rivals_bowled: int = 0
var human_bowled: bool = false

var _room: Node = null
var _spin: float = 0.0
var _hit_pets: Array = []


func _ready() -> void:
	collision_layer = 8  # layer 4: traps
	collision_mask = 1   # layer 1: world
	z_index = 25

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	shape.shape = circle
	shape.position = Vector2(0.0, -18.0)
	add_child(shape)
	queue_redraw()


func setup(p_owner_species: int, p_roll_dir: float, room: Node) -> void:
	owner_species = p_owner_species
	roll_dir = 1.0 if p_roll_dir >= 0.0 else -1.0
	_room = room
	lifetime = DEFAULT_LIFETIME
	_hit_pets.clear()
	velocity = Vector2(roll_dir * ROLL_SPEED, -110.0)
	queue_redraw()


func check_hit_pet(pet: Node, room: Node) -> bool:
	if pet == null or not is_instance_valid(pet):
		return false
	# Cooperative pair rule: completely harmless to Guinea Pig teammates!
	if pet.get("species") == owner_species:
		return false
	if _hit_pets.has(pet):
		return false
	if pet.has_method("is_trap_immune") and pet.is_trap_immune():
		return false
	if global_position.distance_to(pet.global_position) > 34.0:
		return false

	_hit_pets.append(pet)
	if pet.has_method("try_block_with_ducky_shield") and pet.try_block_with_ducky_shield(global_position, room):
		return false
	rivals_bowled += 1
	if pet.has_method("apply_trap_stun"):
		pet.apply_trap_stun(1.4, global_position)
	if room != null and room.has_method("spawn_callout"):
		room.spawn_callout(pet.global_position + Vector2(0.0, -42.0), "BOWLED OVER!", BrandPalette.GUINEA_PIGS_PINK, BrandPalette.PAPER_WHITE)
	if room != null and room.has_method("spawn_slapstick_burst"):
		room.spawn_slapstick_burst(pet.global_position + Vector2(0.0, -18.0), SlapstickBurst.Kind.COMIC_STARS, BrandPalette.GUINEA_PIGS_PINK)
	return true


func check_hit_human(human: Node, room: Node) -> bool:
	if human == null or not is_instance_valid(human) or human_bowled:
		return false
	if human.has_method("is_stumbling") and human.is_stumbling():
		return false
	if global_position.distance_to(human.global_position) > 38.0:
		return false

	human_bowled = true
	if human.has_method("trigger_trap_blunder"):
		human.trigger_trap_blunder(null, "Rolling Hay-Ball", "rolling_hayball")
	if room != null and room.has_method("on_hayball_bowled_human"):
		room.on_hayball_bowled_human(self, human)
	return true


func wipe_path_tiles(room: Node) -> int:
	if room == null:
		return 0
	var grid: TerritoryGrid = room.get("territory_grid")
	if grid == null:
		return 0
	var wiped := grid.wipe_rival_tiles(global_position, owner_species, 38.0)
	tiles_wiped += wiped
	return wiped


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		if _room != null and _room.has_method("spawn_slapstick_burst"):
			_room.spawn_slapstick_burst(global_position + Vector2(0.0, -16.0), SlapstickBurst.Kind.DUST_PUFF, BrandPalette.SUNSHINE_YELLOW)
		queue_free()
		return

	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, 780.0)
	velocity.x = roll_dir * ROLL_SPEED
	move_and_slide()

	if is_on_wall():
		roll_dir = -roll_dir
		velocity.x = roll_dir * ROLL_SPEED

	# Wrap horizontally through room doorways like a true arcade boulder
	if global_position.x < 24.0:
		global_position.x = 1254.0
	elif global_position.x > 1256.0:
		global_position.x = 26.0

	_spin += roll_dir * delta * 11.0
	wipe_path_tiles(_room)

	if _room != null:
		var human: Node = _room.get("human")
		check_hit_human(human, _room)
		var room_pets: Array = _room.get("pets")
		for pet in room_pets:
			check_hit_pet(pet, _room)

	queue_redraw()


func _draw() -> void:
	var center := Vector2(0.0, -18.0)
	draw_set_transform(center, _spin, Vector2.ONE)
	# Cartoon golden hay-ball with pink Guinea Pig bandana ribbon & straw lines
	draw_circle(Vector2.ZERO, 18.0, BrandPalette.SUNSHINE_YELLOW)
	draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 18, BrandPalette.INK_BLACK, 3.0)
	draw_line(Vector2(-14.0, -5.0), Vector2(14.0, 5.0), BrandPalette.DOGS_AMBER, 2.5)
	draw_line(Vector2(-10.0, 10.0), Vector2(10.0, -10.0), BrandPalette.DOGS_AMBER, 2.5)
	draw_arc(Vector2.ZERO, 10.0, 0.0, TAU, 12, BrandPalette.GUINEA_PIGS_PINK, 2.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

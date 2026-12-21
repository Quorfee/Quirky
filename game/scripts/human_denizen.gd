class_name HumanDenizen
extends CharacterBody2D
## The suburban Human Denizen patrolling The Living Room.
## - Pets impress the Human to win "Human Privileges" (a Power-Pill boost for their entire species pair!).
## - Inevitably walks straight into EVERY planted trap with exaggerated slapstick comedy!

signal privileges_awarded(species: int, human: HumanDenizen)
signal blundered_into_trap(trap: SpeciesTrap, human: HumanDenizen)
signal impression_updated(leading_species: int, progress_ratio: float)

const WALK_SPEED := 95.0
const GRAVITY := 980.0
const JUMP_VELOCITY := -430.0
const IMPRESSION_THRESHOLD := 100.0
const PRIVILEGE_DURATION := 7.0

var patrol_dir: float = 1.0
var impression_by_species: Dictionary = {
	SpeciesData.Species.DOGS: 0.0,
	SpeciesData.Species.CATS: 0.0,
	SpeciesData.Species.RABBITS: 0.0,
	SpeciesData.Species.GUINEA_PIGS: 0.0,
}
var favored_species: int = SpeciesData.Species.NONE
var favored_timer: float = 0.0
var stumble_timer: float = 0.0
var traps_tripped_count: int = 0

var _decision_timer: float = 1.6
var _anim_time: float = 0.0
var _room: Node = null


func _ready() -> void:
	collision_layer = 4  # layer 3: human
	collision_mask = 1   # layer 1: world
	z_index = 15

	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 16.0
	capsule.height = 34.0
	shape.shape = capsule
	shape.position = Vector2(0.0, -33.0)
	add_child(shape)


func setup(room: Node) -> void:
	_room = room
	reset_state()


func reset_state() -> void:
	for sp in SpeciesData.ALL_SPECIES:
		impression_by_species[sp] = 0.0
	favored_species = SpeciesData.Species.NONE
	favored_timer = 0.0
	stumble_timer = 0.0
	patrol_dir = 1.0
	velocity = Vector2.ZERO
	impression_updated.emit(SpeciesData.Species.NONE, 0.0)
	queue_redraw()


func is_stumbling() -> bool:
	return stumble_timer > 0.0


func add_impression(species: int, amount: float) -> bool:
	if species == SpeciesData.Species.NONE or is_stumbling():
		return false
	var current: float = impression_by_species.get(species, 0.0) + amount
	impression_by_species[species] = current
	_emit_top_impression()
	if current >= IMPRESSION_THRESHOLD:
		_grant_human_privileges(species)
		return true
	queue_redraw()
	return false


func _grant_human_privileges(species: int) -> void:
	for sp in SpeciesData.ALL_SPECIES:
		impression_by_species[sp] = 0.0
	favored_species = species
	favored_timer = PRIVILEGE_DURATION
	impression_updated.emit(species, 1.0)
	privileges_awarded.emit(species, self)
	if _room != null and _room.has_method("spawn_callout"):
		var sp_name := SpeciesData.get_species_name(species).to_upper()
		_room.spawn_callout(
			global_position + Vector2(0.0, -76.0),
			"AWW! %s PRIVILEGES!" % sp_name,
			BrandPalette.SUNSHINE_YELLOW,
			BrandPalette.INK_BLACK
		)
	queue_redraw()


func trigger_trap_blunder(trap: SpeciesTrap, trap_name: String, trap_behavior: String = "") -> void:
	traps_tripped_count += 1
	var launch_vy := -340.0
	var stun_dur := 2.0
	match trap_behavior:
		"spring_launch":
			launch_vy = -620.0
			stun_dur = 2.3
		"yarn_snare":
			launch_vy = -240.0
			stun_dur = 2.6
		"rolling_hayball":
			launch_vy = -380.0
			stun_dur = 2.1
		"soap_slip":
			launch_vy = -310.0
			stun_dur = 1.9

	stumble_timer = maxf(stumble_timer, stun_dur)
	velocity = Vector2(-patrol_dir * 165.0, launch_vy)
	patrol_dir = -patrol_dir

	# Cartoon slapstick backfire: if the Human trips on the currently favored species' trap,
	# that species immediately loses their Human Privileges!
	var backfired := false
	if favored_species != SpeciesData.Species.NONE and trap != null and trap.owner_species == favored_species:
		favored_species = SpeciesData.Species.NONE
		favored_timer = 0.0
		backfired = true

	if _room != null and _room.has_method("spawn_callout"):
		var msg := "WHOA! MY SLIPPERS!"
		if backfired:
			msg = "HEY! NO TREATS FOR YOU!"
		elif trap_behavior == "spring_launch":
			msg = "WHOA!! SPRING BURROW!!"
		elif trap_behavior == "yarn_snare":
			msg = "TANGLED IN YARN!!"
		elif trap_behavior == "rolling_hayball":
			msg = "WHOA! HAY-BALL!!"
		elif trap_behavior == "soap_slip":
			msg = "WHOA! SLIPPERY SUDS!!"
		elif trap_name != "":
			msg = "YIKES! %s!" % trap_name.to_upper()
		_room.spawn_callout(
			global_position + Vector2(0.0, -78.0),
			msg,
			BrandPalette.SLAPSTICK_RED,
			BrandPalette.PAPER_WHITE
		)
	blundered_into_trap.emit(trap, self)
	queue_redraw()


func _physics_process(delta: float) -> void:
	_anim_time += delta

	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, 760.0)

	if favored_timer > 0.0:
		favored_timer = maxf(0.0, favored_timer - delta)
		if favored_timer <= 0.0:
			favored_species = SpeciesData.Species.NONE
			_emit_top_impression()

	if stumble_timer > 0.0:
		stumble_timer = maxf(0.0, stumble_timer - delta)
		velocity.x = move_toward(velocity.x, 0.0, 260.0 * delta)
	else:
		_decision_timer -= delta
		if _decision_timer <= 0.0:
			_decision_timer = randf_range(1.4, 2.8)
			if is_on_floor() and randf() < 0.35:
				velocity.y = JUMP_VELOCITY
			elif randf() < 0.25:
				patrol_dir = -patrol_dir

		var lure_pull: float = 0.0
		if _room != null and _room.has_method("get_lure_pull_for"):
			lure_pull = _room.get_lure_pull_for(global_position, SpeciesData.Species.NONE)
		velocity.x = patrol_dir * WALK_SPEED + lure_pull

	move_and_slide()

	# Wrap horizontally through the room doorways
	if global_position.x < 24.0:
		global_position.x = 1254.0
	elif global_position.x > 1256.0:
		global_position.x = 26.0

	if is_on_wall():
		patrol_dir = -patrol_dir

	queue_redraw()


func _emit_top_impression() -> void:
	var best_sp: int = SpeciesData.Species.NONE
	var best_val: float = 0.0
	for sp in SpeciesData.ALL_SPECIES:
		var val: float = impression_by_species.get(sp, 0.0)
		if val > best_val:
			best_val = val
			best_sp = sp
	impression_updated.emit(best_sp, clampf(best_val / IMPRESSION_THRESHOLD, 0.0, 1.0))


func _draw() -> void:
	var wobble := 0.0
	var tilt := 0.0
	if is_stumbling():
		tilt = sin(_anim_time * 24.0) * 0.45
		wobble = -4.0
	else:
		wobble = absf(sin(_anim_time * 7.0)) * -3.0

	draw_set_transform(Vector2(0.0, wobble), tilt, Vector2.ONE)

	# Privileged golden aura when a species pair has impressed the Human
	if favored_species != SpeciesData.Species.NONE:
		draw_circle(Vector2(0.0, -34.0), 34.0, Color(BrandPalette.SUNSHINE_YELLOW, 0.35))
		draw_arc(Vector2(0.0, -34.0), 34.0, 0.0, TAU, 24, SpeciesData.get_color(favored_species), 3.0)

	# Cozy slippers
	draw_rect(Rect2(Vector2(-13.0, -7.0), Vector2(11.0, 7.0)), BrandPalette.SLAPSTICK_RED, true)
	draw_rect(Rect2(Vector2(-13.0, -7.0), Vector2(11.0, 7.0)), BrandPalette.INK_BLACK, false, 2.0)
	draw_rect(Rect2(Vector2(2.0, -7.0), Vector2(11.0, 7.0)), BrandPalette.SLAPSTICK_RED, true)
	draw_rect(Rect2(Vector2(2.0, -7.0), Vector2(11.0, 7.0)), BrandPalette.INK_BLACK, false, 2.0)

	# Cozy Denim Blue sweater/trousers (exact BRAND.md RGB)
	var body := Rect2(Vector2(-14.0, -44.0), Vector2(28.0, 38.0))
	draw_rect(body, BrandPalette.HUMAN_DENIM_BLUE, true)
	draw_rect(body, BrandPalette.INK_BLACK, false, 3.0)

	# Cartoon sunshine head (Simpsons-inspired warm cartoon skin tone)
	var head_center := Vector2(0.0, -56.0)
	draw_circle(head_center, 15.0, BrandPalette.SUNSHINE_YELLOW)
	draw_arc(head_center, 15.0, 0.0, TAU, 18, BrandPalette.INK_BLACK, 3.0)

	# Big cartoon eyes
	var look := 3.0 if patrol_dir >= 0.0 else -3.0
	draw_circle(head_center + Vector2(-4.0 + look * 0.4, -2.0), 4.0, BrandPalette.PAPER_WHITE)
	draw_circle(head_center + Vector2(5.0 + look * 0.4, -2.0), 4.0, BrandPalette.PAPER_WHITE)
	draw_circle(head_center + Vector2(-4.0 + look * 0.7, -2.0), 1.8, BrandPalette.INK_BLACK)
	draw_circle(head_center + Vector2(5.0 + look * 0.7, -2.0), 1.8, BrandPalette.INK_BLACK)

	# Expression: dizzy "O" mouth when stumbling, happy smile otherwise
	if is_stumbling():
		draw_circle(head_center + Vector2(look * 0.5, 6.0), 3.8, BrandPalette.SLAPSTICK_RED)
		# Spinning cartoon stars above head
		for i in range(3):
			var ang := _anim_time * 8.0 + float(i) * (TAU / 3.0)
			var star_pos := Vector2(cos(ang) * 18.0, -76.0 + sin(ang) * 5.0)
			draw_circle(star_pos, 4.0, BrandPalette.SUNSHINE_YELLOW)
			draw_arc(star_pos, 4.0, 0.0, TAU, 8, BrandPalette.INK_BLACK, 1.5)
	else:
		draw_arc(head_center + Vector2(look * 0.4, 4.0), 5.0, 0.15, PI - 0.15, 10, BrandPalette.INK_BLACK, 2.2)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Floating Impression ring/bar above the Human
	var top_sp := favored_species
	var ratio := 0.0
	if favored_species != SpeciesData.Species.NONE:
		ratio = favored_timer / PRIVILEGE_DURATION
	else:
		for sp in SpeciesData.ALL_SPECIES:
			var r := clampf(impression_by_species.get(sp, 0.0) / IMPRESSION_THRESHOLD, 0.0, 1.0)
			if r > ratio:
				ratio = r
				top_sp = sp

	if ratio > 0.01 and top_sp != SpeciesData.Species.NONE:
		var bar_bg := Rect2(Vector2(-24.0, -82.0), Vector2(48.0, 8.0))
		draw_rect(bar_bg, BrandPalette.PAPER_WHITE, true)
		var bar_fill := Rect2(Vector2(-23.0, -81.0), Vector2(46.0 * ratio, 6.0))
		var col := BrandPalette.SUNSHINE_YELLOW if favored_species != SpeciesData.Species.NONE else SpeciesData.get_color(top_sp)
		draw_rect(bar_fill, col, true)
		draw_rect(bar_bg, BrandPalette.INK_BLACK, false, 2.0)

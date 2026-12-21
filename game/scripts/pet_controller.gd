class_name PetController
extends CharacterBody2D
## Playable or AI-controlled pet character (1 of 8 pets across 4 cooperative species pairs).
## Supports local multiplayer (Keyboard + Gamepads + Android Touch Controls) and
## renders expressive cartoon silhouettes using exact branding/BRAND.md RGB colors.

const BASE_SPEED := 265.0
const GRAVITY := 1040.0
const JUMP_VELOCITY := -575.0
const COYOTE_TIME := 0.11
const JUMP_BUFFER_TIME := 0.12
const TRAP_COOLDOWN_SEC := 4.5
const CHARM_COOLDOWN_SEC := 1.15

var species: int = SpeciesData.Species.DOGS
var pair_index: int = 0
var pet_name: String = "Biscuit"
var player_slot: int = 0  # 0 = AI, 1 = Local P1, 2 = Local P2

var facing: float = 1.0
var stun_timer: float = 0.0
var tangle_timer: float = 0.0
var speed_boost_timer: float = 0.0
var soap_slide_timer: float = 0.0
var ducky_shield_timer: float = 0.0
var frenzy_timer: float = 0.0
var privilege_timer: float = 0.0
var trap_cooldown: float = 0.0
var charm_cooldown: float = 0.0

var _coyote_timer: float = 0.0
var _jump_buffer: float = 0.0
var _drop_timer: float = 0.0
var _soap_trail_timer: float = 0.0
var _anim_time: float = 0.0
var _squash: Vector2 = Vector2.ONE
var _was_on_floor: bool = false
var _ai: PetAI = PetAI.new()
var _room: Node = null
var _virtual_input: Dictionary = {
	"move_x": 0.0,
	"jump_pressed": false,
	"drop_pressed": false,
	"trap_pressed": false,
	"charm_pressed": false,
}
var _prev_buttons: Dictionary = {
	"jump": false,
	"trap": false,
	"charm": false,
}


func _ready() -> void:
	collision_layer = 2  # layer 2: pets
	collision_mask = 1   # layer 1: world
	z_index = 20

	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 13.0
	capsule.height = 14.0
	shape.shape = capsule
	shape.position = Vector2(0.0, -20.0)
	add_child(shape)
	queue_redraw()


func setup(p_species: int, p_pair_index: int, p_player_slot: int, room: Node) -> void:
	species = p_species
	pair_index = p_pair_index
	pet_name = SpeciesData.get_character_name(p_species, p_pair_index)
	player_slot = p_player_slot
	_room = room
	facing = 1.0 if pair_index == 0 else -1.0
	reset_round_state()


func reset_round_state() -> void:
	velocity = Vector2.ZERO
	stun_timer = 0.0
	tangle_timer = 0.0
	speed_boost_timer = 0.0
	soap_slide_timer = 0.0
	ducky_shield_timer = 0.0
	frenzy_timer = 0.0
	privilege_timer = 0.0
	trap_cooldown = 0.5
	charm_cooldown = 0.0
	_soap_trail_timer = 0.0
	_squash = Vector2.ONE
	queue_redraw()


func set_virtual_input(move_x: float, jump: bool, drop: bool, trap: bool, charm: bool) -> void:
	_virtual_input["move_x"] = clampf(move_x, -1.0, 1.0)
	if jump:
		_virtual_input["jump_pressed"] = true
	if drop:
		_virtual_input["drop_pressed"] = true
	if trap:
		_virtual_input["trap_pressed"] = true
	if charm:
		_virtual_input["charm_pressed"] = true


func is_trap_immune() -> bool:
	# Human Privileges Power-Pill surge protects your species pair from rival trap stuns!
	return privilege_timer > 0.0


func has_ducky_shield() -> bool:
	return ducky_shield_timer > 0.0


func apply_trap_stun(duration: float, trap_pos: Vector2) -> void:
	stun_timer = maxf(stun_timer, duration)
	var away := signf(global_position.x - trap_pos.x)
	if is_zero_approx(away):
		away = -facing
	velocity = Vector2(away * 210.0, -340.0)
	_squash = Vector2(0.75, 1.3)
	queue_redraw()


func apply_soap_slip(duration: float, puddle_pos: Vector2) -> void:
	stun_timer = maxf(stun_timer, duration)
	var away := signf(global_position.x - puddle_pos.x)
	if is_zero_approx(away):
		away = facing
	velocity = Vector2(away * 285.0, -290.0)
	_squash = Vector2(1.38, 0.68)
	queue_redraw()


func apply_yarn_tangle(duration: float) -> void:
	tangle_timer = maxf(tangle_timer, duration)
	queue_redraw()


func apply_spring_launch(duration: float, launch_vy: float, trap_pos: Vector2) -> void:
	stun_timer = maxf(stun_timer, duration)
	var away := signf(global_position.x - trap_pos.x)
	if is_zero_approx(away):
		away = -facing
	velocity = Vector2(away * 145.0, launch_vy)
	_squash = Vector2(0.62, 1.48)
	queue_redraw()


func apply_speed_boost(duration: float) -> void:
	speed_boost_timer = maxf(speed_boost_timer, duration)
	_squash = Vector2(1.25, 0.8)


func apply_soap_slide(duration: float) -> void:
	soap_slide_timer = maxf(soap_slide_timer, duration)
	_soap_trail_timer = 0.85
	_squash = Vector2(1.3, 0.78)
	queue_redraw()


func apply_ducky_shield(duration: float) -> void:
	ducky_shield_timer = maxf(ducky_shield_timer, duration)
	_squash = Vector2(1.22, 0.84)
	queue_redraw()


func try_block_with_ducky_shield(hazard_pos: Vector2, room: Node) -> bool:
	if ducky_shield_timer <= 0.0:
		return false
	ducky_shield_timer = 0.0
	var away := signf(global_position.x - hazard_pos.x)
	if is_zero_approx(away):
		away = -facing
	velocity = Vector2(away * 155.0, -240.0)
	_squash = Vector2(1.32, 0.76)
	if room != null and room.has_method("play_ducky_squeak_sfx"):
		room.play_ducky_squeak_sfx()
	if room != null and room.has_method("spawn_slapstick_burst"):
		room.spawn_slapstick_burst(global_position + Vector2(0.0, -18.0), SlapstickBurst.Kind.SOAP_BUBBLES, BrandPalette.SUNSHINE_YELLOW)
	if room != null and room.has_method("spawn_callout"):
		room.spawn_callout(global_position + Vector2(0.0, -44.0), "SQUEAK! BLOCKED!", BrandPalette.SUNSHINE_YELLOW, BrandPalette.INK_BLACK)
	queue_redraw()
	return true


func apply_pair_frenzy(duration: float) -> void:
	frenzy_timer = maxf(frenzy_timer, duration)
	tangle_timer = 0.0
	_squash = Vector2(1.28, 0.78)
	queue_redraw()


func apply_human_privileges(duration: float) -> void:
	privilege_timer = maxf(privilege_timer, duration)
	stun_timer = 0.0
	tangle_timer = 0.0
	_squash = Vector2(1.3, 0.78)
	queue_redraw()


func clear_human_privileges() -> void:
	privilege_timer = 0.0
	queue_redraw()


func _physics_process(delta: float) -> void:
	_anim_time += delta
	var trap_cd_rate := 2.0 if frenzy_timer > 0.0 else 1.0
	trap_cooldown = maxf(0.0, trap_cooldown - delta * trap_cd_rate)
	charm_cooldown = maxf(0.0, charm_cooldown - delta)
	tangle_timer = maxf(0.0, tangle_timer - delta)
	speed_boost_timer = maxf(0.0, speed_boost_timer - delta)
	soap_slide_timer = maxf(0.0, soap_slide_timer - delta)
	ducky_shield_timer = maxf(0.0, ducky_shield_timer - delta)
	frenzy_timer = maxf(0.0, frenzy_timer - delta)
	privilege_timer = maxf(0.0, privilege_timer - delta)

	if _drop_timer > 0.0:
		_drop_timer -= delta
		if _drop_timer <= 0.0:
			set_collision_mask_value(1, true)

	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, 840.0)
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
	else:
		_coyote_timer = COYOTE_TIME

	var inputs := {
		"move_x": 0.0,
		"jump": false,
		"drop": false,
		"trap": false,
		"charm": false,
	}

	if stun_timer > 0.0:
		stun_timer = maxf(0.0, stun_timer - delta)
		velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
	else:
		if player_slot > 0:
			inputs = _read_human_inputs()
		else:
			inputs = _ai.compute_inputs(self, _room, delta)

		var speed_mult := 1.0
		if speed_boost_timer > 0.0:
			speed_mult *= 1.35
		if soap_slide_timer > 0.0:
			speed_mult *= 1.42
		if frenzy_timer > 0.0:
			speed_mult *= 1.30
		if privilege_timer > 0.0:
			speed_mult *= 1.32
		if tangle_timer > 0.0:
			speed_mult *= 0.45

		var friction_mult: float = _room.get_friction_mult() if (_room != null and _room.has_method("get_friction_mult")) else 1.0
		if soap_slide_timer > 0.0:
			friction_mult *= 0.28
		var env_jump_mult: float = _room.get_jump_mult() if (_room != null and _room.has_method("get_jump_mult")) else 1.0
		var lure_pull: float = 0.0
		if not is_trap_immune() and _room != null and _room.has_method("get_lure_pull_for"):
			lure_pull = _room.get_lure_pull_for(global_position, species)

		var move_x: float = inputs["move_x"]
		if absf(move_x) > 0.05:
			facing = signf(move_x)
			velocity.x = move_toward(velocity.x, move_x * BASE_SPEED * speed_mult + lure_pull, 1950.0 * friction_mult * delta)
		else:
			velocity.x = move_toward(velocity.x, lure_pull, 1750.0 * friction_mult * delta)

		if inputs["drop"] and is_on_floor() and global_position.y < 610.0:
			position.y += 4.0
			_drop_timer = 0.16
		elif inputs["jump"]:
			_jump_buffer = JUMP_BUFFER_TIME

		if _jump_buffer > 0.0:
			_jump_buffer = maxf(0.0, _jump_buffer - delta)
			if _coyote_timer > 0.0:
				var jump_mult := (1.12 if (speed_boost_timer > 0.0 or privilege_timer > 0.0 or frenzy_timer > 0.0) else 1.0) * env_jump_mult
				if tangle_timer > 0.0:
					jump_mult *= 0.82
				velocity.y = JUMP_VELOCITY * jump_mult
				_coyote_timer = 0.0
				_jump_buffer = 0.0
				_squash = Vector2(0.76, 1.28)
				if _room != null and _room.has_method("play_jump_sfx"):
					_room.play_jump_sfx(self)
				if player_slot > 0 and _room != null and _room.has_method("spawn_slapstick_burst"):
					_room.spawn_slapstick_burst(global_position, SlapstickBurst.Kind.DUST_PUFF, BrandPalette.PAPER_WHITE)

		if inputs["trap"] and trap_cooldown <= 0.0 and is_on_floor():
			if _room != null and _room.has_method("plant_trap_for_pet"):
				if _room.plant_trap_for_pet(self):
					trap_cooldown = TRAP_COOLDOWN_SEC
					_squash = Vector2(1.25, 0.78)

		if inputs["charm"] and charm_cooldown <= 0.0:
			charm_cooldown = CHARM_COOLDOWN_SEC
			_squash = Vector2(0.84, 1.22)
			if _room != null and _room.has_method("perform_pet_charm"):
				_room.perform_pet_charm(self)

	move_and_slide()

	# Landing squash, soapy suds trail, & Bounty Bob territory claiming
	if is_on_floor():
		if not _was_on_floor:
			_squash = Vector2(1.26, 0.76)
			if player_slot > 0 and _room != null and _room.has_method("spawn_slapstick_burst"):
				_room.spawn_slapstick_burst(global_position, SlapstickBurst.Kind.DUST_PUFF, BrandPalette.PAPER_WHITE)
		if soap_slide_timer > 0.0 and absf(velocity.x) > 90.0:
			_soap_trail_timer -= delta
			if _soap_trail_timer <= 0.0:
				_soap_trail_timer = 1.25
				if _room != null and _room.has_method("spawn_soap_puddle"):
					_room.spawn_soap_puddle(global_position - Vector2(facing * 24.0, 0.0), species)
		if _room != null and _room.has_method("claim_territory_under_pet"):
			var claim_radius := 20.0
			if privilege_timer > 0.0:
				claim_radius = 52.0
			elif frenzy_timer > 0.0:
				claim_radius = 42.0
			elif soap_slide_timer > 0.0:
				claim_radius = 28.0
			_room.claim_territory_under_pet(self, claim_radius)
	_was_on_floor = is_on_floor()

	# Classic Bubble Bobble horizontal screen wrap through side doorways
	if global_position.x < 24.0:
		global_position.x = 1254.0
	elif global_position.x > 1256.0:
		global_position.x = 26.0

	_squash = _squash.lerp(Vector2.ONE, minf(1.0, delta * 12.0))
	queue_redraw()


func _read_human_inputs() -> Dictionary:
	var move_x := 0.0
	var jump_down := false
	var drop_down := false
	var trap_down := false
	var charm_down := false

	var two_player_active: bool = _room != null and _room.has_method("is_two_player_mode") and _room.is_two_player_mode()

	if player_slot == 1:
		# Keyboard WASD (+ Arrow keys seamlessly when playing 1P!)
		if Input.is_key_pressed(KEY_A) or (not two_player_active and Input.is_key_pressed(KEY_LEFT)):
			move_x -= 1.0
		if Input.is_key_pressed(KEY_D) or (not two_player_active and Input.is_key_pressed(KEY_RIGHT)):
			move_x += 1.0
		jump_down = Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE) or (not two_player_active and Input.is_key_pressed(KEY_UP))
		drop_down = Input.is_key_pressed(KEY_S) or (not two_player_active and Input.is_key_pressed(KEY_DOWN))
		trap_down = Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_F) or Input.is_key_pressed(KEY_SHIFT)
		charm_down = Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_G)

		# Gamepad 0 support (Windows / Android Bluetooth controller)
		if Input.get_connected_joypads().has(0):
			var axis := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
			if absf(axis) > 0.22:
				move_x = clampf(move_x + axis, -1.0, 1.0)
			if Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_LEFT):
				move_x = -1.0
			elif Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_RIGHT):
				move_x = 1.0
			jump_down = jump_down or Input.is_joy_button_pressed(0, JOY_BUTTON_A)
			drop_down = drop_down or Input.is_joy_button_pressed(0, JOY_BUTTON_DPAD_DOWN)
			trap_down = trap_down or Input.is_joy_button_pressed(0, JOY_BUTTON_X)
			charm_down = charm_down or Input.is_joy_button_pressed(0, JOY_BUTTON_B)

		# Merge Android touch controls for P1
		if absf(_virtual_input["move_x"]) > 0.05:
			move_x = _virtual_input["move_x"]
		if _virtual_input["jump_pressed"]:
			jump_down = true
			_virtual_input["jump_pressed"] = false
		if _virtual_input["drop_pressed"]:
			drop_down = true
			_virtual_input["drop_pressed"] = false
		if _virtual_input["trap_pressed"]:
			trap_down = true
			_virtual_input["trap_pressed"] = false
		if _virtual_input["charm_pressed"]:
			charm_down = true
			_virtual_input["charm_pressed"] = false

	elif player_slot == 2:
		# Local P2 Keyboard: Arrow Keys + Right Control/Slash/Enter
		if Input.is_key_pressed(KEY_LEFT):
			move_x -= 1.0
		if Input.is_key_pressed(KEY_RIGHT):
			move_x += 1.0
		jump_down = Input.is_key_pressed(KEY_UP)
		drop_down = Input.is_key_pressed(KEY_DOWN)
		trap_down = Input.is_key_pressed(KEY_SLASH) or Input.is_key_pressed(KEY_CTRL)
		charm_down = Input.is_key_pressed(KEY_PERIOD) or Input.is_key_pressed(KEY_ENTER)

		# Gamepad 1 support
		if Input.get_connected_joypads().has(1):
			var axis1 := Input.get_joy_axis(1, JOY_AXIS_LEFT_X)
			if absf(axis1) > 0.22:
				move_x = clampf(move_x + axis1, -1.0, 1.0)
			if Input.is_joy_button_pressed(1, JOY_BUTTON_DPAD_LEFT):
				move_x = -1.0
			elif Input.is_joy_button_pressed(1, JOY_BUTTON_DPAD_RIGHT):
				move_x = 1.0
			jump_down = jump_down or Input.is_joy_button_pressed(1, JOY_BUTTON_A)
			drop_down = drop_down or Input.is_joy_button_pressed(1, JOY_BUTTON_DPAD_DOWN)
			trap_down = trap_down or Input.is_joy_button_pressed(1, JOY_BUTTON_X)
			charm_down = charm_down or Input.is_joy_button_pressed(1, JOY_BUTTON_B)

	var jump_edge: bool = jump_down and not bool(_prev_buttons["jump"])
	var trap_edge: bool = trap_down and not bool(_prev_buttons["trap"])
	var charm_edge: bool = charm_down and not bool(_prev_buttons["charm"])
	_prev_buttons["jump"] = jump_down
	_prev_buttons["trap"] = trap_down
	_prev_buttons["charm"] = charm_down

	return {
		"move_x": clampf(move_x, -1.0, 1.0),
		"jump": jump_edge,
		"drop": drop_down,
		"trap": trap_edge,
		"charm": charm_edge,
	}


func _draw() -> void:
	var sp_color := SpeciesData.get_color(species)
	var run_bob := absf(sin(_anim_time * 13.0)) * -3.0 if absf(velocity.x) > 25.0 and is_on_floor() else 0.0

	# Power-Pill golden glow when species pair holds Human Privileges, Pair Frenzy, or Speed/Soap buffs!
	if privilege_timer > 0.0:
		var pulse_r := 28.0 + sin(_anim_time * 14.0) * 3.0
		draw_circle(Vector2(0.0, -18.0), pulse_r, Color(BrandPalette.SUNSHINE_YELLOW, 0.45))
		draw_arc(Vector2(0.0, -18.0), pulse_r, 0.0, TAU, 20, BrandPalette.SUNSHINE_YELLOW, 3.0)
	elif frenzy_timer > 0.0:
		var frenzy_r := 26.5 + sin(_anim_time * 16.0) * 2.5
		draw_circle(Vector2(0.0, -18.0), frenzy_r, Color(sp_color, 0.25))
		draw_arc(Vector2(0.0, -18.0), frenzy_r, 0.0, TAU, 18, BrandPalette.SUNSHINE_YELLOW, 2.8)
		draw_arc(Vector2(0.0, -18.0), frenzy_r - 3.5, 0.0, TAU, 16, sp_color, 2.0)
	elif soap_slide_timer > 0.0:
		draw_arc(Vector2(0.0, -18.0), 24.5, 0.0, TAU, 16, BrandPalette.SKY_BLUE, 2.8)
		draw_circle(Vector2(-15.0 * facing, -6.0), 4.0, Color(BrandPalette.SKY_BLUE, 0.65))
		draw_arc(Vector2(-15.0 * facing, -6.0), 4.0, 0.0, TAU, 8, BrandPalette.INK_BLACK, 1.5)
	elif speed_boost_timer > 0.0:
		draw_arc(Vector2(0.0, -18.0), 24.0, 0.0, TAU, 16, BrandPalette.SKY_BLUE, 2.5)

	# Rubber Ducky Shield translucent bubble + orbiting miniature rubber ducky!
	if ducky_shield_timer > 0.0:
		var shield_r := 26.0 + sin(_anim_time * 7.0) * 1.8
		draw_circle(Vector2(0.0, -18.0), shield_r, Color(BrandPalette.SUNSHINE_YELLOW, 0.18))
		draw_arc(Vector2(0.0, -18.0), shield_r, 0.0, TAU, 20, BrandPalette.SUNSHINE_YELLOW, 2.6)
		var duck_ang := _anim_time * 3.8
		var dpos := Vector2(cos(duck_ang) * 25.0, -20.0 + sin(duck_ang) * 8.0)
		draw_circle(dpos, 5.0, BrandPalette.SUNSHINE_YELLOW)
		draw_arc(dpos, 5.0, 0.0, TAU, 10, BrandPalette.INK_BLACK, 1.6)
		draw_circle(dpos + Vector2(3.5, -2.5), 3.2, BrandPalette.SUNSHINE_YELLOW)
		draw_arc(dpos + Vector2(3.5, -2.5), 3.2, 0.0, TAU, 8, BrandPalette.INK_BLACK, 1.4)
		draw_circle(dpos + Vector2(6.5, -2.0), 1.6, BrandPalette.SLAPSTICK_RED)

	draw_set_transform(Vector2(0.0, run_bob), 0.0, Vector2(_squash.x * facing, _squash.y))

	# Distinct Saturday-morning cartoon animal silhouettes per species
	match species:
		SpeciesData.Species.DOGS:
			# Wagging tail
			var wag := sin(_anim_time * 18.0) * 5.0
			draw_line(Vector2(-13.0, -14.0), Vector2(-21.0, -22.0 + wag), BrandPalette.INK_BLACK, 5.0)
			draw_line(Vector2(-13.0, -14.0), Vector2(-21.0, -22.0 + wag), sp_color, 2.5)
			# Body + snout
			draw_circle(Vector2(0.0, -16.0), 15.0, sp_color)
			draw_arc(Vector2(0.0, -16.0), 15.0, 0.0, TAU, 18, BrandPalette.INK_BLACK, 3.0)
			# Floppy cartoon ear
			var ear := Rect2(Vector2(-12.0, -24.0), Vector2(8.0, 15.0))
			draw_rect(ear, sp_color.darkened(0.22), true)
			draw_rect(ear, BrandPalette.INK_BLACK, false, 2.5)
			# Snout + shiny black nose
			draw_circle(Vector2(13.0, -14.0), 6.0, BrandPalette.LIVING_ROOM_CREAM)
			draw_arc(Vector2(13.0, -14.0), 6.0, 0.0, TAU, 12, BrandPalette.INK_BLACK, 2.2)
			draw_circle(Vector2(17.0, -16.0), 3.0, BrandPalette.INK_BLACK)

		SpeciesData.Species.CATS:
			# Curled mischievous tail
			var swish := sin(_anim_time * 10.0) * 4.0
			draw_polyline(
				PackedVector2Array([Vector2(-12.0, -10.0), Vector2(-20.0, -18.0), Vector2(-17.0 + swish, -29.0)]),
				BrandPalette.INK_BLACK,
				5.0
			)
			draw_polyline(
				PackedVector2Array([Vector2(-12.0, -10.0), Vector2(-20.0, -18.0), Vector2(-17.0 + swish, -29.0)]),
				sp_color,
				2.5
			)
			# Pointy ears
			var ear_l := PackedVector2Array([Vector2(-11.0, -24.0), Vector2(-7.0, -37.0), Vector2(-1.0, -27.0)])
			var ear_r := PackedVector2Array([Vector2(2.0, -27.0), Vector2(9.0, -37.0), Vector2(12.0, -23.0)])
			draw_colored_polygon(ear_l, sp_color)
			draw_polyline(ear_l, BrandPalette.INK_BLACK, 2.5)
			draw_colored_polygon(ear_r, sp_color)
			draw_polyline(ear_r, BrandPalette.INK_BLACK, 2.5)
			# Head/body
			draw_circle(Vector2(0.0, -16.0), 14.5, sp_color)
			draw_arc(Vector2(0.0, -16.0), 14.5, 0.0, TAU, 18, BrandPalette.INK_BLACK, 3.0)
			# Whiskers
			draw_line(Vector2(10.0, -13.0), Vector2(19.0, -15.0), BrandPalette.INK_BLACK, 1.8)
			draw_line(Vector2(10.0, -11.0), Vector2(19.0, -10.0), BrandPalette.INK_BLACK, 1.8)

		SpeciesData.Species.RABBITS:
			# Fluffy cotton tail
			draw_circle(Vector2(-15.0, -12.0), 6.0, BrandPalette.PAPER_WHITE)
			draw_arc(Vector2(-15.0, -12.0), 6.0, 0.0, TAU, 12, BrandPalette.INK_BLACK, 2.2)
			# Tall Bugs-Bunny-style ears
			var r_ear1 := Rect2(Vector2(-7.0, -45.0), Vector2(6.5, 22.0))
			var r_ear2 := Rect2(Vector2(2.0, -47.0), Vector2(6.5, 23.0))
			draw_rect(r_ear1, sp_color, true)
			draw_rect(r_ear1, BrandPalette.INK_BLACK, false, 2.5)
			draw_rect(r_ear2, sp_color, true)
			draw_rect(r_ear2, BrandPalette.INK_BLACK, false, 2.5)
			# Body
			draw_circle(Vector2(0.0, -16.0), 14.5, sp_color)
			draw_arc(Vector2(0.0, -16.0), 14.5, 0.0, TAU, 18, BrandPalette.INK_BLACK, 3.0)
			# Buck tooth grin
			draw_rect(Rect2(Vector2(7.0, -12.0), Vector2(4.0, 4.5)), BrandPalette.PAPER_WHITE, true)
			draw_rect(Rect2(Vector2(7.0, -12.0), Vector2(4.0, 4.5)), BrandPalette.INK_BLACK, false, 1.5)

		SpeciesData.Species.GUINEA_PIGS:
			# Chubby round potato silhouette
			draw_rect(Rect2(Vector2(-17.0, -27.0), Vector2(34.0, 22.0)), sp_color, true)
			draw_circle(Vector2(-11.0, -16.0), 11.5, sp_color)
			draw_circle(Vector2(11.0, -16.0), 11.5, sp_color)
			draw_arc(Vector2(-11.0, -16.0), 11.5, PI * 0.5, PI * 1.5, 12, BrandPalette.INK_BLACK, 3.0)
			draw_arc(Vector2(11.0, -16.0), 11.5, -PI * 0.5, PI * 0.5, 12, BrandPalette.INK_BLACK, 3.0)
			draw_line(Vector2(-11.0, -27.5), Vector2(11.0, -27.5), BrandPalette.INK_BLACK, 3.0)
			draw_line(Vector2(-11.0, -4.5), Vector2(11.0, -4.5), BrandPalette.INK_BLACK, 3.0)
			# Tiny round ears
			draw_circle(Vector2(-3.0, -27.0), 4.5, sp_color.darkened(0.18))
			draw_arc(Vector2(-3.0, -27.0), 4.5, 0.0, TAU, 10, BrandPalette.INK_BLACK, 2.0)

	# Second partner in pair gets a crisp white belly/bandana stripe so both teammates look distinct!
	if pair_index == 1:
		draw_rect(Rect2(Vector2(-9.0, -10.0), Vector2(18.0, 4.5)), BrandPalette.PAPER_WHITE, true)
		draw_rect(Rect2(Vector2(-9.0, -10.0), Vector2(18.0, 4.5)), BrandPalette.INK_BLACK, false, 1.5)

	# Expressive cartoon eye
	draw_circle(Vector2(6.0, -19.0), 4.6, BrandPalette.PAPER_WHITE)
	draw_arc(Vector2(6.0, -19.0), 4.6, 0.0, TAU, 10, BrandPalette.INK_BLACK, 1.8)
	if stun_timer > 0.0:
		# X-eye when stunned by a rival trap
		draw_line(Vector2(4.0, -21.0), Vector2(8.0, -17.0), BrandPalette.INK_BLACK, 2.0)
		draw_line(Vector2(8.0, -21.0), Vector2(4.0, -17.0), BrandPalette.INK_BLACK, 2.0)
	else:
		draw_circle(Vector2(7.5, -19.0), 2.1, BrandPalette.INK_BLACK)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Purple cartoon yarn loops wrapped around pet when snared by Cats' Yarn Tripwire
	if tangle_timer > 0.0:
		for y_off in [-8.0, -15.0, -22.0]:
			draw_line(Vector2(-16.0, y_off), Vector2(16.0, y_off + 3.0), BrandPalette.CATS_PURPLE, 3.0)
		draw_arc(Vector2(0.0, -15.0), 17.0, 0.0, TAU, 14, BrandPalette.CATS_PURPLE, 2.2)

	# Spinning stun stars when caught in a rival trap
	if stun_timer > 0.0:
		for i in range(3):
			var ang := _anim_time * 9.0 + float(i) * (TAU / 3.0)
			var star := Vector2(cos(ang) * 16.0, -40.0 + sin(ang) * 4.5)
			draw_circle(star, 3.8, BrandPalette.SUNSHINE_YELLOW)
			draw_arc(star, 3.8, 0.0, TAU, 8, BrandPalette.INK_BLACK, 1.5)

	# Player / Partner marker triangle above human-controlled pets
	if player_slot > 0:
		var badge_col := BrandPalette.SUNSHINE_YELLOW if player_slot == 1 else BrandPalette.SKY_BLUE
		var tri := PackedVector2Array([
			Vector2(0.0, -44.0),
			Vector2(-7.0, -55.0),
			Vector2(7.0, -55.0),
		])
		draw_colored_polygon(tri, badge_col)
		draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), BrandPalette.INK_BLACK, 2.0)

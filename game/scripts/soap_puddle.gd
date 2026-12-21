class_name SoapPuddle
extends Area2D
## Slapstick Spilled Dish-Soap puddle spawned by the DISH_SOAP household power-up.
## - Harmless to owning species pair (gives teammates a brief slippery glide boost!).
## - Rival pets stepping in it slip with cartoon bubble bursts (unless shielded).
## - Inevitably sends the clumsy Human Denizen sliding into a slapstick stumble!

signal puddle_slipped(puddle: SoapPuddle, victim: Node, is_human: bool)

const DEFAULT_LIFETIME := 6.5
const SLIP_STUN_SEC := 0.85

var owner_species: int = SpeciesData.Species.DOGS
var lifetime: float = DEFAULT_LIFETIME
var consumed: bool = false

var _anim_time: float = 0.0
var _teammate_boost_cooldown: Dictionary = {}


func _ready() -> void:
	collision_layer = 8   # layer 4: traps / hazards
	collision_mask = 6    # layer 2 (pets) + layer 3 (human)
	monitoring = true
	monitorable = true
	z_index = 12

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(54.0, 14.0)
	shape.shape = rect
	shape.position = Vector2(0.0, -5.0)
	add_child(shape)
	queue_redraw()


func setup(p_owner_species: int, p_lifetime: float = DEFAULT_LIFETIME) -> void:
	owner_species = p_owner_species
	lifetime = p_lifetime
	consumed = false
	_teammate_boost_cooldown.clear()
	queue_redraw()


func _process(delta: float) -> void:
	_anim_time += delta * 4.5
	lifetime -= delta
	for key in _teammate_boost_cooldown.keys():
		var rem: float = float(_teammate_boost_cooldown[key]) - delta
		if rem <= 0.0:
			_teammate_boost_cooldown.erase(key)
		else:
			_teammate_boost_cooldown[key] = rem
	queue_redraw()
	if lifetime <= 0.0 and not consumed:
		consumed = true
		queue_free()


func can_slip_pet(pet: Node) -> bool:
	if consumed or pet == null or not is_instance_valid(pet):
		return false
	# Cooperative species pair rule: teammates NEVER slip on their own pair's soap puddle!
	if pet.get("species") == owner_species:
		return false
	if pet.has_method("is_trap_immune") and pet.is_trap_immune():
		return false
	if float(pet.get("stun_timer")) > 0.0:
		return false
	return true


func can_slip_human(human: Node) -> bool:
	if consumed or human == null or not is_instance_valid(human):
		return false
	if human.has_method("is_stumbling") and human.is_stumbling():
		return false
	return true


func trigger_on_pet(pet: Node, room: Node) -> bool:
	if consumed or pet == null or not is_instance_valid(pet):
		return false

	# Cooperative species pair bonus: teammates skate over their own suds for a quick slide!
	if pet.get("species") == owner_species:
		var pet_id := pet.get_instance_id()
		if not _teammate_boost_cooldown.has(pet_id):
			_teammate_boost_cooldown[pet_id] = 1.2
			if pet.has_method("apply_soap_slide"):
				pet.apply_soap_slide(1.6)
		return false

	if not can_slip_pet(pet):
		return false

	# Rubber Ducky Shield blocks and pops the soapy puddle harmlessly!
	if pet.has_method("try_block_with_ducky_shield") and pet.try_block_with_ducky_shield(global_position, room):
		consumed = true
		queue_free()
		return false

	consumed = true
	if pet.has_method("apply_soap_slip"):
		pet.apply_soap_slip(SLIP_STUN_SEC, global_position)
	elif pet.has_method("apply_trap_stun"):
		pet.apply_trap_stun(SLIP_STUN_SEC, global_position)

	if room != null and room.has_method("play_soap_slip_sfx"):
		room.play_soap_slip_sfx()
	if room != null and room.has_method("spawn_slapstick_burst"):
		room.spawn_slapstick_burst(pet.global_position + Vector2(0.0, -14.0), SlapstickBurst.Kind.SOAP_BUBBLES, BrandPalette.SKY_BLUE)
	if room != null and room.has_method("spawn_callout"):
		room.spawn_callout(pet.global_position + Vector2(0.0, -42.0), "WHOA! SOAPY SLIP!", BrandPalette.SKY_BLUE, BrandPalette.PAPER_WHITE)
	puddle_slipped.emit(self, pet, false)
	queue_free()
	return true


func trigger_on_human(human: Node, room: Node) -> bool:
	if not can_slip_human(human):
		return false
	consumed = true
	if human.has_method("trigger_trap_blunder"):
		human.trigger_trap_blunder(null, "Spilled Dish-Soap", "soap_slip")
	if room != null and room.has_method("on_soap_puddle_slipped_human"):
		room.on_soap_puddle_slipped_human(self, human)
	puddle_slipped.emit(self, human, true)
	queue_free()
	return true


func _draw() -> void:
	if consumed:
		return
	var fade := clampf(lifetime / 1.0, 0.25, 1.0)
	var sp_col := SpeciesData.get_color(owner_species)

	# Glossy cartoon puddle base
	var puddle_rect := Rect2(Vector2(-28.0, -7.0), Vector2(56.0, 10.0))
	draw_rect(puddle_rect, Color(BrandPalette.SKY_BLUE, 0.72 * fade), true)
	draw_rect(puddle_rect, Color(sp_col, 0.85 * fade), false, 2.5)
	draw_line(Vector2(-20.0, -3.5), Vector2(14.0, -3.5), Color(BrandPalette.PAPER_WHITE, 0.85 * fade), 2.2)

	# Bobbing soap bubbles above puddle
	for i in range(3):
		var bx := -14.0 + float(i) * 14.0
		var by := -10.0 - absf(sin(_anim_time + float(i) * 1.3)) * 8.0
		var r := 4.5 if i == 1 else 3.5
		draw_circle(Vector2(bx, by), r, Color(BrandPalette.SKY_BLUE, 0.45 * fade))
		draw_arc(Vector2(bx, by), r, 0.0, TAU, 10, Color(BrandPalette.INK_BLACK, 0.75 * fade), 1.6)
		draw_circle(Vector2(bx - r * 0.3, by - r * 0.3), r * 0.28, Color(BrandPalette.PAPER_WHITE, 0.9 * fade))

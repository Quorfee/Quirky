class_name CartoonSFX
extends Node
## Zero-dependency procedural slapstick cartoon sound synthesizer.
## Pre-generates crisp 16-bit PCM AudioStreamWAV clips in memory so jumps,
## tile claims, hidden traps, clumsy Human blunders, power-ups, and victories
## pop with Saturday-morning cartoon energy on both Windows and Android.

const SAMPLE_RATE := 22050
const POOL_SIZE := 8

var muted: bool = false
var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_player_idx: int = 0
var _last_claim_ms: int = 0


func _ready() -> void:
	_build_player_pool()
	_build_cartoon_clips()


func _build_player_pool() -> void:
	if not _players.is_empty():
		return
	for i in range(POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer_%d" % i
		player.volume_db = -6.0
		add_child(player)
		_players.append(player)


func _build_cartoon_clips() -> void:
	if not _streams.is_empty():
		return
	# Upward springy BOING!
	_streams["jump"] = _make_sweep(230.0, 620.0, 0.13, 0.42, "sine")
	# Crisp cheerful tile-claim bubble POP!
	_streams["claim"] = _make_sweep(500.0, 820.0, 0.055, 0.24, "sine")
	# Sneaky tiptoe trap-plant blip
	_streams["trap_plant"] = _make_sweep(340.0, 210.0, 0.09, 0.30, "triangle")
	# Slapstick trap SNAP / BONK wobble
	_streams["trap_snap"] = _make_wobble(640.0, 170.0, 28.0, 0.24, 0.48)
	# Looney-Tunes Rabbit Spring Burrow mega BOING!
	_streams["spring_boing"] = _make_wobble(180.0, 920.0, 22.0, 0.30, 0.50)
	# Guinea Pig Rolling Hay-Ball bouncy tumble!
	_streams["hayball_roll"] = _make_arpeggio([260.0, 330.0, 392.0, 330.0, 293.0], 0.055, 0.42, "triangle")
	# Clumsy Human slide-whistle WHOA! tumble
	_streams["human_blunder"] = _make_arpeggio([880.0, 640.0, 420.0, 560.0, 260.0, 160.0], 0.065, 0.48, "sine")
	# Cute upbeat charm chirp
	_streams["charm"] = _make_arpeggio([587.3, 880.0], 0.075, 0.34, "triangle")
	# Bubble-Bobble sparkle pickup chime
	_streams["power_up"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.06, 0.38, "triangle")
	# Golden Human Privileges Power-Pill fanfare
	_streams["privileges"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5, 1318.5], 0.085, 0.45, "triangle")
	# Spilled Dish-Soap slippery slide-whistle zip!
	_streams["soap_slip"] = _make_wobble(960.0, 290.0, 18.0, 0.24, 0.40)
	# Rubber Ducky Shield cartoon double-squeak!
	_streams["ducky_squeak"] = _make_arpeggio([1320.0, 1680.0, 1420.0, 1820.0], 0.045, 0.36, "sine")
	# Cooperative Catnip / Treat Frenzy upbeat riff!
	_streams["frenzy_jingle"] = _make_arpeggio([523.25, 659.25, 783.99, 987.77, 1046.5, 1318.5], 0.055, 0.42, "triangle")
	# Celebratory cartoon room victory jingle
	_streams["victory"] = _make_arpeggio([392.0, 523.25, 659.25, 783.99, 659.25, 1046.5], 0.095, 0.48, "triangle")


func get_clip_names() -> Array:
	_build_cartoon_clips()
	return _streams.keys()


func set_muted(value: bool) -> void:
	muted = value
	if muted:
		for p in _players:
			if is_instance_valid(p):
				p.stop()


func toggle_muted() -> bool:
	set_muted(not muted)
	return muted


func play_cue(cue_name: String, pitch_jitter: float = 0.0, volume_offset_db: float = 0.0) -> bool:
	_build_player_pool()
	_build_cartoon_clips()
	if not _streams.has(cue_name):
		return false
	if muted:
		return true

	var player := _players[_next_player_idx]
	_next_player_idx = (_next_player_idx + 1) % _players.size()
	player.stream = _streams[cue_name]
	player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter) if pitch_jitter > 0.0 else 1.0
	player.volume_db = -6.0 + volume_offset_db
	player.play()
	return true


func play_jump() -> void:
	play_cue("jump", 0.08, -2.0)


func play_claim() -> void:
	var now_ms := Time.get_ticks_msec()
	if now_ms - _last_claim_ms < 45:
		return
	_last_claim_ms = now_ms
	play_cue("claim", 0.12, -5.0)


func play_trap_plant() -> void:
	play_cue("trap_plant", 0.06, -1.0)


func play_trap_snap() -> void:
	play_cue("trap_snap", 0.07, 0.0)


func play_spring_boing() -> void:
	play_cue("spring_boing", 0.05, 0.5)


func play_hayball_roll() -> void:
	play_cue("hayball_roll", 0.06, 0.0)


func play_human_blunder() -> void:
	play_cue("human_blunder", 0.04, 1.0)


func play_charm() -> void:
	play_cue("charm", 0.08, -1.0)


func play_power_up() -> void:
	play_cue("power_up", 0.05, 0.0)


func play_privileges() -> void:
	play_cue("privileges", 0.0, 1.0)


func play_soap_slip() -> void:
	play_cue("soap_slip", 0.07, 0.0)


func play_ducky_squeak() -> void:
	play_cue("ducky_squeak", 0.06, 0.5)


func play_frenzy_jingle() -> void:
	play_cue("frenzy_jingle", 0.03, 0.5)


func play_victory() -> void:
	play_cue("victory", 0.0, 1.5)


func _make_sweep(start_hz: float, end_hz: float, duration: float, amp: float, wave: String) -> AudioStreamWAV:
	var sample_count := maxi(1, int(round(duration * float(SAMPLE_RATE))))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var phase := 0.0

	for i in range(sample_count):
		var t := float(i) / float(sample_count)
		var freq := lerpf(start_hz, end_hz, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var env := _envelope(t)
		var s := _sample_wave(phase, wave) * amp * env
		_write_i16(data, i, s)

	return _wrap_wav(data)


func _make_wobble(start_hz: float, end_hz: float, wobble_hz: float, duration: float, amp: float) -> AudioStreamWAV:
	var sample_count := maxi(1, int(round(duration * float(SAMPLE_RATE))))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var phase := 0.0

	for i in range(sample_count):
		var t := float(i) / float(sample_count)
		var base_f := lerpf(start_hz, end_hz, t)
		var mod_f := base_f + sin(t * duration * TAU * wobble_hz) * 75.0
		phase += TAU * maxf(60.0, mod_f) / float(SAMPLE_RATE)
		var s := _sample_wave(phase, "triangle") * amp * _envelope(t)
		_write_i16(data, i, s)

	return _wrap_wav(data)


func _make_arpeggio(notes: Array, note_dur: float, amp: float, wave: String) -> AudioStreamWAV:
	var per_note := maxi(1, int(round(note_dur * float(SAMPLE_RATE))))
	var total := per_note * notes.size()
	var data := PackedByteArray()
	data.resize(total * 2)
	var phase := 0.0

	for n_idx in range(notes.size()):
		var freq := float(notes[n_idx])
		for i in range(per_note):
			var local_t := float(i) / float(per_note)
			phase += TAU * freq / float(SAMPLE_RATE)
			var s := _sample_wave(phase, wave) * amp * _envelope(local_t)
			_write_i16(data, n_idx * per_note + i, s)

	return _wrap_wav(data)


func _envelope(t: float) -> float:
	var attack := clampf(t / 0.08, 0.0, 1.0)
	var release := clampf((1.0 - t) / 0.25, 0.0, 1.0)
	return attack * release


func _sample_wave(phase: float, wave: String) -> float:
	if wave == "triangle":
		return (2.0 / PI) * asin(sin(phase))
	return sin(phase)


func _write_i16(buf: PackedByteArray, idx: int, sample: float) -> void:
	var clamped := clampf(sample, -1.0, 1.0)
	var val := int(round(clamped * 32767.0))
	if val < 0:
		val += 65536
	buf[idx * 2] = val & 0xFF
	buf[idx * 2 + 1] = (val >> 8) & 0xFF


func _wrap_wav(pcm_data: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = pcm_data
	return wav

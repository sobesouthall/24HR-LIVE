class_name CinematicSoundCues
extends Node

signal cue_played(cue_name: String, timeline_seconds: float)

const UI_CLICK: AudioStream = preload("res://audio/cinematic/ui_click.ogg")
const INTERACTION_CLICK: AudioStream = preload("res://audio/cinematic/interaction_click.ogg")
const MOD_ALERT: AudioStream = preload("res://audio/cinematic/mod_alert.ogg")
const CHAOS_GLITCH: AudioStream = preload("res://audio/cinematic/chaos_glitch.ogg")

var cue_history: Array[Dictionary] = []
var timeline_seconds := 0.0

var _cue_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _footstep_stream: AudioStreamWAV
var _hum_stream: AudioStreamWAV
var _ambient_fade: Tween


func _ready() -> void:
	_cue_player = AudioStreamPlayer.new()
	_cue_player.name = "CinematicCuePlayer"
	add_child(_cue_player)
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.name = "CinematicAmbientPlayer"
	add_child(_ambient_player)
	_footstep_stream = _make_footstep_stream()
	_hum_stream = _make_hum_stream()


func set_timeline_time(seconds: float) -> void:
	timeline_seconds = seconds


func play_cue(cue_name: String) -> void:
	var stream: AudioStream
	var volume_db := -16.0
	var pitch := 1.0
	match cue_name:
		"footstep_soft":
			stream = _footstep_stream
			volume_db = -21.0
			pitch = 0.98 if cue_history.size() % 2 == 0 else 1.04
		"ui_click":
			stream = UI_CLICK
			volume_db = -18.0
		"interaction_click":
			stream = INTERACTION_CLICK
			volume_db = -15.0
		"mod_alert":
			stream = MOD_ALERT
			volume_db = -15.5
		"chaos_glitch":
			stream = CHAOS_GLITCH
			volume_db = -23.0
		_:
			push_warning("Unknown cinematic sound cue: " + cue_name)
			return
	if _cue_player.playing:
		_cue_player.stop()
	_cue_player.stream = stream
	_cue_player.volume_db = volume_db
	_cue_player.pitch_scale = pitch
	_cue_player.play()
	cue_history.append({"name": cue_name, "time": timeline_seconds})
	cue_played.emit(cue_name, timeline_seconds)


func start_ambient_hum(volume_db := -31.0) -> void:
	_cancel_ambient_fade()
	_ambient_player.stream = _hum_stream
	_ambient_player.volume_db = volume_db
	_ambient_player.pitch_scale = 1.0
	_ambient_player.play()
	cue_history.append({"name": "ambient_hum_start", "time": timeline_seconds})
	cue_played.emit("ambient_hum_start", timeline_seconds)


func stop_ambient(fade_seconds := 0.25) -> void:
	if not _ambient_player.playing:
		return
	_cancel_ambient_fade()
	_ambient_fade = create_tween()
	_ambient_fade.tween_property(_ambient_player, "volume_db", -60.0, fade_seconds)
	_ambient_fade.tween_callback(_ambient_player.stop)
	cue_history.append({"name": "ambient_hum_stop", "time": timeline_seconds})
	cue_played.emit("ambient_hum_stop", timeline_seconds)


func stop_all() -> void:
	_cancel_ambient_fade()
	_cue_player.stop()
	_ambient_player.stop()


func reset_history() -> void:
	cue_history.clear()
	timeline_seconds = 0.0


func _cancel_ambient_fade() -> void:
	if _ambient_fade and _ambient_fade.is_valid():
		_ambient_fade.kill()
	_ambient_fade = null


func _make_footstep_stream() -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 0.18
	var sample_count := int(duration * mix_rate)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var random := RandomNumberGenerator.new()
	random.seed = 240217
	for index in range(sample_count):
		var time := float(index) / mix_rate
		var envelope := pow(1.0 - time / duration, 3.2)
		var thump := sin(TAU * 72.0 * time) * 0.42
		var texture := random.randf_range(-1.0, 1.0) * 0.12
		var sample := clampf((thump + texture) * envelope, -1.0, 1.0)
		data.encode_s16(index * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = mix_rate
	stream.stereo = false
	stream.data = data
	return stream


func _make_hum_stream() -> AudioStreamWAV:
	var mix_rate := 22050
	var duration := 2.0
	var sample_count := int(duration * mix_rate)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for index in range(sample_count):
		var time := float(index) / mix_rate
		var sample := (
			sin(TAU * 55.0 * time) * 0.12
			+ sin(TAU * 110.0 * time + 0.4) * 0.035
			+ sin(TAU * 0.5 * time) * 0.018
		)
		data.encode_s16(index * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = mix_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = sample_count
	stream.data = data
	return stream

class_name GameplayRecordingDirector
extends Node

signal sequence_started(sequence_name: String)
signal sequence_finished(sequence_name: String)

const PLAYER_GOES_LIVE := "PLAYER_GOES_LIVE"
const ROOM_EXPLORATION := "ROOM_EXPLORATION"
const INTERACTION_MOMENTS := "INTERACTION_MOMENTS"
const DECISION_MOMENT := "DECISION_MOMENT"
const CHAT_REACTION_MOMENT := "CHAT_REACTION_MOMENT"

const SEQUENCE_NAMES: Array[String] = [
	PLAYER_GOES_LIVE,
	ROOM_EXPLORATION,
	INTERACTION_MOMENTS,
	DECISION_MOMENT,
	CHAT_REACTION_MOMENT,
]

var game: Node
var player: StreamerPlayer
var is_playing := false
var active_sequence := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_resolve_gameplay_nodes")


func get_sequence_names() -> Array[String]:
	return SEQUENCE_NAMES.duplicate()


func play_sequence(sequence_name: String) -> bool:
	if is_playing:
		push_warning("A gameplay recording sequence is already running.")
		return false
	_resolve_gameplay_nodes()
	if game == null or player == null or player.camera == null:
		push_warning("GameplayRecordingDirector could not resolve Main/Player/Camera.")
		return false
	if sequence_name not in SEQUENCE_NAMES:
		push_warning("Unknown gameplay recording sequence: " + sequence_name)
		return false

	is_playing = true
	active_sequence = sequence_name
	sequence_started.emit(sequence_name)
	seed(240217)
	match sequence_name:
		PLAYER_GOES_LIVE:
			await _sequence_player_goes_live()
		ROOM_EXPLORATION:
			await _sequence_room_exploration()
		INTERACTION_MOMENTS:
			await _sequence_interaction_moments()
		DECISION_MOMENT:
			await _sequence_decision_moment()
		CHAT_REACTION_MOMENT:
			await _sequence_chat_reaction()
	is_playing = false
	sequence_finished.emit(sequence_name)
	active_sequence = ""
	return true


func stop_sequence() -> void:
	is_playing = false
	if player:
		player.set_controls_enabled(false)


func _sequence_player_goes_live() -> void:
	# Let the opening identity and GO LIVE call-to-action read before activating it.
	await _hold(1.8)
	if not is_playing:
		return
	var go_live_button: Button = game.get("intro_primary_button") as Button
	if go_live_button:
		go_live_button.emit_signal("pressed")
	else:
		game.call("_start_run")
	_prepare_controlled_gameplay()
	await _hold(0.9)
	game.call("_add_chat", "nightowl", "WE ARE LIVE — the loft reveal is immaculate")
	await _hold(1.1)
	game.call("_add_chat", "pixelpigeon", "chat clocked the cyan lighting immediately")
	await _hold(1.1)
	game.call("_add_chat", "mod_moss", "Welcome in. Keep the stream upright.", false, "moderator")
	await _hold(2.2)


func _sequence_room_exploration() -> void:
	_start_controlled_gameplay()
	_set_player_pose(Vector3(4.35, 0.05, -3.12), Vector3(0.8, 1.0, -1.2))
	game.call("_add_chat", "shotcaller", "entryway tour starts clean", false, "system")
	await _hold(0.7)
	await _move_player(Vector3(1.25, 0.05, -0.65), Vector3(0.0, 0.9, -1.55), 3.6)
	await _hold(0.55)
	await _move_player(Vector3(2.85, 0.05, 0.55), Vector3(3.55, 1.0, 2.45), 3.2)
	await _hold(0.55)
	await _move_player(Vector3(0.15, 0.05, 0.85), Vector3(-3.4, 1.0, 3.35), 3.4)
	await _move_player(Vector3(-2.85, 0.05, 1.65), Vector3(-4.05, 1.03, 3.75), 3.7)
	await _hold(1.0)


func _sequence_interaction_moments() -> void:
	_start_controlled_gameplay()
	_set_player_pose(Vector3(1.25, 0.05, 0.45), Vector3(0.0, 0.52, -1.4))
	await _show_and_use_interaction("couch", "Ocean Teal Hero Couch", 1.35)
	await _move_player(Vector3(2.72, 0.05, 1.0), Vector3(2.7, 1.08, 2.4), 2.5)
	await _show_and_use_interaction("food", "MIDNIGHT SNACK", 1.35)
	await _move_player(Vector3(-2.75, 0.05, 1.9), Vector3(-4.08, 1.06, 4.0), 3.4)
	await _show_and_use_interaction("computer", "STREAM CONTROLS", 1.45)
	await _hold(1.0)


func _sequence_decision_moment() -> void:
	_start_controlled_gameplay()
	_set_player_pose(Vector3(0.1, 0.05, 0.6), Vector3(-0.3, 1.85, -4.65))
	game.call("_add_chat", "nightmod", "Heads up: chat escalation incoming.", false, "moderator")
	await _hold(1.2)
	game.set("event_index", 3)
	game.call("_show_event")
	await _hold(5.0)
	game.call("_choose_event", 1)
	player.set_controls_enabled(false)
	await _hold(2.2)


func _sequence_chat_reaction() -> void:
	_start_controlled_gameplay()
	_set_player_pose(Vector3(1.25, 0.05, 0.45), Vector3(0.0, 0.65, -1.45))
	game.call("_on_target_changed", "Ocean Teal Hero Couch")
	await _hold(1.0)
	player.interacted.emit("couch")
	game.call("_on_target_changed", "")
	await _hold(0.8)
	game.call("_add_chat", "cozybyte", "TEAL COUCH INTERMISSION LET'S GO")
	await _hold(0.8)
	game.call("_add_chat", "clipfarm", "the blanket placement has lore now")
	await _hold(0.8)
	game.call("_add_chat", "mod_moss", "Hydration break approved. Couch discourse contained.", false, "moderator")
	await _hold(0.8)
	game.call("_add_chat", "DONATION $5", "for the couch-cam production budget", true)
	await _hold(2.4)


func _show_and_use_interaction(id: String, label: String, prompt_hold: float) -> void:
	game.call("_on_target_changed", label)
	await _hold(prompt_hold)
	if not is_playing:
		return
	player.interacted.emit(id)
	game.call("_on_target_changed", "")
	await _hold(1.9)


func _start_controlled_gameplay() -> void:
	if not bool(game.get("active")):
		game.call("_start_run")
	_prepare_controlled_gameplay()


func _prepare_controlled_gameplay() -> void:
	player.set_controls_enabled(false)
	player.camera.current = true
	game.set("next_event", 9999.0)
	game.set("chat_clock", -1000.0)
	game.set("ui_paused", false)


func _set_player_pose(position: Vector3, focal_point: Vector3) -> void:
	player.global_position = position
	player.rotation = Vector3.ZERO
	player.camera.rotation = Vector3.ZERO
	var camera_position := player.camera.global_position
	player.camera.global_basis = Transform3D(Basis.IDENTITY, camera_position).looking_at(
		focal_point, Vector3.UP).basis


func _move_player(destination: Vector3, focal_point: Vector3, duration: float) -> void:
	var start_position: Vector3 = player.global_position
	var start_rotation: Quaternion = player.camera.global_basis.get_rotation_quaternion()
	var elapsed_time := 0.0
	while elapsed_time < duration and is_playing:
		var delta := get_process_delta_time()
		elapsed_time = minf(duration, elapsed_time + delta)
		var weight := _smootherstep(elapsed_time / duration)
		player.global_position = start_position.lerp(destination, weight)
		var camera_position := player.camera.global_position
		var desired_basis := Transform3D(Basis.IDENTITY, camera_position).looking_at(
			focal_point, Vector3.UP).basis
		var desired_rotation := desired_basis.get_rotation_quaternion()
		player.camera.global_basis = Basis(start_rotation.slerp(desired_rotation, weight).normalized())
		await get_tree().process_frame


func _hold(duration: float) -> void:
	var elapsed_time := 0.0
	while elapsed_time < duration and is_playing:
		elapsed_time += get_process_delta_time()
		await get_tree().process_frame


func _resolve_gameplay_nodes() -> void:
	game = get_parent()
	if game:
		player = game.get("player") as StreamerPlayer


func _smootherstep(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)

class_name CinematicGameplayDirector
extends Node3D

signal sequence_started(sequence_name: String, duration_seconds: float)
signal sequence_event(sequence_name: String, event_name: String, timeline_seconds: float)
signal sequence_finished(sequence_name: String)

const STREAM_START_MOMENT := "STREAM_START_MOMENT"
const ROOM_REVEAL := "ROOM_REVEAL"
const INTERACTION_MOMENT := "INTERACTION_MOMENT"
const MOD_ALERT_MOMENT := "MOD_ALERT_MOMENT"
const CHAOS_ESCALATION := "CHAOS_ESCALATION"
const CINEMATIC_UI_TEST := "CINEMATIC_UI_TEST"

const SEQUENCE_NAMES: Array[String] = [
	STREAM_START_MOMENT,
	ROOM_REVEAL,
	INTERACTION_MOMENT,
	MOD_ALERT_MOMENT,
	CHAOS_ESCALATION,
	CINEMATIC_UI_TEST,
]

@export var camera_controller_path := NodePath("CameraController")
@export var ui_animator_path := NodePath("CinematicUIAnimator")
@export var sound_cues_path := NodePath("CinematicSoundCues")

var game: Node
var player: StreamerPlayer
var camera_controller: CinematicCameraController
var ui_animator: CinematicUIAnimator
var sound_cues: CinematicSoundCues
var is_playing := false
var active_sequence := ""
var sequence_elapsed := 0.0
var event_history: Array[Dictionary] = []
var _run_generation := 0
var _gameplay_snapshot: Dictionary = {}
var _has_gameplay_snapshot := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_resolve_nodes")


func _process(delta: float) -> void:
	if not is_playing:
		return
	sequence_elapsed += delta
	if sound_cues:
		sound_cues.set_timeline_time(sequence_elapsed)


func get_sequence_names() -> Array[String]:
	return SEQUENCE_NAMES.duplicate()


func get_sequence_duration(sequence_name: String) -> float:
	var shot := get_node_or_null(NodePath(sequence_name)) as TrailerCameraShot
	return shot.duration_seconds if shot else 0.0


func play_sequence(sequence_name: String) -> bool:
	if is_playing:
		push_warning("A cinematic gameplay sequence is already running.")
		return false
	if _has_gameplay_snapshot:
		stop_sequence()
	_resolve_nodes()
	if sequence_name not in SEQUENCE_NAMES:
		push_warning("Unknown cinematic gameplay sequence: " + sequence_name)
		return false
	if game == null or player == null or camera_controller == null or ui_animator == null or sound_cues == null:
		push_warning("Cinematic gameplay sequence dependencies are unavailable.")
		return false
	var current_event: Dictionary = game.get("current_event")
	var minigame_type := str(game.get("minigame_type"))
	if bool(game.get("active")) and (bool(game.get("ui_paused")) or not current_event.is_empty() or not minigame_type.is_empty()):
		print_verbose("Finish the active gameplay event or minigame before starting a cinematic sequence.")
		return false
	var ending_panel: Control = game.get("ending_panel") as Control
	if ending_panel and ending_panel.visible:
		print_verbose("A cinematic sequence cannot start from the ending screen.")
		return false

	_capture_gameplay_state()
	_run_generation += 1
	var run_generation := _run_generation
	is_playing = true
	active_sequence = sequence_name
	sequence_elapsed = 0.0
	event_history.clear()
	sound_cues.reset_history()
	_trigger_event("begin")
	sequence_started.emit(sequence_name, get_sequence_duration(sequence_name))
	var completed := false
	match sequence_name:
		STREAM_START_MOMENT:
			completed = await _stream_start_moment(run_generation)
		ROOM_REVEAL:
			completed = await _room_reveal(run_generation)
		INTERACTION_MOMENT:
			completed = await _interaction_moment(run_generation)
		MOD_ALERT_MOMENT:
			completed = await _mod_alert_moment(run_generation)
		CHAOS_ESCALATION:
			completed = await _chaos_escalation(run_generation)
		CINEMATIC_UI_TEST:
			completed = await _cinematic_ui_test(run_generation)
	if not completed or not _is_run_current(run_generation):
		return false
	_trigger_event("end")
	is_playing = false
	sequence_finished.emit(sequence_name)
	return true


func stop_sequence() -> void:
	_run_generation += 1
	is_playing = false
	if sound_cues:
		sound_cues.stop_all()
	if ui_animator:
		ui_animator.set_cinematic_mode(false)
	if camera_controller:
		camera_controller.deactivate_cinematic_camera(true)
	_restore_gameplay_state()
	active_sequence = ""


func _stream_start_moment(run_generation: int) -> bool:
	_begin_take(STREAM_START_MOMENT, true)
	game.call("_clear_chat")
	ui_animator.set_overlay_visible(false)
	sound_cues.play_cue("footstep_soft")
	await _hold(0.42, run_generation)
	if not _is_run_current(run_generation):
		return false
	sound_cues.play_cue("footstep_soft")
	await _hold(0.48, run_generation)
	if not _is_run_current(run_generation):
		return false
	sound_cues.start_ambient_hum(-34.0)
	await _hold(0.28, run_generation)
	if not _is_run_current(run_generation):
		return false
	sound_cues.play_cue("ui_click")
	_trigger_event("stream_ui_online")
	await ui_animator.fade_in_overlay(0.48)
	if not _is_run_current(run_generation):
		return false
	await ui_animator.present_chat("mod_moss", "Signal is clean. You are live.", 0.18, false, "moderator")
	if not _is_run_current(run_generation):
		return false
	await ui_animator.present_chat("nightowl", "the desk push-in is immaculate", 0.62)
	if not _is_run_current(run_generation):
		return false
	await ui_animator.present_chat("pixelpigeon", "monitors up, ring light locked", 0.46)
	if not _is_run_current(run_generation):
		return false
	await ui_animator.animate_stat_delta("viewers", 84.0, 0.7)
	if not _is_run_current(run_generation):
		return false
	await _wait_until(6.65, run_generation)
	if not _is_run_current(run_generation):
		return false
	sound_cues.stop_ambient(0.25)
	await _wait_until(7.0, run_generation)
	return _is_run_current(run_generation)


func _room_reveal(run_generation: int) -> bool:
	_begin_take(ROOM_REVEAL, false)
	sound_cues.start_ambient_hum(-35.0)
	await _wait_until(3.55, run_generation)
	if not _is_run_current(run_generation):
		return false
	_trigger_event("live_sign_light_breath")
	await _pulse_live_light(run_generation)
	if not _is_run_current(run_generation):
		return false
	await _wait_until(7.65, run_generation)
	if not _is_run_current(run_generation):
		return false
	sound_cues.stop_ambient(0.25)
	await _wait_until(8.0, run_generation)
	return _is_run_current(run_generation)


func _interaction_moment(run_generation: int) -> bool:
	_begin_take(INTERACTION_MOMENT, true)
	player.global_position = Vector3(1.25, 0.05, 0.45)
	await _move_player_slight(Vector3(1.05, 0.05, 0.32), 0.85, run_generation)
	if not _is_run_current(run_generation):
		return false
	game.call("_on_target_changed", "Ocean Teal Hero Couch")
	_trigger_event("interaction_prompt_visible")
	await _wait_until(1.65, run_generation)
	if not _is_run_current(run_generation):
		return false
	sound_cues.play_cue("interaction_click")
	var state: Dictionary = game.get("state")
	var hype_before := float(state.hype)
	player.interacted.emit("couch")
	var hype_after := float(state.hype)
	state.hype = hype_before
	game.call("_on_target_changed", "")
	_trigger_event("couch_interacted")
	await ui_animator.animate_stat_delta("hype", hype_after - hype_before, 0.65)
	if not _is_run_current(run_generation):
		return false
	await ui_animator.present_chat("cozybyte", "couch break landed exactly on cue", 0.08)
	if not _is_run_current(run_generation):
		return false
	await ui_animator.present_chat("clipfarm", "soft launch of the lounge arc", 0.52)
	if not _is_run_current(run_generation):
		return false
	await _wait_until(6.5, run_generation)
	return _is_run_current(run_generation)


func _mod_alert_moment(run_generation: int) -> bool:
	_begin_take(MOD_ALERT_MOMENT, true)
	await ui_animator.present_chat("nightmod", "Hold. Something is moving in chat.", 0.55, false, "moderator")
	if not _is_run_current(run_generation):
		return false
	await _wait_until(1.35, run_generation)
	if not _is_run_current(run_generation):
		return false
	sound_cues.play_cue("mod_alert")
	game.set("event_index", 3)
	_show_cinematic_event()
	var event_panel: Control = game.get("event_panel") as Control
	ui_animator.animate_alert(event_panel)
	_trigger_event("mod_alert_visible")
	camera_controller.stop_path_playback()
	await _hold(0.48, run_generation)
	if not _is_run_current(run_generation):
		return false
	camera_controller.start_path_playback(false)
	_trigger_event("camera_pause_released")
	await _wait_until(5.75, run_generation)
	if not _is_run_current(run_generation):
		return false
	game.call("_choose_event", 0)
	player.set_controls_enabled(false)
	await _wait_until(7.0, run_generation)
	return _is_run_current(run_generation)


func _chaos_escalation(run_generation: int) -> bool:
	_begin_take(CHAOS_ESCALATION, true)
	sound_cues.start_ambient_hum(-37.0)
	ui_animator.chat_activity_multiplier = 1.0
	await ui_animator.present_chat("mildpanic", "wait did the LIVE sign blink", 0.48)
	if not _is_run_current(run_generation):
		return false
	ui_animator.chat_activity_multiplier = 1.2
	await ui_animator.present_chat("lorekeeper", "02:17 again. timestamping this.", 0.42)
	if not _is_run_current(run_generation):
		return false
	sound_cues.play_cue("chaos_glitch")
	_trigger_event("signal_distortion")
	await ui_animator.present_chat("DONATION $5", "for the conspiracy corkboard", 0.34, true)
	if not _is_run_current(run_generation):
		return false
	ui_animator.chat_activity_multiplier = 1.45
	await ui_animator.present_chat("pixelpigeon", "chat is connecting dots that are not there", 0.32)
	if not _is_run_current(run_generation):
		return false
	await ui_animator.animate_stat_delta("controversy", 9.0, 0.75)
	if not _is_run_current(run_generation):
		return false
	await ui_animator.present_chat("mod_moss", "Slow mode is on. Breathe.", 0.22, false, "moderator")
	if not _is_run_current(run_generation):
		return false
	await _wait_until(6.95, run_generation)
	if not _is_run_current(run_generation):
		return false
	sound_cues.stop_ambient(0.22)
	await _wait_until(7.5, run_generation)
	return _is_run_current(run_generation)


func _cinematic_ui_test(run_generation: int) -> bool:
	_begin_take(CINEMATIC_UI_TEST, true)
	game.call("_on_target_changed", "Ocean Teal Hero Couch")
	_trigger_event("idle_prompt_state")
	await _wait_until(1.15, run_generation)
	if not _is_run_current(run_generation):
		return false
	game.call("_on_target_changed", "")
	await ui_animator.present_chat("framecheck", "overlay motion check: readable", 0.12)
	if not _is_run_current(run_generation):
		return false
	await ui_animator.present_chat("nightowl", "chat cadence feels live", 0.5)
	if not _is_run_current(run_generation):
		return false
	_trigger_event("active_chat_state")
	await ui_animator.animate_stat_delta("hype", 14.0, 0.9)
	if not _is_run_current(run_generation):
		return false
	_trigger_event("stat_change_state")
	await _wait_until(4.45, run_generation)
	if not _is_run_current(run_generation):
		return false
	sound_cues.play_cue("mod_alert")
	game.set("event_index", 3)
	_show_cinematic_event()
	await ui_animator.animate_alert(game.get("event_panel") as Control)
	if not _is_run_current(run_generation):
		return false
	_trigger_event("alert_state")
	await _wait_until(6.65, run_generation)
	if not _is_run_current(run_generation):
		return false
	game.call("_choose_event", 0)
	player.set_controls_enabled(false)
	await _wait_until(8.0, run_generation)
	return _is_run_current(run_generation)


func _begin_take(sequence_name: String, show_ui: bool) -> void:
	if not bool(game.get("active")):
		game.call("_start_run")
	player.set_controls_enabled(false)
	game.set("next_event", 9999.0)
	game.set("chat_clock", -1000.0)
	game.set("ui_paused", false)
	ui_animator.bind_game(game)
	ui_animator.set_cinematic_mode(true)
	ui_animator.chat_activity_multiplier = 1.0
	ui_animator.set_overlay_visible(show_ui)
	for modal_property in ["event_panel", "mini_panel", "ending_panel", "prompt_panel"]:
		var modal: Control = game.get(modal_property) as Control
		if modal:
			modal.hide()
	var shot := get_node(sequence_name) as TrailerCameraShot
	var path := shot.get_camera_path()
	camera_controller.deactivate_cinematic_camera(true)
	camera_controller.camera_path_path = NodePath()
	camera_controller.camera_path = path
	camera_controller.progress = 0.0
	var motion_duration := shot.duration_seconds - 0.48 if sequence_name == MOD_ALERT_MOMENT else shot.duration_seconds
	camera_controller.movement_speed = path.get_length() / motion_duration
	camera_controller.speed_multiplier = 1.0
	camera_controller.ease_in = shot.ease_in
	camera_controller.ease_out = shot.ease_out
	camera_controller.rotation_smoothing = shot.rotation_smoothing
	camera_controller.field_of_view = shot.fov_start
	camera_controller.field_of_view_end = shot.fov_end
	camera_controller.sway_enabled = shot.sway_enabled
	camera_controller.sway_position_amount = shot.sway_position_amount
	camera_controller.sway_rotation_degrees = shot.sway_rotation_degrees
	camera_controller.sway_frequency = shot.sway_frequency
	camera_controller.set_look_target_world_position(shot.focal_point)
	camera_controller.activate_cinematic_camera_immediate()
	camera_controller.start_path_playback(true)


func _move_player_slight(destination: Vector3, duration: float, run_generation: int) -> void:
	var start := player.global_position
	var elapsed := 0.0
	while elapsed < duration and _is_run_current(run_generation):
		elapsed = minf(duration, elapsed + get_process_delta_time())
		var t := elapsed / duration
		var weight := t * t * (3.0 - 2.0 * t)
		player.global_position = start.lerp(destination, weight)
		await get_tree().process_frame


func _pulse_live_light(run_generation: int) -> void:
	var light := game.get_node_or_null("CyanLiveNeonGlow") as OmniLight3D
	if light == null:
		return
	var original_energy := light.light_energy
	var elapsed := 0.0
	var duration := 0.8
	while elapsed < duration and _is_run_current(run_generation):
		elapsed = minf(duration, elapsed + get_process_delta_time())
		var normalized := elapsed / duration
		light.light_energy = original_energy * (1.0 + sin(normalized * PI) * 0.1)
		await get_tree().process_frame
	light.light_energy = original_energy


func _trigger_event(event_name: String) -> void:
	event_history.append({"name": event_name, "time": sequence_elapsed})
	sequence_event.emit(active_sequence, event_name, sequence_elapsed)


func _wait_until(target_time: float, run_generation: int) -> void:
	while sequence_elapsed < target_time and _is_run_current(run_generation):
		await get_tree().process_frame


func _hold(duration: float, run_generation: int) -> void:
	var target := sequence_elapsed + duration
	await _wait_until(target, run_generation)


func _is_run_current(run_generation: int) -> bool:
	return is_playing and run_generation == _run_generation


func _show_cinematic_event() -> void:
	var reduced_motion_before := bool(game.get("reduced_motion"))
	game.set("reduced_motion", true)
	game.call("_show_event")
	game.set("reduced_motion", reduced_motion_before)


func _capture_gameplay_state() -> void:
	var state: Dictionary = game.get("state")
	var current_event: Dictionary = game.get("current_event")
	var interaction_cooldowns: Dictionary = game.get("interaction_cooldowns")
	var content_history: Array = game.get("content_history")
	var modal_visibility := {}
	for modal_property in ["event_panel", "mini_panel", "ending_panel", "prompt_panel"]:
		var modal: Control = game.get(modal_property) as Control
		modal_visibility[modal_property] = modal.visible if modal else false
	var hud: Control = game.get("gameplay_hud_root") as Control
	var intro: Control = game.get("intro") as Control
	var prompt_target_label: Label = game.get("prompt_target_label") as Label
	var live_light := game.get_node_or_null("CyanLiveNeonGlow") as OmniLight3D
	_gameplay_snapshot = {
		"active": bool(game.get("active")),
		"ui_paused": bool(game.get("ui_paused")),
		"next_event": float(game.get("next_event")),
		"chat_clock": float(game.get("chat_clock")),
		"elapsed": float(game.get("elapsed")),
		"event_index": int(game.get("event_index")),
		"event_deadline": float(game.get("event_deadline")),
		"current_event": current_event.duplicate(true),
		"state": state.duplicate(true),
		"interaction_cooldowns": interaction_cooldowns.duplicate(true),
		"content_history": content_history.duplicate(true),
		"chat_rows": _capture_chat_rows(),
		"chat_scroll": _get_chat_scroll_position(),
		"current_zone": str(game.get("current_zone")),
		"last_zone": str(game.get("last_zone")),
		"current_target_label": str(game.get("current_target_label")),
		"prompt_target_text": prompt_target_label.text if prompt_target_label else "",
		"player_transform": player.global_transform,
		"controls_enabled": player.controls_enabled,
		"hud_visible": hud.visible if hud else false,
		"hud_modulate": hud.modulate if hud else Color.WHITE,
		"intro_visible": intro.visible if intro else false,
		"modal_visibility": modal_visibility,
		"live_light_energy": live_light.light_energy if live_light else -1.0,
	}
	_has_gameplay_snapshot = true


func _restore_gameplay_state() -> void:
	if not _has_gameplay_snapshot or game == null or player == null:
		return
	game.set("active", _gameplay_snapshot.active)
	game.set("ui_paused", _gameplay_snapshot.ui_paused)
	game.set("next_event", _gameplay_snapshot.next_event)
	game.set("chat_clock", _gameplay_snapshot.chat_clock)
	game.set("elapsed", _gameplay_snapshot.elapsed)
	game.set("event_index", _gameplay_snapshot.event_index)
	game.set("event_deadline", _gameplay_snapshot.event_deadline)
	game.set("current_event", (_gameplay_snapshot.current_event as Dictionary).duplicate(true))
	game.set("state", (_gameplay_snapshot.state as Dictionary).duplicate(true))
	game.set("interaction_cooldowns", (_gameplay_snapshot.interaction_cooldowns as Dictionary).duplicate(true))
	game.set("content_history", (_gameplay_snapshot.content_history as Array).duplicate(true))
	_restore_chat_rows(_gameplay_snapshot.chat_rows as Array, int(_gameplay_snapshot.chat_scroll))
	game.set("current_zone", _gameplay_snapshot.current_zone)
	game.set("last_zone", _gameplay_snapshot.last_zone)
	game.set("current_target_label", _gameplay_snapshot.current_target_label)
	var prompt_target_label: Label = game.get("prompt_target_label") as Label
	if prompt_target_label:
		prompt_target_label.text = str(_gameplay_snapshot.prompt_target_text)
	player.global_transform = _gameplay_snapshot.player_transform
	player.set_controls_enabled(_gameplay_snapshot.controls_enabled)
	var hud: Control = game.get("gameplay_hud_root") as Control
	if hud:
		hud.visible = _gameplay_snapshot.hud_visible
		hud.modulate = _gameplay_snapshot.hud_modulate
	var intro: Control = game.get("intro") as Control
	if intro:
		intro.visible = _gameplay_snapshot.intro_visible
	var modal_visibility: Dictionary = _gameplay_snapshot.modal_visibility
	for modal_property in modal_visibility:
		var modal: Control = game.get(modal_property) as Control
		if modal:
			modal.visible = bool(modal_visibility[modal_property])
	var live_light := game.get_node_or_null("CyanLiveNeonGlow") as OmniLight3D
	if live_light and float(_gameplay_snapshot.live_light_energy) >= 0.0:
		live_light.light_energy = float(_gameplay_snapshot.live_light_energy)
	_gameplay_snapshot.clear()
	_has_gameplay_snapshot = false


func _capture_chat_rows() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var chat_box: VBoxContainer = game.get("chat_box") as VBoxContainer
	if chat_box == null:
		return rows
	for child in chat_box.get_children():
		var row := child as Control
		if row == null:
			continue
		var kind := str(row.get_meta("chat_kind", "viewer"))
		var content := row.get_child(0) as VBoxContainer if row.get_child_count() > 0 else null
		if content == null:
			continue
		var message_label := content.get_node_or_null("Message") as Label
		var labels: Array[Label] = []
		var header := content.get_child(0) as HBoxContainer if content.get_child_count() > 0 else null
		if header:
			for header_child in header.get_children():
				if header_child is Label:
					labels.append(header_child as Label)
		if message_label == null or labels.is_empty():
			continue
		var user := labels[0].text
		if kind != "viewer" and labels.size() > 1:
			user = labels.back().text
		if kind == "donation":
			user = "DONATION " + user
		rows.append({
			"user": user,
			"message": message_label.text,
			"donation": kind == "donation",
			"kind": kind,
		})
	return rows


func _restore_chat_rows(rows: Array, scroll_position: int) -> void:
	var reduced_motion_before := bool(game.get("reduced_motion"))
	game.set("reduced_motion", true)
	game.call("_clear_chat")
	for entry_variant in rows:
		var entry: Dictionary = entry_variant
		game.call("_add_chat", str(entry.user), str(entry.message), bool(entry.donation), str(entry.kind))
	game.set("reduced_motion", reduced_motion_before)
	_restore_chat_scroll_deferred(scroll_position)


func _restore_chat_scroll_deferred(scroll_position: int) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	if game == null:
		return
	var chat_scroll: ScrollContainer = game.get("chat_scroll") as ScrollContainer
	if chat_scroll:
		chat_scroll.scroll_vertical = scroll_position


func _get_chat_scroll_position() -> int:
	var chat_scroll: ScrollContainer = game.get("chat_scroll") as ScrollContainer
	return chat_scroll.scroll_vertical if chat_scroll else 0


func _resolve_nodes() -> void:
	game = get_parent()
	if game:
		player = game.get("player") as StreamerPlayer
	camera_controller = get_node_or_null(camera_controller_path) as CinematicCameraController
	ui_animator = get_node_or_null(ui_animator_path) as CinematicUIAnimator
	sound_cues = get_node_or_null(sound_cues_path) as CinematicSoundCues
	if ui_animator and game:
		ui_animator.bind_game(game)

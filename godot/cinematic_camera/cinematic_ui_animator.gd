class_name CinematicUIAnimator
extends Node

signal chat_message_presented(user: String, message: String)
signal stat_animation_finished(stat_name: String, value: float)
signal alert_animation_finished

var game: Node
var cinematic_mode := false
var chat_activity_multiplier := 1.0
var chat_history: Array[Dictionary] = []
var stat_history: Array[Dictionary] = []
var alert_count := 0
var _prompt_clock := 0.0
var _animation_generation := 0


func _process(delta: float) -> void:
	if not cinematic_mode or game == null or bool(game.get("reduced_motion")):
		return
	_prompt_clock += delta
	var prompt: Control = game.get("prompt_panel") as Control
	if prompt and prompt.visible:
		prompt.self_modulate.a = 0.965 + sin(_prompt_clock * 2.4) * 0.035


func bind_game(game_node: Node) -> void:
	game = game_node


func set_cinematic_mode(enabled: bool) -> void:
	_animation_generation += 1
	if enabled and not cinematic_mode:
		chat_history.clear()
		stat_history.clear()
		alert_count = 0
	cinematic_mode = enabled
	_prompt_clock = 0.0
	if game == null:
		return
	var prompt: Control = game.get("prompt_panel") as Control
	if prompt:
		prompt.self_modulate = Color.WHITE
	if not enabled:
		var hud: Control = game.get("gameplay_hud_root") as Control
		if hud:
			hud.modulate = Color.WHITE
			hud.show()
		for modal_property in ["event_panel", "mini_panel", "ending_panel", "prompt_panel"]:
			var modal: Control = game.get(modal_property) as Control
			if modal:
				modal.scale = Vector2.ONE
				modal.modulate = Color.WHITE
				modal.self_modulate = Color.WHITE
		var labels: Dictionary = game.get("stat_labels")
		var bars: Dictionary = game.get("stat_bars")
		for collection in [labels, bars]:
			for control: Control in collection.values():
				if control:
					control.scale = Vector2.ONE


func fade_in_overlay(duration := 0.45) -> void:
	if game == null:
		return
	var hud: Control = game.get("gameplay_hud_root") as Control
	if hud == null:
		return
	hud.show()
	hud.modulate.a = 0.0
	if bool(game.get("reduced_motion")):
		hud.modulate.a = 1.0
		return
	var generation := _animation_generation
	var elapsed := 0.0
	while elapsed < duration and _is_animation_current(generation):
		elapsed = minf(duration, elapsed + get_process_delta_time())
		hud.modulate.a = 1.0 - pow(1.0 - elapsed / duration, 2.0)
		await get_tree().process_frame


func set_overlay_visible(visible: bool) -> void:
	if game == null:
		return
	var hud: Control = game.get("gameplay_hud_root") as Control
	if hud:
		hud.visible = visible


func present_chat(
	user: String,
	message: String,
	delay_seconds := 0.0,
	donation := false,
	kind := ""
) -> void:
	var generation := _animation_generation
	if delay_seconds > 0.0:
		await get_tree().create_timer(delay_seconds / maxf(0.25, chat_activity_multiplier)).timeout
	if not _is_animation_current(generation) or game == null:
		return
	var chat_box: VBoxContainer = game.get("chat_box") as VBoxContainer
	var reduced_motion_before := bool(game.get("reduced_motion"))
	game.set("reduced_motion", true)
	game.call("_add_chat", user, message, donation, kind)
	game.set("reduced_motion", reduced_motion_before)
	if chat_box and chat_box.get_child_count() > 0:
		var row := chat_box.get_child(chat_box.get_child_count() - 1) as Control
		if reduced_motion_before:
			row.modulate.a = 1.0
		else:
			row.modulate.a = 0.0
			_fade_chat_row(row, generation)
	chat_message_presented.emit(user, message)
	chat_history.append({"user": user, "message": message})


func animate_stat_delta(stat_name: String, delta_value: float, duration := 0.8) -> void:
	if game == null:
		return
	var state: Dictionary = game.get("state")
	if not state.has(stat_name):
		return
	var start_value := float(state[stat_name])
	var target_value := maxf(0.0, start_value + delta_value)
	if stat_name not in ["viewers", "money"]:
		target_value = minf(100.0, target_value)
	var generation := _animation_generation
	if bool(game.get("reduced_motion")):
		state[stat_name] = target_value
		stat_history.append({"name": stat_name, "from": start_value, "to": target_value})
		stat_animation_finished.emit(stat_name, target_value)
		return
	var elapsed := 0.0
	while elapsed < duration and _is_animation_current(generation):
		elapsed = minf(duration, elapsed + get_process_delta_time())
		var weight := _smootherstep(elapsed / duration)
		state[stat_name] = lerpf(start_value, target_value, weight)
		await get_tree().process_frame
	if not _is_animation_current(generation):
		return
	state[stat_name] = target_value
	_pulse_stat(stat_name, generation)
	stat_history.append({"name": stat_name, "from": start_value, "to": target_value})
	stat_animation_finished.emit(stat_name, target_value)


func animate_alert(panel: Control) -> void:
	if panel == null:
		return
	alert_count += 1
	panel.pivot_offset = panel.size * 0.5
	if bool(game.get("reduced_motion")):
		panel.scale = Vector2.ONE
		panel.modulate = Color.WHITE
		panel.self_modulate = Color.WHITE
		alert_animation_finished.emit()
		return
	var generation := _animation_generation
	panel.scale = Vector2(0.965, 0.965)
	panel.modulate.a = 0.82
	panel.self_modulate = Color(1.08, 1.04, 0.96, 1.0)
	var elapsed := 0.0
	while elapsed < 0.13 and _is_animation_current(generation):
		elapsed = minf(0.13, elapsed + get_process_delta_time())
		var weight := 1.0 - pow(1.0 - elapsed / 0.13, 3.0)
		panel.scale = Vector2(0.965, 0.965).lerp(Vector2(1.012, 1.012), weight)
		panel.modulate.a = lerpf(0.82, 1.0, weight)
		await get_tree().process_frame
	if not _is_animation_current(generation):
		return
	elapsed = 0.0
	while elapsed < 0.28 and _is_animation_current(generation):
		elapsed = minf(0.28, elapsed + get_process_delta_time())
		panel.scale = Vector2(1.012, 1.012).lerp(Vector2.ONE, _smootherstep(minf(1.0, elapsed / 0.16)))
		panel.self_modulate = Color(1.08, 1.04, 0.96, 1.0).lerp(Color.WHITE, _smootherstep(elapsed / 0.28))
		await get_tree().process_frame
	if not _is_animation_current(generation):
		return
	panel.scale = Vector2.ONE
	panel.modulate.a = 1.0
	panel.self_modulate = Color.WHITE
	alert_animation_finished.emit()


func _pulse_stat(stat_name: String, generation: int) -> void:
	var labels: Dictionary = game.get("stat_labels")
	var bars: Dictionary = game.get("stat_bars")
	var label: Control = labels.get(stat_name) as Control
	var bar: Control = bars.get(stat_name) as Control
	for control in [label, bar]:
		if control == null:
			continue
		control.pivot_offset = control.size * 0.5
		_pulse_control(control, generation)


func _fade_chat_row(row: Control, generation: int) -> void:
	var elapsed := 0.0
	while elapsed < 0.18 and _is_animation_current(generation) and is_instance_valid(row):
		elapsed = minf(0.18, elapsed + get_process_delta_time())
		row.modulate.a = 1.0 - pow(1.0 - elapsed / 0.18, 2.0)
		await get_tree().process_frame
	if _is_animation_current(generation) and is_instance_valid(row):
		row.modulate.a = 1.0


func _pulse_control(control: Control, generation: int) -> void:
	var elapsed := 0.0
	while elapsed < 0.28 and _is_animation_current(generation) and is_instance_valid(control):
		elapsed = minf(0.28, elapsed + get_process_delta_time())
		var normalized := elapsed / 0.28
		control.scale = Vector2.ONE * (1.0 + sin(normalized * PI) * 0.045)
		await get_tree().process_frame
	if _is_animation_current(generation) and is_instance_valid(control):
		control.scale = Vector2.ONE


func _is_animation_current(generation: int) -> bool:
	return cinematic_mode and generation == _animation_generation


func _smootherstep(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)

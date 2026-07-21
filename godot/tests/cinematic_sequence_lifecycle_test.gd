extends SceneTree

var canon_test_save_path := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://main.tscn")
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	await physics_frame
	canon_test_save_path = "user://audience_canon_cinematic_lifecycle_%s.json" % str(Time.get_ticks_usec())
	var canon_manager: Node = game.get("audience_canon_manager")
	if canon_manager:
		canon_manager.call("set_storage_path_for_tests", canon_test_save_path)
	game.call("_start_run")
	await process_frame
	game.set("last_zone", game.get("current_zone"))
	game.set("next_event", 41.0)
	game.set("chat_clock", 1.25)
	game.set("elapsed", 10.0)
	var director := game.get_node_or_null("CinematicGameplaySequences") as CinematicGameplayDirector
	var player: StreamerPlayer = game.get("player") as StreamerPlayer
	if director == null or player == null:
		_fail("Cinematic sequence lifecycle dependencies are missing.")
		return
	var original_transform := player.global_transform
	var original_chat := _chat_messages(game)
	var cancel_timer := create_timer(0.65)
	cancel_timer.timeout.connect(director.stop_sequence, CONNECT_ONE_SHOT)
	var completed: bool = await director.play_sequence(CinematicGameplayDirector.STREAM_START_MOMENT)
	if completed:
		_fail("A cancelled sequence reported successful completion.")
		return
	var restored_xz := Vector2(player.global_position.x, player.global_position.z)
	var original_xz := Vector2(original_transform.origin.x, original_transform.origin.z)
	if restored_xz.distance_to(original_xz) > 0.01:
		_fail("Player horizontal transform was not restored after cancellation.")
		return
	await create_timer(1.0).timeout
	if director.is_playing or not director.active_sequence.is_empty():
		_fail("Cancelled sequence remained active.")
		return
	if director.event_history.size() != 1 or str(director.event_history[0].name) != "begin":
		_fail("Cancelled sequence emitted a late timeline event.")
		return
	if not bool(game.get("active")) or bool(game.get("ui_paused")):
		_fail("Gameplay active/pause state was not restored.")
		return
	if not player.controls_enabled or not player.camera.current:
		_fail("Gameplay controls or camera were not restored.")
		return
	if absf(float(game.get("next_event")) - 41.0) > 0.001:
		_fail("Gameplay event schedule was not restored.")
		return
	if float(game.get("chat_clock")) < 1.25 or float(game.get("chat_clock")) > 2.5:
		_fail("Gameplay chat schedule was not restored.")
		return
	if _chat_messages(game) != original_chat:
		_fail("Gameplay chat transcript was not restored: %s -> %s" % [original_chat, _chat_messages(game)])
		return
	game.call("_on_target_changed", "Original Gameplay Target")
	var prompt_target_label: Label = game.get("prompt_target_label") as Label
	var prompt_restore_timer := create_timer(0.45)
	prompt_restore_timer.timeout.connect(director.stop_sequence, CONNECT_ONE_SHOT)
	var ui_test_completed: bool = await director.play_sequence(CinematicGameplayDirector.CINEMATIC_UI_TEST)
	if ui_test_completed or prompt_target_label == null or prompt_target_label.text != "Original Gameplay Target":
		_fail("Gameplay interaction prompt was not restored after cinematic staging.")
		return
	game.set("ui_paused", true)
	game.set("current_event", {})
	var started_over_modal: bool = await director.play_sequence(CinematicGameplayDirector.MOD_ALERT_MOMENT)
	if started_over_modal:
		_fail("A cinematic sequence started over an active gameplay modal.")
		return
	print("CINEMATIC_SEQUENCE_LIFECYCLE PASS stop_cancel_restore=true")
	game.queue_free()
	await process_frame
	_cleanup_test_save()
	quit(0)


func _fail(message: String) -> void:
	push_error("Cinematic sequence lifecycle test failed: " + message)
	_cleanup_test_save()
	quit(1)


func _cleanup_test_save() -> void:
	if not canon_test_save_path.is_empty() and FileAccess.file_exists(canon_test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(canon_test_save_path))


func _chat_messages(game: Node) -> Array[String]:
	var messages: Array[String] = []
	var chat_box: VBoxContainer = game.get("chat_box") as VBoxContainer
	if chat_box:
		for row in chat_box.get_children():
			var message := row.find_child("Message", true, false) as Label
			if message:
				messages.append(message.text)
	return messages

extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")

var failures: Array[String] = []
var test_save_path := ""
var use_backend := false


func _initialize() -> void:
	use_backend = "--backend" in OS.get_cmdline_user_args()
	call_deferred("_run")


func _run() -> void:
	test_save_path = "user://audience_canon_game_integration_%s.json" % str(Time.get_ticks_usec())
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(6)

	var manager: Node = game.get("audience_canon_manager")
	_check(manager != null, "Main did not create its additive AudienceCanonManager")
	if manager == null:
		await _finish(game)
		return
	manager.call("set_storage_path_for_tests", test_save_path)
	manager.call(
		"configure_runtime",
		"backend" if use_backend else "scripted",
		"http://127.0.0.1:8787/api/audience/canonize"
	)

	game.call("_start_run")
	await _wait_frames(3)
	game.set_process(false)
	game.set("elapsed", 8.0)
	game.call("_on_interacted", "couch")
	game.set("elapsed", 45.0)
	game.call("_on_interacted", "couch")
	game.call("_on_interacted", "clue")

	var stats_before: Dictionary = (game.get("state") as Dictionary).duplicate(true)
	game.set("elapsed", 180.0)
	game.call("_end_game", "success")
	if use_backend:
		await _wait_for_result(game, 720)
	else:
		await _wait_frames(4)

	var result: Dictionary = game.get("audience_canon_last_result")
	_check(not result.is_empty(), "A completed stream did not produce a validated canon result")
	_check(str(result.get("status", "")) == "created", "Meaningful verified events did not create canon")
	_check(
		str(result.get("source", "")) == ("mock" if use_backend else "scripted_fallback"),
		"Unexpected canon source for the selected integration mode"
	)
	_check((game.get("state") as Dictionary) == stats_before, "Canonization modified script-authoritative gameplay stats")
	_check(manager.call("get_saved_memories").size() == 1, "Validated canon was not saved")

	var recap_panel: Control = game.get("audience_canon_recap_panel")
	_check(recap_panel != null and recap_panel.visible, "End-of-stream recap UI did not appear")
	if recap_panel:
		_check(str(recap_panel.get_meta("presentation_state", "")) == "created", "Recap UI did not show the validated created state")

	game.call("_reset_state")
	game.call("_start_run")
	game.set_process(false)
	await _wait_frames(5)
	_check(_chat_contains(game, "A regular remembers something from the last stream."), "Next stream did not announce a saved callback")
	_check(_chat_contains_any_saved_callback(game, manager.call("get_saved_memories")), "Next stream did not display a saved persona callback")
	var recalled_memories: Array = manager.call("get_saved_memories")
	_check(int((recalled_memories[0] as Dictionary).get("times_recalled", 0)) == 1, "Recall counter was not incremented exactly once")

	game.call("_reset_state")
	game.call("_start_run")
	game.set_process(false)
	await _wait_frames(5)
	_check(not _chat_contains(game, "A regular remembers something from the last stream."), "Recall cooldown allowed the same canon in consecutive sessions")
	var cooled_memories: Array = manager.call("get_saved_memories")
	_check(int((cooled_memories[0] as Dictionary).get("times_recalled", 0)) == 1, "Cooldown session changed recall count")
	var restart_button := recap_panel.find_child("AudienceCanonRestartButton", true, false) as Button
	_check(restart_button != null, "Recap has no usable restart action")
	if restart_button:
		restart_button.emit_signal("pressed")
		await _wait_frames(3)
		_check(not bool(game.get("active")), "Recap restart did not reset the active stream")
		_check((game.get("intro") as Control).visible, "Recap restart did not restore the intro")

	await _finish(game)


func _wait_for_result(game: Node, max_frames: int) -> void:
	for _frame in range(max_frames):
		if not (game.get("audience_canon_last_result") as Dictionary).is_empty():
			return
		await process_frame
	_check(false, "Backend canonization timed out in the integration test")


func _chat_contains(game: Node, expected: String) -> bool:
	var chat_box: VBoxContainer = game.get("chat_box")
	for row in chat_box.get_children():
		var message := row.find_child("Message", true, false) as Label
		if message and message.text == expected:
			return true
	return false


func _chat_contains_any_saved_callback(game: Node, memories: Array) -> bool:
	for memory_value in memories:
		var memory: Dictionary = memory_value
		for callback_value in memory.get("viewer_callbacks", []):
			var callback: Dictionary = callback_value
			if _chat_contains(game, str(callback.get("callback_line", ""))):
				return true
	return false


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("AUDIENCE_CANON_GAME_INTEGRATION: " + message)


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await process_frame


func _finish(game: Node) -> void:
	if game:
		game.queue_free()
		await process_frame
	if not test_save_path.is_empty() and FileAccess.file_exists(test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path))
	if failures.is_empty():
		print("AUDIENCE_CANON_GAME_INTEGRATION PASS (mode=%s)" % ("backend_mock" if use_backend else "scripted"))
		quit(0)
	else:
		print("AUDIENCE_CANON_GAME_INTEGRATION FAILURES=", failures.size())
		quit(1)

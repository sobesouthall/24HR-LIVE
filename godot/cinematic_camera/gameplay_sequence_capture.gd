extends SceneTree

var _requested_sequence := GameplayRecordingDirector.PLAYER_GOES_LIVE


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--sequence="):
			_requested_sequence = argument.trim_prefix("--sequence=")
	call_deferred("_capture")


func _capture() -> void:
	var packed: PackedScene = load("res://main.tscn")
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	var director := game.get_node_or_null("GameplayRecordingDirector") as GameplayRecordingDirector
	if director == null:
		push_error("GameplayRecordingDirector is missing from the main apartment.")
		quit(1)
		return
	var completed: bool = await director.play_sequence(_requested_sequence)
	await process_frame
	if not completed:
		push_error("Gameplay sequence failed: " + _requested_sequence)
		quit(1)
		return
	print("GAMEPLAY_SEQUENCE_CAPTURE PASS sequence=" + _requested_sequence)
	quit(0)

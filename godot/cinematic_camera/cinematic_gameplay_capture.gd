extends SceneTree

var _requested_sequence := CinematicGameplayDirector.STREAM_START_MOMENT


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
	var director := game.get_node_or_null("CinematicGameplaySequences") as CinematicGameplayDirector
	if director == null:
		push_error("CinematicGameplaySequences is missing from the main apartment.")
		quit(1)
		return
	var completed: bool = await director.play_sequence(_requested_sequence)
	if not completed:
		push_error("Cinematic gameplay sequence failed: " + _requested_sequence)
		quit(1)
		return
	print("CINEMATIC_GAMEPLAY_CAPTURE PASS sequence=" + _requested_sequence)
	quit(0)

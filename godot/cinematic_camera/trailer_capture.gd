extends SceneTree

var _requested_shot := "APARTMENT_WIDE_INTRO"


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--shot="):
			_requested_shot = argument.trim_prefix("--shot=")
	call_deferred("_capture")


func _capture() -> void:
	var packed: PackedScene = load("res://main.tscn")
	var game := packed.instantiate()
	root.add_child(game)
	_hide_canvas_layers(game)
	await process_frame
	var director := game.get_node_or_null("TrailerCameraPaths") as TrailerShotDirector
	if director == null or not director.play_shot(_requested_shot):
		push_error("Could not start trailer shot: " + _requested_shot)
		quit(1)
		return
	# Movie Maker runs deterministic fixed-rate frames, independent of render speed.
	while director.controller.is_playing or director.controller.mode == CinematicCameraController.CameraMode.BLENDING_IN:
		await process_frame
	await process_frame
	print("TRAILER_CAPTURE PASS shot=" + _requested_shot)
	quit(0)


func _hide_canvas_layers(node: Node) -> void:
	if node is CanvasLayer:
		node.visible = false
	for child in node.get_children():
		_hide_canvas_layers(child)

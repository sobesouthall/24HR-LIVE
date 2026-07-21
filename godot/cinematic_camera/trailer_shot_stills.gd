extends SceneTree

const OUTPUT_DIR := "res://trailer_exports/stills"


func _initialize() -> void:
	call_deferred("_capture_stills")


func _capture_stills() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	var packed: PackedScene = load("res://main.tscn")
	var game := packed.instantiate()
	root.add_child(game)
	_hide_canvas_layers(game)
	await process_frame
	var director := game.get_node_or_null("TrailerCameraPaths") as TrailerShotDirector
	if director == null:
		push_error("TrailerCameraPaths not found for still capture.")
		quit(1)
		return
	for shot_name in director.get_shot_names():
		if not director.play_shot(shot_name):
			push_error("Could not preview shot: " + shot_name)
			quit(1)
			return
		director.controller.camera_blend_time = 0.05
		for frame in range(4):
			await process_frame
		director.controller.stop_path_playback()
		director.controller.seek(0.5)
		for frame in range(3):
			await process_frame
		var image := root.get_texture().get_image()
		var output_path := "%s/%s.png" % [OUTPUT_DIR, shot_name.to_lower()]
		var save_error := image.save_png(output_path)
		if save_error != OK:
			push_error("Could not save trailer still: " + output_path)
			quit(1)
			return
		print("TRAILER_STILL " + output_path)
	print("TRAILER_STILLS PASS count=" + str(director.get_shot_names().size()))
	quit(0)


func _hide_canvas_layers(node: Node) -> void:
	if node is CanvasLayer:
		node.visible = false
	for child in node.get_children():
		_hide_canvas_layers(child)

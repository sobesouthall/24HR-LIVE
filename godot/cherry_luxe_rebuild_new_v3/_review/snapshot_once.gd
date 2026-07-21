extends Node3D

@export var output_file: String

func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(output_file)
	if error != OK:
		push_error("Could not save screenshot %s: %s" % [output_file, error_string(error)])
	get_tree().quit(error)

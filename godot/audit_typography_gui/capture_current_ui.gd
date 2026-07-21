extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")
const OUTPUT_DIR := "res://audit_typography_gui/screenshots/current_ui_baseline"


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var mkdir_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)
	if mkdir_error != OK:
		push_error("Could not create UI audit output folder: " + error_string(mkdir_error))
		quit(2)
		return

	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(12)
	if not await _save_viewport("opening_menu_current.png"):
		quit(3)
		return

	game.call("_start_run")
	await _wait_frames(6)
	game.call("_add_chat", "cyanstatic", "ROOM TOUR. show us the cable drawer, coward")
	game.call("_add_chat", "softlaunch", "the warm lamp and cyan spill are in a custody battle")
	game.call("_add_chat", "DONATION +$20", "Chat is getting weird", true)
	game.call("_add_chat", "mod_moss", "chat, indoor voices. the neighbor has lore armor")
	game.call("_add_chat", "emotionalwifi", "CLIP IT BEFORE THE VOD GETS MEMORY-HOLED")
	await _wait_frames(6)
	if not await _save_viewport("gameplay_hud_current.png"):
		quit(4)
		return

	game.call("_on_target_changed", "Ocean Teal Hero Couch")
	await _wait_frames(5)
	if not await _save_viewport("interaction_prompt_current.png"):
		quit(5)
		return

	game.call("_on_target_changed", "")
	game.set("event_index", 3)
	game.call("_show_event")
	await _wait_frames(6)
	if not await _save_viewport("mod_decision_current.png"):
		quit(6)
		return

	print("UI_AUDIT_CAPTURE PASS -> ", OUTPUT_DIR)
	game.queue_free()
	await process_frame
	quit(0)


func _save_viewport(filename: String) -> bool:
	var image := root.get_texture().get_image()
	if image.is_empty():
		push_error("Viewport capture was empty for " + filename)
		return false
	var output_path := "%s/%s" % [OUTPUT_DIR, filename]
	var save_error := image.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		push_error("Could not save %s: %s" % [output_path, error_string(save_error)])
		return false
	print("UI_AUDIT_CAPTURE -> ", output_path)
	return true


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await process_frame

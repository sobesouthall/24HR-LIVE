extends SceneTree

## Deterministic production-style captures for the additive Audience Canon UI.
## No API call is made and no save data is read or written.

const MAIN_SCENE := preload("res://main.tscn")
const RECAP_PANEL_SCRIPT := preload("res://scripts/audience_canon/audience_canon_recap_panel.gd")
const OUTPUT_DIR := "res://polish/audience_canon/screenshots"
const EXPECTED_SIZE := Vector2i(1280, 720)

const MOCK_RESULT := {
	"status": "created",
	"canon_event": {
		"canon_id": "canon_fridge_standoff_001",
		"title": "The Fridge Standoff",
		"summary": "The player repeatedly checked the refrigerator while exhausted but never took a snack.",
		"tone": "comedic",
		"importance": 0.74,
		"source_event_ids": ["event_14", "event_21", "event_32"],
		"tags": ["repeated_behavior", "low_stamina", "late_night"],
		"viewer_callbacks": [
			{
				"viewer_id": "moonmilk",
				"stance": "amused",
				"callback_line": "Please don't start another Fridge Standoff tonight."
			},
			{
				"viewer_id": "cliphunter",
				"stance": "excited",
				"callback_line": "Fridge Standoff II incoming?"
			}
		]
	},
	"stream_recap": {
		"episode_title": "The Snack That Never Was",
		"one_sentence_recap": "Three late-night fridge checks turned an ordinary snack break into chat's favorite unresolved standoff.",
		"unresolved_thread": "Will the player finally take a snack?"
	}
}

var capture_failures: Array[String] = []
var capture_save_path := ""


func _initialize() -> void:
	call_deferred("_capture_all")


func _capture_all() -> void:
	var mkdir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	if mkdir_error != OK:
		push_error("Could not create Audience Canon screenshot directory: " + error_string(mkdir_error))
		quit(2)
		return

	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(18)
	capture_save_path = "user://audience_canon_visual_capture_%s.json" % str(Time.get_ticks_usec())
	var canon_manager: Node = game.get("audience_canon_manager")
	if canon_manager:
		canon_manager.call("set_storage_path_for_tests", capture_save_path)
	game.set_process(false)
	game.set("reduced_motion", true)
	var player := game.get("player") as Node
	if player and player.has_method("set_controls_enabled"):
		player.call("set_controls_enabled", false)
	var intro := game.get("intro") as Control
	var gameplay_hud := game.get("gameplay_hud_root") as Control
	if intro:
		intro.hide()
	if gameplay_hud:
		gameplay_hud.hide()

	var recap_panel = RECAP_PANEL_SCRIPT.new()
	var hud := game.get("hud") as CanvasLayer
	if hud == null:
		capture_failures.append("Shipping HUD CanvasLayer was not available.")
		_finish(game)
		return
	else:
		hud.add_child(recap_panel)
	recap_panel.show_result(MOCK_RESULT, "validated_mock")
	await _wait_frames(8)
	var recap_image := await _capture("recap_validated.png")

	recap_panel.hide_panel()
	game.call("_start_run")
	game.set_process(false)
	game.set("reduced_motion", true)
	if player and player.has_method("set_controls_enabled"):
		player.call("set_controls_enabled", false)
	game.call("_clear_chat")
	await _wait_frames(2)
	game.call("_add_chat", "system", "A regular remembers something from the last stream.", false, "system")
	game.call("_add_chat", "moonmilk", "Please don't start another Fridge Standoff tonight.", false, "viewer")
	game.call("_add_chat", "cliphunter", "Fridge Standoff II incoming?", false, "viewer")
	game.call("_update_hud")
	await _wait_frames(10)
	var callback_image := await _capture("future_callback_in_chat.png")

	if not recap_image.is_empty() and not callback_image.is_empty():
		_save_contact_sheet(recap_image, callback_image)
	_finish(game)


func _capture(filename: String) -> Image:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image.is_empty():
		capture_failures.append("Viewport capture was empty for " + filename)
		return Image.new()
	if image.get_size() != EXPECTED_SIZE:
		capture_failures.append("%s resolution was %s; expected %s." % [filename, image.get_size(), EXPECTED_SIZE])
		return Image.new()
	var output_path := "%s/%s" % [OUTPUT_DIR, filename]
	var save_error := image.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		capture_failures.append("Could not save %s: %s" % [output_path, error_string(save_error)])
		return Image.new()
	print("AUDIENCE_CANON_VISUAL_CAPTURE -> ", output_path)
	return image


func _save_contact_sheet(recap_image: Image, callback_image: Image) -> void:
	var half_size := Vector2i(640, 360)
	var recap_thumb := recap_image.duplicate()
	var callback_thumb := callback_image.duplicate()
	recap_thumb.resize(half_size.x, half_size.y, Image.INTERPOLATE_LANCZOS)
	callback_thumb.resize(half_size.x, half_size.y, Image.INTERPOLATE_LANCZOS)
	var sheet := Image.create(1280, 360, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#071019"))
	sheet.blit_rect(recap_thumb, Rect2i(Vector2i.ZERO, half_size), Vector2i.ZERO)
	sheet.blit_rect(callback_thumb, Rect2i(Vector2i.ZERO, half_size), Vector2i(640, 0))
	var output_path := "%s/recap_and_callback_contact_sheet.png" % OUTPUT_DIR
	var save_error := sheet.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		capture_failures.append("Could not save Audience Canon contact sheet: " + error_string(save_error))
	else:
		print("AUDIENCE_CANON_VISUAL_CAPTURE -> ", output_path)


func _finish(game: Node) -> void:
	game.queue_free()
	await process_frame
	if not capture_save_path.is_empty() and FileAccess.file_exists(capture_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(capture_save_path))
	if capture_failures.is_empty():
		print("AUDIENCE_CANON_VISUAL_CAPTURE PASS (2/2 + contact sheet)")
		quit(0)
	else:
		for failure in capture_failures:
			push_error("AUDIENCE_CANON_VISUAL_CAPTURE FAIL: " + failure)
		quit(1)


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await process_frame

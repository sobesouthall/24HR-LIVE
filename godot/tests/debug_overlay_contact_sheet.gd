extends SceneTree

const ROOT := "res://polish/debug_overlay_fix"
const SHOTS := ["lounge_wide", "streamer_corner", "entryway", "kitchen", "apartment_wide"]
const CELL_SIZE := Vector2i(640, 360)


func _initialize() -> void:
	var sheet := Image.create_empty(CELL_SIZE.x * 2, CELL_SIZE.y * SHOTS.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#071015"))
	for row in range(SHOTS.size()):
		var shot_name: String = SHOTS[row]
		var before := Image.load_from_file(ProjectSettings.globalize_path(
			"%s/pass_00_before/%s.png" % [ROOT, shot_name]))
		var after := Image.load_from_file(ProjectSettings.globalize_path(
			"%s/pass_01_after/%s.png" % [ROOT, shot_name]))
		if before == null or after == null or before.is_empty() or after.is_empty():
			push_error("Missing comparison image for %s" % shot_name)
			quit(2)
			return
		before.resize(CELL_SIZE.x, CELL_SIZE.y, Image.INTERPOLATE_LANCZOS)
		after.resize(CELL_SIZE.x, CELL_SIZE.y, Image.INTERPOLATE_LANCZOS)
		var source_rect := Rect2i(Vector2i.ZERO, CELL_SIZE)
		sheet.blit_rect(before, source_rect, Vector2i(0, row * CELL_SIZE.y))
		sheet.blit_rect(after, source_rect, Vector2i(CELL_SIZE.x, row * CELL_SIZE.y))
		# Warm before marker, cyan after marker, and restrained row dividers.
		sheet.fill_rect(Rect2i(0, row * CELL_SIZE.y, CELL_SIZE.x, 5), Color("#ffb66f"))
		sheet.fill_rect(Rect2i(CELL_SIZE.x, row * CELL_SIZE.y, CELL_SIZE.x, 5), Color("#00f5ff"))
		if row > 0:
			sheet.fill_rect(Rect2i(0, row * CELL_SIZE.y - 2, CELL_SIZE.x * 2, 2), Color("#172830"))
	sheet.fill_rect(Rect2i(CELL_SIZE.x - 2, 0, 4, sheet.get_height()), Color("#172830"))

	var output_path := "%s/comparison_before_left_after_right.png" % ROOT
	var save_error := sheet.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		push_error("Could not save comparison sheet: %s" % output_path)
		quit(3)
		return
	print("DEBUG_OVERLAY_CONTACT_SHEET PASS -> ", output_path)
	quit(0)

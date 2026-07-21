extends SceneTree

const SIGN_SCENE := preload("res://coastal_teal_rebuild/lounge_anchor/live_sign/CoastalTeal_LIVE_Outlined.tscn")
const IN_ROOM_SCENE := preload("res://coastal_teal_rebuild/lounge_anchor/live_sign/CoastalTeal_LIVE_InRoom.tscn")
const DAY_SCENE := preload("res://coastal_teal_rebuild/lounge_anchor/live_sign/review/CoastalTeal_LIVE_DayReview.tscn")
const NIGHT_SCENE := preload("res://coastal_teal_rebuild/lounge_anchor/live_sign/review/CoastalTeal_LIVE_NightReview.tscn")
const OUTPUT_DIR := "res://polish/lounge_anchor/screenshots/live_sign"
const REFERENCE_PATH := "C:/Users/Admin/Downloads/ChatGPT Image Jul 20, 2026, 03_45_55 PM.png"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var mkdir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	if mkdir_error != OK:
		push_error("Could not create LIVE-sign screenshot directory: %s" % error_string(mkdir_error))
		quit(2)
		return

	var sign := SIGN_SCENE.instantiate()
	root.add_child(sign)
	await _wait_frames(4)
	if not _validate_sign(sign):
		quit(3)
		return
	sign.queue_free()
	await process_frame

	var in_room := IN_ROOM_SCENE.instantiate()
	root.add_child(in_room)
	await _wait_frames(3)
	var interaction := in_room.get_node_or_null("Interaction")
	if interaction == null or interaction.get_meta("interaction_id", "") != "neon":
		push_error("In-room LIVE sign interaction wrapper did not instantiate correctly")
		quit(3)
		return
	in_room.queue_free()
	await process_frame

	var day_image := await _capture_scene(DAY_SCENE, "%s/day_unlit_front.png" % OUTPUT_DIR)
	var night_image := await _capture_scene(NIGHT_SCENE, "%s/night_illuminated_front.png" % OUTPUT_DIR)
	if day_image == null or night_image == null:
		quit(4)
		return

	_create_reference_comparison(day_image, night_image)
	print("LIVE_SIGN_VALIDATE PASS native outline, exact subtitle, day/night instantiate and capture")
	quit(0)


func _validate_sign(sign: Node) -> bool:
	var required_nodes := [
		"SoftCyanHaloSegments", "SoftCyanHaloJoints",
		"CyanOuterTubeSegments", "CyanOuterTubeJoints",
		"WhiteHotInnerTubeSegments", "WhiteHotInnerTubeJoints",
		"SubtitleWarmWhite",
	]
	for node_name: String in required_nodes:
		if sign.get_node_or_null(node_name) == null:
			push_error("LIVE sign failed to generate required node: %s" % node_name)
			return false

	var subtitle := sign.get_node("SubtitleWarmWhite") as Label3D
	if subtitle.text != "FOCUS. CREATE. CONNECT.":
		push_error("LIVE sign subtitle changed: %s" % subtitle.text)
		return false
	if sign.get_meta("main_word_is_filled_text", true):
		push_error("LIVE sign incorrectly reports filled-text main geometry")
		return false

	var cyan_segments := sign.get_node("CyanOuterTubeSegments") as MultiMeshInstance3D
	var cyan_joints := sign.get_node("CyanOuterTubeJoints") as MultiMeshInstance3D
	if cyan_segments.multimesh.instance_count != 29 or cyan_joints.multimesh.instance_count != 29:
		push_error("Expected 29 closed-outline tube segments and joints, got %d/%d" % [
			cyan_segments.multimesh.instance_count, cyan_joints.multimesh.instance_count])
		return false

	print("LIVE_SIGN_GEOMETRY dimensions=", sign.get_meta("visual_dimensions_m"),
		" segments=29 joints=29 tube_layers=3")
	return true


func _capture_scene(scene_resource: PackedScene, output_path: String) -> Image:
	var scene := scene_resource.instantiate()
	root.add_child(scene)
	await _wait_frames(10)
	var image := root.get_texture().get_image()
	if image.is_empty():
		push_error("Empty viewport while capturing %s" % output_path)
		scene.queue_free()
		await process_frame
		return null
	var save_error := image.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		push_error("Could not save %s: %s" % [output_path, error_string(save_error)])
		scene.queue_free()
		await process_frame
		return null
	print("LIVE_SIGN_CAPTURE -> ", output_path)
	scene.queue_free()
	await process_frame
	return image


func _create_reference_comparison(day_image: Image, night_image: Image) -> void:
	var reference := Image.load_from_file(REFERENCE_PATH)
	if reference == null or reference.is_empty():
		push_warning("Reference image unavailable; day/night captures remain valid: %s" % REFERENCE_PATH)
		return

	const PANEL_WIDTH := 640
	const PANEL_HEIGHT := 420
	var contact_sheet := Image.create(PANEL_WIDTH * 3, PANEL_HEIGHT, false, Image.FORMAT_RGBA8)
	contact_sheet.fill(Color("#061018"))
	_blit_letterboxed(contact_sheet, reference, 0, PANEL_WIDTH, PANEL_HEIGHT)
	_blit_letterboxed(contact_sheet, day_image, PANEL_WIDTH, PANEL_WIDTH, PANEL_HEIGHT)
	_blit_letterboxed(contact_sheet, night_image, PANEL_WIDTH * 2, PANEL_WIDTH, PANEL_HEIGHT)
	contact_sheet.fill_rect(Rect2i(PANEL_WIDTH - 2, 0, 4, PANEL_HEIGHT), Color("#00F5FF"))
	contact_sheet.fill_rect(Rect2i(PANEL_WIDTH * 2 - 2, 0, 4, PANEL_HEIGHT), Color("#00F5FF"))
	var output_path := "%s/reference_day_night_comparison.png" % OUTPUT_DIR
	var save_error := contact_sheet.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		push_error("Could not save reference comparison: %s" % error_string(save_error))
	else:
		print("LIVE_SIGN_COMPARISON left=reference center=day right=night -> ", output_path)


func _blit_letterboxed(canvas: Image, source: Image, x_offset: int, width: int, height: int) -> void:
	var copy := source.duplicate()
	if copy.get_format() != Image.FORMAT_RGBA8:
		copy.convert(Image.FORMAT_RGBA8)
	var source_ratio := float(copy.get_width()) / float(copy.get_height())
	var panel_ratio := float(width) / float(height)
	var target_width := width
	var target_height := height
	if source_ratio > panel_ratio:
		target_height = roundi(float(width) / source_ratio)
	else:
		target_width = roundi(float(height) * source_ratio)
	copy.resize(target_width, target_height, Image.INTERPOLATE_LANCZOS)
	var destination := Vector2i(
		x_offset + (width - target_width) / 2,
		(height - target_height) / 2)
	canvas.blit_rect(copy, Rect2i(Vector2i.ZERO, Vector2i(target_width, target_height)), destination)


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await process_frame

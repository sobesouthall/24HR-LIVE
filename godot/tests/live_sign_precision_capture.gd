extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")
const OUTPUT_DIR := "res://polish/lounge_anchor/screenshots/live_sign_precision"

const PRESENTATION_SHOTS := [
	{
		"name": "front_alignment",
		"position": Vector3(-0.3051, 2.04, 1.20),
		"target": Vector3(-0.3051, 2.04, -4.76),
		"fov": 34.0,
	},
	{
		"name": "in_room_wide",
		"position": Vector3(0.20, 1.72, 4.35),
		"target": Vector3(0.10, 1.18, -1.25),
		"fov": 60.0,
	},
	{
		"name": "lounge_view",
		"position": Vector3(2.55, 1.58, 1.10),
		"target": Vector3(-0.40, 1.05, -1.85),
		"fov": 56.0,
	},
]


func _initialize() -> void:
	call_deferred("_capture")


func _capture() -> void:
	var mkdir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	if mkdir_error != OK:
		push_error("Could not create precision screenshot folder: " + error_string(mkdir_error))
		quit(2)
		return

	var game := MAIN_SCENE.instantiate() as Node3D
	root.add_child(game)
	await _wait_frames(10)
	var hud := game.get("hud") as CanvasLayer
	if hud:
		hud.visible = false
	var player := game.get("player") as CharacterBody3D
	var player_camera := player.get_node_or_null("Camera") as Camera3D if player else null
	if player_camera:
		player_camera.current = false

	var camera := Camera3D.new()
	camera.name = "LIVEPrecisionPresentationCamera"
	camera.current = true
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	game.add_child(camera)
	await _wait_frames(3)

	var captured: Array[Image] = []
	for shot: Dictionary in PRESENTATION_SHOTS:
		camera.global_position = shot.position
		camera.fov = shot.fov
		camera.look_at(shot.target, Vector3.UP)
		await _wait_frames(8)
		var image := await _save_viewport_image("%s/%s.png" % [OUTPUT_DIR, shot.name])
		if image == null:
			quit(3)
			return
		captured.append(image)

	# This final proof uses the real first-person Camera3D attached to the player,
	# including its gameplay FOV and hierarchy rather than the review camera.
	camera.current = false
	if player == null or player_camera == null:
		push_error("Gameplay player/camera unavailable for LIVE precision capture")
		quit(4)
		return
	player.global_position = Vector3(-1.75, 0.05, 0.55)
	player.rotation = Vector3.ZERO
	player_camera.current = true
	player_camera.look_at(Vector3(-0.3051, 2.03, -4.72), Vector3.UP)
	await _wait_frames(8)
	var gameplay_image := await _save_viewport_image("%s/gameplay_camera.png" % OUTPUT_DIR)
	if gameplay_image == null:
		quit(5)
		return
	captured.append(gameplay_image)

	_create_contact_sheet(captured)
	print("LIVE_SIGN_PRECISION_CAPTURE PASS front, wide, lounge, gameplay, contact sheet")
	game.queue_free()
	await process_frame
	quit(0)


func _save_viewport_image(path: String) -> Image:
	var image := root.get_texture().get_image()
	if image.is_empty():
		push_error("Empty viewport while capturing " + path)
		return null
	var save_error := image.save_png(ProjectSettings.globalize_path(path))
	if save_error != OK:
		push_error("Could not save %s: %s" % [path, error_string(save_error)])
		return null
	print("LIVE_SIGN_PRECISION_CAPTURE -> ", path)
	return image


func _create_contact_sheet(images: Array[Image]) -> void:
	const CELL_WIDTH := 800
	const CELL_HEIGHT := 450
	var sheet := Image.create(CELL_WIDTH * 2, CELL_HEIGHT * 2, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("#061018"))
	for index in range(mini(images.size(), 4)):
		var x_offset := (index % 2) * CELL_WIDTH
		var y_offset := (index / 2) * CELL_HEIGHT
		_blit_letterboxed(sheet, images[index], x_offset, y_offset, CELL_WIDTH, CELL_HEIGHT)
	sheet.fill_rect(Rect2i(CELL_WIDTH - 2, 0, 4, CELL_HEIGHT * 2), Color("#00F5FF"))
	sheet.fill_rect(Rect2i(0, CELL_HEIGHT - 2, CELL_WIDTH * 2, 4), Color("#00F5FF"))
	var path := "%s/precision_contact_sheet.png" % OUTPUT_DIR
	var save_error := sheet.save_png(ProjectSettings.globalize_path(path))
	if save_error != OK:
		push_error("Could not save precision contact sheet: " + error_string(save_error))
	else:
		print("LIVE_SIGN_PRECISION_CONTACT_SHEET top=front/wide bottom=lounge/gameplay -> ", path)


func _blit_letterboxed(
	canvas: Image,
	source: Image,
	x_offset: int,
	y_offset: int,
	width: int,
	height: int
) -> void:
	var copy := source.duplicate()
	if copy.get_format() != Image.FORMAT_RGBA8:
		copy.convert(Image.FORMAT_RGBA8)
	var source_ratio := float(copy.get_width()) / float(copy.get_height())
	var cell_ratio := float(width) / float(height)
	var target_width := width
	var target_height := height
	if source_ratio > cell_ratio:
		target_height = roundi(float(width) / source_ratio)
	else:
		target_width = roundi(float(height) * source_ratio)
	copy.resize(target_width, target_height, Image.INTERPOLATE_LANCZOS)
	var destination := Vector2i(
		x_offset + (width - target_width) / 2,
		y_offset + (height - target_height) / 2)
	canvas.blit_rect(copy, Rect2i(Vector2i.ZERO, Vector2i(target_width, target_height)), destination)


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await process_frame

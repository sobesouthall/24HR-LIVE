extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")
const OUTPUT_ROOT := "res://polish/screenshots"

# These transforms are the fixed evaluation contract for every polish pass.
const SHOTS := [
	{
		"name": "streamer_corner",
		"position": Vector3(0.10, 1.62, 1.15),
		"target": Vector3(-3.75, 1.28, 3.25),
		"fov": 55.0,
	},
	{
		"name": "lounge",
		"position": Vector3(2.55, 1.58, 1.10),
		"target": Vector3(-0.40, 1.05, -1.85),
		"fov": 56.0,
	},
	{
		"name": "kitchen",
		"position": Vector3(0.75, 1.60, -0.20),
		"target": Vector3(3.70, 1.28, 3.20),
		"fov": 56.0,
	},
	{
		"name": "entryway",
		"position": Vector3(0.75, 1.60, -0.15),
		"target": Vector3(4.10, 1.20, -3.50),
		"fov": 55.0,
	},
	{
		"name": "apartment_wide",
		"position": Vector3(0.20, 1.72, 4.35),
		"target": Vector3(0.10, 1.18, -1.25),
		"fov": 60.0,
	},
]

var pass_id := "pass_00_baseline"


func _initialize() -> void:
	call_deferred("_capture_pass")


func _capture_pass() -> void:
	_parse_user_arguments()
	if not _valid_pass_id(pass_id):
		push_error("Invalid polish pass id: %s" % pass_id)
		quit(2)
		return

	var output_dir := "%s/%s" % [OUTPUT_ROOT, pass_id]
	var mkdir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	if mkdir_error != OK:
		push_error("Could not create screenshot directory: %s" % output_dir)
		quit(3)
		return

	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(8)

	var hud_value: Variant = game.get("hud")
	if hud_value is CanvasLayer:
		(hud_value as CanvasLayer).visible = false

	var player_value: Variant = game.get("player")
	if player_value is Node3D:
		var player_camera := (player_value as Node3D).get_node_or_null("Camera") as Camera3D
		if player_camera:
			player_camera.current = false

	var camera := Camera3D.new()
	camera.name = "PolishEvaluationCamera"
	camera.current = true
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	game.add_child(camera)
	await _wait_frames(4)

	for shot: Dictionary in SHOTS:
		camera.global_position = shot.position
		camera.fov = shot.fov
		camera.look_at(shot.target, Vector3.UP)
		await _wait_frames(5)
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image.is_empty():
			push_error("Viewport capture was empty for %s" % shot.name)
			quit(4)
			return
		var output_path := "%s/%s.png" % [output_dir, shot.name]
		var save_error := image.save_png(ProjectSettings.globalize_path(output_path))
		if save_error != OK:
			push_error("Could not save screenshot: %s" % output_path)
			quit(5)
			return
		print("POLISH_CAPTURE ", pass_id, " ", shot.name, " -> ", output_path)

	camera.queue_free()
	game.queue_free()
	await process_frame
	quit(0)


func _parse_user_arguments() -> void:
	var args := OS.get_cmdline_user_args()
	for index in range(args.size()):
		if args[index] == "--pass" and index + 1 < args.size():
			pass_id = args[index + 1]
		elif args[index].begins_with("--pass="):
			pass_id = args[index].trim_prefix("--pass=")


func _valid_pass_id(candidate: String) -> bool:
	return candidate in [
		"pass_00_baseline",
		"pass_01_lighting",
		"pass_02_materials",
		"pass_03_dressing",
		"pass_04_composition",
		"pass_05_final",
	]


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await process_frame

extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")
const OUTPUT_ROOT := "res://polish/debug_overlay_fix"

# These transforms are intentionally shared by the before and after passes.
# They exercise every major gameplay zone from the normal runtime scene.
const SHOTS := [
	{
		"name": "lounge_wide",
		"position": Vector3(2.55, 1.58, 1.10),
		"target": Vector3(-0.40, 1.05, -1.85),
		"fov": 56.0,
	},
	{
		"name": "streamer_corner",
		"position": Vector3(0.10, 1.62, 1.15),
		"target": Vector3(-3.75, 1.28, 3.25),
		"fov": 55.0,
	},
	{
		"name": "entryway",
		"position": Vector3(0.75, 1.60, -0.15),
		"target": Vector3(4.10, 1.20, -3.50),
		"fov": 55.0,
	},
	{
		"name": "kitchen",
		"position": Vector3(0.75, 1.60, -0.20),
		"target": Vector3(3.70, 1.28, 3.20),
		"fov": 56.0,
	},
	{
		"name": "apartment_wide",
		"position": Vector3(0.20, 1.72, 4.35),
		"target": Vector3(0.10, 1.18, -1.25),
		"fov": 60.0,
	},
]

var pass_id := "pass_00_before"


func _initialize() -> void:
	call_deferred("_capture_runtime_pass")


func _capture_runtime_pass() -> void:
	_parse_user_arguments()
	if pass_id not in ["pass_00_before", "pass_01_after"]:
		push_error("Invalid debug-overlay capture pass: %s" % pass_id)
		quit(2)
		return

	var output_dir := "%s/%s" % [OUTPUT_ROOT, pass_id]
	var mkdir_error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	if mkdir_error != OK:
		push_error("Could not create capture directory: %s" % output_dir)
		quit(3)
		return

	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(10)

	# Enter the exact playable state: intro dismissed, player controls active,
	# gameplay HUD running. The fixed review cameras replace only the viewpoint.
	if game.has_method("_start_run"):
		game.call("_start_run")
	await _wait_frames(5)

	var hud_value: Variant = game.get("hud")
	if hud_value is CanvasLayer:
		(hud_value as CanvasLayer).visible = false

	var player_value: Variant = game.get("player")
	if player_value is Node3D:
		var player_camera := (player_value as Node3D).get_node_or_null("Camera") as Camera3D
		if player_camera:
			player_camera.current = false

	var camera := Camera3D.new()
	camera.name = "DebugOverlayRuntimeEvidenceCamera"
	camera.current = true
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	game.add_child(camera)
	await _wait_frames(4)

	for shot: Dictionary in SHOTS:
		camera.global_position = shot.position
		camera.fov = shot.fov
		camera.look_at(shot.target, Vector3.UP)
		await _wait_frames(7)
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
		print("DEBUG_OVERLAY_CAPTURE ", pass_id, " ", shot.name, " -> ", output_path)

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


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await process_frame

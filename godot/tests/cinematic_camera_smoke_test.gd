extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var test_scene := Node3D.new()
	test_scene.name = "CinematicCameraTest"
	root.add_child(test_scene)

	var gameplay_camera := Camera3D.new()
	gameplay_camera.name = "GameplayCamera"
	gameplay_camera.position = Vector3(0, 1.7, 6.0)
	gameplay_camera.current = true
	test_scene.add_child(gameplay_camera)
	gameplay_camera.look_at(Vector3(0, 1.0, 0))

	var path := CameraPath.new()
	path.name = "TestPath"
	path.curve_tension = 0.65
	test_scene.add_child(path)
	for point_position in [
		Vector3(-2.5, 1.7, 4.0),
		Vector3(-1.0, 2.0, 2.0),
		Vector3(1.2, 1.8, 1.5),
		Vector3(3.0, 1.6, 3.0),
	]:
		var point := CameraPathPoint.new()
		point.position = point_position
		path.add_child(point)
	path.rebuild_curve()

	var rig := CinematicCameraController.new()
	rig.name = "CinematicCameraController"
	rig.camera_path_path = NodePath("../TestPath")
	rig.gameplay_camera_path = NodePath("../GameplayCamera")
	rig.look_target_position = Vector3(0, 1.0, 0)
	rig.camera_blend_time = 0.08
	rig.movement_speed = 4.0
	rig.sway_enabled = false
	test_scene.add_child(rig)
	await process_frame
	await process_frame

	if path.get_path_points().size() != 4 or path.get_length() < 5.0:
		_fail("The validation path was not built from its four authored points.")
		return
	if not gameplay_camera.current:
		_fail("Gameplay camera was not active before the cinematic override.")
		return

	var previous_speed := rig.speed_multiplier
	rig.set_speed_multiplier(1.5)
	if not is_equal_approx(rig.speed_multiplier, 1.5) or is_equal_approx(previous_speed, rig.speed_multiplier):
		_fail("Speed multiplier control did not update.")
		return

	rig.start_path_playback(true)
	if not rig.is_playing or not rig.cinematic_camera.current:
		_fail("Starting playback did not override the gameplay camera.")
		return
	var initial_position := rig.cinematic_camera.global_position
	for frame in range(20):
		await process_frame
	var traveled := initial_position.distance_to(rig.cinematic_camera.global_position)
	if rig.mode != CinematicCameraController.CameraMode.CINEMATIC or traveled < 0.05:
		_fail("Cinematic playback did not blend in and move smoothly along the path.")
		return

	var paused_progress := rig.progress
	rig.stop_path_playback()
	for frame in range(5):
		await process_frame
	if rig.is_playing or absf(rig.progress - paused_progress) > 0.001:
		_fail("Stopping playback did not hold the camera on the path.")
		return

	rig.deactivate_cinematic_camera()
	for frame in range(20):
		await process_frame
	if rig.mode != CinematicCameraController.CameraMode.GAMEPLAY or not gameplay_camera.current:
		_fail("The cinematic camera did not blend back to the gameplay camera.")
		return

	print("CINEMATIC_CAMERA_TEST PASS length=%.2f traveled=%.2f paused_at=%.3f" % [
		path.get_length(), traveled, paused_progress
	])
	quit(0)


func _fail(message: String) -> void:
	push_error("Cinematic camera smoke test failed: " + message)
	quit(1)

extends SceneTree

const EXPECTED_SHOTS := [
	"APARTMENT_WIDE_INTRO",
	"STREAMER_CORNER_HERO",
	"LOUNGE_DETAIL_SHOT",
	"KITCHEN_ZONE",
	"ENTRYWAY_SHOT",
	"VANITY_PERSONAL_ZONE",
	"LIVE_SIGN_FOCUS",
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://main.tscn")
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	await physics_frame
	var director := game.get_node_or_null("TrailerCameraPaths") as TrailerShotDirector
	if director == null:
		_fail("Main apartment is missing TrailerCameraPaths.")
		return
	if director.get_shot_names() != EXPECTED_SHOTS:
		_fail("Trailer shot names/order do not match the approved seven-shot list.")
		return

	var camera_shape := SphereShape3D.new()
	camera_shape.radius = 0.12
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = camera_shape
	query.collision_mask = 1
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var total_duration := 0.0
	for shot_name in EXPECTED_SHOTS:
		var shot := director.get_shot(shot_name)
		var path := shot.get_camera_path() if shot else null
		if shot == null or path == null:
			_fail("Missing shot or path: " + shot_name)
			return
		if shot.duration_seconds < 3.0 or shot.duration_seconds > 8.0:
			_fail("Shot duration outside 3–8 seconds: " + shot_name)
			return
		if path.get_path_points().size() < 3 or path.get_length() < 0.8:
			_fail("Shot path is too short or has too few control points: " + shot_name)
			return
		total_duration += shot.duration_seconds
		for sample_index in range(25):
			var progress := float(sample_index) / 24.0
			var position := path.sample_normalized(progress)
			query.transform = Transform3D(Basis.IDENTITY, position)
			var collisions: Array[Dictionary] = space.intersect_shape(query, 4)
			if not collisions.is_empty():
				_fail("Camera clearance sphere intersects level collision in %s at %.3f: %s" % [
					shot_name, progress, position
				])
				return
		if not director.play_shot(shot_name):
			_fail("Director could not start authored shot: " + shot_name)
			return
		if director.active_shot != shot or not is_equal_approx(
			director.controller.movement_speed, path.get_length() / shot.duration_seconds
		):
			_fail("Director did not apply duration-based speed for: " + shot_name)
			return
		director.stop_shot(false)

	print("TRAILER_CAMERA_PATHS PASS shots=7 coverage_seconds=%.1f collision_samples=%d" % [
		total_duration, EXPECTED_SHOTS.size() * 25
	])
	quit(0)


func _fail(message: String) -> void:
	push_error("Trailer camera path test failed: " + message)
	quit(1)

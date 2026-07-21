extends SceneTree

## Geometry, hierarchy, interaction, and navigation acceptance test for one
## lounge candidate. Run once per candidate with:
##   --script res://tests/lounge_anchor_acceptance_test.gd -- --lounge-variant A

const EXPECTED_SCENES := {
	"A": "res://coastal_teal_rebuild/lounge_anchor/variant_a/CoastalTeal_Lounge_Anchor_Variant_A.tscn",
	"B": "res://coastal_teal_rebuild/lounge_anchor/variant_b/CoastalTeal_Lounge_Variant_B_RollPillow.tscn",
}

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("LOUNGE_ACCEPTANCE: " + message)


func _requested_variant() -> String:
	var result := "A"
	var args := OS.get_cmdline_user_args()
	for index in range(args.size()):
		if args[index] == "--lounge-variant" and index + 1 < args.size():
			result = args[index + 1].to_upper()
		elif args[index].begins_with("--lounge-variant="):
			result = args[index].trim_prefix("--lounge-variant=").to_upper()
	return result


func _run() -> void:
	var variant := _requested_variant()
	_check(EXPECTED_SCENES.has(variant), "Candidate must be A or B, received '%s'." % variant)
	if not EXPECTED_SCENES.has(variant):
		_finish(variant)
		return

	var packed := load("res://main.tscn") as PackedScene
	_check(packed != null, "Main scene failed to load.")
	if packed == null:
		_finish(variant)
		return
	var game := packed.instantiate() as Node3D
	root.add_child(game)
	await process_frame
	await process_frame
	await physics_frame
	await physics_frame

	_check(str(game.get("active_lounge_variant")) == variant, "Main scene selected the wrong candidate.")
	var couch := game.get_node_or_null("Ocean Teal Hero Couch") as Node3D
	var chair := game.get_node_or_null("SelectedHarborAccentChair") as Node3D
	var table := game.get_node_or_null("SelectedWalnutCoffeeTable") as Node3D
	var side_table := game.get_node_or_null("SelectedDriftwoodSideTable") as Node3D
	var lamp := game.get_node_or_null("SelectedWarmFloorLamp") as Node3D
	var rug := game.get_node_or_null("SelectedSeafoamLoungeRug") as Node3D
	_check(couch != null, "Hero couch is missing.")
	_check(chair != null, "Rebalanced armchair is missing.")
	_check(table != null, "Centered coffee table is missing.")
	_check(side_table != null, "Side table is missing.")
	_check(lamp != null, "Floor lamp is missing.")
	_check(rug != null, "Rebalanced lounge rug is missing.")
	if couch == null or chair == null or table == null or side_table == null or lamp == null or rug == null:
		_finish(variant, game)
		return

	_check(couch.scene_file_path == EXPECTED_SCENES[variant], "Hero couch does not use the saved candidate scene.")
	_check(str(couch.get_meta("lounge_variant", "")) == variant, "Hero couch lacks its candidate metadata.")
	_check(not couch.find_children("*", "CollisionShape3D", true, false).is_empty(), "Hero couch has no collision.")

	var couch_bounds: AABB = game.call("_combined_world_mesh_aabb", couch)
	var chair_bounds: AABB = game.call("_combined_world_mesh_aabb", chair)
	var table_bounds: AABB = game.call("_combined_world_mesh_aabb", table)
	var side_bounds: AABB = game.call("_combined_world_mesh_aabb", side_table)
	var lamp_bounds: AABB = game.call("_combined_world_mesh_aabb", lamp)
	var rug_bounds: AABB = game.call("_combined_world_mesh_aabb", rug)
	_check(couch_bounds.size.x >= 2.95, "Hero couch is still too slight (%.3f m wide)." % couch_bounds.size.x)
	_check(couch_bounds.size.x / chair_bounds.size.x >= 2.0, "Armchair still competes with the couch hierarchy.")
	_check(absf(table_bounds.get_center().x - couch_bounds.get_center().x) <= 0.06, "Coffee table is not centered to the couch.")
	var front_clearance := table_bounds.position.z - couch_bounds.end.z
	_check(front_clearance >= 0.74, "Couch-to-table interaction clearance is only %.3f m." % front_clearance)
	_check(rug_bounds.size.x >= couch_bounds.size.x + 0.60, "Rug does not comfortably anchor the wider couch.")
	_check(rug_bounds.position.x <= couch_bounds.position.x + 0.05 and rug_bounds.end.x >= couch_bounds.end.x - 0.05, "Couch is not visually contained by the rug.")
	_check(not _overlap_xz(couch_bounds, chair_bounds), "Couch and armchair broad bounds overlap.")
	_check(not _overlap_xz(couch_bounds, side_bounds), "Couch and side table broad bounds overlap.")
	_check(not _overlap_xz(chair_bounds, side_bounds), "Armchair and side table broad bounds overlap.")
	_check(not _overlap_xz(chair_bounds, lamp_bounds), "Armchair and floor lamp broad bounds overlap.")

	var couch_proxy := game.get_node_or_null("InteractionProxy_couch") as StaticBody3D
	_check(couch_proxy != null and str(couch_proxy.get_meta("interaction_label", "")) == "Ocean Teal Hero Couch", "Couch interaction does not use the final canonical name.")
	var sign := game.get_node_or_null("SignatureCyanLiveNeon") as Node3D
	_check(sign != null, "In-room LIVE sign is missing.")
	if sign != null:
		_check(sign.scene_file_path == "res://coastal_teal_rebuild/lounge_anchor/live_sign/CoastalTeal_LIVE_InRoom.tscn", "LIVE landmark does not use the reusable in-room scene.")
		var visual := sign.get_node_or_null("OutlinedLiveVisual") as Node3D
		_check(visual != null, "LIVE outlined visual is missing.")
		if visual != null:
			_check(visual.get_meta("main_word_is_filled_text", true) == false, "LIVE main word reverted to filled text.")
			_check(str(visual.get_meta("subtitle", "")) == "FOCUS. CREATE. CONNECT.", "LIVE subtitle metadata is wrong.")
			for tube_name in ["SoftCyanHaloSegments", "CyanOuterTubeSegments", "WhiteHotInnerTubeSegments"]:
				var tube := visual.get_node_or_null(tube_name) as MultiMeshInstance3D
				_check(tube != null and tube.multimesh != null and tube.multimesh.instance_count == 29, "%s is not the complete native outline." % tube_name)
			var subtitle := visual.get_node_or_null("SubtitleWarmWhite") as Label3D
			_check(subtitle != null and subtitle.text == "FOCUS. CREATE. CONNECT.", "Readable subtitle is absent or altered.")

	_check(FileAccess.file_exists("res://coastal_teal_rebuild/lounge_anchor/live_sign/review/CoastalTeal_LIVE_DayReview.tscn"), "Daytime/unlit sign review scene is missing.")
	_check(FileAccess.file_exists("res://coastal_teal_rebuild/lounge_anchor/live_sign/review/CoastalTeal_LIVE_NightReview.tscn"), "Nighttime sign review scene is missing.")
	_check(FileAccess.file_exists("res://polish/lounge_anchor/screenshots/variant_%s/lounge_front.png" % variant.to_lower()), "Fixed front comparison screenshot is missing.")
	_check(FileAccess.file_exists("res://polish/lounge_anchor/screenshots/variant_%s/lounge_profile.png" % variant.to_lower()), "Fixed profile comparison screenshot is missing.")

	var player := game.get("player") as CharacterBody3D
	_check(player != null and _navigation_component_reaches_all_zones(game, player), "Candidate obstructs the connected five-zone walking network.")

	print("LOUNGE_ACCEPTANCE_METRICS variant=%s couch=(%.3f, %.3f, %.3f) chair_width=%.3f hierarchy=%.2f table_clearance=%.3f rug_width=%.3f" % [
		variant, couch_bounds.size.x, couch_bounds.size.y, couch_bounds.size.z,
		chair_bounds.size.x, couch_bounds.size.x / chair_bounds.size.x,
		front_clearance, rug_bounds.size.x,
	])
	_finish(variant, game)


func _overlap_xz(first: AABB, second: AABB, epsilon := 0.015) -> bool:
	return (
		first.position.x < second.end.x - epsilon
		and first.end.x > second.position.x + epsilon
		and first.position.z < second.end.z - epsilon
		and first.end.z > second.position.z + epsilon
	)


func _navigation_component_reaches_all_zones(game: Node3D, player: CharacterBody3D) -> bool:
	const GRID_STEP := 0.5
	const MIN_X := -5.0
	const MIN_Z := -4.0
	const X_COUNT := 21
	const Z_COUNT := 17

	var space := game.get_world_3d().direct_space_state
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.75
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.collision_mask = 1
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [player.get_rid()]

	var clear_cells := {}
	for grid_x in range(X_COUNT):
		for grid_z in range(Z_COUNT):
			var point := Vector3(MIN_X + grid_x * GRID_STEP, 0.9, MIN_Z + grid_z * GRID_STEP)
			query.transform = Transform3D(Basis.IDENTITY, point)
			if space.intersect_shape(query, 1).is_empty():
				clear_cells[Vector2i(grid_x, grid_z)] = true

	var start_cell := Vector2i(-1, -1)
	var nearest_distance := INF
	for cell_value in clear_cells:
		var cell: Vector2i = cell_value
		var point_2d := Vector2(MIN_X + cell.x * GRID_STEP, MIN_Z + cell.y * GRID_STEP)
		var distance := point_2d.distance_to(Vector2(player.global_position.x, player.global_position.z))
		if distance < nearest_distance:
			nearest_distance = distance
			start_cell = cell
	if start_cell.x < 0 or nearest_distance > 1.0:
		return false

	var queue: Array[Vector2i] = [start_cell]
	var visited := {start_cell: true}
	var min_reached_x := INF
	var max_reached_x := -INF
	var min_reached_z := INF
	var max_reached_z := -INF
	var zones := {"stream": false, "kitchen": false, "vanity": false, "entry": false, "lounge": false}
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		var world_x: float = MIN_X + cell.x * GRID_STEP
		var world_z: float = MIN_Z + cell.y * GRID_STEP
		min_reached_x = minf(min_reached_x, world_x)
		max_reached_x = maxf(max_reached_x, world_x)
		min_reached_z = minf(min_reached_z, world_z)
		max_reached_z = maxf(max_reached_z, world_z)
		if world_x < -1.0 and world_z > 0.0:
			zones.stream = true
		elif world_x > 2.1 and world_z > 0.0:
			zones.kitchen = true
		elif world_x < -1.0 and world_z < -1.5:
			zones.vanity = true
		elif world_x > 2.2 and world_z < -1.4:
			zones.entry = true
		else:
			zones.lounge = true
		for direction in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var neighbor: Vector2i = cell + direction
			if clear_cells.has(neighbor) and not visited.has(neighbor):
				visited[neighbor] = true
				queue.append(neighbor)

	return (
		max_reached_x - min_reached_x >= 7.0
		and max_reached_z - min_reached_z >= 6.0
		and zones.stream and zones.kitchen and zones.vanity and zones.entry and zones.lounge
	)


func _finish(variant: String, game: Node = null) -> void:
	if game != null:
		game.queue_free()
		await process_frame
	if failures.is_empty():
		print("LOUNGE_ANCHOR_ACCEPTANCE PASS variant=" + variant)
		quit(0)
	else:
		print("LOUNGE_ANCHOR_ACCEPTANCE FAIL variant=%s failures=%d" % [variant, failures.size()])
		quit(1)

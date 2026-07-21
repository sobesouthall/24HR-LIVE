extends SceneTree

const EXPECTED_IDS := [
	"computer", "ring", "camera", "stove", "food", "sink",
	"phone", "mirror", "neon", "clue", "door", "couch", "mic"
]

const REQUIRED_HEROES := [
	"res://coastal_teal_rebuild/lounge_anchor/variant_a/CoastalTeal_Lounge_Anchor_Variant_A.tscn",
	"res://coastal_teal_rebuild/Couch/Variants/CoastalTeal_Couch_B_Ocean_Lounge.tscn",
	"res://coastal_teal_rebuild/StreamerChair/Variants/CoastalTeal_StreamerChair_B_Teal_Circuit.tscn",
	"res://coastal_teal_rebuild/AccentChair/Variants/CoastalTeal_AccentChair_A_Harbor_Velvet.tscn",
	"res://coastal_teal_rebuild/Supporting/Desk/CoastalTeal_Streamer_Desk_v3_A_Walnut_Black_Cyan.tscn",
	"res://coastal_teal_rebuild/lounge_anchor/live_sign/CoastalTeal_LIVE_InRoom.tscn",
	"res://coastal_teal_rebuild/lounge_anchor/live_sign/CoastalTeal_LIVE_Outlined.tscn",
]

const REQUIRED_CLEANUP_ASSETS := [
	"res://coastal_teal_rebuild/gameplay_cleanup/door/CoastalTeal_FrontDoor_1m_Right.tscn",
	"res://coastal_teal_rebuild/gameplay_cleanup/surfboard/CoastalTeal_Patterned_Surfboard.tscn",
	"res://coastal_teal_rebuild/gameplay_cleanup/props/CoastalCuttingBoard.tscn",
	"res://coastal_teal_rebuild/gameplay_cleanup/props/SideboardClueCluster.tscn",
]

var failures: Array[String] = []
var canon_test_save_path := ""


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("COASTAL_SMOKE: " + message)


func _run() -> void:
	_check(ResourceLoader.exists("res://main.tscn"), "Main scene is missing.")
	var packed := load("res://main.tscn") as PackedScene
	_check(packed != null, "Main scene did not load as a PackedScene.")
	if packed == null:
		_finish()
		return

	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	await physics_frame
	canon_test_save_path = "user://audience_canon_coastal_smoke_%s.json" % str(Time.get_ticks_usec())
	var canon_manager: Node = game.get("audience_canon_manager")
	if canon_manager:
		canon_manager.call("set_storage_path_for_tests", canon_test_save_path)
	await physics_frame

	var player := game.get("player") as CharacterBody3D
	_check(player != null and player.is_inside_tree(), "First-person player was not created.")
	if player == null:
		_finish(game)
		return
	var camera := player.get_node_or_null("Camera") as Camera3D
	var ray := player.get_node_or_null("Camera/InteractionRay") as RayCast3D
	_check(camera != null and camera.current, "Player camera is missing or not current.")
	_check(ray != null and (ray.collision_mask & 2) != 0, "Interaction ray does not scan layer 2.")

	var scene_counts := {}
	_collect_scene_paths(game, scene_counts)
	for scene_path in REQUIRED_HEROES:
		_check(
			int(scene_counts.get(scene_path, 0)) == 1,
			"Expected exactly one selected hero instance: " + scene_path
		)
	for scene_path in REQUIRED_CLEANUP_ASSETS:
		_check(
			int(scene_counts.get(scene_path, 0)) == 1,
			"Expected exactly one cleanup asset instance: " + scene_path
		)

	var interaction_nodes := {}
	_collect_interactions(game, interaction_nodes)
	var interaction_data := game.get("interactions") as Dictionary
	var actual_ids: Array = interaction_data.keys()
	var expected_ids: Array = EXPECTED_IDS.duplicate()
	actual_ids.sort()
	expected_ids.sort()
	_check(actual_ids == expected_ids, "Gameplay interaction dictionary no longer matches the 13-ID contract.")
	for id in EXPECTED_IDS:
		var matches: Array = interaction_nodes.get(id, [])
		_check(matches.size() == 1, "Interaction ID '%s' has %d physical proxies." % [id, matches.size()])
		if matches.size() == 1:
			var proxy := matches[0] as CollisionObject3D
			_check(proxy != null, "Interaction '%s' is not a CollisionObject3D." % id)
			if proxy != null:
				_check((proxy.collision_layer & 2) != 0, "Interaction '%s' is not on layer 2." % id)
				_check(
					not str(proxy.get_meta("interaction_label", "")).is_empty(),
					"Interaction '%s' has no prompt label." % id
				)
				_check(
					not proxy.find_children("*", "CollisionShape3D", true, false).is_empty(),
					"Interaction '%s' has no collision shape." % id
				)

	_check(_navigation_component_reaches_all_zones(game, player), "Open floor network does not reach all five gameplay zones.")

	game.call("_start_run")
	var start_position := player.global_position
	Input.action_press("move_forward")
	for _frame in range(30):
		await physics_frame
	Input.action_release("move_forward")
	var end_position := player.global_position
	var horizontal_distance := Vector2(
		end_position.x - start_position.x,
		end_position.z - start_position.z
	).length()
	_check(horizontal_distance >= 0.5, "Player moved less than 0.5 m horizontally.")
	_check(absf(end_position.y - start_position.y) <= 0.25, "Player lost stable floor support.")

	var ring_light := game.get("ring_light") as SpotLight3D
	var neon_light := game.get("neon_light") as OmniLight3D
	var neon_visual := game.get("neon_sign_visual") as Node3D
	_check(ring_light != null and ring_light.visible, "Ring light did not initialize on for a readable stream station.")
	_check(neon_light != null and neon_light.visible, "LIVE neon did not initialize on.")
	_check(neon_visual != null and bool(neon_visual.get("illuminated")), "Outlined LIVE geometry did not initialize illuminated.")
	_check(neon_visual != null and neon_visual.get_meta("main_word_is_filled_text", true) == false, "LIVE landmark reverted to ordinary filled text.")
	game.call("_on_interacted", "ring")
	game.call("_on_interacted", "neon")
	_check(ring_light != null and not ring_light.visible, "Ring light interaction did not toggle the gameplay light off.")
	_check(neon_light != null and not neon_light.visible, "LIVE neon interaction did not toggle the gameplay light.")
	_check(neon_visual != null and not bool(neon_visual.get("illuminated")), "Outlined LIVE tube materials did not follow the gameplay toggle.")

	_finish(game)


func _collect_scene_paths(node: Node, counts: Dictionary) -> void:
	if not node.scene_file_path.is_empty():
		counts[node.scene_file_path] = int(counts.get(node.scene_file_path, 0)) + 1
	for child in node.get_children():
		_collect_scene_paths(child, counts)


func _collect_interactions(node: Node, matches: Dictionary) -> void:
	if node.has_meta("interaction_id"):
		var id := str(node.get_meta("interaction_id"))
		if not matches.has(id):
			matches[id] = []
		matches[id].append(node)
	for child in node.get_children():
		_collect_interactions(child, matches)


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
	var excluded: Array[RID] = [player.get_rid()]
	query.exclude = excluded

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


func _finish(game: Node = null) -> void:
	if game != null:
		game.queue_free()
		await process_frame
	if not canon_test_save_path.is_empty() and FileAccess.file_exists(canon_test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(canon_test_save_path))
	if failures.is_empty():
		print("COASTAL_TEAL_SMOKE PASS")
		quit(0)
	else:
		print("COASTAL_TEAL_SMOKE FAILURES=", failures.size())
		quit(1)

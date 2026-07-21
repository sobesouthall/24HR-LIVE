extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")
const DEBUG_POLICY := preload("res://scripts/debug_overlay_policy.gd")
const EXPECTED_INTERACTIONS := 13

var failures: Array[String] = []
var canon_test_save_path := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check(DEBUG_POLICY.SHOW_DEBUG_OVERLAYS == false,
		"global SHOW_DEBUG_OVERLAYS default must remain false")
	_check(bool(ProjectSettings.get_setting(DEBUG_POLICY.PROJECT_SETTING, true)) == false,
		"checked-in project debug overlay setting must remain false")

	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	await physics_frame

	canon_test_save_path = "user://audience_canon_debug_overlay_%s.json" % str(Time.get_ticks_usec())
	var canon_manager: Node = game.get("audience_canon_manager")
	if canon_manager:
		canon_manager.call("set_storage_path_for_tests", canon_test_save_path)

	_check(game.get_meta("show_debug_overlays", true) == false,
		"runtime scene did not adopt the default-off overlay policy")
	_check(debug_collisions_hint == false, "collision debug hint remained enabled")
	_check(debug_navigation_hint == false, "navigation debug hint remained enabled")
	_check(debug_paths_hint == false, "path debug hint remained enabled")
	_check(game.get_viewport().debug_draw == Viewport.DEBUG_DRAW_DISABLED,
		"viewport debug drawing is not disabled")

	var debug_visuals := get_nodes_in_group(DEBUG_POLICY.DEBUG_VISUALS_GROUP)
	_check(debug_visuals.size() >= 18,
		"expected path helpers and five floor guides in debug_visuals")
	for visual in debug_visuals:
		if visual is CanvasItem:
			_check(not (visual as CanvasItem).visible,
				"debug CanvasItem remains visible: %s" % visual.get_path())
		elif visual is Node3D:
			_check(not (visual as Node3D).visible,
				"debug Node3D remains visible: %s" % visual.get_path())

	var floor_guides := game.find_children("FloorBoardGuide_*", "MeshInstance3D", true, false)
	_check(floor_guides.size() == 5, "five retained floor guides were not found")
	for guide in floor_guides:
		_check(guide.is_in_group(DEBUG_POLICY.DEBUG_VISUALS_GROUP),
			"floor guide is not governed by debug_visuals: %s" % guide.name)
		_check(not (guide as MeshInstance3D).is_visible_in_tree(),
			"floor guide is visible during normal play: %s" % guide.name)

	for side in ["North", "South", "West", "East"]:
		var baseboard := game.get_node_or_null("Baseboard" + side) as MeshInstance3D
		_check(baseboard != null, "missing architectural baseboard: %s" % side)
		if baseboard:
			var material := baseboard.material_override as StandardMaterial3D
			_check(material != null and material.resource_name == "Charcoal Soft Matte",
				"baseboard did not receive the low-contrast charcoal material: %s" % side)
			if material:
				_check(material.albedo_color.r < 0.15 and material.albedo_color.g < 0.15,
					"baseboard still uses a warm warning-like color: %s" % side)

	var collision_shapes := game.find_children("*", "CollisionShape3D", true, false)
	_check(not collision_shapes.is_empty(), "no collision shapes remain to support gameplay")
	for candidate in collision_shapes:
		var shape := candidate as CollisionShape3D
		_check(shape.shape != null, "functional collision shape lost its Shape3D resource")
		_check(is_zero_approx(shape.debug_color.a),
			"collision debug color remains visible: %s" % shape.get_path())
		_check(not shape.debug_fill,
			"collision debug fill remains enabled: %s" % shape.get_path())

	for candidate in game.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := candidate as MeshInstance3D
		if not mesh_instance.is_visible_in_tree() or not (mesh_instance.mesh is ArrayMesh):
			continue
		var array_mesh := mesh_instance.mesh as ArrayMesh
		for surface_index in range(array_mesh.get_surface_count()):
			var primitive: int = array_mesh.surface_get_primitive_type(surface_index)
			_check(primitive not in [Mesh.PRIMITIVE_LINES, Mesh.PRIMITIVE_LINE_STRIP],
				"visible line-primitive mesh remains: %s" % mesh_instance.get_path())

	var interaction_proxies: Array[Node] = []
	_collect_interaction_proxies(game, interaction_proxies)
	_check(interaction_proxies.size() == EXPECTED_INTERACTIONS,
		"interaction proxy count changed from the 13-object contract")
	for proxy_node in interaction_proxies:
		var proxy := proxy_node as CollisionObject3D
		_check(proxy != null and (proxy.collision_layer & 2) != 0,
			"interaction proxy lost collision layer 2: %s" % proxy_node.get_path())
		_check(not proxy_node.find_children("*", "CollisionShape3D", true, false).is_empty(),
			"interaction proxy lost its collision shape: %s" % proxy_node.get_path())

	game.call("_start_run")
	await physics_frame
	var player := game.get("player") as StreamerPlayer
	var gameplay_hud := game.get("gameplay_hud_root") as Control
	var intro := game.get("intro") as Control
	_check(player != null and player.controls_enabled, "first-person controls did not enable")
	_check(gameplay_hud != null and gameplay_hud.visible, "gameplay HUD did not remain visible")
	_check(intro != null and not intro.visible, "opening menu did not hide for normal play")

	if player:
		# Verify a real prompt ray still resolves an invisible interaction bound.
		player.global_position = Vector3(4.25, 0.05, -2.0)
		player.rotation = Vector3.ZERO
		player.camera.rotation = Vector3.ZERO
		player.camera.look_at(Vector3(4.25, 1.26, -4.56), Vector3.UP)
		await physics_frame
		player.ray.force_raycast_update()
		player.call("_update_target")
		_check(player.prompt_target == "door",
			"front-door interaction prompt no longer resolves through the hidden proxy")

		# Drive directly into the north wall: physics must stop the player while
		# its collision visualization remains fully transparent.
		player.global_position = Vector3(0.0, 0.05, -3.8)
		player.rotation = Vector3.ZERO
		player.camera.rotation = Vector3.ZERO
		player.velocity = Vector3.ZERO
		Input.action_press("move_forward")
		for _frame in range(55):
			await physics_frame
		Input.action_release("move_forward")
		_check(player.global_position.z > -4.58,
			"north wall collision no longer stops the player")
		_check(player.global_position.y > -0.1,
			"floor collision no longer supports the player")

	var path_helpers := game.find_children("*", "Path3D", true, false)
	_check(path_helpers.size() >= 13, "cinematic camera path data is missing")
	for path_node in path_helpers:
		_check(path_node.is_in_group(DEBUG_POLICY.DEBUG_VISUALS_GROUP),
			"camera path is not protected by the debug_visuals policy: %s" % path_node.get_path())
		if path_node.has_method("get_length"):
			_check(float(path_node.call("get_length")) > 0.0,
				"hidden cinematic path lost its usable curve data: %s" % path_node.get_path())

	await _finish(game)


func _collect_interaction_proxies(node: Node, output: Array[Node]) -> void:
	if node.has_meta("interaction_id"):
		output.append(node)
	for child in node.get_children():
		_collect_interaction_proxies(child, output)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("DEBUG_OVERLAY_ACCEPTANCE: " + message)


func _finish(game: Node) -> void:
	Input.action_release("move_forward")
	game.queue_free()
	await process_frame
	if not canon_test_save_path.is_empty() and FileAccess.file_exists(canon_test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(canon_test_save_path))
	if failures.is_empty():
		print("DEBUG_OVERLAY_ACCEPTANCE PASS")
		quit(0)
	else:
		print("DEBUG_OVERLAY_ACCEPTANCE FAILURES=", failures.size())
		quit(1)

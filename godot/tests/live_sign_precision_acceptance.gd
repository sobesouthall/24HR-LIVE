extends SceneTree

const CANONICAL_COUCH_NAME := "Ocean Teal Hero Couch"
const TARGET_SLANT_DEGREES := 12.0
const MIN_BEAM_CLEARANCE := 0.125
const MAX_ALIGNMENT_ERROR := 0.006

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("LIVE_PRECISION: " + message)


func _run() -> void:
	var packed := load("res://main.tscn") as PackedScene
	_check(packed != null, "Main scene failed to load.")
	if packed == null:
		_finish()
		return
	var game := packed.instantiate() as Node3D
	root.add_child(game)
	await process_frame
	await process_frame
	await physics_frame

	var sign := game.get_node_or_null("SignatureCyanLiveNeon") as Node3D
	var visual := sign.get_node_or_null("OutlinedLiveVisual") as Node3D if sign else null
	var beam := game.get_node_or_null("CoveFasciaNorth") as Node3D
	var left_frame := game.get_node_or_null("OceanNightHeroPoster") as Node3D
	_check(sign != null and visual != null, "In-room outlined LIVE sign is missing.")
	_check(beam != null, "Horizontal wall beam is missing.")
	_check(left_frame != null, "Left picture anchor is missing.")
	if sign == null or visual == null or beam == null or left_frame == null:
		_finish(game)
		return

	var right_frames: Array[Node3D] = []
	for node_name in [
		"ClueBoardFrameTop", "ClueBoardFrameBottom",
		"ClueBoardFrameLeft", "ClueBoardFrameRight"
	]:
		var frame := game.get_node_or_null(node_name) as Node3D
		_check(frame != null, "Right picture anchor component is missing: " + node_name)
		if frame:
			right_frames.append(frame)
	if right_frames.size() != 4:
		_finish(game)
		return

	var left_bounds := _world_geometry_aabb(left_frame)
	var right_bounds := _merged_world_bounds(right_frames)
	var tube_bounds := _main_tube_world_aabb(visual)
	var beam_bounds := _world_geometry_aabb(beam)
	var expected_midpoint := (left_bounds.end.x + right_bounds.position.x) * 0.5
	var live_center := tube_bounds.get_center().x
	var left_gap := tube_bounds.position.x - left_bounds.end.x
	var right_gap := right_bounds.position.x - tube_bounds.end.x
	var beam_clearance := beam_bounds.position.y - tube_bounds.end.y

	_check(absf(live_center - expected_midpoint) <= MAX_ALIGNMENT_ERROR,
		"LIVE center %.5f is not the frame-inner-edge midpoint %.5f." % [live_center, expected_midpoint])
	_check(absf(left_gap - right_gap) <= MAX_ALIGNMENT_ERROR,
		"Unequal horizontal gaps: left %.5f m, right %.5f m." % [left_gap, right_gap])
	_check(left_gap > 0.0 and right_gap > 0.0, "LIVE overlaps a frame anchor.")
	_check(beam_clearance >= MIN_BEAM_CLEARANCE,
		"LIVE-to-beam clearance is %.5f m; minimum is %.2f m." % [beam_clearance, MIN_BEAM_CLEARANCE])
	_check(tube_bounds.end.y < beam_bounds.position.y, "LIVE tubes touch or overlap the structural beam.")

	var paths: Array = visual.call("_glyph_paths")
	_check(paths.size() == 4, "LIVE did not produce four glyph contours.")
	if paths.size() == 4:
		var slants := PackedFloat32Array([
			_stem_slant_degrees(paths[0][0], paths[0][1]),
			_stem_slant_degrees(paths[1][0], paths[1][1]),
			_v_silhouette_slant_degrees(paths[2]),
			_stem_slant_degrees(paths[3][0], paths[3][11]),
		])
		for index in range(slants.size()):
			_check(slants[index] >= 10.0 and slants[index] <= 15.0,
				"Glyph %d slant %.3f degrees is outside 10–15 degrees." % [index, slants[index]])
			_check(absf(slants[index] - TARGET_SLANT_DEGREES) <= 0.05,
				"Glyph %d does not share the 12-degree affine slant." % index)
		_check(absf(slants[2] - slants[0]) <= 0.05, "V does not lean with the L.")
		print("LIVE_PRECISION_SLANTS L=%.3f I=%.3f V=%.3f E=%.3f" % [
			slants[0], slants[1], slants[2], slants[3]])

	var subtitle := visual.get_node_or_null("SubtitleWarmWhite") as Label3D
	var subtitle_glow := visual.get_node_or_null("SubtitleSoftGlow") as Label3D
	_check(subtitle != null and subtitle_glow != null, "Subtitle core/glow layers are missing.")
	if subtitle and subtitle_glow:
		_check(subtitle.text == "FOCUS. CREATE. CONNECT." and not subtitle.text.contains("\n"), "Subtitle is not the required single line.")
		_check(subtitle.font_size >= 58, "Subtitle was not enlarged for gameplay readability.")
		_check(absf(subtitle.position.x) <= 0.001, "Subtitle is not centered under LIVE.")
		_check(absf(subtitle.rotation.z) <= 0.001, "Subtitle is italicized or rotated.")
		var glow_color := subtitle_glow.modulate
		_check(glow_color.r >= 0.90 and glow_color.g >= 0.85 and glow_color.b >= 0.78,
			"Subtitle glow is not soft white.")
		_check(glow_color.r >= glow_color.b, "Subtitle glow still reads cyan.")

	var couch := game.get_node_or_null(CANONICAL_COUCH_NAME)
	var legacy_couch_name := "Selected" + "LoungeAnchorCouch"
	var old_couch := game.get_node_or_null(legacy_couch_name)
	var couch_proxy := game.get_node_or_null("InteractionProxy_couch") as CollisionObject3D
	var interactions := game.get("interactions") as Dictionary
	_check(couch != null, "Final couch object name is missing.")
	_check(old_couch == null, "Old couch object name remains in the runtime scene.")
	_check(couch_proxy != null and str(couch_proxy.get_meta("interaction_label", "")) == CANONICAL_COUCH_NAME,
		"Couch raycast tooltip is not canonical.")
	_check(interactions.has("couch") and str(interactions.couch.label) == CANONICAL_COUCH_NAME,
		"Couch interaction/UI definition is not canonical.")

	print("LIVE_PRECISION_ALIGNMENT midpoint=%.5f live_center=%.5f left_gap=%.5f right_gap=%.5f beam_clearance=%.5f" % [
		expected_midpoint, live_center, left_gap, right_gap, beam_clearance])
	_finish(game)


func _stem_slant_degrees(bottom: Vector2, top: Vector2) -> float:
	return rad_to_deg(atan2(top.x - bottom.x, top.y - bottom.y))


func _v_silhouette_slant_degrees(path: PackedVector2Array) -> float:
	var top_center := (path[0] + path[4]) * 0.5
	var bottom_center := (path[5] + path[6]) * 0.5
	return _stem_slant_degrees(bottom_center, top_center)


func _main_tube_world_aabb(visual: Node3D) -> AABB:
	var tube_nodes: Array[Node3D] = []
	for child in visual.get_children():
		if child is MultiMeshInstance3D:
			tube_nodes.append(child as Node3D)
	return _merged_world_bounds(tube_nodes)


func _merged_world_bounds(nodes: Array[Node3D]) -> AABB:
	var found := false
	var combined := AABB()
	for node in nodes:
		var bounds := _world_geometry_aabb(node)
		if bounds.size == Vector3.ZERO:
			continue
		if not found:
			combined = bounds
			found = true
		else:
			combined = combined.merge(bounds)
	return combined


func _world_geometry_aabb(node: Node3D) -> AABB:
	var found := false
	var combined := AABB()
	var candidates: Array[Node] = [node]
	candidates.append_array(node.find_children("*", "MeshInstance3D", true, false))
	candidates.append_array(node.find_children("*", "MultiMeshInstance3D", true, false))
	for candidate in candidates:
		var local_bounds := AABB()
		if candidate is MeshInstance3D:
			var mesh_instance := candidate as MeshInstance3D
			if mesh_instance.mesh == null:
				continue
			local_bounds = mesh_instance.get_aabb()
		elif candidate is MultiMeshInstance3D:
			var multimesh_instance := candidate as MultiMeshInstance3D
			if multimesh_instance.multimesh == null or multimesh_instance.multimesh.mesh == null:
				continue
			var source_bounds := multimesh_instance.multimesh.mesh.get_aabb()
			for instance_index in range(multimesh_instance.multimesh.instance_count):
				var instance_local_bounds: AABB = (
					multimesh_instance.multimesh.get_instance_transform(instance_index) * source_bounds)
				var instance_world_bounds: AABB = multimesh_instance.global_transform * instance_local_bounds
				if not found:
					combined = instance_world_bounds
					found = true
				else:
					combined = combined.merge(instance_world_bounds)
			continue
		else:
			continue
		var world_bounds: AABB = (candidate as Node3D).global_transform * local_bounds
		if not found:
			combined = world_bounds
			found = true
		else:
			combined = combined.merge(world_bounds)
	return combined


func _finish(game: Node = null) -> void:
	if game:
		game.queue_free()
		await process_frame
	if failures.is_empty():
		print("LIVE_SIGN_PRECISION_ACCEPTANCE PASS")
		quit(0)
	else:
		print("LIVE_SIGN_PRECISION_ACCEPTANCE FAIL failures=", failures.size())
		quit(1)

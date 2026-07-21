extends SceneTree

const BASE_SCENE := "res://coastal_teal_rebuild/Couch/Variants/CoastalTeal_Couch_B_Ocean_Lounge.tscn"
const VARIANT_SCENE := "res://coastal_teal_rebuild/lounge_anchor/variant_a/CoastalTeal_Lounge_Anchor_Variant_A.tscn"


func _initialize() -> void:
	measure.call_deferred()


func measure() -> void:
	for scene_path in [BASE_SCENE, VARIANT_SCENE]:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			print("LOAD_FAIL|%s" % scene_path)
			continue
		var instance := packed.instantiate()
		root.add_child(instance)
		await process_frame
		var visual_bounds := _visual_bounds(instance)
		var collision_bounds := _collision_bounds(instance)
		print("SCENE|%s" % scene_path)
		print("VISUAL_MIN|%s" % visual_bounds.position)
		print("VISUAL_MAX|%s" % visual_bounds.end)
		print("VISUAL_SIZE|%s" % visual_bounds.size)
		print("COLLISION_MIN|%s" % collision_bounds.position)
		print("COLLISION_MAX|%s" % collision_bounds.end)
		print("COLLISION_SIZE|%s" % collision_bounds.size)
		instance.queue_free()
		await process_frame
	quit()


func _visual_bounds(root_node: Node3D) -> AABB:
	var points := PackedVector3Array()
	_collect_mesh_points(root_node, root_node, points)
	return _bounds_from_points(points)


func _collision_bounds(root_node: Node3D) -> AABB:
	var points := PackedVector3Array()
	_collect_collision_points(root_node, root_node, points)
	return _bounds_from_points(points)


func _collect_mesh_points(node: Node, root_node: Node3D, points: PackedVector3Array) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			_append_aabb_corners(mesh_instance.get_aabb(), root_node.global_transform.affine_inverse() * mesh_instance.global_transform, points)
	for child in node.get_children():
		_collect_mesh_points(child, root_node, points)


func _collect_collision_points(node: Node, root_node: Node3D, points: PackedVector3Array) -> void:
	if node is CollisionShape3D:
		var collision := node as CollisionShape3D
		if collision.shape is BoxShape3D:
			var box := collision.shape as BoxShape3D
			var local_bounds := AABB(-box.size * 0.5, box.size)
			_append_aabb_corners(local_bounds, root_node.global_transform.affine_inverse() * collision.global_transform, points)
	for child in node.get_children():
		_collect_collision_points(child, root_node, points)


func _append_aabb_corners(bounds: AABB, relative_transform: Transform3D, points: PackedVector3Array) -> void:
	for x in [bounds.position.x, bounds.end.x]:
		for y in [bounds.position.y, bounds.end.y]:
			for z in [bounds.position.z, bounds.end.z]:
				points.append(relative_transform * Vector3(x, y, z))


func _bounds_from_points(points: PackedVector3Array) -> AABB:
	if points.is_empty():
		return AABB()
	var bounds := AABB(points[0], Vector3.ZERO)
	for point in points:
		bounds = bounds.expand(point)
	return bounds

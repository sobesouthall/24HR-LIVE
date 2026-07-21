extends SceneTree

const SOURCE_PATH := "res://coastal_teal_rebuild/_source_geometry/couch_roll_pillow_v3.glb"
const FINAL_PATH := "res://coastal_teal_rebuild/lounge_anchor/variant_b/CoastalTeal_Lounge_Variant_B_RollPillow.tscn"

func _initialize() -> void:
	var source := load(SOURCE_PATH) as PackedScene
	if source == null:
		push_error("VARIANT_B_FAIL: source GLB did not load")
		quit(1)
		return
	var source_instance := source.instantiate()
	print("VARIANT_B_SOURCE_TREE")
	_print_tree(source_instance, "")
	source_instance.free()

	if not ResourceLoader.exists(FINAL_PATH):
		print("VARIANT_B_INFO: final scene has not been authored yet")
		quit(0)
		return
	var final_scene := load(FINAL_PATH) as PackedScene
	if final_scene == null:
		push_error("VARIANT_B_FAIL: final scene did not load")
		quit(1)
		return
	var final_instance := final_scene.instantiate()
	root.add_child(final_instance)
	await process_frame
	await process_frame
	var collision := final_instance.get_node_or_null("Collision/Shape") as CollisionShape3D
	var proxy := final_instance.get_node_or_null("InteractionProxy") as Marker3D
	if collision == null or collision.shape == null:
		push_error("VARIANT_B_FAIL: missing simplified collision")
		quit(1)
		return
	if proxy == null:
		push_error("VARIANT_B_FAIL: missing recommended interaction proxy marker")
		quit(1)
		return
	var mesh_count := _count_meshes(final_instance)
	if mesh_count < 1:
		push_error("VARIANT_B_FAIL: no mesh instances found")
		quit(1)
		return
	var visible_pillows := _visible_pillows(final_instance)
	if visible_pillows != PackedStringArray(["pillow_2", "pillow_4", "pillow_6"]):
		push_error("VARIANT_B_FAIL: unexpected visible pillow set %s" % [visible_pillows])
		quit(1)
		return
	var bounds := _visible_bounds(final_instance)
	var target := Vector3(2.98, 0.84, 1.06)
	if not bounds.size.is_equal_approx(target) and bounds.size.distance_to(target) > 0.002:
		push_error("VARIANT_B_FAIL: measured size %s differs from target %s" % [bounds.size, target])
		quit(1)
		return
	print("VARIANT_B_BOUNDS: position=%s size=%s" % [bounds.position, bounds.size])
	print("VARIANT_B_PASS: load/instantiate, meshes=%d, visible_pillows=%s, proxy=%s" % [mesh_count, visible_pillows, proxy.position])
	final_instance.queue_free()
	await process_frame
	quit(0)

func _print_tree(node: Node, indent: String) -> void:
	var suffix := ""
	if node is Node3D:
		var n3 := node as Node3D
		suffix = " pos=%s rot=%s scale=%s" % [n3.position, n3.rotation, n3.scale]
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			suffix += " aabb=%s surfaces=%d" % [mesh_instance.get_aabb(), mesh_instance.mesh.get_surface_count()]
	print("%s%s <%s>%s" % [indent, node.name, node.get_class(), suffix])
	for child in node.get_children():
		_print_tree(child, indent + "  ")

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count

func _visible_pillows(node: Node) -> PackedStringArray:
	var names := PackedStringArray()
	if node is MeshInstance3D and String(node.name).begins_with("pillow_") and (node as MeshInstance3D).visible:
		names.append(String(node.name))
	for child in node.get_children():
		names.append_array(_visible_pillows(child))
	names.sort()
	return names

func _visible_bounds(node: Node) -> AABB:
	var first := true
	var result := AABB()
	var meshes := _visible_meshes(node)
	for mesh_instance in meshes:
		var local_bounds := mesh_instance.get_aabb()
		for x in [local_bounds.position.x, local_bounds.end.x]:
			for y in [local_bounds.position.y, local_bounds.end.y]:
				for z in [local_bounds.position.z, local_bounds.end.z]:
					var point := mesh_instance.global_transform * Vector3(x, y, z)
					if first:
						result = AABB(point, Vector3.ZERO)
						first = false
					else:
						result = result.expand(point)
	return result

func _visible_meshes(node: Node) -> Array[MeshInstance3D]:
	var meshes: Array[MeshInstance3D] = []
	if node is MeshInstance3D and (node as MeshInstance3D).visible:
		meshes.append(node as MeshInstance3D)
	for child in node.get_children():
		meshes.append_array(_visible_meshes(child))
	return meshes

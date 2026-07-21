extends SceneTree

const ASSETS := [
	"res://coastal_teal_rebuild/Decor/SourceModels/book_occult_knowledge.glb",
	"res://coastal_teal_rebuild/Decor/SourceModels/book_fortune_telling.glb",
	"res://coastal_teal_rebuild/Decor/SourceModels/book_cartomancy.glb",
	"res://coastal_teal_rebuild/Decor/SourceModels/book_conjuring.glb",
	"res://coastal_teal_rebuild/Decor/SourceModels/book_esotericism.glb",
	"res://coastal_teal_rebuild/Decor/SourceModels/fruits_salad.glb",
	"res://coastal_teal_rebuild/Decor/SourceModels/bottle_water_b.glb",
	"res://coastal_teal_rebuild/Decor/SourceModels/potato_chips_pack.glb",
	"res://coastal_teal_rebuild/Decor/SourceModels/camera_cc0.glb",
	"res://coastal_teal_rebuild/Decor/SourceModels/cup_of_coffee.obj",
]


func _initialize() -> void:
	call_deferred("_inspect")


func _inspect() -> void:
	for asset_path in ASSETS:
		var resource := load(asset_path)
		if resource is Mesh:
			var mesh_bounds := (resource as Mesh).get_aabb()
			print(
				"DECOR_INSPECT ", asset_path,
				" position=", mesh_bounds.position,
				" size=", mesh_bounds.size,
			)
			continue
		var packed := resource as PackedScene
		if not packed:
			print("DECOR_INSPECT failed ", asset_path)
			continue
		var instance := packed.instantiate() as Node3D
		root.add_child(instance)
		await process_frame
		if asset_path.ends_with("book_occult_knowledge.glb"):
			print("DECOR_TREE_BEGIN")
			instance.print_tree_pretty()
			print("DECOR_TREE_END")
		var bounds := _world_bounds(instance)
		print(
			"DECOR_INSPECT ", asset_path,
			" position=", bounds.position,
			" size=", bounds.size,
		)
		instance.queue_free()
		await process_frame
	quit()


func _world_bounds(node: Node) -> AABB:
	var has_bounds := false
	var bounds := AABB()
	var meshes := node.find_children("*", "MeshInstance3D", true, false)
	for mesh_node in meshes:
		var mesh_instance := mesh_node as MeshInstance3D
		if not mesh_instance.mesh:
			continue
		var local_bounds := mesh_instance.get_aabb()
		var world_bounds := _transform_aabb(local_bounds, mesh_instance.global_transform)
		if has_bounds:
			bounds = bounds.merge(world_bounds)
		else:
			bounds = world_bounds
			has_bounds = true
	return bounds


func _transform_aabb(box: AABB, xform: Transform3D) -> AABB:
	var first := true
	var result := AABB()
	for x in [0.0, 1.0]:
		for y in [0.0, 1.0]:
			for z in [0.0, 1.0]:
				var corner := box.position + box.size * Vector3(x, y, z)
				var point := xform * corner
				if first:
					result = AABB(point, Vector3.ZERO)
					first = false
				else:
					result = result.expand(point)
	return result

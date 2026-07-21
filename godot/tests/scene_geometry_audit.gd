extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")

const TARGET_NAMES := [
	"CreatorDisplayShelf",
	"CreatorShelfDecorCluster",
	"FrontDoor",
	"DoorInset",
	"EntryStorage",
	"SubtleSurfboard",
	"ShoeA",
	"ShoeB",
	"VanityTable",
	"MirrorFrame",
	"OceanNightHeroPoster",
	"ClothingRail",
	"HangingLook",
	"SelectedMediaConsole",
	"CreatorGramophone",
	"NorthGalleryShelf",
	"AwardFrame",
	"AwardDisc",
	"CeilingTimberBatten",
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	for target_name in TARGET_NAMES:
		var nodes := game.find_children(target_name, "", true, false)
		for node in nodes:
			if node is Node3D:
				var bounds := _combined_world_aabb(node as Node3D)
				print(
					"SCENE_AUDIT ", (node as Node).get_path(),
					" pos=", (node as Node3D).global_position,
					" bounds=", bounds)

	for detail_root_name in ["CreatorDisplayShelf", "CreatorShelfDecorCluster"]:
		var detail_root := game.find_child(detail_root_name, true, false)
		if detail_root:
			for candidate in detail_root.find_children("*", "MeshInstance3D", true, false):
				var mesh_instance := candidate as MeshInstance3D
				if mesh_instance.mesh:
					print(
						"SCENE_AUDIT_DETAIL ", mesh_instance.get_path(),
						" bounds=", mesh_instance.global_transform * mesh_instance.mesh.get_aabb())

	game.queue_free()
	await process_frame
	quit(0)


func _combined_world_aabb(node: Node3D) -> AABB:
	var found := false
	var combined := AABB()
	var candidates: Array[Node] = [node]
	candidates.append_array(node.find_children("*", "MeshInstance3D", true, false))
	for candidate in candidates:
		if candidate is MeshInstance3D:
			var mesh_instance := candidate as MeshInstance3D
			if not mesh_instance.mesh:
				continue
			var world_bounds: AABB = mesh_instance.global_transform * mesh_instance.mesh.get_aabb()
			if not found:
				combined = world_bounds
				found = true
			else:
				combined = combined.merge(world_bounds)
	return combined

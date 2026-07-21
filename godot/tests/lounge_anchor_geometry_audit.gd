extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")

const TARGETS := [
	"Ocean Teal Hero Couch",
	"SelectedHarborAccentChair",
	"SelectedWarmFloorLamp",
	"SelectedDriftwoodSideTable",
	"SelectedWalnutCoffeeTable",
	"SelectedSeafoamLoungeRug",
	"SignatureCyanLiveNeon",
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	for target_name in TARGETS:
		var target := game.find_child(target_name, true, false) as Node3D
		if target:
			print("LOUNGE_ANCHOR_AUDIT ", target_name,
				" origin=", target.global_position,
				" bounds=", _combined_world_aabb(target))
		else:
			print("LOUNGE_ANCHOR_AUDIT missing=", target_name)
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

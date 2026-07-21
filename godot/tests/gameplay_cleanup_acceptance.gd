extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")

const FORBIDDEN_PLACEHOLDERS := [
	"FrontDoor", "DoorInset", "EntryStorage", "KeyBowl", "Mail", "Backpack",
	"Jacket", "ShoeA", "ShoeB", "ClothingRail", "HangingLook",
	"CreatorAward", "AwardFrame", "AwardDisc", "NorthGalleryShelf",
	"VanityNotebook", "JewelryTray", "SmallDeskDecorCluster", "SubtleSurfboard",
]

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	for forbidden_name in FORBIDDEN_PLACEHOLDERS:
		_check(game.find_children(forbidden_name, "", true, false).is_empty(),
			"placeholder remains: %s" % forbidden_name)

	var shelf := game.find_child("CreatorDisplayShelf", true, false) as Node3D
	var shelf_decor := game.find_child("CreatorShelfDecorCluster", true, false) as Node3D
	var shelf_surface := game.find_child("Middle Shelf", true, false) as Node3D
	_check(shelf != null and shelf_decor != null and shelf_surface != null,
		"streamer shelf audit nodes must exist")
	if shelf and shelf_decor and shelf_surface:
		var shelf_bounds := _combined_world_aabb(shelf)
		var decor_bounds := _combined_world_aabb(shelf_decor)
		var surface_bounds := _combined_world_aabb(shelf_surface)
		var shelf_top := surface_bounds.position.y + surface_bounds.size.y
		_check(decor_bounds.position.y >= shelf_top - 0.004,
			"books/decor penetrate the middle shelf")
		_check(decor_bounds.position.z >= shelf_bounds.position.z - 0.004 and
			decor_bounds.end.z <= shelf_bounds.end.z + 0.004,
			"books/decor extend beyond the shelf depth")

	var door := game.find_child("SelectedCoastalTealFrontDoor", true, false) as Node3D
	var console := game.find_child("SelectedMediaConsole", true, false) as Node3D
	var gramophone := game.find_child("CreatorGramophone", true, false) as Node3D
	var clue_cluster := game.find_child("SideboardClueCluster", true, false) as Node3D
	_check(door != null and console != null and gramophone != null and clue_cluster != null,
		"entry/clue-wall audit nodes must exist")
	if door and console and gramophone and clue_cluster:
		var door_bounds := _combined_world_aabb(door)
		var console_bounds := _combined_world_aabb(console)
		var gramophone_bounds := _combined_world_aabb(gramophone)
		var cluster_bounds := _combined_world_aabb(clue_cluster)
		var console_top := console_bounds.position.y + console_bounds.size.y
		_check(door_bounds.position.x - console_bounds.end.x >= 0.30,
			"media console crowds the front-door silhouette")
		_check(gramophone_bounds.position.y >= console_top - 0.004,
			"gramophone sinks into the sideboard")
		_check(cluster_bounds.position.y >= console_top - 0.004,
			"clue cluster sinks into the sideboard")
		_check(cluster_bounds.position.x - gramophone_bounds.end.x >= 0.05,
			"gramophone overlaps the clue cluster")
		_check(cluster_bounds.end.x <= console_bounds.end.x + 0.004,
			"clue cluster hangs beyond the sideboard")

	var surfboard := game.find_child("SelectedPatternedSurfboard", true, false) as Node3D
	_check(surfboard != null, "patterned surfboard must exist")
	if surfboard:
		_check(surfboard.find_children("*", "CollisionObject3D", true, false).is_empty(),
			"wall-mounted surfboard must not affect circulation")

	var beams: Array[Node] = []
	for candidate in game.find_children("*", "MeshInstance3D", true, false):
		if String(candidate.name).begins_with("CeilingTimberBatten"):
			beams.append(candidate)
	print("GAMEPLAY_CLEANUP_ACCEPTANCE ceiling_battens=", beams.size(), " names=", beams.map(func(node: Node) -> String: return String(node.name)))
	_check(beams.size() == 4, "exactly four ceiling battens should remain")
	for beam in beams:
		var beam_bounds := _combined_world_aabb(beam as Node3D)
		_check(beam_bounds.position.z <= -4.94 and beam_bounds.end.z >= 4.94,
			"ceiling batten does not resolve into both wall boundaries")

	game.queue_free()
	await process_frame
	if failures.is_empty():
		print("GAMEPLAY_CLEANUP_ACCEPTANCE PASS: all hard-fail geometry checks cleared")
		quit(0)
	else:
		for failure in failures:
			push_error("GAMEPLAY_CLEANUP_ACCEPTANCE FAIL: " + failure)
		quit(1)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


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

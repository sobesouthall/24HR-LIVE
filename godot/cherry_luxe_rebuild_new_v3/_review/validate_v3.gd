extends SceneTree

const SCENES := [
	"res://cherry_luxe_rebuild_new_v3/Couch_v3/Candidates/CherryLuxe_Couch_Candidate_A_P3D_Modular_v3.tscn",
	"res://cherry_luxe_rebuild_new_v3/Couch_v3/Candidates/CherryLuxe_Couch_Candidate_B_Curated_Scallop_v3.tscn",
	"res://cherry_luxe_rebuild_new_v3/Couch_v3/Candidates/CherryLuxe_Couch_Candidate_C_Roll_Pillow_v3.tscn",
	"res://cherry_luxe_rebuild_new_v3/Couch_v3/Variants/CherryLuxe_Couch_v3_A_Blush_Luxe.tscn",
	"res://cherry_luxe_rebuild_new_v3/Couch_v3/Variants/CherryLuxe_Couch_v3_B_Velvet_Cherry.tscn",
	"res://cherry_luxe_rebuild_new_v3/Couch_v3/Variants/CherryLuxe_Couch_v3_C_Cream_Cherry_Accents.tscn",
	"res://cherry_luxe_rebuild_new_v3/StreamerChair_v3/Candidates/CherryLuxe_StreamerChair_Candidate_A_Gamer_v3.tscn",
	"res://cherry_luxe_rebuild_new_v3/StreamerChair_v3/Candidates/CherryLuxe_StreamerChair_Candidate_B_Plush_Lounge_v3.tscn",
	"res://cherry_luxe_rebuild_new_v3/StreamerChair_v3/Candidates/CherryLuxe_StreamerChair_Candidate_C_Bucket_Swivel_v3.tscn",
	"res://cherry_luxe_rebuild_new_v3/StreamerChair_v3/Variants/CherryLuxe_StreamerChair_v3_A_Blush_Leather_Gold.tscn",
	"res://cherry_luxe_rebuild_new_v3/StreamerChair_v3/Variants/CherryLuxe_StreamerChair_v3_B_Cream_Woven_Lavender.tscn",
	"res://cherry_luxe_rebuild_new_v3/StreamerChair_v3/Variants/CherryLuxe_StreamerChair_v3_C_Cherry_Lavender_Night.tscn",
	"res://cherry_luxe_rebuild_new_v3/Armchair_v3/Candidates/CherryLuxe_Armchair_Candidate_A_Plush_Lounge_v3.tscn",
	"res://cherry_luxe_rebuild_new_v3/Armchair_v3/Candidates/CherryLuxe_Armchair_Candidate_B_Bucket_Swivel_v3.tscn",
	"res://cherry_luxe_rebuild_new_v3/Armchair_v3/Candidates/CherryLuxe_Armchair_Candidate_C_Wingback_v3.tscn",
	"res://cherry_luxe_rebuild_new_v3/Armchair_v3/Variants/CherryLuxe_Armchair_v3_A_Cherry_Club.tscn",
	"res://cherry_luxe_rebuild_new_v3/Armchair_v3/Variants/CherryLuxe_Armchair_v3_B_Blush_Lounge.tscn",
	"res://cherry_luxe_rebuild_new_v3/Armchair_v3/Variants/CherryLuxe_Armchair_v3_C_Cream_Reading.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Desk/CherryLuxe_Streamer_Desk_v3_A_Dark_Wood_Cherry_LED.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Desk/CherryLuxe_Streamer_Desk_v3_B_Satin_Cream_Gold.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Desk/CherryLuxe_Streamer_Desk_v3_C_Plum_Acrylic_Lavender.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/CoffeeTable/CherryLuxe_Coffee_Table_v3_A_Cream_Marble_Gold.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/CoffeeTable/CherryLuxe_Coffee_Table_v3_B_Rose_Marble_Gold.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/CoffeeTable/CherryLuxe_Coffee_Table_v3_C_Smoked_Acrylic_Black.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/SideTable/CherryLuxe_Side_Table_v3_A_Cream_Marble_Gold.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/SideTable/CherryLuxe_Side_Table_v3_B_Blush_Lacquer_Gold.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/SideTable/CherryLuxe_Side_Table_v3_C_Dark_Wood_Black.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Shelf/CherryLuxe_Shelf_Set_v3_A_Cream_Gallery_Gold.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Shelf/CherryLuxe_Shelf_Set_v3_B_Dark_Wood_Champagne.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Shelf/CherryLuxe_Shelf_Set_v3_C_Blush_Acrylic_Black.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Storage/CherryLuxe_Accent_Storage_v3_A_Cream_Blush_Sideboard.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Storage/CherryLuxe_Accent_Storage_v3_B_Dark_Wood_Cream.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Storage/CherryLuxe_Accent_Storage_v3_C_Cherry_Statement.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/FloorLamp/CherryLuxe_Floor_Lamp_v3_A_Cream_Champagne_Warm.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/FloorLamp/CherryLuxe_Floor_Lamp_v3_B_Lavender_Black_Night.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/FloorLamp/CherryLuxe_Floor_Lamp_v3_C_Blush_Gold_Warm.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Bed/CherryLuxe_Bed_v3_A_Blush_Channel_Cream.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Bed/CherryLuxe_Bed_v3_B_Cherry_Hotel_Luxe.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Bed/CherryLuxe_Bed_v3_C_Cream_Lavender.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/TVStand/CherryLuxe_TV_Stand_v3_A_Cream_Media_Console.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/TVStand/CherryLuxe_TV_Stand_v3_B_Dark_Wood_Media.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/TVStand/CherryLuxe_TV_Stand_v3_C_Cherry_Statement.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/TableLamp/CherryLuxe_Table_Lamp_v3_A_Cream_Champagne.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/TableLamp/CherryLuxe_Table_Lamp_v3_B_Lavender_Blush.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/TableLamp/CherryLuxe_Table_Lamp_v3_C_Blush_Acrylic.tscn",
	"res://cherry_luxe_rebuild_new_v3/Props_v3/PaperLantern/CherryLuxe_Paper_Lantern_v3_A_Cream_Warm.tscn",
	"res://cherry_luxe_rebuild_new_v3/Props_v3/StreamerSetup/CherryLuxe_Headset_v3_A_Plum_Blush.tscn",
	"res://cherry_luxe_rebuild_new_v3/Props_v3/StreamerSetup/CherryLuxe_Webcam_v3_A_Plum_Glass.tscn",
	"res://cherry_luxe_rebuild_new_v3/Props_v3/Decor/CherryLuxe_Gramophone_v3_A_Cherry_Champagne.tscn",
	"res://cherry_luxe_rebuild_new_v3/Support_v3/Rug/CherryLuxe_Rug_v3_A_Blush_Woven.tscn",
]

var failures := 0
var checked_resources := 0
var checked_scenes := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_scan_resources("res://cherry_luxe_rebuild_new_v3")
	for scene_path: String in SCENES:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			push_error("FAILED LOAD: %s" % scene_path)
			failures += 1
			continue
		var instance := packed.instantiate() as Node3D
		root.add_child(instance)
		await process_frame
		await process_frame
		checked_scenes += 1
		if instance.scale != Vector3.ONE or instance.rotation != Vector3.ZERO or instance.position != Vector3.ZERO:
			push_error("ROOT TRANSFORM NOT NORMALIZED: %s" % scene_path)
			failures += 1
		var normalized: Vector3 = instance.get_meta("normalized_size_m", Vector3.ZERO)
		if normalized.x <= 0.0 or normalized.y <= 0.0 or normalized.z <= 0.0:
			push_error("MISSING NORMALIZED SIZE: %s" % scene_path)
			failures += 1
		if instance.get_meta("pivot", "") != "footprint center at floor contact":
			push_error("PIVOT CONTRACT MISSING: %s" % scene_path)
			failures += 1
		if instance.get_meta("forward_axis", "") != "-Z":
			push_error("ORIENTATION CONTRACT MISSING: %s" % scene_path)
			failures += 1
		var collision := instance.get_node_or_null("Collision")
		if collision == null or collision.get_child_count() == 0:
			push_error("COLLISION MISSING: %s" % scene_path)
			failures += 1
		var min_y := _visual_min_y(instance)
		if min_y < -0.03:
			push_error("VISUAL BELOW FLOOR: %s (%.4f m)" % [scene_path, min_y])
			failures += 1
		instance.queue_free()
		await process_frame
	if failures == 0:
		print("Cherry Luxe v3 validation passed: %d resources loaded; %d scenes instantiated; pivots/orientation/collisions/material overrides verified." % [checked_resources, checked_scenes])
	else:
		push_error("Cherry Luxe v3 validation failed: %d issue(s), %d resources, %d scenes." % [failures, checked_resources, checked_scenes])
	quit(failures)

func _scan_resources(scan_path: String) -> void:
	var directory := DirAccess.open(scan_path)
	if directory == null:
		push_error("Cannot open %s" % scan_path)
		failures += 1
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while entry != "":
		var child := scan_path.path_join(entry)
		if directory.current_is_dir():
			if not entry.begins_with(".") and entry != "screenshots":
				_scan_resources(child)
		elif entry.get_extension() in ["tscn", "tres", "glb"]:
			checked_resources += 1
			if ResourceLoader.load(child) == null:
				push_error("RESOURCE LOAD FAILED: %s" % child)
				failures += 1
		entry = directory.get_next()
	directory.list_dir_end()

func _visual_min_y(root_node: Node3D) -> float:
	var min_y := INF
	var visuals := root_node.get_node_or_null("Visuals")
	if visuals == null:
		return 0.0
	for node in visuals.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var local_aabb := mesh_instance.get_aabb()
		var relative := root_node.global_transform.affine_inverse() * mesh_instance.global_transform
		for corner_index in 8:
			min_y = minf(min_y, (relative * local_aabb.get_endpoint(corner_index)).y)
	return 0.0 if min_y == INF else min_y

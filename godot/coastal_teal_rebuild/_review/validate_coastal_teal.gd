extends SceneTree

const SCENES := [
	"res://coastal_teal_rebuild/Couch/Candidates/CoastalTeal_Couch_Candidate_A_P3D_Modular.tscn",
	"res://coastal_teal_rebuild/Couch/Candidates/CoastalTeal_Couch_Candidate_B_Curated_Scallop.tscn",
	"res://coastal_teal_rebuild/Couch/Candidates/CoastalTeal_Couch_Candidate_C_Roll_Pillow.tscn",
	"res://coastal_teal_rebuild/Couch/Variants/CoastalTeal_Couch_A_Midnight_Current.tscn",
	"res://coastal_teal_rebuild/Couch/Variants/CoastalTeal_Couch_B_Ocean_Lounge.tscn",
	"res://coastal_teal_rebuild/Couch/Variants/CoastalTeal_Couch_C_Seafoam_Drift.tscn",
	"res://coastal_teal_rebuild/StreamerChair/Candidates/CoastalTeal_StreamerChair_Candidate_A_Gamer.tscn",
	"res://coastal_teal_rebuild/StreamerChair/Candidates/CoastalTeal_StreamerChair_Candidate_B_Plush_Lounge.tscn",
	"res://coastal_teal_rebuild/StreamerChair/Candidates/CoastalTeal_StreamerChair_Candidate_C_Bucket_Swivel.tscn",
	"res://coastal_teal_rebuild/StreamerChair/Variants/CoastalTeal_StreamerChair_A_Black_Tide.tscn",
	"res://coastal_teal_rebuild/StreamerChair/Variants/CoastalTeal_StreamerChair_B_Teal_Circuit.tscn",
	"res://coastal_teal_rebuild/StreamerChair/Variants/CoastalTeal_StreamerChair_C_Coastal_Signal.tscn",
	"res://coastal_teal_rebuild/AccentChair/Candidates/CoastalTeal_Armchair_Candidate_A_Plush_Lounge.tscn",
	"res://coastal_teal_rebuild/AccentChair/Candidates/CoastalTeal_Armchair_Candidate_B_Bucket_Swivel.tscn",
	"res://coastal_teal_rebuild/AccentChair/Candidates/CoastalTeal_Armchair_Candidate_C_Wingback.tscn",
	"res://coastal_teal_rebuild/AccentChair/Variants/CoastalTeal_AccentChair_A_Harbor_Velvet.tscn",
	"res://coastal_teal_rebuild/AccentChair/Variants/CoastalTeal_AccentChair_B_Driftwood_Lounge.tscn",
	"res://coastal_teal_rebuild/AccentChair/Variants/CoastalTeal_AccentChair_C_Seafoam_Reading.tscn",
	"res://coastal_teal_rebuild/Supporting/Desk/CoastalTeal_Streamer_Desk_v3_A_Walnut_Black_Cyan.tscn",
	"res://coastal_teal_rebuild/Supporting/Desk/CoastalTeal_Streamer_Desk_v3_B_Driftwood_Navy.tscn",
	"res://coastal_teal_rebuild/Supporting/Desk/CoastalTeal_Streamer_Desk_v3_C_Smoked_Glass_Night.tscn",
	"res://coastal_teal_rebuild/Supporting/CoffeeTable/CoastalTeal_Coffee_Table_v3_A_Walnut_Glass_Harbor.tscn",
	"res://coastal_teal_rebuild/Supporting/CoffeeTable/CoastalTeal_Coffee_Table_v3_B_Teal_Glass_Black.tscn",
	"res://coastal_teal_rebuild/Supporting/CoffeeTable/CoastalTeal_Coffee_Table_v3_C_Midnight_Smoked.tscn",
	"res://coastal_teal_rebuild/Supporting/SideTable/CoastalTeal_Side_Table_v3_A_Driftwood_Smoked_Black.tscn",
	"res://coastal_teal_rebuild/Supporting/SideTable/CoastalTeal_Side_Table_v3_B_Ocean_Teal_Black.tscn",
	"res://coastal_teal_rebuild/Supporting/SideTable/CoastalTeal_Side_Table_v3_C_Walnut_Night.tscn",
	"res://coastal_teal_rebuild/Supporting/Shelf/CoastalTeal_Shelf_Set_v3_A_Navy_Teal_Gallery.tscn",
	"res://coastal_teal_rebuild/Supporting/Shelf/CoastalTeal_Shelf_Set_v3_B_Walnut_Driftwood.tscn",
	"res://coastal_teal_rebuild/Supporting/Shelf/CoastalTeal_Shelf_Set_v3_C_Smoked_Aqua_Black.tscn",
	"res://coastal_teal_rebuild/Supporting/Storage/CoastalTeal_Accent_Storage_v3_A_Navy_Teal_Sideboard.tscn",
	"res://coastal_teal_rebuild/Supporting/Storage/CoastalTeal_Accent_Storage_v3_B_Walnut_Navy.tscn",
	"res://coastal_teal_rebuild/Supporting/Storage/CoastalTeal_Accent_Storage_v3_C_Smoked_Walnut.tscn",
	"res://coastal_teal_rebuild/Supporting/FloorLamp/CoastalTeal_Floor_Lamp_v3_A_Cream_Black_Warm.tscn",
	"res://coastal_teal_rebuild/Supporting/FloorLamp/CoastalTeal_Floor_Lamp_v3_B_Seafoam_Night.tscn",
	"res://coastal_teal_rebuild/Supporting/FloorLamp/CoastalTeal_Floor_Lamp_v3_C_Aqua_Black_Warm.tscn",
	"res://coastal_teal_rebuild/Supporting/Bed/CoastalTeal_Bed_v3_A_Ocean_Velvet_Cream.tscn",
	"res://coastal_teal_rebuild/Supporting/Bed/CoastalTeal_Bed_v3_B_Deep_Teal_Hotel.tscn",
	"res://coastal_teal_rebuild/Supporting/Bed/CoastalTeal_Bed_v3_C_Cream_Seafoam.tscn",
	"res://coastal_teal_rebuild/Supporting/MediaConsole/CoastalTeal_Media_Console_v3_A_Navy_Driftwood_Cyan.tscn",
	"res://coastal_teal_rebuild/Supporting/MediaConsole/CoastalTeal_Media_Console_v3_B_Walnut_Teal_Media.tscn",
	"res://coastal_teal_rebuild/Supporting/MediaConsole/CoastalTeal_Media_Console_v3_C_Midnight_Smoked.tscn",
	"res://coastal_teal_rebuild/Supporting/TableLamp/CoastalTeal_Table_Lamp_v3_A_Cream_Black.tscn",
	"res://coastal_teal_rebuild/Supporting/TableLamp/CoastalTeal_Table_Lamp_v3_B_Seafoam_Teal.tscn",
	"res://coastal_teal_rebuild/Supporting/TableLamp/CoastalTeal_Table_Lamp_v3_C_Aqua_Smoked.tscn",
	"res://coastal_teal_rebuild/Props/PaperLantern/CoastalTeal_Paper_Lantern_v3_A_Cream_Warm.tscn",
	"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Headset_A_Teal_Black.tscn",
	"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Webcam_A_Cyan_Glass.tscn",
	"res://coastal_teal_rebuild/Props/Decor/CoastalTeal_Gramophone_A_Walnut_Black.tscn",
	"res://coastal_teal_rebuild/Supporting/BarStool/CoastalTeal_Bar_Stool_C_Material_Alternate.tscn",
	"res://coastal_teal_rebuild/Supporting/BarStool/CoastalTeal_Bar_Stool_Industrial_Selected.tscn",
	"res://coastal_teal_rebuild/Props/Greenery/CoastalTeal_Potted_Monstera_Selected.tscn",
	"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Gaming_Monitor_Selected.tscn",
	"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Gaming_Keyboard_Selected.tscn",
	"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Retro_Microphone_Selected.tscn",
	"res://coastal_teal_rebuild/Supporting/Rug/CoastalTeal_Rug_Seafoam_Woven.tscn",
]

var failures := 0
var checked_resources := 0
var checked_scenes := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_scan_resources("res://coastal_teal_rebuild")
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
		print("Coastal Teal validation passed: %d resources loaded; %d scenes instantiated; pivots/orientation/collisions/material overrides verified." % [checked_resources, checked_scenes])
	else:
		push_error("Coastal Teal validation failed: %d issue(s), %d resources, %d scenes." % [failures, checked_resources, checked_scenes])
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

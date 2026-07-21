extends SceneTree

const SCENES := [
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Couch/CherryLuxe_Couch_v2_A_Blush_Luxe.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Couch/CherryLuxe_Couch_v2_B_Velvet_Cherry.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Couch/CherryLuxe_Couch_v2_C_Cream_Cherry_Accents.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/GamingRoomFurniture_v2/StreamerChair/CherryLuxe_Streamer_Chair_v2_A_Blush_Leather_Gold.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/GamingRoomFurniture_v2/StreamerChair/CherryLuxe_Streamer_Chair_v2_B_Cream_Woven_Lavender.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/GamingRoomFurniture_v2/StreamerChair/CherryLuxe_Streamer_Chair_v2_C_Cherry_Lavender_Night.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/DSFurniturePack01_v2/Desk/CherryLuxe_Streamer_Desk_v2_A_Dark_Wood_Cherry_Edge.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/DSFurniturePack01_v2/Desk/CherryLuxe_Streamer_Desk_v2_B_Satin_Cream_Gold.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/DSFurniturePack01_v2/Desk/CherryLuxe_Streamer_Desk_v2_C_Plum_Lacquer_Acrylic.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/DSFurniturePack01_v2/CoffeeTable/CherryLuxe_Coffee_Table_v2_A_Cream_Marble_Gold.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/DSFurniturePack01_v2/CoffeeTable/CherryLuxe_Coffee_Table_v2_B_Blush_Lacquer_Gold.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/DSFurniturePack01_v2/CoffeeTable/CherryLuxe_Coffee_Table_v2_C_Smoked_Acrylic_Dark_Wood.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Side Table_v2/CherryLuxe_Side_Table_v2_A_Round_Marble_Pedestal.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Side Table_v2/CherryLuxe_Side_Table_v2_B_Blush_Drum.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Side Table_v2/CherryLuxe_Side_Table_v2_C_Acrylic_C_Table.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Lights/FloorLamp/CherryLuxe_Floor_Lamp_v2_A_Arc_Cream_Champagne.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Lights/FloorLamp/CherryLuxe_Floor_Lamp_v2_B_Plum_Lavender_LED.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Lights/FloorLamp/CherryLuxe_Floor_Lamp_v2_C_Blush_Tripod.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Shelf/CherryLuxe_Shelf_Set_v2_A_Cream_Gallery_Shelves.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Shelf/CherryLuxe_Shelf_Set_v2_B_Dark_Wood_Staggered.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Shelf/CherryLuxe_Shelf_Set_v2_C_Acrylic_Display.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese Apartment Props and Furniture - FBX_v2/Storage/CherryLuxe_Accent_Storage_v2_A_Cream_Blush_Sideboard.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese Apartment Props and Furniture - FBX_v2/Storage/CherryLuxe_Accent_Storage_v2_B_Dark_Wood_Cream.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese Apartment Props and Furniture - FBX_v2/Storage/CherryLuxe_Accent_Storage_v2_C_Cherry_Acrylic.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Armchair_v2/CherryLuxe_Armchair_v2_A_Cherry_Club.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Armchair_v2/CherryLuxe_Armchair_v2_B_Blush_Lounge.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Armchair_v2/CherryLuxe_Armchair_v2_C_Cream_Reading.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/bedroom_v2/Bed/CherryLuxe_Bed_v2_A_Blush_Channel_Headboard.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/bedroom_v2/Bed/CherryLuxe_Bed_v2_B_Cherry_Hotel_Luxe.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/bedroom_v2/Bed/CherryLuxe_Bed_v2_C_Cream_Soft_Luxe.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese Apartment Props and Furniture - FBX_v2/Vanity/CherryLuxe_Vanity_v2_A_Cream_Oval_Mirror.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese Apartment Props and Furniture - FBX_v2/Vanity/CherryLuxe_Vanity_v2_B_Blush_Glam.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese Apartment Props and Furniture - FBX_v2/Vanity/CherryLuxe_Vanity_v2_C_Dark_Wood_Night.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/living room_v2/Rug/CherryLuxe_Rug_v2_A_Blush_Carpet012.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/living room_v2/Rug/CherryLuxe_Rug_v2_B_Lavender_Carpet012.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/living room_v2/Rug/CherryLuxe_Rug_v2_C_Cream_Woven.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/DSFurniturePack01_v2/TVStand/CherryLuxe_TV_Stand_v2_A_Cream_Media_Console.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/DSFurniturePack01_v2/TVStand/CherryLuxe_TV_Stand_v2_B_Dark_Wood_Media.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/DSFurniturePack01_v2/TVStand/CherryLuxe_TV_Stand_v2_C_Cherry_Statement.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Study lights_v2/TableLamp/CherryLuxe_Table_Lamp_v2_A_Cream_Champagne.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Study lights_v2/TableLamp/CherryLuxe_Table_Lamp_v2_B_Lavender_Blush.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Study lights_v2/TableLamp/CherryLuxe_Table_Lamp_v2_C_Blush_Acrylic.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Study lights_v2/WallLamp/CherryLuxe_Wall_Lamp_v2_A_Cream_Sconce.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Study lights_v2/WallLamp/CherryLuxe_Wall_Lamp_v2_B_Lavender_Sconce.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Study lights_v2/WallLamp/CherryLuxe_Wall_Lamp_v2_C_Blush_Sconce.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Bath_Hygiene_v2/Bathroom/CherryLuxe_Bathroom_Vanity_v2_A_Cream_Blush_Vanity.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Bath_Hygiene_v2/Bathroom/CherryLuxe_Bathroom_Vanity_v2_B_Blush_Vanity.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Bath_Hygiene_v2/Bathroom/CherryLuxe_Bathroom_Vanity_v2_C_Warm_Wood_Vanity.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese apartment objects_v2/Decor/CherryLuxe_Bar_Cart_v2_A_Acrylic_Champagne_Cart.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese apartment objects_v2/Decor/CherryLuxe_Bar_Cart_v2_B_Rose_Marble_Cart.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese apartment objects_v2/Decor/CherryLuxe_Bar_Cart_v2_C_Dark_Wood_Cart.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Dining/Table/CherryLuxe_Dining_Table_v2_A_Dark_Wood_Dining.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Dining/Table/CherryLuxe_Dining_Table_v2_B_Marble_Dining.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Dining/Table/CherryLuxe_Dining_Table_v2_C_Cream_Dining.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Dining/Chair/CherryLuxe_Dining_Chair_v2_A_Blush_Dining.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Dining/Chair/CherryLuxe_Dining_Chair_v2_B_Cream_Dining.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/FurnitureSet_Godot_v2/Dining/Chair/CherryLuxe_Dining_Chair_v2_C_Cherry_Dining.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Side Table_v2/Nightstand/CherryLuxe_Nightstand_v2_A_Cream_Charging_Nightstand.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Side Table_v2/Nightstand/CherryLuxe_Nightstand_v2_B_Blush_Charging_Nightstand.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Side Table_v2/Nightstand/CherryLuxe_Nightstand_v2_C_Dark_Wood_Charging_Nightstand.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese One Room Apartment - FBX_v2/ModularShell/WallPanel_WarmTaupe_v2.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese One Room Apartment - FBX_v2/ModularShell/FloorPanel_WarmWood_v2.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese One Room Apartment - FBX_v2/ModularShell/WindowPanel_LED_v2.tscn",
	"res://cherry_luxe_rebuild_all_v2/furniture and fixtures/Japanese One Room Apartment - FBX_v2/ModularShell/CurtainPanel_Velvet_v2.tscn",
]

var failures := 0
var checked_resources := 0
var checked_scenes := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	_scan_resources("res://cherry_luxe_rebuild_all_v2/furniture and fixtures")
	for scene_path: String in SCENES:
		var packed := load(scene_path) as PackedScene
		if packed == null:
			push_error("FAILED LOAD: %s" % scene_path)
			failures += 1
			continue
		var instance := packed.instantiate() as Node3D
		root.add_child(instance)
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
		if min_y < -0.025:
			push_error("VISUAL BELOW FLOOR: %s (%.4f m)" % [scene_path, min_y])
			failures += 1
		instance.queue_free()
		await process_frame
	if failures == 0:
		print("Cherry Luxe v2 validation passed: %d resources loaded; %d scenes instantiated; pivots/orientation/collision normalized." % [checked_resources, checked_scenes])
	else:
		push_error("Cherry Luxe v2 validation failed: %d issue(s), %d resources, %d scenes." % [failures, checked_resources, checked_scenes])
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
		elif entry.get_extension() in ["tscn", "tres"]:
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
	for child in visuals.get_children():
		if child is MeshInstance3D:
			var mesh_instance := child as MeshInstance3D
			if mesh_instance.mesh == null:
				continue
			var local_aabb: AABB = mesh_instance.get_aabb()
			var relative: Transform3D = root_node.global_transform.affine_inverse() * mesh_instance.global_transform
			for corner_index in 8:
				min_y = minf(min_y, (relative * local_aabb.get_endpoint(corner_index)).y)
	return 0.0 if min_y == INF else min_y

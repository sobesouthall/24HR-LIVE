@tool
extends Node3D

@export_enum(
	"couch",
	"streamer_chair",
	"desk",
	"coffee_table",
	"side_table",
	"floor_lamp",
	"shelves",
	"storage",
	"armchair",
	"bed",
	"vanity",
	"rug",
	"tv_stand",
	"table_lamp",
	"wall_lamp",
	"bath_vanity",
	"bar_cart",
	"dining_table",
	"dining_chair",
	"nightstand",
	"wall_panel",
	"floor_panel",
	"window_panel",
	"curtain_panel"
) var item_type: String = "couch"
@export_range(1, 3, 1) var variant: int = 1
@export var source_basis: String = ""
@export var normalized_size: Vector3 = Vector3.ONE
@export var selected_variant: bool = false
@export var texel_density_px_per_m: int = 512

const MATERIAL_ROOT := "res://cherry_luxe_rebuild_all_v2/furniture and fixtures/_shared/materials/"

var materials: Dictionary = {}
var collision_body: StaticBody3D

func _ready() -> void:
	if get_node_or_null("Visuals") != null:
		return
	_load_materials()
	set_meta("units", "meters")
	set_meta("up_axis", "+Y")
	set_meta("forward_axis", "-Z")
	set_meta("pivot", "footprint center at floor contact")
	set_meta("normalized_size_m", normalized_size)
	set_meta("texel_density_px_per_m", texel_density_px_per_m)
	set_meta("source_basis", source_basis)
	set_meta("variant", variant)
	set_meta("selected", selected_variant)
	var visuals := Node3D.new()
	visuals.name = "Visuals"
	add_child(visuals)
	collision_body = StaticBody3D.new()
	collision_body.name = "Collision"
	collision_body.collision_layer = 1
	collision_body.collision_mask = 1
	add_child(collision_body)
	match item_type:
		"couch":
			_build_couch()
		"streamer_chair":
			_build_streamer_chair()
		"desk":
			_build_desk()
		"coffee_table":
			_build_coffee_table()
		"side_table":
			_build_side_table()
		"floor_lamp":
			_build_floor_lamp()
		"shelves":
			_build_shelves()
		"storage":
			_build_storage()
		"armchair":
			_build_armchair()
		"bed":
			_build_bed()
		"vanity":
			_build_vanity()
		"rug":
			_build_rug()
		"tv_stand":
			_build_tv_stand()
		"table_lamp":
			_build_table_lamp()
		"wall_lamp":
			_build_wall_lamp()
		"bath_vanity":
			_build_bath_vanity()
		"bar_cart":
			_build_bar_cart()
		"dining_table":
			_build_dining_table()
		"dining_chair":
			_build_dining_chair()
		"nightstand":
			_build_nightstand()
		"wall_panel":
			_build_wall_panel()
		"floor_panel":
			_build_floor_panel()
		"window_panel":
			_build_window_panel()
		"curtain_panel":
			_build_curtain_panel()

func _load_materials() -> void:
	var names: Array[String] = [
		"velvet_blush_v2",
		"velvet_cherry_v2",
		"velvet_lavender_v2",
		"woven_cream_v2",
		"leather_blush_v2",
		"satin_blush_v2",
		"dark_wood_v2",
		"warm_taupe_wood_v2",
		"cream_lacquer_v2",
		"blush_lacquer_v2",
		"cherry_lacquer_v2",
		"plum_tech_plastic_v2",
		"white_marble_v2",
		"rose_marble_v2",
		"clear_acrylic_v2",
		"smoked_acrylic_v2",
		"champagne_gold_v2",
		"screen_glass_v2",
		"warm_taupe_wall_v2",
		"rug_blush_v2",
		"rug_lavender_v2",
		"warm_lamp_v2",
		"led_pink_v2",
		"led_lavender_v2",
	]
	for material_name: String in names:
		materials[material_name] = load(MATERIAL_ROOT + material_name + ".tres")

func _mat(name: String) -> Material:
	return materials.get(name) as Material

func _visuals() -> Node3D:
	return get_node("Visuals") as Node3D

func _add_rounded(
	node_name: String,
	size: Vector3,
	position: Vector3,
	material_name: String,
	radius: float = 0.04,
	rotation: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	mesh_instance.rotation = rotation
	mesh_instance.mesh = _rounded_box_mesh(size, radius)
	mesh_instance.material_override = _mat(material_name)
	_visuals().add_child(mesh_instance)
	return mesh_instance

func _add_box(
	node_name: String,
	size: Vector3,
	position: Vector3,
	material_name: String,
	rotation: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	mesh_instance.rotation = rotation
	mesh_instance.mesh = box
	mesh_instance.material_override = _mat(material_name)
	_visuals().add_child(mesh_instance)
	return mesh_instance

func _add_cylinder(
	node_name: String,
	radius: float,
	height: float,
	position: Vector3,
	material_name: String,
	rotation: Vector3 = Vector3.ZERO,
	radial_segments: int = 24
) -> MeshInstance3D:
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = radial_segments
	cylinder.rings = 2
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	mesh_instance.rotation = rotation
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = _mat(material_name)
	_visuals().add_child(mesh_instance)
	return mesh_instance

func _add_frustum(
	node_name: String,
	top_radius: float,
	bottom_radius: float,
	height: float,
	position: Vector3,
	material_name: String,
	rotation: Vector3 = Vector3.ZERO,
	radial_segments: int = 32
) -> MeshInstance3D:
	var frustum := CylinderMesh.new()
	frustum.top_radius = top_radius
	frustum.bottom_radius = bottom_radius
	frustum.height = height
	frustum.radial_segments = radial_segments
	frustum.rings = 2
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	mesh_instance.rotation = rotation
	mesh_instance.mesh = frustum
	mesh_instance.material_override = _mat(material_name)
	_visuals().add_child(mesh_instance)
	return mesh_instance

func _add_sphere(
	node_name: String,
	radius: float,
	position: Vector3,
	material_name: String,
	scale_value: Vector3 = Vector3.ONE
) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 24
	sphere.rings = 12
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	mesh_instance.scale = scale_value
	mesh_instance.mesh = sphere
	mesh_instance.material_override = _mat(material_name)
	_visuals().add_child(mesh_instance)
	return mesh_instance

func _add_torus(
	node_name: String,
	inner_radius: float,
	outer_radius: float,
	position: Vector3,
	material_name: String,
	rotation: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.inner_radius = inner_radius
	torus.outer_radius = outer_radius
	torus.rings = 32
	torus.ring_segments = 10
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.position = position
	mesh_instance.rotation = rotation
	mesh_instance.mesh = torus
	mesh_instance.material_override = _mat(material_name)
	_visuals().add_child(mesh_instance)
	return mesh_instance

func _add_box_collision(node_name: String, size: Vector3, position: Vector3, rotation: Vector3 = Vector3.ZERO) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.name = node_name
	collision.position = position
	collision.rotation = rotation
	collision.shape = shape
	collision_body.add_child(collision)

func _add_cylinder_collision(node_name: String, radius: float, height: float, position: Vector3) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	var collision := CollisionShape3D.new()
	collision.name = node_name
	collision.position = position
	collision.shape = shape
	collision_body.add_child(collision)

func _add_light(node_name: String, position: Vector3, color: Color, energy: float, light_range: float) -> void:
	var light := OmniLight3D.new()
	light.name = node_name
	light.position = position
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	light.shadow_enabled = false
	_visuals().add_child(light)

func _build_couch() -> void:
	var upholstery: String = ["", "velvet_blush_v2", "velvet_cherry_v2", "woven_cream_v2"][variant]
	var frame: String = ["", "warm_taupe_wood_v2", "dark_wood_v2", "cherry_lacquer_v2"][variant]
	var piping: String = ["", "woven_cream_v2", "satin_blush_v2", "champagne_gold_v2"][variant]
	var width := 2.28
	_add_rounded("StructuralPlinth", Vector3(width, 0.22, 0.78), Vector3(0, 0.28, 0.02), frame, 0.055)
	_add_rounded("BackRail", Vector3(2.12, 0.62, 0.18), Vector3(0, 0.68, 0.34), upholstery, 0.075, Vector3(-0.08, 0, 0))
	for foot_x: float in [-0.91, 0.91]:
		for foot_z: float in [-0.27, 0.27]:
			_add_cylinder("ChampagneFoot", 0.035, 0.16, Vector3(foot_x, 0.08, foot_z), "champagne_gold_v2")
	for index in 3:
		var x := -0.70 + index * 0.70
		_add_rounded("SeatCushion%d" % (index + 1), Vector3(0.66, 0.20, 0.66), Vector3(x, 0.50, -0.05), upholstery, 0.085)
		_add_rounded("SeatPiping%d" % (index + 1), Vector3(0.58, 0.018, 0.018), Vector3(x, 0.585, -0.372), piping, 0.007)
		_add_rounded("BackCushion%d" % (index + 1), Vector3(0.66, 0.48, 0.17), Vector3(x, 0.82, 0.23), upholstery, 0.075, Vector3(-0.17, 0, 0))
		_add_rounded("BackPiping%d" % (index + 1), Vector3(0.56, 0.018, 0.018), Vector3(x, 1.03, 0.145), piping, 0.007, Vector3(-0.17, 0, 0))
		for tuft_y: float in [0.74, 0.89]:
			_add_cylinder("ChannelTuft", 0.011, 0.018, Vector3(x, tuft_y, 0.135), piping, Vector3(PI * 0.5, 0, 0), 12)
	for arm_x: float in [-1.07, 1.07]:
		_add_rounded("StructuredArm", Vector3(0.18, 0.47, 0.76), Vector3(arm_x, 0.58, 0.0), upholstery, 0.07)
	var left_pillow := "cherry_lacquer_v2" if variant != 2 else "woven_cream_v2"
	var right_pillow := "velvet_lavender_v2" if variant != 3 else "velvet_blush_v2"
	_add_rounded("LeftAccentPillow", Vector3(0.40, 0.40, 0.13), Vector3(-0.75, 0.74, -0.31), left_pillow, 0.065, Vector3(-0.13, 0.10, -0.12))
	_add_rounded("RightAccentPillow", Vector3(0.40, 0.40, 0.13), Vector3(0.75, 0.73, -0.31), right_pillow, 0.065, Vector3(-0.13, -0.08, 0.13))
	_add_rounded("LumbarPillow", Vector3(0.50, 0.25, 0.12), Vector3(0.05, 0.70, -0.34), "woven_cream_v2", 0.055, Vector3(-0.10, 0, -0.03))
	_add_rounded("SatinThrowSeat", Vector3(0.68, 0.025, 0.52), Vector3(0.30, 0.615, -0.10), "satin_blush_v2", 0.009, Vector3(0.02, -0.05, 0))
	_add_rounded("SatinThrowDrapeFoldA", Vector3(0.14, 0.30, 0.024), Vector3(0.25, 0.45, -0.42), "satin_blush_v2", 0.012, Vector3(-0.03, -0.04, 0.035))
	_add_rounded("SatinThrowDrapeFoldB", Vector3(0.16, 0.34, 0.025), Vector3(0.39, 0.43, -0.425), "satin_blush_v2", 0.012, Vector3(-0.02, 0.02, -0.025))
	_add_rounded("SatinThrowDrapeFoldC", Vector3(0.13, 0.27, 0.024), Vector3(0.53, 0.46, -0.42), "satin_blush_v2", 0.012, Vector3(-0.04, 0.05, 0.045))
	_add_box_collision("Seat", Vector3(2.20, 0.46, 0.78), Vector3(0, 0.48, 0))
	_add_box_collision("Back", Vector3(2.10, 0.62, 0.22), Vector3(0, 0.80, 0.30), Vector3(-0.10, 0, 0))

func _build_streamer_chair() -> void:
	var upholstery: String = ["", "leather_blush_v2", "woven_cream_v2", "velvet_cherry_v2"][variant]
	var accent: String = ["", "velvet_blush_v2", "velvet_lavender_v2", "velvet_lavender_v2"][variant]
	var shell := "plum_tech_plastic_v2" if variant != 2 else "cream_lacquer_v2"
	_add_rounded("SeatShell", Vector3(0.66, 0.11, 0.58), Vector3(0, 0.48, -0.01), shell, 0.055)
	_add_rounded("SeatPad", Vector3(0.58, 0.16, 0.50), Vector3(0, 0.57, -0.05), upholstery, 0.065)
	_add_rounded("BackShell", Vector3(0.58, 0.67, 0.10), Vector3(0, 0.93, 0.25), shell, 0.065, Vector3(-0.12, 0, 0))
	_add_rounded("BackPad", Vector3(0.50, 0.59, 0.13), Vector3(0, 0.92, 0.18), upholstery, 0.06, Vector3(-0.12, 0, 0))
	for wing_x: float in [-0.29, 0.29]:
		_add_rounded("BackWing", Vector3(0.11, 0.52, 0.16), Vector3(wing_x, 0.95, 0.17), accent, 0.045, Vector3(-0.12, wing_x * -0.35, 0))
		_add_cylinder("ArmSupport", 0.018, 0.28, Vector3(wing_x * 1.15, 0.69, -0.01), "champagne_gold_v2")
		_add_rounded("ArmPad", Vector3(0.09, 0.055, 0.31), Vector3(wing_x * 1.15, 0.83, -0.06), shell, 0.025)
	_add_rounded("Headrest", Vector3(0.34, 0.14, 0.14), Vector3(0, 1.24, 0.15), accent, 0.05, Vector3(-0.12, 0, 0))
	_add_rounded("Lumbar", Vector3(0.36, 0.20, 0.12), Vector3(0, 0.80, 0.08), accent, 0.05)
	_add_cylinder("LiftPost", 0.035, 0.34, Vector3(0, 0.28, 0), "champagne_gold_v2")
	for spoke_index in 5:
		var angle := TAU * spoke_index / 5.0
		var direction := Vector3(cos(angle), 0, sin(angle))
		var spoke := _add_cylinder("BaseSpoke%d" % spoke_index, 0.018, 0.39, Vector3(direction.x * 0.17, 0.11, direction.z * 0.17), "champagne_gold_v2", Vector3(direction.z * PI * 0.5, 0, -direction.x * PI * 0.5), 14)
		spoke.rotation.y = -angle
		_add_torus("Caster%d" % spoke_index, 0.023, 0.039, Vector3(direction.x * 0.37, 0.052, direction.z * 0.37), "plum_tech_plastic_v2", Vector3(PI * 0.5, angle, 0))
	_add_rounded("BackLED", Vector3(0.38, 0.018, 0.018), Vector3(0, 1.13, 0.32), "led_lavender_v2", 0.007, Vector3(-0.12, 0, 0))
	_add_box_collision("Seat", Vector3(0.64, 0.24, 0.56), Vector3(0, 0.54, 0))
	_add_box_collision("Back", Vector3(0.58, 0.66, 0.20), Vector3(0, 0.94, 0.23), Vector3(-0.12, 0, 0))

func _build_desk() -> void:
	var top_material: String = ["", "dark_wood_v2", "cream_lacquer_v2", "plum_tech_plastic_v2"][variant]
	var edge_material: String = ["", "cherry_lacquer_v2", "champagne_gold_v2", "clear_acrylic_v2"][variant]
	_add_rounded("Desktop", Vector3(1.78, 0.075, 0.72), Vector3(0, 0.75, 0), top_material, 0.028)
	_add_rounded("FrontInlay", Vector3(1.70, 0.035, 0.035), Vector3(0, 0.73, -0.37), edge_material, 0.012)
	for x: float in [-0.72, 0.72]:
		for z: float in [-0.27, 0.27]:
			_add_rounded("SlimLeg", Vector3(0.045, 0.71, 0.045), Vector3(x, 0.355, z), "champagne_gold_v2", 0.012)
	_add_rounded("FloatingDrawer", Vector3(0.44, 0.11, 0.42), Vector3(-0.49, 0.66, 0.05), "blush_lacquer_v2" if variant == 2 else "cherry_lacquer_v2", 0.022)
	_add_rounded("DrawerPull", Vector3(0.16, 0.018, 0.022), Vector3(-0.49, 0.66, -0.17), "champagne_gold_v2", 0.007)
	_add_rounded("CableTray", Vector3(0.68, 0.08, 0.14), Vector3(0.26, 0.62, 0.24), "plum_tech_plastic_v2", 0.018)
	_add_rounded("PowerRail", Vector3(0.34, 0.05, 0.07), Vector3(0.26, 0.61, 0.16), "cream_lacquer_v2", 0.014)
	_add_rounded("UnderDeskLED", Vector3(1.35, 0.015, 0.025), Vector3(0.10, 0.69, 0.30), "led_pink_v2" if variant != 3 else "led_lavender_v2", 0.006)
	_add_box_collision("Top", Vector3(1.78, 0.075, 0.72), Vector3(0, 0.75, 0))
	for x: float in [-0.72, 0.72]:
		for z: float in [-0.27, 0.27]:
			_add_box_collision("Leg", Vector3(0.05, 0.71, 0.05), Vector3(x, 0.355, z))

func _build_coffee_table() -> void:
	var top_material: String = ["", "white_marble_v2", "blush_lacquer_v2", "smoked_acrylic_v2"][variant]
	_add_rounded("PremiumTop", Vector3(1.18, 0.07, 0.66), Vector3(0, 0.43, 0), top_material, 0.035)
	_add_rounded("GoldEdge", Vector3(1.12, 0.018, 0.018), Vector3(0, 0.45, -0.34), "champagne_gold_v2", 0.007)
	_add_rounded("LowerShelf", Vector3(0.94, 0.045, 0.52), Vector3(0, 0.22, 0), "warm_taupe_wood_v2" if variant != 2 else "velvet_blush_v2", 0.025)
	for x: float in [-0.49, 0.49]:
		for z: float in [-0.23, 0.23]:
			_add_cylinder("SlimLeg", 0.022, 0.40, Vector3(x, 0.20, z), "champagne_gold_v2", Vector3.ZERO, 16)
	_add_box_collision("Top", Vector3(1.18, 0.07, 0.66), Vector3(0, 0.43, 0))
	_add_box_collision("Base", Vector3(1.02, 0.35, 0.58), Vector3(0, 0.20, 0))

func _build_side_table() -> void:
	if variant == 1:
		_add_cylinder("MarbleTop", 0.29, 0.055, Vector3(0, 0.57, 0), "white_marble_v2", Vector3.ZERO, 40)
		_add_cylinder("CenterPost", 0.025, 0.52, Vector3(0, 0.285, 0), "champagne_gold_v2")
		_add_cylinder("WeightedBase", 0.19, 0.045, Vector3(0, 0.025, 0), "champagne_gold_v2", Vector3.ZERO, 32)
	elif variant == 2:
		_add_rounded("BlushDrum", Vector3(0.52, 0.48, 0.52), Vector3(0, 0.25, 0), "blush_lacquer_v2", 0.13)
		_add_rounded("CreamTop", Vector3(0.56, 0.06, 0.56), Vector3(0, 0.52, 0), "woven_cream_v2", 0.06)
		_add_rounded("GoldReveal", Vector3(0.42, 0.025, 0.54), Vector3(0, 0.40, -0.01), "champagne_gold_v2", 0.01)
	else:
		_add_rounded("AcrylicTop", Vector3(0.56, 0.055, 0.42), Vector3(0, 0.60, 0), "clear_acrylic_v2", 0.028)
		_add_rounded("AcrylicSpine", Vector3(0.055, 0.60, 0.42), Vector3(0.25, 0.30, 0), "clear_acrylic_v2", 0.024)
		_add_rounded("CherryFoot", Vector3(0.56, 0.055, 0.42), Vector3(0, 0.03, 0), "cherry_lacquer_v2", 0.028)
	_add_box_collision("Body", Vector3(0.58, 0.62, 0.54), Vector3(0, 0.31, 0))

func _build_floor_lamp() -> void:
	var stand_material := "champagne_gold_v2" if variant != 2 else "plum_tech_plastic_v2"
	var shade_material: String = ["", "woven_cream_v2", "velvet_lavender_v2", "satin_blush_v2"][variant]
	_add_cylinder("Base", 0.23, 0.055, Vector3(0, 0.028, 0), stand_material, Vector3.ZERO, 36)
	if variant == 3:
		for angle: float in [-0.24, 0, 0.24]:
			_add_cylinder("TripodLeg", 0.018, 1.28, Vector3(angle * 0.58, 0.62, angle * 0.18), stand_material, Vector3(angle, 0, -angle), 16)
		_add_cylinder("ShadeStem", 0.018, 0.28, Vector3(0, 1.34, -0.02), stand_material, Vector3.ZERO, 16)
	else:
		_add_cylinder("MainStem", 0.022, 1.36, Vector3(0, 0.71, 0), stand_material, Vector3.ZERO, 18)
		_add_cylinder("ArcArm", 0.018, 0.68, Vector3(0.20, 1.34, -0.02), stand_material, Vector3(0, 0, -0.66), 16)
	_add_frustum("Shade", 0.17, 0.25, 0.30, Vector3(0.42 if variant != 3 else 0, 1.56, -0.02), shade_material)
	_add_frustum("InnerGlow", 0.11, 0.18, 0.24, Vector3(0.42 if variant != 3 else 0, 1.54, -0.02), "warm_lamp_v2")
	_add_torus("ShadeRim", 0.20, 0.23, Vector3(0.42 if variant != 3 else 0, 1.41, -0.02), stand_material)
	_add_light("WarmPool", Vector3(0.42 if variant != 3 else 0, 1.40, -0.08), Color("#ffd1a1"), 0.72, 3.4)
	_add_cylinder_collision("Base", 0.24, 0.07, Vector3(0, 0.035, 0))
	_add_box_collision("Stem", Vector3(0.09, 1.55, 0.09), Vector3(0, 0.78, 0))
	_add_cylinder_collision("Shade", 0.25, 0.31, Vector3(0.42 if variant != 3 else 0, 1.56, -0.02))

func _build_shelves() -> void:
	var shelf_material: String = ["", "cream_lacquer_v2", "dark_wood_v2", "clear_acrylic_v2"][variant]
	var shelf_widths: Array[float] = [1.24, 0.98, 0.72]
	for index in 3:
		var y := 0.42 + index * 0.46
		var width: float = shelf_widths[index] if variant != 2 else shelf_widths[2 - index]
		_add_rounded("Shelf%d" % (index + 1), Vector3(width, 0.055, 0.26), Vector3(0, y, 0), shelf_material, 0.02)
		for x: float in [-width * 0.34, width * 0.34]:
			_add_rounded("Bracket", Vector3(0.035, 0.20, 0.22), Vector3(x, y - 0.10, 0.02), "champagne_gold_v2", 0.012)
	_add_rounded("BookCherry", Vector3(0.16, 0.24, 0.12), Vector3(-0.28, 0.57, -0.02), "cherry_lacquer_v2", 0.012)
	_add_rounded("BookCream", Vector3(0.13, 0.20, 0.12), Vector3(-0.10, 0.55, -0.02), "woven_cream_v2", 0.012, Vector3(0, 0, -0.08))
	_add_cylinder("Vase", 0.075, 0.23, Vector3(0.28, 1.46, -0.02), "blush_lacquer_v2", Vector3.ZERO, 24)
	_add_sphere("CherryDecorA", 0.055, Vector3(-0.16, 1.38, -0.03), "cherry_lacquer_v2")
	_add_sphere("CherryDecorB", 0.050, Vector3(-0.06, 1.36, -0.03), "cherry_lacquer_v2")
	_add_cylinder("CherryStem", 0.008, 0.17, Vector3(-0.10, 1.48, -0.03), "champagne_gold_v2", Vector3(0, 0, -0.32), 10)
	_add_rounded("ShelfLED", Vector3(0.64, 0.012, 0.018), Vector3(0, 1.30, 0.12), "led_lavender_v2", 0.005)
	_add_box_collision("ShelfStack", Vector3(1.28, 1.45, 0.30), Vector3(0, 0.73, 0))

func _build_storage() -> void:
	var case_material: String = ["", "cream_lacquer_v2", "dark_wood_v2", "cherry_lacquer_v2"][variant]
	var front_material: String = ["", "blush_lacquer_v2", "woven_cream_v2", "clear_acrylic_v2"][variant]
	_add_rounded("CabinetCase", Vector3(1.42, 0.64, 0.42), Vector3(0, 0.45, 0), case_material, 0.045)
	_add_rounded("StoneTop", Vector3(1.46, 0.055, 0.44), Vector3(0, 0.80, 0), "white_marble_v2" if variant != 3 else "rose_marble_v2", 0.025)
	for index in 3:
		var x := -0.46 + index * 0.46
		_add_rounded("Door%d" % (index + 1), Vector3(0.42, 0.50, 0.035), Vector3(x, 0.47, -0.23), front_material, 0.025)
		_add_cylinder("Handle%d" % (index + 1), 0.012, 0.16, Vector3(x + 0.14, 0.48, -0.255), "champagne_gold_v2", Vector3(0, 0, PI * 0.5), 12)
	for x: float in [-0.56, 0.56]:
		_add_cylinder("Foot", 0.026, 0.20, Vector3(x, 0.10, 0), "champagne_gold_v2", Vector3.ZERO, 16)
	_add_rounded("BaseLED", Vector3(1.05, 0.014, 0.018), Vector3(0, 0.24, -0.22), "led_pink_v2", 0.005)
	_add_box_collision("Cabinet", Vector3(1.46, 0.82, 0.46), Vector3(0, 0.41, 0))

func _build_armchair() -> void:
	var upholstery: String = ["", "velvet_cherry_v2", "velvet_blush_v2", "woven_cream_v2"][variant]
	_add_rounded("ChairBase", Vector3(0.88, 0.22, 0.74), Vector3(0, 0.30, 0), "dark_wood_v2" if variant == 1 else "blush_lacquer_v2", 0.065)
	_add_rounded("SeatCushion", Vector3(0.66, 0.20, 0.60), Vector3(0, 0.51, -0.05), upholstery, 0.085)
	_add_rounded("BackCushion", Vector3(0.66, 0.58, 0.18), Vector3(0, 0.82, 0.24), upholstery, 0.085, Vector3(-0.15, 0, 0))
	for x: float in [-0.39, 0.39]:
		_add_rounded("WingArm", Vector3(0.16, 0.48, 0.70), Vector3(x, 0.59, 0), upholstery, 0.07, Vector3(0, x * 0.12, 0))
	for x: float in [-0.29, 0.29]:
		for z: float in [-0.23, 0.23]:
			_add_cylinder("GoldFoot", 0.026, 0.18, Vector3(x, 0.09, z), "champagne_gold_v2", Vector3.ZERO, 14)
	_add_rounded("LumbarPillow", Vector3(0.40, 0.23, 0.11), Vector3(0, 0.70, -0.27), "velvet_lavender_v2" if variant != 3 else "velvet_cherry_v2", 0.05)
	_add_box_collision("Chair", Vector3(0.90, 0.96, 0.78), Vector3(0, 0.48, 0))

func _build_bed() -> void:
	var head_material: String = ["", "velvet_blush_v2", "velvet_cherry_v2", "woven_cream_v2"][variant]
	_add_rounded("Platform", Vector3(1.74, 0.28, 2.10), Vector3(0, 0.24, 0), "warm_taupe_wood_v2", 0.065)
	_add_rounded("Mattress", Vector3(1.62, 0.25, 1.94), Vector3(0, 0.48, -0.04), "woven_cream_v2", 0.085)
	_add_rounded("Headboard", Vector3(1.78, 1.08, 0.16), Vector3(0, 0.86, 0.98), head_material, 0.08)
	for index in 5:
		var x := -0.64 + index * 0.32
		_add_rounded("HeadboardChannel", Vector3(0.018, 0.86, 0.018), Vector3(x, 0.88, 0.885), "satin_blush_v2", 0.006)
	_add_rounded("PillowLeft", Vector3(0.66, 0.18, 0.46), Vector3(-0.39, 0.68, 0.58), "woven_cream_v2", 0.08, Vector3(-0.10, 0, 0.04))
	_add_rounded("PillowRight", Vector3(0.66, 0.18, 0.46), Vector3(0.39, 0.68, 0.58), "velvet_lavender_v2", 0.08, Vector3(-0.10, 0, -0.04))
	_add_rounded("Duvet", Vector3(1.52, 0.10, 1.20), Vector3(0, 0.66, -0.25), "satin_blush_v2" if variant != 3 else "velvet_blush_v2", 0.06)
	_add_rounded("CherryRunner", Vector3(1.50, 0.035, 0.42), Vector3(0, 0.73, -0.66), "velvet_cherry_v2", 0.025)
	_add_box_collision("Bed", Vector3(1.78, 0.70, 2.12), Vector3(0, 0.35, 0))
	_add_box_collision("Headboard", Vector3(1.78, 1.08, 0.18), Vector3(0, 0.86, 0.98))

func _build_vanity() -> void:
	var case_material: String = ["", "cream_lacquer_v2", "blush_lacquer_v2", "dark_wood_v2"][variant]
	_add_rounded("VanityTop", Vector3(1.22, 0.065, 0.47), Vector3(0, 0.78, 0), case_material, 0.025)
	for x: float in [-0.48, 0.48]:
		_add_rounded("Leg", Vector3(0.045, 0.74, 0.045), Vector3(x, 0.38, 0.13), "champagne_gold_v2", 0.012)
	_add_rounded("Drawer", Vector3(0.62, 0.12, 0.38), Vector3(0, 0.69, 0.02), "cherry_lacquer_v2" if variant != 2 else "woven_cream_v2", 0.022)
	_add_cylinder("DrawerPull", 0.012, 0.18, Vector3(0, 0.69, -0.19), "champagne_gold_v2", Vector3(0, 0, PI * 0.5), 12)
	_add_torus("MirrorFrame", 0.37, 0.40, Vector3(0, 1.32, 0.17), "champagne_gold_v2", Vector3(PI * 0.5, 0, 0))
	_add_cylinder("MirrorGlass", 0.37, 0.018, Vector3(0, 1.32, 0.185), "screen_glass_v2", Vector3(PI * 0.5, 0, 0), 48)
	for x: float in [-0.35, 0.31]:
		_add_cylinder("Bottle", 0.035, 0.13, Vector3(x, 0.88, -0.05), "velvet_lavender_v2" if x < 0 else "blush_lacquer_v2", Vector3.ZERO, 18)
	_add_rounded("MirrorLED", Vector3(0.50, 0.014, 0.014), Vector3(0, 1.70, 0.17), "led_pink_v2", 0.005)
	_add_box_collision("Vanity", Vector3(1.24, 0.82, 0.50), Vector3(0, 0.41, 0))

func _build_rug() -> void:
	var rug_material: String = ["", "rug_blush_v2", "rug_lavender_v2", "woven_cream_v2"][variant]
	_add_rounded("RugBody", Vector3(2.20, 0.035, 1.48), Vector3(0, 0.018, 0), rug_material, 0.14)
	for x: float in [-0.90, -0.60, -0.30, 0, 0.30, 0.60, 0.90]:
		_add_cylinder("FringeFront", 0.006, 0.12, Vector3(x, 0.018, -0.79), rug_material, Vector3(PI * 0.5, 0, 0), 8)
		_add_cylinder("FringeBack", 0.006, 0.12, Vector3(x, 0.018, 0.79), rug_material, Vector3(PI * 0.5, 0, 0), 8)
	_add_box_collision("Rug", Vector3(2.18, 0.025, 1.46), Vector3(0, 0.013, 0))

func _build_tv_stand() -> void:
	var body_material: String = ["", "cream_lacquer_v2", "dark_wood_v2", "cherry_lacquer_v2"][variant]
	_add_rounded("ConsoleBody", Vector3(1.62, 0.48, 0.42), Vector3(0, 0.39, 0), body_material, 0.04)
	_add_rounded("StoneTop", Vector3(1.66, 0.055, 0.44), Vector3(0, 0.66, 0), "white_marble_v2" if variant != 3 else "rose_marble_v2", 0.025)
	for index in 3:
		var x := -0.52 + index * 0.52
		_add_rounded("Drawer%d" % index, Vector3(0.48, 0.18, 0.035), Vector3(x, 0.46, -0.23), "blush_lacquer_v2" if index == 1 else body_material, 0.018)
		_add_cylinder("Pull%d" % index, 0.010, 0.13, Vector3(x, 0.46, -0.255), "champagne_gold_v2", Vector3(0, 0, PI * 0.5), 10)
	for x: float in [-0.64, 0.64]:
		_add_cylinder("Foot", 0.025, 0.18, Vector3(x, 0.09, 0), "champagne_gold_v2")
	_add_rounded("MediaLED", Vector3(1.16, 0.014, 0.018), Vector3(0, 0.23, -0.22), "led_lavender_v2", 0.005)
	_add_box_collision("Console", Vector3(1.68, 0.70, 0.46), Vector3(0, 0.35, 0))

func _build_table_lamp() -> void:
	var base_material: String = ["", "champagne_gold_v2", "blush_lacquer_v2", "clear_acrylic_v2"][variant]
	var shade_material: String = ["", "woven_cream_v2", "velvet_lavender_v2", "satin_blush_v2"][variant]
	_add_cylinder("Base", 0.14, 0.045, Vector3(0, 0.023, 0), base_material, Vector3.ZERO, 32)
	_add_cylinder("Stem", 0.018, 0.38, Vector3(0, 0.23, 0), "champagne_gold_v2", Vector3.ZERO, 16)
	_add_frustum("Shade", 0.14, 0.21, 0.24, Vector3(0, 0.50, 0), shade_material)
	_add_frustum("GlowCore", 0.09, 0.15, 0.18, Vector3(0, 0.49, 0), "warm_lamp_v2", Vector3.ZERO, 24)
	_add_torus("ShadeTrim", 0.17, 0.20, Vector3(0, 0.39, 0), "champagne_gold_v2")
	_add_light("WarmGlow", Vector3(0, 0.45, -0.08), Color("#ffd0a0"), 0.46, 2.2)
	_add_cylinder_collision("Lamp", 0.20, 0.62, Vector3(0, 0.31, 0))

func _build_wall_lamp() -> void:
	var shade_material: String = ["", "woven_cream_v2", "velvet_lavender_v2", "satin_blush_v2"][variant]
	_add_rounded("WallPlate", Vector3(0.18, 0.30, 0.05), Vector3(0, 0.46, 0.14), "champagne_gold_v2", 0.04)
	_add_cylinder("Arm", 0.018, 0.26, Vector3(0, 0.48, 0.02), "champagne_gold_v2", Vector3(PI * 0.5, 0, 0), 16)
	_add_frustum("Shade", 0.12, 0.19, 0.23, Vector3(0, 0.43, -0.18), shade_material, Vector3(PI * 0.5, 0, 0), 30)
	_add_frustum("GlowCore", 0.08, 0.13, 0.18, Vector3(0, 0.43, -0.20), "warm_lamp_v2", Vector3(PI * 0.5, 0, 0), 24)
	_add_light("WallGlow", Vector3(0, 0.43, -0.35), Color("#ffd0a0"), 0.48, 2.4)
	_add_box_collision("Sconce", Vector3(0.40, 0.38, 0.46), Vector3(0, 0.45, -0.08))

func _build_bath_vanity() -> void:
	var case_material: String = ["", "cream_lacquer_v2", "blush_lacquer_v2", "warm_taupe_wood_v2"][variant]
	_add_rounded("VanityCase", Vector3(1.18, 0.62, 0.48), Vector3(0, 0.39, 0), case_material, 0.04)
	_add_rounded("Counter", Vector3(1.24, 0.07, 0.52), Vector3(0, 0.74, 0), "white_marble_v2", 0.03)
	_add_rounded("Basin", Vector3(0.52, 0.10, 0.30), Vector3(0, 0.80, -0.02), "woven_cream_v2", 0.10)
	_add_cylinder("TapStem", 0.018, 0.20, Vector3(0, 0.91, 0.14), "champagne_gold_v2")
	_add_cylinder("TapSpout", 0.015, 0.20, Vector3(0, 1.00, 0.05), "champagne_gold_v2", Vector3(PI * 0.5, 0, 0), 14)
	for x: float in [-0.33, 0.33]:
		_add_rounded("Door", Vector3(0.50, 0.46, 0.035), Vector3(x, 0.43, -0.26), "blush_lacquer_v2" if variant == 2 else case_material, 0.025)
		_add_cylinder("Handle", 0.010, 0.15, Vector3(x * 0.38, 0.44, -0.285), "champagne_gold_v2", Vector3.ZERO, 10)
	_add_box_collision("BathroomVanity", Vector3(1.26, 0.86, 0.54), Vector3(0, 0.43, 0))

func _build_bar_cart() -> void:
	var shelf_material: String = ["", "clear_acrylic_v2", "rose_marble_v2", "dark_wood_v2"][variant]
	for y: float in [0.22, 0.72]:
		_add_rounded("Tray", Vector3(0.82, 0.055, 0.42), Vector3(0, y, 0), shelf_material, 0.035)
	for x: float in [-0.35, 0.35]:
		for z: float in [-0.16, 0.16]:
			_add_cylinder("FramePost", 0.018, 0.76, Vector3(x, 0.40, z), "champagne_gold_v2", Vector3.ZERO, 14)
	for x: float in [-0.35, 0.35]:
		_add_torus("Caster", 0.025, 0.042, Vector3(x, 0.06, -0.16), "plum_tech_plastic_v2", Vector3(PI * 0.5, 0, 0))
	_add_cylinder("BottleA", 0.045, 0.30, Vector3(-0.20, 0.90, 0), "cherry_lacquer_v2", Vector3.ZERO, 20)
	_add_cylinder("BottleB", 0.035, 0.24, Vector3(0.02, 0.87, 0), "velvet_lavender_v2", Vector3.ZERO, 20)
	_add_torus("Handle", 0.08, 0.10, Vector3(0.38, 0.86, 0), "champagne_gold_v2", Vector3(0, PI * 0.5, 0))
	_add_box_collision("Cart", Vector3(0.88, 0.98, 0.48), Vector3(0, 0.49, 0))

func _build_dining_table() -> void:
	var top_material: String = ["", "dark_wood_v2", "white_marble_v2", "cream_lacquer_v2"][variant]
	_add_rounded("DiningTop", Vector3(1.52, 0.08, 0.84), Vector3(0, 0.75, 0), top_material, 0.045)
	_add_rounded("TableInlay", Vector3(1.36, 0.018, 0.018), Vector3(0, 0.76, -0.43), "champagne_gold_v2", 0.007)
	for x: float in [-0.61, 0.61]:
		for z: float in [-0.28, 0.28]:
			_add_cylinder("Leg", 0.026, 0.72, Vector3(x, 0.36, z), "champagne_gold_v2", Vector3.ZERO, 16)
	_add_box_collision("Top", Vector3(1.52, 0.08, 0.84), Vector3(0, 0.75, 0))
	_add_box_collision("Base", Vector3(1.32, 0.72, 0.66), Vector3(0, 0.36, 0))

func _build_dining_chair() -> void:
	var upholstery: String = ["", "velvet_blush_v2", "woven_cream_v2", "velvet_cherry_v2"][variant]
	_add_rounded("Seat", Vector3(0.50, 0.14, 0.48), Vector3(0, 0.50, 0), upholstery, 0.065)
	_add_rounded("Back", Vector3(0.48, 0.52, 0.12), Vector3(0, 0.84, 0.20), upholstery, 0.065, Vector3(-0.10, 0, 0))
	for x: float in [-0.19, 0.19]:
		for z: float in [-0.16, 0.16]:
			_add_cylinder("Leg", 0.020, 0.48, Vector3(x, 0.24, z), "champagne_gold_v2", Vector3.ZERO, 14)
	_add_box_collision("Chair", Vector3(0.54, 1.10, 0.54), Vector3(0, 0.55, 0))

func _build_nightstand() -> void:
	var body_material: String = ["", "cream_lacquer_v2", "blush_lacquer_v2", "dark_wood_v2"][variant]
	_add_rounded("NightstandBody", Vector3(0.62, 0.48, 0.44), Vector3(0, 0.34, 0), body_material, 0.04)
	_add_rounded("StoneTop", Vector3(0.66, 0.055, 0.46), Vector3(0, 0.61, 0), "white_marble_v2", 0.025)
	_add_rounded("Drawer", Vector3(0.52, 0.17, 0.035), Vector3(0, 0.44, -0.24), "cherry_lacquer_v2" if variant != 2 else "woven_cream_v2", 0.018)
	_add_cylinder("Pull", 0.010, 0.14, Vector3(0, 0.44, -0.265), "champagne_gold_v2", Vector3(0, 0, PI * 0.5), 10)
	for x: float in [-0.22, 0.22]:
		for z: float in [-0.15, 0.15]:
			_add_cylinder("Foot", 0.020, 0.18, Vector3(x, 0.09, z), "champagne_gold_v2", Vector3.ZERO, 14)
	_add_rounded("ChargingGlow", Vector3(0.32, 0.012, 0.016), Vector3(0, 0.20, -0.23), "led_lavender_v2", 0.005)
	_add_box_collision("Nightstand", Vector3(0.68, 0.66, 0.48), Vector3(0, 0.33, 0))

func _build_wall_panel() -> void:
	_add_box("WallPanel", Vector3(2.40, 2.60, 0.10), Vector3(0, 1.30, 0), "warm_taupe_wall_v2")
	_add_rounded("Baseboard", Vector3(2.40, 0.12, 0.04), Vector3(0, 0.06, -0.07), "cream_lacquer_v2", 0.018)
	_add_box_collision("Wall", Vector3(2.40, 2.60, 0.10), Vector3(0, 1.30, 0))

func _build_floor_panel() -> void:
	_add_box("FloorPanel", Vector3(2.40, 0.08, 2.40), Vector3(0, 0.04, 0), "warm_taupe_wood_v2")
	_add_box_collision("Floor", Vector3(2.40, 0.08, 2.40), Vector3(0, 0.04, 0))

func _build_window_panel() -> void:
	_add_rounded("WindowFrameTop", Vector3(2.30, 0.08, 0.09), Vector3(0, 2.55, 0), "champagne_gold_v2", 0.02)
	_add_rounded("WindowFrameBottom", Vector3(2.30, 0.08, 0.09), Vector3(0, 0.10, 0), "champagne_gold_v2", 0.02)
	for x: float in [-1.11, 0, 1.11]:
		_add_rounded("WindowMullion", Vector3(0.08, 2.45, 0.09), Vector3(x, 1.33, 0), "champagne_gold_v2", 0.02)
	_add_box("WindowGlass", Vector3(2.20, 2.35, 0.02), Vector3(0, 1.33, 0.02), "screen_glass_v2")
	_add_rounded("LavenderLED", Vector3(2.16, 0.018, 0.018), Vector3(0, 2.46, -0.07), "led_lavender_v2", 0.006)
	_add_box_collision("Frame", Vector3(2.38, 2.60, 0.12), Vector3(0, 1.30, 0))

func _build_curtain_panel() -> void:
	var panel_width := 1.18
	for index in 6:
		var x := -panel_width * 0.42 + index * panel_width * 0.168
		_add_rounded("Pleat%d" % index, Vector3(0.20, 2.34, 0.10), Vector3(x, 1.20, 0), "velvet_lavender_v2" if index % 2 == 0 else "velvet_blush_v2", 0.045)
	_add_rounded("Valance", Vector3(1.22, 0.18, 0.14), Vector3(0, 2.38, 0), "satin_blush_v2", 0.055)
	_add_cylinder("CurtainRod", 0.022, 1.40, Vector3(0, 2.54, 0), "champagne_gold_v2", Vector3(0, 0, PI * 0.5), 18)
	_add_box_collision("Curtain", Vector3(1.22, 2.52, 0.16), Vector3(0, 1.26, 0))

func _rounded_box_mesh(size: Vector3, corner_radius: float) -> ArrayMesh:
	var half := size * 0.5
	var radius := minf(corner_radius, minf(half.x, minf(half.y, half.z)) - 0.001)
	radius = maxf(radius, 0.001)
	var inner := half - Vector3.ONE * radius
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	_add_rounded_face(surface, Vector3.RIGHT, Vector3(0, 0, -1), Vector3.UP, half, inner, radius)
	_add_rounded_face(surface, Vector3.LEFT, Vector3(0, 0, 1), Vector3.UP, half, inner, radius)
	_add_rounded_face(surface, Vector3.UP, Vector3.RIGHT, Vector3(0, 0, -1), half, inner, radius)
	_add_rounded_face(surface, Vector3.DOWN, Vector3.RIGHT, Vector3(0, 0, 1), half, inner, radius)
	_add_rounded_face(surface, Vector3.BACK, Vector3.RIGHT, Vector3.UP, half, inner, radius)
	_add_rounded_face(surface, Vector3.FORWARD, Vector3.LEFT, Vector3.UP, half, inner, radius)
	surface.index()
	surface.generate_normals()
	return surface.commit()

func _add_rounded_face(
	surface: SurfaceTool,
	normal: Vector3,
	axis_u: Vector3,
	axis_v: Vector3,
	half: Vector3,
	inner: Vector3,
	radius: float
) -> void:
	var face_center := Vector3(normal.x * half.x, normal.y * half.y, normal.z * half.z)
	var half_u := absf(axis_u.x) * half.x + absf(axis_u.y) * half.y + absf(axis_u.z) * half.z
	var half_v := absf(axis_v.x) * half.x + absf(axis_v.y) * half.y + absf(axis_v.z) * half.z
	var inner_u := maxf(half_u - radius, 0.001)
	var inner_v := maxf(half_v - radius, 0.001)
	var coords_u := PackedFloat32Array([-half_u, -inner_u, -inner_u * 0.5, 0.0, inner_u * 0.5, inner_u, half_u])
	var coords_v := PackedFloat32Array([-half_v, -inner_v, -inner_v * 0.5, 0.0, inner_v * 0.5, inner_v, half_v])
	for v_index in coords_v.size() - 1:
		for u_index in coords_u.size() - 1:
			var p00 := _rounded_point(face_center + axis_u * coords_u[u_index] + axis_v * coords_v[v_index], inner, radius)
			var p10 := _rounded_point(face_center + axis_u * coords_u[u_index + 1] + axis_v * coords_v[v_index], inner, radius)
			var p11 := _rounded_point(face_center + axis_u * coords_u[u_index + 1] + axis_v * coords_v[v_index + 1], inner, radius)
			var p01 := _rounded_point(face_center + axis_u * coords_u[u_index] + axis_v * coords_v[v_index + 1], inner, radius)
			surface.add_vertex(p00)
			surface.add_vertex(p11)
			surface.add_vertex(p10)
			surface.add_vertex(p00)
			surface.add_vertex(p01)
			surface.add_vertex(p11)

func _rounded_point(point: Vector3, inner: Vector3, radius: float) -> Vector3:
	var nearest := Vector3(
		clampf(point.x, -inner.x, inner.x),
		clampf(point.y, -inner.y, inner.y),
		clampf(point.z, -inner.z, inner.z)
	)
	var delta := point - nearest
	if delta.length_squared() < 0.000001:
		return point
	return nearest + delta.normalized() * radius

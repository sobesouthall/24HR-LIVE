extends Node3D

const MODEL_FILES := [
	"Armchair.fbx",
	"GamingChair.obj",
	"GamingSofa.obj",
]

var preview_material := StandardMaterial3D.new()

func _ready() -> void:
	preview_material.albedo_color = Color(0.72, 0.19, 0.34, 1.0)
	preview_material.roughness = 0.68
	for index in MODEL_FILES.size():
		var model_file: String = MODEL_FILES[index]
		var model_name: String = model_file.get_basename()
		var packed: PackedScene = load("res://cherry_luxe_rebuild/_preview_models/%s" % model_file) as PackedScene
		if packed == null:
			continue
		var instance: Node3D = packed.instantiate() as Node3D
		add_child(instance)
		_apply_material(instance)
		var bounds: AABB = _combined_bounds(instance, instance)
		if bounds.size.length() > 0.001:
			var target_width: float = 2.25 if model_name.contains("Sofa") else 1.15
			var factor: float = target_width / maxf(bounds.size.x, 0.001)
			instance.scale = Vector3.ONE * factor
			instance.position.y = -bounds.position.y * factor
		instance.rotation.y = PI
		var column: int = index % 3
		instance.position.x += (column - 1.0) * 3.2
		instance.position.z = 0.0
		var label: Label3D = Label3D.new()
		label.text = model_name
		label.font_size = 48
		label.outline_size = 8
		label.position = Vector3(instance.position.x, 1.5, instance.position.z)
		add_child(label)
	$Camera3D.look_at_from_position(Vector3(0, 3.0, 7.5), Vector3(0, 0.8, 0))

func _apply_material(node: Node) -> void:
	if node is MeshInstance3D:
		node.material_override = preview_material
	for child in node.get_children():
		_apply_material(child)

func _combined_bounds(root: Node3D, node: Node) -> AABB:
	var result: AABB = AABB()
	var has_bounds: bool = false
	if node is MeshInstance3D and node.mesh != null:
		var local: AABB = node.get_aabb()
		var relative: Transform3D = root.global_transform.affine_inverse() * node.global_transform
		for corner_index in 8:
			var corner: Vector3 = local.get_endpoint(corner_index)
			var point: Vector3 = relative * corner
			if has_bounds:
				result = result.expand(point)
			else:
				result = AABB(point, Vector3.ZERO)
				has_bounds = true
	for child in node.get_children():
		var child_bounds: AABB = _combined_bounds(root, child)
		if child_bounds.size.length() > 0.0:
			if has_bounds:
				result = result.merge(child_bounds)
			else:
				result = child_bounds
				has_bounds = true
	return result

extends Node3D

const MODEL_FILES := [
	"Couch_A.fbx",
	"Couch_B.fbx",
	"Couch_C.fbx",
	"Couch_D.fbx",
	"Couch_E.fbx",
	"Couch_F.fbx",
	"Couch_G.fbx",
	"Couch_H.fbx",
	"Couch_I.fbx",
	"Couch_J.fbx",
	"Couch_K.fbx",
	"Couch_L.fbx",
]

var preview_material := StandardMaterial3D.new()

func _ready() -> void:
	preview_material.albedo_color = Color("#d986a3")
	preview_material.roughness = 0.72
	for index in MODEL_FILES.size():
		var model_file: String = MODEL_FILES[index]
		var packed := load("res://cherry_luxe_rebuild/_preview_models/%s" % model_file) as PackedScene
		if packed == null:
			continue
		var instance := packed.instantiate() as Node3D
		add_child(instance)
		_apply_material(instance)
		var bounds := _combined_bounds(instance, instance)
		if bounds.size.length() <= 0.001:
			continue
		var factor: float = 1.75 / maxf(bounds.size.x, 0.001)
		instance.scale = Vector3.ONE * factor
		instance.position.y = -bounds.position.y * factor
		instance.rotation.y = PI
		var column: int = index % 4
		var row: int = index / 4
		instance.position.x += (column - 1.5) * 2.5
		instance.position.z += (row - 1.0) * 2.2
		var label := Label3D.new()
		label.text = model_file.get_basename()
		label.font_size = 44
		label.outline_size = 8
		label.position = Vector3(instance.position.x, 1.35, instance.position.z)
		add_child(label)
	$Camera3D.look_at_from_position(Vector3(0, 7.2, 10.8), Vector3(0, 0.55, 0))
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png("res://tests/couch_candidate_gallery.png")
	get_tree().quit()

func _apply_material(node: Node) -> void:
	if node is MeshInstance3D:
		node.material_override = preview_material
	for child in node.get_children():
		_apply_material(child)

func _combined_bounds(root: Node3D, node: Node) -> AABB:
	var result := AABB()
	var has_bounds := false
	if node is MeshInstance3D and node.mesh != null:
		var mesh_instance := node as MeshInstance3D
		var local: AABB = mesh_instance.get_aabb()
		var relative: Transform3D = root.global_transform.affine_inverse() * mesh_instance.global_transform
		for corner_index in 8:
			var point: Vector3 = relative * local.get_endpoint(corner_index)
			if has_bounds:
				result = result.expand(point)
			else:
				result = AABB(point, Vector3.ZERO)
				has_bounds = true
	for child in node.get_children():
		var child_bounds := _combined_bounds(root, child)
		if child_bounds.size.length() > 0.0:
			if has_bounds:
				result = result.merge(child_bounds)
			else:
				result = child_bounds
				has_bounds = true
	return result

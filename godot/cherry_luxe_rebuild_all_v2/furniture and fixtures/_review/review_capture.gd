extends Node3D

@export var variant_paths: PackedStringArray
@export var variant_labels: PackedStringArray
@export var output_file: String
@export var spacing: float = 2.4
@export var title: String = "Cherry Luxe v2 Material Variants"
@export var label_height: float = 1.2
@export var title_height: float = 1.6

func _ready() -> void:
	for index in variant_paths.size():
		var packed := load(variant_paths[index]) as PackedScene
		if packed == null:
			push_error("Could not load review variant: %s" % variant_paths[index])
			continue
		var instance := packed.instantiate() as Node3D
		instance.position.x = ((variant_paths.size() - 1) * 0.5 - index) * spacing
		add_child(instance)
		var label := Label3D.new()
		label.text = variant_labels[index]
		label.font_size = 22
		label.outline_size = 6
		label.modulate = Color("#f8e9f0")
		label.position = Vector3(instance.position.x, label_height, -0.55)
		label.rotation.y = PI
		add_child(label)
	$Title.text = title
	$Title.position.y = title_height
	await get_tree().process_frame
	await get_tree().process_frame
	_fit_camera()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(output_file)
	if error != OK:
		push_error("Could not save review screenshot %s: %s" % [output_file, error_string(error)])
	get_tree().quit(error)

func _fit_camera() -> void:
	var bounds := _combined_bounds(self, self)
	if bounds.size.length() <= 0.001:
		$Camera3D.look_at_from_position(Vector3(0, 2.4, 7.0), Vector3(0, 0.8, 0))
		return
	var center := bounds.get_center()
	var width := maxf(bounds.size.x, 2.0)
	var height := maxf(bounds.size.y, 1.2)
	var distance := maxf(width * 0.62, height * 1.45) + 2.0
	$Camera3D.look_at_from_position(
		Vector3(center.x, maxf(center.y + height * 0.30, 1.4), center.z - distance),
		Vector3(center.x, maxf(center.y, 0.65), center.z)
	)

func _combined_bounds(root: Node3D, node: Node) -> AABB:
	var result := AABB()
	var has_bounds := false
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null and mesh_instance.name not in ["Floor", "Backdrop"]:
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

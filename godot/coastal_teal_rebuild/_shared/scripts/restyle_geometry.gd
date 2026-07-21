@tool
extends Node3D

@export var item_type: String = "furniture"
@export var source_basis: String = ""
@export var normalized_size: Vector3 = Vector3.ONE
@export var selected_variant: bool = false
@export var texel_density_px_per_m: int = 512
@export var primary_material: Material
@export var secondary_material: Material
@export var accent_material: Material
@export var metal_material: Material
@export var emissive_material: Material
@export var glass_material: Material
@export var secondary_patterns: PackedStringArray
@export var accent_patterns: PackedStringArray
@export var metal_patterns: PackedStringArray
@export var emissive_patterns: PackedStringArray
@export var glass_patterns: PackedStringArray
@export var add_top_overlay: bool = false
@export var top_overlay_size: Vector3 = Vector3.ZERO
@export var add_led_strip: bool = false
@export var practical_light_enabled: bool = false
@export var practical_light_color: Color = Color(1.0, 0.62, 0.38, 1.0)
@export var practical_light_energy: float = 1.15

func _ready() -> void:
	set_meta("units", "meters")
	set_meta("up_axis", "+Y")
	set_meta("forward_axis", "-Z")
	set_meta("pivot", "footprint center at floor contact")
	set_meta("normalized_size_m", normalized_size)
	set_meta("texel_density_px_per_m", texel_density_px_per_m)
	set_meta("source_basis", source_basis)
	set_meta("selected", selected_variant)
	_apply_materials(self)
	_build_polish_accents()

func _apply_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null and not mesh_instance.name.begins_with("Polish"):
			var surface_count := mesh_instance.mesh.get_surface_count()
			for surface_index in surface_count:
				var surface_name := ""
				var source_material := mesh_instance.mesh.surface_get_material(surface_index)
				if source_material != null:
					surface_name = source_material.resource_name
				var haystack := ("%s %s surface_%d" % [mesh_instance.name, surface_name, surface_index]).to_lower()
				var chosen := _material_for(haystack)
				if chosen != null:
					mesh_instance.set_surface_override_material(surface_index, chosen)
	for child in node.get_children():
		_apply_materials(child)

func _material_for(haystack: String) -> Material:
	if _matches(haystack, emissive_patterns) and emissive_material != null:
		return emissive_material
	if _matches(haystack, glass_patterns) and glass_material != null:
		return glass_material
	if _matches(haystack, metal_patterns) and metal_material != null:
		return metal_material
	if _matches(haystack, accent_patterns) and accent_material != null:
		return accent_material
	if _matches(haystack, secondary_patterns) and secondary_material != null:
		return secondary_material
	return primary_material

func _matches(haystack: String, patterns: PackedStringArray) -> bool:
	for pattern in patterns:
		if pattern.strip_edges() != "" and haystack.contains(pattern.to_lower()):
			return true
	return false

func _build_polish_accents() -> void:
	if get_node_or_null("PolishAccents") != null:
		return
	if not add_top_overlay and not add_led_strip and not practical_light_enabled:
		return
	var accents := Node3D.new()
	accents.name = "PolishAccents"
	add_child(accents)
	if add_top_overlay and top_overlay_size.length() > 0.01:
		var top_mesh := BoxMesh.new()
		top_mesh.size = top_overlay_size
		var top := MeshInstance3D.new()
		top.name = "PolishTopOverlay"
		top.mesh = top_mesh
		top.material_override = secondary_material if secondary_material != null else primary_material
		top.position = Vector3(0, normalized_size.y + top_overlay_size.y * 0.15, 0)
		accents.add_child(top)
	if add_led_strip and emissive_material != null:
		var led_mesh := BoxMesh.new()
		led_mesh.size = Vector3(maxf(normalized_size.x * 0.88, 0.24), 0.018, 0.026)
		var led := MeshInstance3D.new()
		led.name = "PolishLEDStrip"
		led.mesh = led_mesh
		led.material_override = emissive_material
		led.position = Vector3(0, maxf(normalized_size.y * 0.07, 0.035), normalized_size.z * 0.47)
		accents.add_child(led)
	if practical_light_enabled:
		var light := OmniLight3D.new()
		light.name = "PracticalLight"
		light.light_color = practical_light_color
		light.light_energy = practical_light_energy
		light.omni_range = maxf(normalized_size.y * 2.4, 2.2)
		light.shadow_enabled = false
		light.position = Vector3(0, normalized_size.y * 0.72, 0)
		accents.add_child(light)

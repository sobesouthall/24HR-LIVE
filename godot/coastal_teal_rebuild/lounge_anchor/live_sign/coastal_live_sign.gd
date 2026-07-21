@tool
extends Node3D
class_name CoastalOutlinedLiveSign

## Native, reusable tube-geometry version of the apartment's hero LIVE mark.
## The main word is intentionally not a Label3D or filled texture: each glyph is
## a hand-authored condensed italic outline rendered as concentric tube layers.

const NEON_CYAN := Color("#00F5FF")
const OCEAN_TEAL := Color("#008B8B")
const WARM_WHITE := Color("#F4EFE6")
const MIDNIGHT_NAVY := Color("#0B1320")
const ITALIC_SLANT_DEGREES := 12.0
const GLYPH_CENTERING_X := -0.026278

@export var illuminated := true
@export_range(0.0, 2.0, 0.05) var brightness_multiplier := 1.0


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	for child in get_children():
		child.free()

	var paths := _glyph_paths()
	var halo_material := _make_tube_material("Soft cyan optical halo", NEON_CYAN, 1.35, 0.20)
	var cyan_material := _make_tube_material("Cyan neon jacket", NEON_CYAN, 5.2, 1.0)
	var core_material := _make_tube_material("White-hot neon core", WARM_WHITE, 8.5, 1.0)

	# The halo sits behind the opaque jacket, while the narrow warm-white core
	# protrudes slightly toward the viewer. This preserves three readable bands
	# instead of allowing the larger cyan cylinder to occlude the inner line.
	_add_tube_layer("SoftCyanHalo", paths, 0.074, -0.045, halo_material)
	_add_tube_layer("CyanOuterTube", paths, 0.047, 0.000, cyan_material)
	_add_tube_layer("WhiteHotInnerTube", paths, 0.022, 0.034, core_material)
	_add_subtitle()

	set_meta("visual_dimensions_m", Vector3(3.00, 1.46, 0.18))
	set_meta("glyph_method", "Hand-authored closed outlines with one 12-degree affine forward shear; concentric native cylinder/sphere MultiMeshes")
	set_meta("italic_slant_degrees", ITALIC_SLANT_DEGREES)
	set_meta("main_word_local_top_y", 0.994)
	set_meta("subtitle", "FOCUS. CREATE. CONNECT.")
	set_meta("main_word_is_filled_text", false)
	set_meta("recommended_in_room_position", Vector3(-0.3051, 1.81, -4.70))
	set_meta("recommended_in_room_scale", Vector3(0.82, 0.82, 0.82))


func _glyph_paths() -> Array[PackedVector2Array]:
	# Condensed broad-stroke silhouettes start upright. One affine shear is then
	# applied to every point in every letter. This makes L, I, V, and E share the
	# same measurable 12-degree forward slant instead of approximating the lean
	# independently per glyph.
	var baseline := -0.08
	var cap_height := 0.92
	var half_width := 1.395
	var paths: Array[PackedVector2Array] = []

	paths.append(_italicize_and_offset(PackedVector2Array([
		Vector2(0.00, baseline), Vector2(0.00, cap_height),
		Vector2(0.20, cap_height), Vector2(0.20, 0.12),
		Vector2(0.57, 0.12), Vector2(0.57, baseline),
	]), -half_width, baseline))

	paths.append(_italicize_and_offset(PackedVector2Array([
		Vector2(0.00, baseline), Vector2(0.00, cap_height),
		Vector2(0.22, cap_height), Vector2(0.22, baseline),
	]), 0.74 - half_width, baseline))

	paths.append(_italicize_and_offset(PackedVector2Array([
		Vector2(0.00, cap_height), Vector2(0.20, cap_height),
		Vector2(0.34, 0.17), Vector2(0.48, cap_height),
		Vector2(0.68, cap_height), Vector2(0.44, baseline),
		Vector2(0.24, baseline),
	]), 1.26 - half_width, baseline))

	paths.append(_italicize_and_offset(PackedVector2Array([
		Vector2(0.00, baseline), Vector2(0.58, baseline),
		Vector2(0.58, 0.12), Vector2(0.20, 0.12),
		Vector2(0.20, 0.34), Vector2(0.48, 0.34),
		Vector2(0.48, 0.54), Vector2(0.20, 0.54),
		Vector2(0.20, 0.74), Vector2(0.55, 0.74),
		Vector2(0.55, cap_height), Vector2(0.00, cap_height),
	]), 2.08 - half_width, baseline))
	return paths


func _italicize_and_offset(
	source: PackedVector2Array,
	x_offset: float,
	baseline: float
) -> PackedVector2Array:
	var result := PackedVector2Array()
	var shear := tan(deg_to_rad(ITALIC_SLANT_DEGREES))
	for point in source:
		result.append(Vector2(point.x + x_offset + (point.y - baseline) * shear + GLYPH_CENTERING_X, point.y))
	return result


func _add_tube_layer(
	name_prefix: String,
	paths: Array[PackedVector2Array],
	radius: float,
	z_offset: float,
	material: StandardMaterial3D
) -> void:
	var segment_count := 0
	var joint_count := 0
	for path in paths:
		segment_count += path.size()
		joint_count += path.size()

	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 1.0
	cylinder.bottom_radius = 1.0
	cylinder.height = 1.0
	cylinder.radial_segments = 12
	cylinder.rings = 1

	var segment_multimesh := MultiMesh.new()
	segment_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	segment_multimesh.mesh = cylinder
	segment_multimesh.instance_count = segment_count

	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 12
	sphere.rings = 6

	var joint_multimesh := MultiMesh.new()
	joint_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	joint_multimesh.mesh = sphere
	joint_multimesh.instance_count = joint_count

	var segment_index := 0
	var joint_index := 0
	for path in paths:
		for index in range(path.size()):
			var point_2d := path[index]
			var next_2d := path[(index + 1) % path.size()]
			var start := Vector3(point_2d.x, point_2d.y, z_offset)
			var finish := Vector3(next_2d.x, next_2d.y, z_offset)
			var delta := finish - start
			var rotation_basis := Basis(Quaternion(Vector3.UP, delta.normalized()))
			var segment_basis := rotation_basis * Basis.from_scale(Vector3(radius, delta.length(), radius))
			segment_multimesh.set_instance_transform(
				segment_index, Transform3D(segment_basis, (start + finish) * 0.5))
			segment_index += 1

			joint_multimesh.set_instance_transform(
				joint_index,
				Transform3D(Basis.from_scale(Vector3.ONE * radius), start))
			joint_index += 1

	var segments := MultiMeshInstance3D.new()
	segments.name = "%sSegments" % name_prefix
	segments.multimesh = segment_multimesh
	segments.material_override = material
	segments.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(segments)

	var joints := MultiMeshInstance3D.new()
	joints.name = "%sJoints" % name_prefix
	joints.multimesh = joint_multimesh
	joints.material_override = material
	joints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(joints)


func _make_tube_material(
	material_name: String,
	color: Color,
	emission_energy: float,
	alpha: float
) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.resource_name = material_name
	material.albedo_color = Color(color.r, color.g, color.b, alpha if illuminated else minf(alpha, 0.86))
	material.metallic = 0.0
	material.roughness = 0.24 if illuminated else 0.44
	if alpha < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.render_priority = -1
	if illuminated:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission_energy * brightness_multiplier
	else:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		material.emission_enabled = false
	return material


func _add_subtitle() -> void:
	var subtitle_glow := Label3D.new()
	subtitle_glow.name = "SubtitleSoftGlow"
	subtitle_glow.text = "FOCUS. CREATE. CONNECT."
	subtitle_glow.position = Vector3(0.0, -0.35, -0.015)
	subtitle_glow.scale = Vector3(1.15, 1.0, 1.0)
	subtitle_glow.font_size = 58
	subtitle_glow.pixel_size = 0.0028
	subtitle_glow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_glow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle_glow.modulate = Color(1.0, 0.96, 0.90, 0.22 if illuminated else 0.0)
	subtitle_glow.outline_size = 10
	subtitle_glow.outline_modulate = Color(1.0, 0.94, 0.86, 0.10 if illuminated else 0.0)
	subtitle_glow.shaded = not illuminated
	subtitle_glow.double_sided = false
	subtitle_glow.no_depth_test = false
	add_child(subtitle_glow)

	var subtitle := Label3D.new()
	subtitle.name = "SubtitleWarmWhite"
	subtitle.text = "FOCUS. CREATE. CONNECT."
	subtitle.position = Vector3(0.0, -0.35, 0.012)
	subtitle.scale = Vector3(1.15, 1.0, 1.0)
	subtitle.font_size = 58
	subtitle.pixel_size = 0.0028
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle.modulate = WARM_WHITE
	subtitle.outline_size = 3 if illuminated else 2
	subtitle.outline_modulate = Color(0.05, 0.11, 0.14, 0.82)
	subtitle.shaded = not illuminated
	subtitle.double_sided = false
	subtitle.no_depth_test = false
	add_child(subtitle)

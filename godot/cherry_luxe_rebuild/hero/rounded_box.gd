extends MeshInstance3D

@export var box_size: Vector3 = Vector3.ONE
@export_range(0.001, 0.5, 0.001) var corner_radius: float = 0.05

func _ready() -> void:
	mesh = _build_rounded_box()

func _build_rounded_box() -> ArrayMesh:
	var half: Vector3 = box_size * 0.5
	var radius: float = minf(corner_radius, minf(half.x, minf(half.y, half.z)) - 0.001)
	var inner: Vector3 = half - Vector3.ONE * radius
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(0)
	_add_face(surface, Vector3.RIGHT, Vector3(0, 0, -1), Vector3.UP, half, inner, radius)
	_add_face(surface, Vector3.LEFT, Vector3(0, 0, 1), Vector3.UP, half, inner, radius)
	_add_face(surface, Vector3.UP, Vector3.RIGHT, Vector3(0, 0, -1), half, inner, radius)
	_add_face(surface, Vector3.DOWN, Vector3.RIGHT, Vector3(0, 0, 1), half, inner, radius)
	_add_face(surface, Vector3.BACK, Vector3.RIGHT, Vector3.UP, half, inner, radius)
	_add_face(surface, Vector3.FORWARD, Vector3.LEFT, Vector3.UP, half, inner, radius)
	surface.index()
	surface.generate_normals()
	return surface.commit()

func _add_face(surface: SurfaceTool, normal: Vector3, axis_u: Vector3, axis_v: Vector3, half: Vector3, inner: Vector3, radius: float) -> void:
	var face_center: Vector3 = Vector3(normal.x * half.x, normal.y * half.y, normal.z * half.z)
	var half_u: float = absf(axis_u.x) * half.x + absf(axis_u.y) * half.y + absf(axis_u.z) * half.z
	var half_v: float = absf(axis_v.x) * half.x + absf(axis_v.y) * half.y + absf(axis_v.z) * half.z
	var inner_u: float = maxf(half_u - radius, 0.001)
	var inner_v: float = maxf(half_v - radius, 0.001)
	var coords_u: PackedFloat32Array = PackedFloat32Array([-half_u, -inner_u, -inner_u * 0.5, 0.0, inner_u * 0.5, inner_u, half_u])
	var coords_v: PackedFloat32Array = PackedFloat32Array([-half_v, -inner_v, -inner_v * 0.5, 0.0, inner_v * 0.5, inner_v, half_v])
	for v_index in coords_v.size() - 1:
		for u_index in coords_u.size() - 1:
			var p00: Vector3 = _rounded(face_center + axis_u * coords_u[u_index] + axis_v * coords_v[v_index], inner, radius)
			var p10: Vector3 = _rounded(face_center + axis_u * coords_u[u_index + 1] + axis_v * coords_v[v_index], inner, radius)
			var p11: Vector3 = _rounded(face_center + axis_u * coords_u[u_index + 1] + axis_v * coords_v[v_index + 1], inner, radius)
			var p01: Vector3 = _rounded(face_center + axis_u * coords_u[u_index] + axis_v * coords_v[v_index + 1], inner, radius)
			surface.add_vertex(p00)
			surface.add_vertex(p11)
			surface.add_vertex(p10)
			surface.add_vertex(p00)
			surface.add_vertex(p01)
			surface.add_vertex(p11)

func _rounded(point: Vector3, inner: Vector3, radius: float) -> Vector3:
	var nearest := Vector3(
		clampf(point.x, -inner.x, inner.x),
		clampf(point.y, -inner.y, inner.y),
		clampf(point.z, -inner.z, inner.z)
	)
	var delta: Vector3 = point - nearest
	if delta.length_squared() < 0.000001:
		return point
	return nearest + delta.normalized() * radius

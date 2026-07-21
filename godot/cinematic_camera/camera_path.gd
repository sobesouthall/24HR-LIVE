@tool
class_name CameraPath
extends Path3D

## Builds a smooth cubic path from CameraPathPoint children.

@export var closed := false:
	set(value):
		closed = value
		_rebuild_deferred()
@export_range(0.0, 1.0, 0.01) var curve_tension := 0.5:
	set(value):
		curve_tension = value
		_rebuild_deferred()
@export_range(0.02, 1.0, 0.01, "or_greater") var bake_interval := 0.1:
	set(value):
		bake_interval = value
		_rebuild_deferred()

var _rebuild_queued := false


func _ready() -> void:
	rebuild_curve()
	child_order_changed.connect(_rebuild_deferred)


func get_path_points() -> Array[CameraPathPoint]:
	var points: Array[CameraPathPoint] = []
	for child in get_children():
		if child is CameraPathPoint:
			points.append(child)
	return points


func rebuild_curve() -> void:
	_rebuild_queued = false
	var points := get_path_points()
	var rebuilt := Curve3D.new()
	rebuilt.bake_interval = bake_interval
	if points.is_empty():
		curve = rebuilt
		return

	for index in range(points.size()):
		var point := points[index]
		var tangent := _tangent_for(index, points) * curve_tension * point.tangent_weight
		rebuilt.add_point(point.position, -tangent, tangent)
	rebuilt.closed = closed and points.size() > 2
	curve = rebuilt


func sample_normalized(progress: float) -> Vector3:
	if curve == null or curve.point_count == 0:
		return global_position
	var distance := clampf(progress, 0.0, 1.0) * curve.get_baked_length()
	return to_global(curve.sample_baked(distance, true))


func get_length() -> float:
	return curve.get_baked_length() if curve else 0.0


func _tangent_for(index: int, points: Array[CameraPathPoint]) -> Vector3:
	if points.size() < 2:
		return Vector3.ZERO
	if closed and points.size() > 2:
		var previous := points[(index - 1 + points.size()) % points.size()].position
		var following := points[(index + 1) % points.size()].position
		return following - previous
	if index == 0:
		return points[1].position - points[0].position
	if index == points.size() - 1:
		return points[index].position - points[index - 1].position
	return points[index + 1].position - points[index - 1].position


func _rebuild_deferred() -> void:
	if _rebuild_queued or not is_inside_tree():
		return
	_rebuild_queued = true
	call_deferred("rebuild_curve")

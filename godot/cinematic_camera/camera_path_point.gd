@tool
class_name CameraPathPoint
extends Marker3D

## An editor-friendly control point consumed by CameraPath.
## Move these nodes in the 3D editor; their sibling order defines shot order.

@export_range(0.0, 1.0, 0.01) var tangent_weight := 0.5:
	set(value):
		tangent_weight = value
		_notify_path_changed()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		_notify_path_changed()


func _notify_path_changed() -> void:
	var camera_path := get_parent()
	if camera_path and camera_path.has_method("rebuild_curve"):
		camera_path.call_deferred("rebuild_curve")

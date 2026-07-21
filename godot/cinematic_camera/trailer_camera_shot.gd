class_name TrailerCameraShot
extends Node3D

## Per-shot direction kept beside its authored CameraPath.

@export_range(3.0, 8.0, 0.1) var duration_seconds := 5.0
@export var focal_point := Vector3.ZERO
@export var focal_node_path: NodePath
@export_range(1.0, 179.0, 0.1) var fov_start := 48.0
@export_range(1.0, 179.0, 0.1) var fov_end := 48.0
@export_range(0.0, 1.0, 0.01) var ease_in := 0.9
@export_range(0.0, 1.0, 0.01) var ease_out := 0.9
@export_range(0.1, 30.0, 0.1) var rotation_smoothing := 5.0
@export var sway_enabled := true
@export_range(0.0, 0.1, 0.0005) var sway_position_amount := 0.008
@export_range(0.0, 2.0, 0.01) var sway_rotation_degrees := 0.1
@export_range(0.01, 5.0, 0.01) var sway_frequency := 0.18
@export_range(1.0, 2.0, 0.01) var live_glow_multiplier := 1.0


func get_camera_path() -> CameraPath:
	for child in get_children():
		if child is CameraPath:
			return child
	return null

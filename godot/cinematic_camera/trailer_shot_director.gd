class_name TrailerShotDirector
extends Node3D

signal shot_started(shot_name: String, duration: float)
signal shot_finished(shot_name: String)

@export var controller_path := NodePath("ShotController")

var active_shot: TrailerCameraShot
var controller: CinematicCameraController
var _live_glow: OmniLight3D
var _original_live_glow_energy := 0.0


func _ready() -> void:
	controller = get_node_or_null(controller_path) as CinematicCameraController
	if controller:
		controller.playback_finished.connect(_on_playback_finished)
	call_deferred("_resolve_live_glow")


func get_shot_names() -> Array[String]:
	var names: Array[String] = []
	for child in get_children():
		if child is TrailerCameraShot:
			names.append(child.name)
	return names


func get_shot(shot_name: String) -> TrailerCameraShot:
	return get_node_or_null(NodePath(shot_name)) as TrailerCameraShot


func play_shot(shot_name: String) -> bool:
	var shot := get_shot(shot_name)
	if shot == null:
		push_warning("Unknown trailer camera shot: " + shot_name)
		return false
	var path := shot.get_camera_path()
	if path == null or path.get_length() <= 0.001:
		push_warning("Trailer shot has no usable path: " + shot_name)
		return false
	if controller == null:
		controller = get_node_or_null(controller_path) as CinematicCameraController
	if controller == null:
		push_warning("TrailerShotDirector requires a CinematicCameraController.")
		return false

	_restore_live_glow()
	controller.deactivate_cinematic_camera(true)
	active_shot = shot
	controller.camera_path_path = NodePath()
	controller.camera_path = path
	controller.progress = 0.0
	controller.movement_speed = path.get_length() / shot.duration_seconds
	controller.speed_multiplier = 1.0
	controller.ease_in = shot.ease_in
	controller.ease_out = shot.ease_out
	controller.rotation_smoothing = shot.rotation_smoothing
	controller.field_of_view = shot.fov_start
	controller.field_of_view_end = shot.fov_end
	controller.sway_enabled = shot.sway_enabled
	controller.sway_position_amount = shot.sway_position_amount
	controller.sway_rotation_degrees = shot.sway_rotation_degrees
	controller.sway_frequency = shot.sway_frequency
	var focal_node := shot.get_node_or_null(shot.focal_node_path) as Node3D if not shot.focal_node_path.is_empty() else null
	if focal_node:
		controller.set_look_target_node(focal_node)
	else:
		controller.set_look_target_world_position(shot.focal_point)
	_apply_live_glow(shot.live_glow_multiplier)
	controller.start_path_playback(true)
	shot_started.emit(shot.name, shot.duration_seconds)
	return true


func stop_shot(return_to_gameplay := true) -> void:
	if controller:
		controller.stop_path_playback()
		if return_to_gameplay:
			controller.deactivate_cinematic_camera()
	_restore_live_glow()


func _on_playback_finished() -> void:
	var finished_name: String = active_shot.name if active_shot else ""
	_restore_live_glow()
	shot_finished.emit(finished_name)


func _resolve_live_glow() -> void:
	var scene_root := get_tree().current_scene
	if scene_root:
		_live_glow = scene_root.get_node_or_null("CyanLiveNeonGlow") as OmniLight3D
	if _live_glow:
		_original_live_glow_energy = _live_glow.light_energy


func _apply_live_glow(multiplier: float) -> void:
	if _live_glow == null:
		_resolve_live_glow()
	if _live_glow:
		_original_live_glow_energy = _live_glow.light_energy
		_live_glow.light_energy *= multiplier


func _restore_live_glow() -> void:
	if _live_glow and _original_live_glow_energy > 0.0:
		_live_glow.light_energy = _original_live_glow_energy

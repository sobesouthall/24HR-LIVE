class_name CinematicCameraController
extends Node3D

signal playback_started
signal playback_stopped
signal playback_finished
signal camera_mode_changed(cinematic: bool)
signal speed_multiplier_changed(value: float)

enum CameraMode { GAMEPLAY, BLENDING_IN, CINEMATIC, BLENDING_OUT }

@export_category("Rig")
@export var camera_path_path: NodePath
@export var gameplay_camera_path: NodePath
@export var look_target_path: NodePath
@export var look_target_position := Vector3.ZERO
@export var use_target_node := false
@export var auto_activate := false
@export var auto_play := false
@export var loop := false

@export_category("Motion")
@export_range(0.05, 20.0, 0.05, "or_greater") var movement_speed := 0.65
@export_range(0.05, 8.0, 0.05, "or_greater") var speed_multiplier := 1.0
@export_range(0.0, 1.0, 0.01) var ease_in := 0.9
@export_range(0.0, 1.0, 0.01) var ease_out := 0.9
@export_range(0.05, 5.0, 0.05, "or_greater") var camera_blend_time := 1.5
@export_range(0.1, 30.0, 0.1, "or_greater") var rotation_smoothing := 5.0

@export_category("Lens")
@export_range(1.0, 179.0, 0.1) var field_of_view := 48.0
@export_range(1.0, 179.0, 0.1) var field_of_view_end := 48.0
@export var depth_of_field_enabled := true
@export_range(0.01, 1.0, 0.01) var depth_of_field_amount := 0.12
@export_range(0.1, 20.0, 0.1) var depth_of_field_range := 2.5

@export_category("Subtle Handheld")
@export var sway_enabled := true
@export_range(0.0, 0.1, 0.0005) var sway_position_amount := 0.012
@export_range(0.0, 2.0, 0.01) var sway_rotation_degrees := 0.18
@export_range(0.01, 5.0, 0.01) var sway_frequency := 0.22

@export_category("Keyboard Controls")
@export var keyboard_controls_enabled := true

var cinematic_camera: Camera3D
var camera_path: CameraPath
var gameplay_camera: Camera3D
var look_target: Node3D
var mode := CameraMode.GAMEPLAY
var is_playing := false
var progress := 0.0

var _blend_progress := 0.0
var _blend_from := Transform3D.IDENTITY
var _smoothed_rotation := Quaternion.IDENTITY
var _sway_clock := 0.0
var _world_environment: WorldEnvironment
var _previous_camera_attributes: CameraAttributes
var _cinematic_camera_attributes: CameraAttributesPractical


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	cinematic_camera = Camera3D.new()
	cinematic_camera.name = "CinematicCamera"
	cinematic_camera.current = false
	add_child(cinematic_camera)
	call_deferred("_resolve_nodes_and_autostart")


func _process(delta: float) -> void:
	if mode == CameraMode.GAMEPLAY:
		return
	_sway_clock += delta
	match mode:
		CameraMode.BLENDING_IN:
			_update_blend_in(delta)
		CameraMode.CINEMATIC:
			_update_cinematic(delta)
		CameraMode.BLENDING_OUT:
			_update_blend_out(delta)


func _unhandled_input(event: InputEvent) -> void:
	if not keyboard_controls_enabled or not (event is InputEventKey):
		return
	if not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_F8:
			toggle_camera_mode()
			get_viewport().set_input_as_handled()
		KEY_F9:
			if is_playing:
				stop_path_playback()
			else:
				start_path_playback(false)
			get_viewport().set_input_as_handled()
		KEY_BRACKETLEFT:
			set_speed_multiplier(speed_multiplier / 1.25)
			get_viewport().set_input_as_handled()
		KEY_BRACKETRIGHT:
			set_speed_multiplier(speed_multiplier * 1.25)
			get_viewport().set_input_as_handled()


func start_path_playback(restart := true) -> void:
	_resolve_nodes()
	if camera_path == null or camera_path.get_length() <= 0.001:
		push_warning("Cinematic camera playback requires a CameraPath with at least two distinct points.")
		return
	if restart:
		progress = 0.0
	if mode == CameraMode.GAMEPLAY or mode == CameraMode.BLENDING_OUT:
		activate_cinematic_camera()
	is_playing = true
	playback_started.emit()


func stop_path_playback() -> void:
	if not is_playing:
		return
	is_playing = false
	playback_stopped.emit()


func activate_cinematic_camera() -> void:
	_resolve_nodes()
	if camera_path == null or cinematic_camera == null:
		return
	if mode == CameraMode.CINEMATIC or mode == CameraMode.BLENDING_IN:
		return
	if gameplay_camera == null:
		gameplay_camera = get_viewport().get_camera_3d()
	var source := gameplay_camera.global_transform if gameplay_camera else _path_transform()
	_blend_from = source
	_blend_progress = 0.0
	cinematic_camera.global_transform = source
	_smoothed_rotation = source.basis.get_rotation_quaternion()
	cinematic_camera.fov = field_of_view
	cinematic_camera.current = true
	mode = CameraMode.BLENDING_IN
	_apply_depth_of_field()
	camera_mode_changed.emit(true)


func activate_cinematic_camera_immediate() -> void:
	_resolve_nodes()
	if camera_path == null or cinematic_camera == null:
		return
	if gameplay_camera == null:
		gameplay_camera = get_viewport().get_camera_3d()
	progress = clampf(progress, 0.0, 1.0)
	cinematic_camera.fov = field_of_view
	cinematic_camera.global_transform = _path_transform(false)
	_smoothed_rotation = cinematic_camera.global_basis.get_rotation_quaternion()
	cinematic_camera.current = true
	mode = CameraMode.CINEMATIC
	_apply_depth_of_field()
	camera_mode_changed.emit(true)


func deactivate_cinematic_camera(immediate := false) -> void:
	if mode == CameraMode.GAMEPLAY:
		return
	stop_path_playback()
	if immediate or gameplay_camera == null:
		_finish_blend_out()
		return
	_blend_from = cinematic_camera.global_transform
	_blend_progress = 0.0
	mode = CameraMode.BLENDING_OUT


func toggle_camera_mode() -> void:
	if mode == CameraMode.GAMEPLAY or mode == CameraMode.BLENDING_OUT:
		activate_cinematic_camera()
	else:
		deactivate_cinematic_camera()


func set_speed_multiplier(value: float) -> void:
	speed_multiplier = clampf(value, 0.05, 8.0)
	speed_multiplier_changed.emit(speed_multiplier)


func set_look_target_node(target: Node3D) -> void:
	look_target = target
	use_target_node = target != null


func set_look_target_world_position(target: Vector3) -> void:
	look_target_position = target
	use_target_node = false


func seek(normalized_progress: float) -> void:
	progress = clampf(normalized_progress, 0.0, 1.0)
	if mode != CameraMode.GAMEPLAY:
		cinematic_camera.global_transform = _path_transform()


func get_eased_progress(raw_progress: float) -> float:
	var t := clampf(raw_progress, 0.0, 1.0)
	# Cubic Hermite mapping: the endpoint slopes independently control ease-in/out.
	var start_slope := 1.0 - ease_in
	var end_slope := 1.0 - ease_out
	var t2 := t * t
	var t3 := t2 * t
	return (-2.0 * t3 + 3.0 * t2) + start_slope * (t3 - 2.0 * t2 + t) + end_slope * (t3 - t2)


func _resolve_nodes_and_autostart() -> void:
	_resolve_nodes()
	if auto_activate:
		activate_cinematic_camera()
	if auto_play:
		start_path_playback(true)


func _resolve_nodes() -> void:
	if not camera_path_path.is_empty():
		camera_path = get_node_or_null(camera_path_path) as CameraPath
	if not gameplay_camera_path.is_empty():
		gameplay_camera = get_node_or_null(gameplay_camera_path) as Camera3D
	if gameplay_camera == null:
		var active_camera := get_viewport().get_camera_3d()
		if active_camera != cinematic_camera:
			gameplay_camera = active_camera
	if not look_target_path.is_empty():
		look_target = get_node_or_null(look_target_path) as Node3D


func _update_blend_in(delta: float) -> void:
	_blend_progress = minf(1.0, _blend_progress + delta / camera_blend_time)
	var weight := _smootherstep(_blend_progress)
	var target_transform := _path_transform(false, delta)
	cinematic_camera.global_transform = _interpolate_transform(_blend_from, target_transform, weight)
	if _blend_progress >= 1.0:
		mode = CameraMode.CINEMATIC
		_smoothed_rotation = cinematic_camera.global_basis.get_rotation_quaternion()


func _update_cinematic(delta: float) -> void:
	if is_playing and camera_path and camera_path.get_length() > 0.001:
		progress += delta * movement_speed * speed_multiplier / camera_path.get_length()
		if progress >= 1.0:
			if loop:
				progress = fmod(progress, 1.0)
			else:
				progress = 1.0
				is_playing = false
				playback_finished.emit()
	cinematic_camera.global_transform = _path_transform(true, delta)
	cinematic_camera.fov = lerpf(field_of_view, field_of_view_end, get_eased_progress(progress))
	_update_depth_of_field_focus()


func _update_blend_out(delta: float) -> void:
	if gameplay_camera == null:
		_finish_blend_out()
		return
	_blend_progress = minf(1.0, _blend_progress + delta / camera_blend_time)
	var weight := _smootherstep(_blend_progress)
	cinematic_camera.global_transform = _interpolate_transform(
		_blend_from, gameplay_camera.global_transform, weight)
	if _blend_progress >= 1.0:
		_finish_blend_out()


func _finish_blend_out() -> void:
	mode = CameraMode.GAMEPLAY
	if gameplay_camera:
		gameplay_camera.current = true
	if cinematic_camera:
		cinematic_camera.current = false
	_restore_depth_of_field()
	camera_mode_changed.emit(false)


func _path_transform(smooth_rotation := true, delta := 0.0) -> Transform3D:
	var camera_position := camera_path.sample_normalized(get_eased_progress(progress))
	var target := look_target.global_position if use_target_node and is_instance_valid(look_target) else look_target_position
	if camera_position.is_equal_approx(target):
		target += Vector3.FORWARD
	var desired_basis := Transform3D(Basis.IDENTITY, camera_position).looking_at(target, Vector3.UP).basis
	var desired_rotation := desired_basis.get_rotation_quaternion()
	if smooth_rotation and delta > 0.0:
		var rotation_weight := 1.0 - exp(-rotation_smoothing * delta)
		_smoothed_rotation = _smoothed_rotation.slerp(desired_rotation, rotation_weight).normalized()
	else:
		_smoothed_rotation = desired_rotation
	var result := Transform3D(Basis(_smoothed_rotation), camera_position)
	return _apply_sway(result) if sway_enabled else result


func _apply_sway(base_transform: Transform3D) -> Transform3D:
	var phase := _sway_clock * TAU * sway_frequency
	var position_offset := Vector3(
		sin(phase * 0.73 + 1.1),
		sin(phase * 1.13),
		cos(phase * 0.89 + 0.4)
	) * sway_position_amount
	var radians := deg_to_rad(sway_rotation_degrees)
	var rotation_offset := Vector3(
		sin(phase * 0.67) * radians * 0.45,
		sin(phase * 0.53 + 2.0) * radians * 0.35,
		cos(phase * 0.79) * radians
	)
	base_transform.origin += base_transform.basis * position_offset
	base_transform.basis *= Basis.from_euler(rotation_offset)
	return base_transform


func _interpolate_transform(from: Transform3D, to: Transform3D, weight: float) -> Transform3D:
	var rotation := from.basis.get_rotation_quaternion().slerp(
		to.basis.get_rotation_quaternion(), weight).normalized()
	return Transform3D(Basis(rotation), from.origin.lerp(to.origin, weight))


func _apply_depth_of_field() -> void:
	if not depth_of_field_enabled:
		return
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		return
	_world_environment = _find_world_environment(get_tree().current_scene)
	if _world_environment == null:
		return
	_previous_camera_attributes = _world_environment.camera_attributes
	_cinematic_camera_attributes = CameraAttributesPractical.new()
	_cinematic_camera_attributes.dof_blur_amount = depth_of_field_amount
	_cinematic_camera_attributes.dof_blur_far_enabled = true
	_cinematic_camera_attributes.dof_blur_near_enabled = true
	_world_environment.camera_attributes = _cinematic_camera_attributes
	_update_depth_of_field_focus()


func _update_depth_of_field_focus() -> void:
	if _cinematic_camera_attributes == null:
		return
	var target := look_target.global_position if use_target_node and is_instance_valid(look_target) else look_target_position
	var focus_distance := cinematic_camera.global_position.distance_to(target)
	var half_range := depth_of_field_range * 0.5
	_cinematic_camera_attributes.dof_blur_near_distance = maxf(0.05, focus_distance - half_range)
	_cinematic_camera_attributes.dof_blur_near_transition = maxf(0.05, half_range)
	_cinematic_camera_attributes.dof_blur_far_distance = focus_distance + half_range
	_cinematic_camera_attributes.dof_blur_far_transition = maxf(0.05, half_range)


func _restore_depth_of_field() -> void:
	if _world_environment:
		_world_environment.camera_attributes = _previous_camera_attributes
	_world_environment = null
	_previous_camera_attributes = null
	_cinematic_camera_attributes = null


func _find_world_environment(node: Node) -> WorldEnvironment:
	if node == null:
		return null
	if node is WorldEnvironment:
		return node
	for child in node.get_children():
		var found := _find_world_environment(child)
		if found:
			return found
	return null


func _smootherstep(value: float) -> float:
	var t := clampf(value, 0.0, 1.0)
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0)

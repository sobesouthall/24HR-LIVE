class_name StreamerPlayer
extends CharacterBody3D

signal target_changed(label: String)
signal interacted(id: String)

@export var walk_speed := 4.1
@export var sprint_speed := 6.2
@export var mouse_sensitivity := 0.0022

var controls_enabled := false
var sprinting := false
var camera: Camera3D
var ray: RayCast3D
var prompt_target := ""
var pitch := 0.0
var buffered_input := Vector2.ZERO
var input_buffer_time := 0.0


func _ready() -> void:
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.position = Vector3(0, 0.68, 0)
	camera.current = true
	add_child(camera)

	ray = RayCast3D.new()
	ray.name = "InteractionRay"
	ray.target_position = Vector3(0, 0, -3.2)
	ray.collision_mask = 2
	ray.collide_with_areas = false
	ray.collide_with_bodies = true
	camera.add_child(ray)

	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.75
	collider.shape = shape
	collider.position.y = 0.88
	add_child(collider)


func set_controls_enabled(enabled: bool) -> void:
	controls_enabled = enabled
	if enabled:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		velocity = Vector3.ZERO


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and controls_enabled:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	if not controls_enabled:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var pressed_key: int = int(event.physical_keycode if event.physical_keycode != 0 else event.keycode)
		match pressed_key:
			KEY_W:
				buffered_input = Vector2(0, -1)
				input_buffer_time = 0.14
			KEY_S:
				buffered_input = Vector2(0, 1)
				input_buffer_time = 0.14
			KEY_A:
				buffered_input = Vector2(-1, 0)
				input_buffer_time = 0.14
			KEY_D:
				buffered_input = Vector2(1, 0)
				input_buffer_time = 0.14
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		pitch = clampf(pitch - event.relative.y * mouse_sensitivity, -1.25, 1.15)
		camera.rotation.x = pitch
	if event.is_action_pressed("interact") and not prompt_target.is_empty():
		interacted.emit(prompt_target)


func _physics_process(delta: float) -> void:
	if not controls_enabled:
		_update_target()
		return

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input.length() < 0.1 and input_buffer_time > 0.0:
		input = buffered_input
	input_buffer_time = maxf(0.0, input_buffer_time - delta)
	var direction := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	sprinting = Input.is_action_pressed("sprint") and input.length() > 0.1
	var speed := sprint_speed if sprinting else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.5
	move_and_slide()
	_update_target()


func _update_target() -> void:
	var next_target := ""
	var next_label := ""
	if ray and ray.is_colliding():
		var body := ray.get_collider()
		if body and body.has_meta("interaction_id"):
			next_target = str(body.get_meta("interaction_id"))
			next_label = str(body.get_meta("interaction_label"))
	if next_target != prompt_target:
		prompt_target = next_target
		target_changed.emit(next_label)

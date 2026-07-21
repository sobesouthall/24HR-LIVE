extends Node3D

@onready var review_cameras: Array[Camera3D] = [
	$ReviewCameras/StreamCornerHero,
	$ReviewCameras/LoungeShot,
	$ReviewCameras/SideAngle,
	$ReviewCameras/RoomTour,
]

func _ready() -> void:
	_activate_camera(0)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1:
			_activate_camera(0)
		KEY_2:
			_activate_camera(1)
		KEY_3:
			_activate_camera(2)
		KEY_4:
			_activate_camera(3)

func _activate_camera(index: int) -> void:
	for camera_index in review_cameras.size():
		review_cameras[camera_index].current = camera_index == index

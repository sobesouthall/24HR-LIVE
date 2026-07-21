extends SceneTree

var canon_test_save_path := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://main.tscn")
	var game = packed.instantiate()
	root.add_child(game)
	await process_frame
	await physics_frame
	canon_test_save_path = "user://audience_canon_movement_smoke_%s.json" % str(Time.get_ticks_usec())
	var canon_manager: Node = game.get("audience_canon_manager")
	if canon_manager:
		canon_manager.call("set_storage_path_for_tests", canon_test_save_path)

	game._start_run()
	var start_position: Vector3 = game.player.global_position
	Input.action_press("move_forward")
	for frame in range(30):
		await physics_frame
	Input.action_release("move_forward")
	var end_position: Vector3 = game.player.global_position
	var horizontal_distance := Vector2(
		end_position.x - start_position.x,
		end_position.z - start_position.z
	).length()
	var vertical_drift := absf(end_position.y - start_position.y)

	print(
		"MOVEMENT_TEST start=", start_position,
		" end=", end_position,
		" horizontal=", horizontal_distance,
		" vertical_drift=", vertical_drift
	)
	game.queue_free()
	await process_frame
	if FileAccess.file_exists(canon_test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(canon_test_save_path))
	if horizontal_distance < 0.5:
		push_error("Movement smoke test failed: player moved less than 0.5 meters.")
		quit(1)
	elif vertical_drift > 0.25 or end_position.y < -0.1:
		push_error("Movement smoke test failed: player did not remain supported by the apartment floor.")
		quit(1)
	else:
		print("MOVEMENT_TEST PASS")
		quit(0)

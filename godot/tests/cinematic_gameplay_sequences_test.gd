extends SceneTree

const EXPECTED_SEQUENCES: Array[String] = [
	CinematicGameplayDirector.STREAM_START_MOMENT,
	CinematicGameplayDirector.ROOM_REVEAL,
	CinematicGameplayDirector.INTERACTION_MOMENT,
	CinematicGameplayDirector.MOD_ALERT_MOMENT,
	CinematicGameplayDirector.CHAOS_ESCALATION,
	CinematicGameplayDirector.CINEMATIC_UI_TEST,
]

const REQUIRED_CUES := {
	"STREAM_START_MOMENT": ["footstep_soft", "ui_click", "ambient_hum_start"],
	"ROOM_REVEAL": ["ambient_hum_start"],
	"INTERACTION_MOMENT": ["interaction_click"],
	"MOD_ALERT_MOMENT": ["mod_alert"],
	"CHAOS_ESCALATION": ["ambient_hum_start", "chaos_glitch"],
	"CINEMATIC_UI_TEST": ["mod_alert"],
}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for sequence_name in EXPECTED_SEQUENCES:
		var packed: PackedScene = load("res://main.tscn")
		var game := packed.instantiate()
		root.add_child(game)
		await process_frame
		await physics_frame
		var director := game.get_node_or_null("CinematicGameplaySequences") as CinematicGameplayDirector
		if director == null or director.get_sequence_names() != EXPECTED_SEQUENCES:
			_fail("Cinematic sequence registry is incomplete.")
			return
		var duration := director.get_sequence_duration(sequence_name)
		if duration < 3.0 or duration > 8.0:
			_fail("Sequence duration is outside 3–8 seconds: " + sequence_name)
			return
		var shot := director.get_node(sequence_name) as TrailerCameraShot
		var path := shot.get_camera_path()
		if path == null or path.get_path_points().size() < 3:
			_fail("Sequence camera path is incomplete: " + sequence_name)
			return
		for sample_index in range(31):
			var position := path.sample_normalized(float(sample_index) / 30.0)
			if position.y < 1.5:
				_fail("Camera drops below furniture-safe height in %s: %s" % [sequence_name, position])
				return

		var completed: bool = await director.play_sequence(sequence_name)
		if not completed or director.event_history.size() < 3:
			_fail("Sequence did not produce a complete event timeline: " + sequence_name)
			return
		if absf(director.sequence_elapsed - duration) > 0.12:
			_fail("Sequence timing drifted from authored duration: %s %.3f/%.3f" % [
				sequence_name, director.sequence_elapsed, duration
			])
			return
		var cue_names: Array[String] = []
		for cue: Dictionary in director.sound_cues.cue_history:
			cue_names.append(str(cue.name))
		for required_cue: String in REQUIRED_CUES[sequence_name]:
			if required_cue not in cue_names:
				_fail("Missing timed sound cue %s in %s" % [required_cue, sequence_name])
				return
		if director.camera_controller.cinematic_camera.global_position.y < 1.5:
			_fail("Final cinematic camera height is unsafe: " + sequence_name)
			return
		if sequence_name == CinematicGameplayDirector.CINEMATIC_UI_TEST:
			if director.ui_animator.chat_history.size() < 2:
				_fail("UI test did not show active staggered chat.")
				return
			if director.ui_animator.stat_history.is_empty():
				_fail("UI test did not animate a stat change.")
				return
			if director.ui_animator.alert_count != 1:
				_fail("UI test did not present one readable alert animation.")
				return
		director.stop_sequence()
		game.queue_free()
		await process_frame

	print("CINEMATIC_GAMEPLAY_SEQUENCES PASS count=6 resolution_target=1920x1080")
	quit(0)


func _fail(message: String) -> void:
	push_error("Cinematic gameplay sequence test failed: " + message)
	quit(1)

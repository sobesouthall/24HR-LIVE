extends SceneTree

const EXPECTED_SEQUENCES: Array[String] = [
	GameplayRecordingDirector.PLAYER_GOES_LIVE,
	GameplayRecordingDirector.ROOM_EXPLORATION,
	GameplayRecordingDirector.INTERACTION_MOMENTS,
	GameplayRecordingDirector.DECISION_MOMENT,
	GameplayRecordingDirector.CHAT_REACTION_MOMENT,
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for sequence_name in EXPECTED_SEQUENCES:
		var packed: PackedScene = load("res://main.tscn")
		var game := packed.instantiate()
		root.add_child(game)
		await process_frame
		var director := game.get_node_or_null("GameplayRecordingDirector") as GameplayRecordingDirector
		if director == null or director.get_sequence_names() != EXPECTED_SEQUENCES:
			_fail("Callable gameplay sequence registry is incomplete.")
			return
		var completed: bool = await director.play_sequence(sequence_name)
		if not completed or director.is_playing:
			_fail("Sequence did not complete cleanly: " + sequence_name)
			return
		if not bool(game.get("active")) or game.get("intro").visible:
			_fail("Sequence did not establish active gameplay UI: " + sequence_name)
			return
		match sequence_name:
			GameplayRecordingDirector.ROOM_EXPLORATION:
				if game.get("player").global_position.distance_to(Vector3(-2.85, 0.05, 1.65)) > 0.05:
					_fail("Room exploration did not finish at the streamer desk.")
					return
			GameplayRecordingDirector.INTERACTION_MOMENTS:
				var cooldowns: Dictionary = game.get("interaction_cooldowns")
				for interaction_id in ["couch", "food", "computer"]:
					if not cooldowns.has(interaction_id):
						_fail("Missing recorded interaction: " + interaction_id)
						return
			GameplayRecordingDirector.DECISION_MOMENT:
				if not game.get("current_event").is_empty() or game.get("event_panel").visible:
					_fail("Decision moment did not resolve its MOD ALERT choice.")
					return
			GameplayRecordingDirector.CHAT_REACTION_MOMENT:
				if game.get("chat_box").get_child_count() < 6:
					_fail("Chat reaction moment did not populate the reaction stack.")
					return
		game.queue_free()
		await process_frame

	print("GAMEPLAY_RECORDING_SEQUENCES PASS count=" + str(EXPECTED_SEQUENCES.size()))
	quit(0)


func _fail(message: String) -> void:
	push_error("Gameplay recording sequence test failed: " + message)
	quit(1)

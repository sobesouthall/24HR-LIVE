extends SceneTree

const PersonasScript := preload("res://scripts/audience_canon/viewer_personas.gd")
const EventLogScript := preload("res://scripts/audience_canon/session_event_log.gd")
const ValidatorScript := preload("res://scripts/audience_canon/canon_validator.gd")
const FallbackScript := preload("res://scripts/audience_canon/canon_fallback.gd")
const SaveStoreScript := preload("res://scripts/audience_canon/canon_save_store.gd")
const ManagerScript := preload("res://scripts/audience_canon/audience_canon_manager.gd")

var failures: Array[String] = []
var test_save_paths: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("AUDIENCE_CANON_CORE: " + message)


func _run() -> void:
	_test_personas()
	_test_event_log_bounds_and_dedup()
	_test_validation()
	_test_fallback()
	_test_save_recall_and_cooldown()
	_test_manager_scripted_round_trip()
	_cleanup()
	if failures.is_empty():
		print("AUDIENCE_CANON_CORE PASS: validation, bounds, fallback, save, recall, cooldown")
		quit(0)
	else:
		for failure in failures:
			print("AUDIENCE_CANON_CORE FAIL: " + failure)
		quit(1)


func _test_personas() -> void:
	var personas = PersonasScript.new()
	_check(personas.all().size() == 4, "MVP persona allow-list is not exactly four entries")
	var ids: Array[String] = personas.ids()
	var unique := {}
	for viewer_id in ids:
		unique[viewer_id] = true
	_check(unique.size() == 4, "MVP persona IDs are not unique")


func _test_event_log_bounds_and_dedup() -> void:
	var log = EventLogScript.new()
	log.begin_session("safe_session")
	log.record_event("object_interacted", 1.0, "kitchen", "fridge", "opened", "no_item_taken", {}, [], 0.5)
	log.record_event("object_interacted", 1.5, "kitchen", "fridge", "opened", "no_item_taken", {}, [], 0.5)
	_check(log.size() == 1, "near-identical event was not deduplicated")
	_check(int(log.events()[0].get("repetition_count", 0)) == 2, "deduplicated event did not retain repetition count")
	for index in range(80):
		log.record_event("object_interacted", 10.0 + index * 3.0, "lounge", "object_%02d" % index, "used", "complete", {}, [], float(index % 10) / 10.0)
	_check(log.size() == EventLogScript.MAX_EVENTS, "event log did not enforce 64-event bound")
	_check(log.select_relevant(99).size() == EventLogScript.MAX_REQUEST_EVENTS, "request selection did not enforce 24-event bound")
	_check(log.record_event("player_moved", 999.0).is_empty(), "unapproved trivial event was accepted")


func _test_validation() -> void:
	var validator = ValidatorScript.new()
	var candidate := _valid_candidate()
	var allowed_events := ["event_001", "event_002"]
	var allowed_viewers := ["moonmilk", "cliphunter"]
	var settings := {"profanity": false, "flirting": false, "conflict_level": "low", "horror": "off"}
	_check(bool(validator.validate_response(candidate, allowed_events, allowed_viewers, [], settings)["valid"]), "valid structured response was rejected")
	var unknown_viewer := candidate.duplicate(true)
	unknown_viewer["canon_event"]["viewer_callbacks"][0]["viewer_id"] = "invented_viewer"
	_check(not bool(validator.validate_response(unknown_viewer, allowed_events, allowed_viewers, [], settings)["valid"]), "unknown viewer ID was accepted")
	var unknown_event := candidate.duplicate(true)
	unknown_event["canon_event"]["source_event_ids"] = ["event_999"]
	_check(not bool(validator.validate_response(unknown_event, allowed_events, allowed_viewers, [], settings)["valid"]), "unknown source event ID was accepted")
	var invented_object := candidate.duplicate(true)
	invented_object["canon_event"]["title"] = "The Surfboard Standoff"
	invented_object["canon_event"]["summary"] = "The surfboard became the defining moment."
	var grounding_events := [
		{"event_id": "event_001", "event_type": "object_interacted", "room_id": "kitchen", "object_id": "refrigerator", "action": "opened", "result": "no_item_taken", "tags": []},
		{"event_id": "event_002", "event_type": "interaction_repeated", "room_id": "kitchen", "object_id": "refrigerator", "action": "opened", "result": "no_item_taken", "tags": ["repeated_behavior"]},
	]
	_check(
		not bool(validator.validate_response(invented_object, allowed_events, allowed_viewers, [], settings, grounding_events)["valid"]),
		"known apartment concept absent from verified events was accepted"
	)
	var duplicate := validator.validate_response(candidate, allowed_events, allowed_viewers, ["The Fridge Standoff"], settings)
	_check(not bool(duplicate["valid"]), "duplicate canon title was accepted")
	var unsafe := candidate.duplicate(true)
	unsafe["canon_event"]["summary"] = "The chat described a blood soaked room."
	_check(not bool(validator.validate_response(unsafe, allowed_events, allowed_viewers, [], settings)["valid"]), "content-setting violation was accepted")
	_check(not bool(validator.validate_response({"status": "created"}, allowed_events, allowed_viewers, [], settings)["valid"]), "malformed response was accepted")


func _test_fallback() -> void:
	var fallback = FallbackScript.new()
	var personas = PersonasScript.new()
	var none := fallback.generate("session_1", {}, [], personas.all(), [])
	_check(str(none["status"]) == "no_meaningful_canon", "empty event log did not produce no-meaningful fallback")
	_check(none["canon_event"] is Dictionary and (none["canon_event"] as Dictionary).has("tone"), "no-meaningful fallback did not preserve the strict canon_event object shape")
	var validator = ValidatorScript.new()
	var safe_settings := {"profanity": false, "flirting": false, "conflict_level": "low", "horror": "off"}
	_check(bool(validator.validate_response(none, [], personas.ids(), [], safe_settings)["valid"]), "strict no-meaningful fallback did not pass Godot validation")
	var repeated := [
		{"event_id": "event_001", "event_type": "object_interacted", "object_id": "fridge", "action": "opened", "result": "no_item_taken", "importance_hint": 0.55, "repetition_count": 1},
		{"event_id": "event_002", "event_type": "object_interacted", "object_id": "fridge", "action": "opened", "result": "no_item_taken", "importance_hint": 0.62, "repetition_count": 2},
	]
	var created := fallback.generate("session_1", {}, repeated, personas.all(), [])
	_check(str(created["status"]) == "created", "repeated verified behavior did not produce scripted canon")
	_check((created["canon_event"]["source_event_ids"] as Array).size() == 2, "fallback canon did not preserve verified provenance")


func _test_save_recall_and_cooldown() -> void:
	var test_save_path := "user://audience_canon_core_test_%s.json" % str(Time.get_ticks_usec())
	test_save_paths.append(test_save_path)
	var store = SaveStoreScript.new(test_save_path)
	_check(store.load_from_disk(), "fresh test save did not initialize")
	store.advance_session()
	_check(store.save_canon(_valid_candidate()["canon_event"], "session_001"), "validated canon did not save")
	store.advance_session()
	var recall_one: Dictionary = store.claim_recall(["moonmilk", "cliphunter"], 2, 3, 1)
	_check(not recall_one.is_empty(), "saved canon was not recalled in the next session")
	_check((recall_one.get("viewer_callbacks", []) as Array).size() <= 2, "recall returned more than two callbacks")
	store.advance_session()
	var cooled_down: Dictionary = store.claim_recall(["moonmilk", "cliphunter"], 2, 3, 1)
	_check(cooled_down.is_empty(), "cooldown did not prevent back-to-back recall")
	store.advance_session()
	var recall_two: Dictionary = store.claim_recall(["moonmilk", "cliphunter"], 2, 3, 1)
	_check(not recall_two.is_empty(), "canon did not become eligible after cooldown")
	var reloaded = SaveStoreScript.new(test_save_path)
	_check(reloaded.load_from_disk(), "saved canon file did not reload")
	_check(reloaded.get_memories().size() == 1, "reload did not preserve the approved canon record")


func _test_manager_scripted_round_trip() -> void:
	var manager = ManagerScript.new()
	root.add_child(manager)
	var manager_save_path := "user://audience_canon_manager_test_%s.json" % str(Time.get_ticks_usec())
	test_save_paths.append(manager_save_path)
	manager.set_storage_path_for_tests(manager_save_path)
	manager.configure_runtime("scripted")
	var completions: Array = []
	var recalls: Array = []
	manager.canonization_finished.connect(func(result: Dictionary): completions.append(result))
	manager.recall_ready.connect(func(recall: Dictionary): recalls.append(recall))
	manager.begin_session(
		{"stamina": 18, "hype": 57, "controversy": 12, "viewers": 3274},
		"kitchen",
		{"session_id": "manager_session_1", "local_time_bucket": "late_night", "selected_vibe": "calm"},
		{"profanity": false, "flirting": false, "conflict_level": "low", "horror": "off"}
	)
	manager.record_verified_event("object_interacted", 10.0, "kitchen", "fridge", "opened", "no_item_taken", {}, [], 0.6)
	manager.record_verified_event("object_interacted", 15.0, "kitchen", "fridge", "opened", "no_item_taken", {}, [], 0.65)
	manager.finish_session(72.0, {"stamina": 18, "hype": 57, "controversy": 12, "viewers": 3274}, "success")
	_check(completions.size() == 1, "scripted manager did not complete synchronously")
	_check(not completions.is_empty() and str(completions[0].get("status", "")) == "created", "scripted manager did not produce validated canon")
	_check(manager.get_saved_memories().size() == 1, "scripted manager did not save approved canon")
	manager.begin_session({}, "stream_corner", {"session_id": "manager_session_2"}, {})
	_check(recalls.size() == 1, "future manager session did not recall saved canon locally")
	_check(not recalls.is_empty() and (recalls[0].get("viewer_callbacks", []) as Array).size() <= 2, "manager recall exceeded callback bound")
	manager.queue_free()


func _valid_candidate() -> Dictionary:
	return {
		"status": "created",
		"canon_event": {
			"canon_id": "canon_fridge_standoff_001",
			"title": "The Fridge Standoff",
			"summary": "The player repeatedly checked the refrigerator but never took a snack.",
			"tone": "comedic",
			"importance": 0.74,
			"source_event_ids": ["event_001", "event_002"],
			"tags": ["repeated_behavior", "late_night"],
			"viewer_callbacks": [
				{"viewer_id": "moonmilk", "stance": "amused", "callback_line": "Please do not start another Fridge Standoff tonight."},
				{"viewer_id": "cliphunter", "stance": "excited", "callback_line": "Fridge Standoff II incoming?"},
			],
		},
		"stream_recap": {
			"episode_title": "The Fridge Standoff",
			"one_sentence_recap": "A late-night refrigerator loop became the stream's running joke.",
			"unresolved_thread": null,
		},
	}


func _cleanup() -> void:
	for test_save_path in test_save_paths:
		if FileAccess.file_exists(test_save_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(test_save_path))

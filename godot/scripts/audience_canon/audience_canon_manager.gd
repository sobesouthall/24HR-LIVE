class_name AudienceCanonManager
extends Node

signal canonization_started(session_id: String)
signal canonization_finished(result: Dictionary)
signal recap_ready(stream_recap: Dictionary, canon_event: Variant, source: String)
signal recall_ready(recall: Dictionary)
signal non_sensitive_error(code: String)

const PersonasScript := preload("res://scripts/audience_canon/viewer_personas.gd")
const EventLogScript := preload("res://scripts/audience_canon/session_event_log.gd")
const ValidatorScript := preload("res://scripts/audience_canon/canon_validator.gd")
const FallbackScript := preload("res://scripts/audience_canon/canon_fallback.gd")
const SaveStoreScript := preload("res://scripts/audience_canon/canon_save_store.gd")
const ClientScript := preload("res://scripts/audience_canon/audience_canon_client.gd")

const DEFAULT_CONTENT_SETTINGS := {
	"profanity": false,
	"flirting": false,
	"conflict_level": "low",
	"horror": "off",
}

@export_enum("scripted", "mock", "backend") var runtime_mode := "scripted"
@export var backend_endpoint := "http://127.0.0.1:8787/api/audience/canonize"
@export_range(2.0, 30.0, 0.5) var request_timeout_seconds := 10.0

var _personas
var _event_log
var _validator
var _fallback
var _store
var _client
var _store_path_override := ""
var _session_id := ""
var _session_context := {}
var _content_settings := DEFAULT_CONTENT_SETTINGS.duplicate(true)
var _session_active := false
var _session_finished := false
var _request_pending := false
var _pending_session_id := ""
var _submitted_event_ids: Array = []
var _mock_response: Dictionary = {}
var _pending_payload: Dictionary = {}


func _ready() -> void:
	_ensure_components()


func configure_runtime(requested_mode: String, endpoint := "", mock_response: Dictionary = {}) -> void:
	runtime_mode = requested_mode if requested_mode in ["scripted", "mock", "backend"] else "scripted"
	if not endpoint.is_empty():
		backend_endpoint = endpoint
	_mock_response = mock_response.duplicate(true)
	_ensure_components()
	_client.configure(runtime_mode, backend_endpoint, _mock_response)


func cancel_current_session() -> void:
	_ensure_components()
	_client.cancel_pending()
	_session_active = false
	_session_finished = true
	_request_pending = false
	_pending_session_id = ""
	_pending_payload.clear()
	_submitted_event_ids.clear()


func set_selected_vibe(requested_vibe: String) -> void:
	var vibe := requested_vibe if requested_vibe in ["calm", "chaos", "balanced"] else "balanced"
	_session_context["selected_vibe"] = vibe


func set_storage_path_for_tests(path: String) -> void:
	_store_path_override = path
	if _store != null:
		_store.save_path = path
		_store.reset_in_memory()
		_store.load_from_disk()


func begin_session(
	initial_stats: Dictionary = {},
	room_id := "stream_corner",
	requested_context: Dictionary = {},
	requested_content_settings: Dictionary = {}
) -> String:
	_ensure_components()
	if _request_pending:
		_client.cancel_pending()
	_request_pending = false
	_pending_session_id = ""
	_pending_payload.clear()
	_session_id = _safe_session_id(str(requested_context.get("session_id", "")))
	_session_context = _safe_session_context(requested_context)
	_content_settings = _safe_content_settings(requested_content_settings)
	_event_log.begin_session(_session_id)
	_store.advance_session()
	_session_active = true
	_session_finished = false
	record_verified_event(
		"stream_started", 0.0, room_id, "stream", "started", "active",
		initial_stats, [str(_session_context.get("local_time_bucket", "late_night"))], 0.35
	)
	var recall: Dictionary = _store.claim_recall(_personas.ids(), 2)
	if not recall.is_empty():
		recall_ready.emit(recall.duplicate(true))
	return _session_id


func record_verified_event(
	event_type: String,
	timestamp_seconds: float,
	room_id := "",
	object_id := "",
	action := "",
	result := "",
	stat_snapshot: Dictionary = {},
	tags: Array = [],
	importance_hint := 0.5
) -> Dictionary:
	if not _session_active or _session_finished:
		return {}
	return _event_log.record_event(
		event_type, timestamp_seconds, room_id, object_id, action, result,
		stat_snapshot, tags, importance_hint
	)


func finish_session(duration_seconds: float, ending_stats: Dictionary, ending_type := "completed") -> void:
	if not _session_active or _session_finished:
		return
	record_verified_event(
		"stream_ended", duration_seconds, "", "stream", "ended", ending_type,
		ending_stats, ["session_end"], 0.4
	)
	_session_finished = true
	_session_active = false
	var payload := build_request_payload(duration_seconds, ending_stats)
	_pending_payload = payload.duplicate(true)
	_submitted_event_ids.clear()
	for event_value in payload["events"]:
		_submitted_event_ids.append(str((event_value as Dictionary).get("event_id", "")))
	_request_pending = true
	_pending_session_id = _session_id
	canonization_started.emit(_session_id)
	_client.configure(runtime_mode, backend_endpoint, _mock_response)
	if runtime_mode == "scripted":
		_complete_with_fallback("scripted_mode", payload)
	else:
		_client.request_canon(payload)


func build_request_payload(duration_seconds: float, ending_stats: Dictionary) -> Dictionary:
	_ensure_components()
	var context := _session_context.duplicate(true)
	context["session_duration_minutes"] = clampi(roundi(duration_seconds / 60.0), 0, 1440)
	context["ending_stats"] = _safe_stats(ending_stats)
	return {
		"session_id": _session_id,
		"session_context": context,
		"events": _event_log.select_relevant(EventLogScript.MAX_REQUEST_EVENTS),
		"viewer_personas": _personas.all(),
		"existing_canon_titles": _store.get_canon_titles(),
		"content_settings": _content_settings.duplicate(true),
	}


func accept_candidate_for_test(candidate: Dictionary, source := "test") -> Dictionary:
	_ensure_components()
	if _submitted_event_ids.is_empty():
		_submitted_event_ids = _event_log.event_ids()
	_request_pending = true
	_pending_session_id = _session_id
	return _commit_validated(candidate, source, false, "")


func get_session_events() -> Array:
	_ensure_components()
	return _event_log.events()


func get_saved_memories() -> Array:
	_ensure_components()
	return _store.get_memories()


func get_saved_canon_titles() -> Array[String]:
	_ensure_components()
	return _store.get_canon_titles()


func approved_viewer_personas() -> Array:
	_ensure_components()
	return _personas.all()


func _ensure_components() -> void:
	if _personas == null:
		_personas = PersonasScript.new()
	if _event_log == null:
		_event_log = EventLogScript.new()
	if _validator == null:
		_validator = ValidatorScript.new()
	if _fallback == null:
		_fallback = FallbackScript.new()
	if _store == null:
		_store = SaveStoreScript.new(_store_path_override)
		_store.load_from_disk()
	if _client == null:
		_client = ClientScript.new()
		_client.name = "AudienceCanonClient"
		add_child(_client)
		_client.completed.connect(_on_client_completed)
		_client.configure(runtime_mode, backend_endpoint, _mock_response)
	_client.timeout_seconds = request_timeout_seconds


func _on_client_completed(result: Dictionary) -> void:
	if not _request_pending or _pending_session_id != _session_id:
		return
	var payload := _pending_payload.duplicate(true)
	if not bool(result.get("ok", false)):
		_complete_with_fallback(str(result.get("error_code", "backend_unavailable")), payload)
		return
	var candidate: Variant = result.get("response")
	if not candidate is Dictionary:
		_complete_with_fallback("malformed_response", payload)
		return
	var validation: Dictionary = _validator.validate_response(
		candidate, _submitted_event_ids, _personas.ids(), _store.get_canon_titles(), _content_settings,
		payload.get("events", [])
	)
	if not bool(validation["valid"]):
		_complete_with_fallback("validation_failed", payload)
		return
	var error_code := str(result.get("error_code", ""))
	if not error_code.is_empty():
		non_sensitive_error.emit(error_code)
	_commit_validated(
		validation["value"],
		str(result.get("source", "backend")),
		bool(result.get("fallback_used", false)),
		error_code
	)


func _complete_with_fallback(code: String, payload: Dictionary) -> void:
	if code != "scripted_mode":
		non_sensitive_error.emit(code)
	var candidate: Dictionary = _fallback.generate(
		_session_id,
		payload.get("session_context", {}),
		payload.get("events", []),
		payload.get("viewer_personas", []),
		payload.get("existing_canon_titles", [])
	)
	var validation: Dictionary = _validator.validate_response(
		candidate, _submitted_event_ids, _personas.ids(), _store.get_canon_titles(), _content_settings,
		payload.get("events", [])
	)
	if not bool(validation["valid"]):
		candidate = {
			"status": "no_meaningful_canon",
			"canon_event": {
				"canon_id": "",
				"title": "",
				"summary": "",
				"tone": "warm",
				"importance": 0.0,
				"source_event_ids": [],
				"tags": [],
				"viewer_callbacks": [],
			},
			"stream_recap": {
				"episode_title": "Stream Complete",
				"one_sentence_recap": "The stream ended and the audience canon service was unavailable.",
				"unresolved_thread": null,
			},
		}
		validation = _validator.validate_response(
			candidate, _submitted_event_ids, _personas.ids(), _store.get_canon_titles(), _content_settings,
			payload.get("events", [])
		)
	_commit_validated(validation["value"], "scripted_fallback", true, code)


func _commit_validated(candidate: Dictionary, source: String, fallback_used: bool, error_code: String) -> Dictionary:
	var validation: Dictionary = _validator.validate_response(
		candidate, _submitted_event_ids, _personas.ids(), _store.get_canon_titles(), _content_settings,
		_pending_payload.get("events", [])
	)
	if not bool(validation["valid"]):
		return {}
	var approved: Dictionary = validation["value"]
	if str(approved["status"]) == "created" and approved["canon_event"] is Dictionary:
		_store.save_canon(approved["canon_event"], _session_id)
	_request_pending = false
	_pending_session_id = ""
	_pending_payload.clear()
	var result := approved.duplicate(true)
	result["source"] = source
	result["fallback_used"] = fallback_used
	if not error_code.is_empty():
		result["error_code"] = error_code
	canonization_finished.emit(result)
	recap_ready.emit(result["stream_recap"], result["canon_event"], source)
	return result


func _emit_recall_if_current(expected_session_id: String, recall: Dictionary) -> void:
	if expected_session_id == _session_id and _session_active:
		recall_ready.emit(recall.duplicate(true))


func _safe_session_context(requested: Dictionary) -> Dictionary:
	var bucket := str(requested.get("local_time_bucket", "late_night"))
	if bucket == "afternoon":
		bucket = "daytime"
	if bucket not in ["morning", "daytime", "evening", "late_night"]:
		bucket = "late_night"
	var vibe := str(requested.get("selected_vibe", "calm"))
	if vibe not in ["calm", "chaos", "balanced"]:
		vibe = "calm"
	return {"local_time_bucket": bucket, "selected_vibe": vibe}


func _safe_content_settings(requested: Dictionary) -> Dictionary:
	var result := DEFAULT_CONTENT_SETTINGS.duplicate(true)
	if requested.has("profanity"):
		result["profanity"] = bool(requested["profanity"])
	if requested.has("flirting"):
		result["flirting"] = bool(requested["flirting"])
	var conflict := str(requested.get("conflict_level", result["conflict_level"]))
	result["conflict_level"] = conflict if conflict in ["off", "low"] else "low"
	var horror := str(requested.get("horror", result["horror"]))
	result["horror"] = horror if horror == "off" else "off"
	return result


func _safe_stats(snapshot: Dictionary) -> Dictionary:
	var result := {}
	for key in ["stamina", "hype", "controversy", "viewers"]:
		if snapshot.has(key) and typeof(snapshot[key]) in [TYPE_INT, TYPE_FLOAT]:
			result[key] = maxi(0, roundi(float(snapshot[key]))) if key == "viewers" else clampi(roundi(float(snapshot[key])), 0, 100)
	return result


func _safe_session_id(requested: String) -> String:
	var regex := RegEx.new()
	regex.compile("[^a-zA-Z0-9_-]+")
	var safe := regex.sub(requested, "_", true).strip_edges().substr(0, 80)
	if not safe.is_empty():
		return safe
	var random_bytes := Crypto.new().generate_random_bytes(8)
	return "session_" + random_bytes.hex_encode()

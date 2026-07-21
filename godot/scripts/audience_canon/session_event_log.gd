class_name SessionEventLog
extends RefCounted

const MAX_EVENTS := 64
const MAX_REQUEST_EVENTS := 24
const DEDUP_WINDOW_SECONDS := 2.0

const APPROVED_EVENT_TYPES := [
	"stream_started",
	"stream_ended",
	"room_entered",
	"object_interacted",
	"interaction_repeated",
	"challenge_accepted",
	"challenge_refused",
	"moderator_choice_made",
	"donation_received",
	"donation_acknowledged",
	"donation_ignored",
	"stamina_critical",
	"hype_high",
	"controversy_high",
	"hidden_object_discovered",
	"player_selected_calm",
	"player_selected_chaos",
	"unusual_repeated_behavior",
	"major_minigame_result",
]

const STAT_KEYS := ["stamina", "hype", "controversy", "viewers"]

var session_id := ""
var _events: Array = []
var _next_event_number := 1
var _signature_counts := {}
var _signature_last_time := {}
var _signature_last_event_id := {}


func begin_session(safe_session_id: String) -> void:
	session_id = _safe_identifier(safe_session_id, 80)
	_events.clear()
	_next_event_number = 1
	_signature_counts.clear()
	_signature_last_time.clear()
	_signature_last_event_id.clear()


func clear() -> void:
	begin_session("")


func size() -> int:
	return _events.size()


func events() -> Array:
	return _events.duplicate(true)


func event_ids() -> Array[String]:
	var result: Array[String] = []
	for event_value in _events:
		var event: Dictionary = event_value
		result.append(str(event["event_id"]))
	return result


func has_event_id(event_id: String) -> bool:
	return event_id in event_ids()


func record_event(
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
	if event_type not in APPROVED_EVENT_TYPES:
		return {}

	var safe_room := _safe_identifier(room_id, 48)
	var safe_object := _safe_identifier(object_id, 64)
	var safe_action := _safe_identifier(action, 64)
	var safe_result := _safe_identifier(result, 80)
	var safe_time := clampf(timestamp_seconds, 0.0, 172800.0)
	var signature := "|".join([event_type, safe_room, safe_object, safe_action, safe_result])
	var repetition_count := clampi(int(_signature_counts.get(signature, 0)) + 1, 1, 999)
	_signature_counts[signature] = repetition_count

	var previous_time := float(_signature_last_time.get(signature, -1000000.0))
	var previous_id := str(_signature_last_event_id.get(signature, ""))
	if not previous_id.is_empty() and safe_time - previous_time <= DEDUP_WINDOW_SECONDS:
		for index in range(_events.size() - 1, -1, -1):
			var previous: Dictionary = _events[index]
			if str(previous.get("event_id", "")) == previous_id:
				previous["repetition_count"] = repetition_count
				previous["importance_hint"] = clampf(
					maxf(float(previous.get("importance_hint", 0.0)), importance_hint) + 0.03,
					0.0,
					1.0
				)
				var previous_tags: Array = previous.get("tags", [])
				if repetition_count >= 2 and "repeated_behavior" not in previous_tags:
					previous_tags.append("repeated_behavior")
				previous["tags"] = previous_tags
				_events[index] = previous
				_signature_last_time[signature] = safe_time
				return previous.duplicate(true)

	var event := {
		"event_id": "event_%03d" % _next_event_number,
		"event_type": event_type,
		"timestamp_seconds": roundi(safe_time),
		"room_id": safe_room,
		"object_id": safe_object,
		"action": safe_action,
		"result": safe_result,
		"stat_snapshot": _safe_stats(stat_snapshot),
		"tags": _safe_tags(tags, repetition_count),
		"repetition_count": repetition_count,
		"importance_hint": clampf(importance_hint, 0.0, 1.0),
	}
	_next_event_number += 1
	if _events.size() >= MAX_EVENTS:
		_remove_lowest_priority_event()
	_events.append(event)
	_signature_last_time[signature] = safe_time
	_signature_last_event_id[signature] = event["event_id"]
	return event.duplicate(true)


func select_relevant(max_count := MAX_REQUEST_EVENTS) -> Array:
	var requested_count := clampi(max_count, 0, MAX_REQUEST_EVENTS)
	if requested_count == 0:
		return []
	var scored: Array = []
	for index in range(_events.size()):
		var event: Dictionary = _events[index]
		var score := float(event.get("importance_hint", 0.0))
		score += minf(0.18, (int(event.get("repetition_count", 1)) - 1) * 0.04)
		if str(event.get("event_type", "")) in [
			"major_minigame_result", "hidden_object_discovered", "interaction_repeated", "unusual_repeated_behavior",
			"stamina_critical", "hype_high", "controversy_high"
		]:
			score += 0.08
		scored.append({"event": event, "score": score, "index": index})
	scored.sort_custom(_score_sort)
	var selected: Array = []
	for index in range(mini(requested_count, scored.size())):
		selected.append((scored[index]["event"] as Dictionary).duplicate(true))
	selected.sort_custom(_chronological_sort)
	return selected


func _remove_lowest_priority_event() -> void:
	if _events.is_empty():
		return
	var remove_index := -1
	var lowest_score := INF
	for index in range(_events.size()):
		var event: Dictionary = _events[index]
		if str(event.get("event_type", "")) == "stream_started" and _events.size() > 1:
			continue
		var score := float(event.get("importance_hint", 0.0))
		score += minf(0.15, (int(event.get("repetition_count", 1)) - 1) * 0.03)
		if score < lowest_score:
			lowest_score = score
			remove_index = index
	if remove_index < 0:
		remove_index = 0
	_events.remove_at(remove_index)


func _safe_stats(snapshot: Dictionary) -> Dictionary:
	var result := {}
	for key in STAT_KEYS:
		if snapshot.has(key) and typeof(snapshot[key]) in [TYPE_INT, TYPE_FLOAT]:
			if key == "viewers":
				result[key] = clampi(roundi(float(snapshot[key])), 0, 100000000)
			else:
				result[key] = clampi(roundi(float(snapshot[key])), 0, 100)
	return result


func _safe_tags(tags: Array, repetition_count: int) -> Array[String]:
	var result: Array[String] = []
	var direct_tag_limit := 7 if repetition_count >= 2 else 8
	for tag_value in tags:
		var tag := _safe_identifier(str(tag_value), 32)
		if not tag.is_empty() and tag not in result:
			result.append(tag)
		if result.size() >= direct_tag_limit:
			break
	if repetition_count >= 2 and "repeated_behavior" not in result:
		result.append("repeated_behavior")
	return result


func _safe_identifier(value: String, max_length: int) -> String:
	var safe := value.strip_edges().to_lower()
	safe = safe.replace("\n", "_").replace("\r", "_").replace("\t", "_")
	var regex := RegEx.new()
	regex.compile("[^a-z0-9_-]+")
	safe = regex.sub(safe, "_", true).strip_edges()
	while safe.contains("__"):
		safe = safe.replace("__", "_")
	return safe.substr(0, mini(max_length, safe.length())).trim_prefix("_").trim_suffix("_")


func _score_sort(a: Dictionary, b: Dictionary) -> bool:
	if not is_equal_approx(float(a["score"]), float(b["score"])):
		return float(a["score"]) > float(b["score"])
	return int(a["index"]) > int(b["index"])


func _chronological_sort(a: Dictionary, b: Dictionary) -> bool:
	var time_a := int(a.get("timestamp_seconds", 0))
	var time_b := int(b.get("timestamp_seconds", 0))
	if time_a != time_b:
		return time_a < time_b
	return str(a.get("event_id", "")) < str(b.get("event_id", ""))

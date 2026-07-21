class_name AudienceCanonSaveStore
extends RefCounted

const SAVE_VERSION := 1
const DEFAULT_SAVE_PATH := "user://audience_canon_v1.json"
const MAX_CANON_RECORDS := 32
const DEFAULT_MAX_RECALLS := 3
const DEFAULT_COOLDOWN_SESSIONS := 1

var save_path := DEFAULT_SAVE_PATH
var _data := _empty_data()


func _init(custom_save_path := "") -> void:
	if not custom_save_path.is_empty():
		save_path = custom_save_path


func load_from_disk() -> bool:
	if not FileAccess.file_exists(save_path):
		_data = _empty_data()
		return true
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		_data = _empty_data()
		push_warning("Audience canon save could not be read.")
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or int((parsed as Dictionary).get("version", -1)) != SAVE_VERSION:
		_data = _empty_data()
		push_warning("Audience canon save had an unsupported or malformed format.")
		return false
	var source: Dictionary = parsed
	var memories: Array = []
	var source_memories: Variant = source.get("canon_memories", [])
	if source_memories is Array:
		for memory_value in source_memories:
			var memory := _sanitize_saved_record(memory_value)
			if not memory.is_empty():
				memories.append(memory)
			if memories.size() >= MAX_CANON_RECORDS:
				break
	_data = {
		"version": SAVE_VERSION,
		"session_counter": maxi(0, int(source.get("session_counter", 0))),
		"canon_memories": memories,
	}
	return true


func save_to_disk() -> bool:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_warning("Audience canon save could not be written.")
		return false
	file.store_string(JSON.stringify(_data, "  "))
	return true


func advance_session() -> int:
	_data["session_counter"] = int(_data.get("session_counter", 0)) + 1
	save_to_disk()
	return int(_data["session_counter"])


func current_session_index() -> int:
	return int(_data.get("session_counter", 0))


func save_canon(canon_event: Dictionary, created_session_id: String) -> bool:
	var record := _record_from_approved_canon(canon_event, created_session_id)
	if record.is_empty():
		return false
	var memories: Array = _data.get("canon_memories", [])
	var normalized_title := _normalize_title(str(record["title"]))
	for existing_value in memories:
		var existing: Dictionary = existing_value
		if str(existing.get("canon_id", "")) == str(record["canon_id"]):
			return false
		if _normalize_title(str(existing.get("title", ""))) == normalized_title:
			return false
	memories.append(record)
	while memories.size() > MAX_CANON_RECORDS:
		memories.pop_front()
	_data["canon_memories"] = memories
	return save_to_disk()


func get_memories() -> Array:
	return (_data.get("canon_memories", []) as Array).duplicate(true)


func get_canon_titles() -> Array[String]:
	var result: Array[String] = []
	for memory_value in _data.get("canon_memories", []):
		result.append(str((memory_value as Dictionary).get("title", "")))
	return result


func claim_recall(
	approved_viewer_ids: Array,
	max_callbacks := 2,
	max_recalls := DEFAULT_MAX_RECALLS,
	cooldown_sessions := DEFAULT_COOLDOWN_SESSIONS
) -> Dictionary:
	var memories: Array = _data.get("canon_memories", [])
	var chosen_index := -1
	for index in range(memories.size()):
		var memory: Dictionary = memories[index]
		if int(memory.get("created_session_index", 0)) >= current_session_index():
			continue
		var times_recalled := int(memory.get("times_recalled", 0))
		if times_recalled >= max_recalls:
			continue
		if times_recalled > 0:
			var since_last := current_session_index() - int(memory.get("last_recalled_session_index", -999))
			if since_last <= cooldown_sessions:
				continue
		if _eligible_callbacks(memory, approved_viewer_ids).is_empty():
			continue
		if chosen_index < 0 or _recall_better(memory, memories[chosen_index]):
			chosen_index = index
	if chosen_index < 0:
		return {}

	var chosen: Dictionary = memories[chosen_index]
	var eligible := _eligible_callbacks(chosen, approved_viewer_ids)
	var selected_callbacks: Array = []
	var offset := int(chosen.get("times_recalled", 0)) % eligible.size()
	for step in range(mini(clampi(max_callbacks, 1, 2), eligible.size())):
		selected_callbacks.append((eligible[(offset + step) % eligible.size()] as Dictionary).duplicate(true))
	chosen["times_recalled"] = int(chosen.get("times_recalled", 0)) + 1
	chosen["last_recalled_session_index"] = current_session_index()
	memories[chosen_index] = chosen
	_data["canon_memories"] = memories
	save_to_disk()
	return {
		"canon_id": chosen["canon_id"],
		"title": chosen["title"],
		"summary": chosen["summary"],
		"tone": chosen["tone"],
		"viewer_callbacks": selected_callbacks,
		"times_recalled": chosen["times_recalled"],
	}


func reset_in_memory() -> void:
	_data = _empty_data()


func _record_from_approved_canon(canon_event: Dictionary, created_session_id: String) -> Dictionary:
	for key in ["canon_id", "title", "summary", "tone", "importance", "source_event_ids", "viewer_callbacks"]:
		if not canon_event.has(key):
			return {}
	var callbacks: Array = []
	if not canon_event["viewer_callbacks"] is Array:
		return {}
	for callback_value in canon_event["viewer_callbacks"]:
		if callback_value is Dictionary:
			var callback: Dictionary = callback_value
			callbacks.append({
				"viewer_id": str(callback.get("viewer_id", "")).substr(0, 64),
				"stance": str(callback.get("stance", "")).substr(0, 24),
				"callback_line": str(callback.get("callback_line", "")).substr(0, 140),
			})
		if callbacks.size() >= 3:
			break
	if callbacks.is_empty():
		return {}
	var source_ids: Array[String] = []
	if canon_event["source_event_ids"] is Array:
		for source_id in canon_event["source_event_ids"]:
			source_ids.append(str(source_id).substr(0, 80))
			if source_ids.size() >= 12:
				break
	return {
		"canon_id": str(canon_event["canon_id"]).substr(0, 80),
		"title": str(canon_event["title"]).substr(0, 72),
		"summary": str(canon_event["summary"]).substr(0, 280),
		"tone": str(canon_event["tone"]),
		"importance": clampf(float(canon_event["importance"]), 0.0, 1.0),
		"source_event_ids": source_ids,
		"created_session_id": created_session_id.substr(0, 80),
		"created_session_index": current_session_index(),
		"viewer_callbacks": callbacks,
		"times_recalled": 0,
		"last_recalled_session_index": -999,
	}


func _sanitize_saved_record(value: Variant) -> Dictionary:
	if not value is Dictionary:
		return {}
	var source: Dictionary = value
	var rebuilt := _record_from_approved_canon(source, str(source.get("created_session_id", "")))
	if rebuilt.is_empty():
		return {}
	rebuilt["created_session_index"] = maxi(0, int(source.get("created_session_index", 0)))
	rebuilt["times_recalled"] = clampi(int(source.get("times_recalled", 0)), 0, DEFAULT_MAX_RECALLS)
	rebuilt["last_recalled_session_index"] = int(source.get("last_recalled_session_index", -999))
	return rebuilt


func _eligible_callbacks(memory: Dictionary, approved_viewer_ids: Array) -> Array:
	var result: Array = []
	for callback_value in memory.get("viewer_callbacks", []):
		var callback: Dictionary = callback_value
		if str(callback.get("viewer_id", "")) in approved_viewer_ids:
			result.append(callback)
	return result


func _recall_better(candidate: Dictionary, current: Dictionary) -> bool:
	var candidate_recalled := int(candidate.get("times_recalled", 0))
	var current_recalled := int(current.get("times_recalled", 0))
	if candidate_recalled != current_recalled:
		return candidate_recalled < current_recalled
	if not is_equal_approx(float(candidate.get("importance", 0.0)), float(current.get("importance", 0.0))):
		return float(candidate.get("importance", 0.0)) > float(current.get("importance", 0.0))
	return int(candidate.get("created_session_index", 0)) < int(current.get("created_session_index", 0))


func _normalize_title(value: String) -> String:
	var regex := RegEx.new()
	regex.compile("[^a-z0-9]+")
	return regex.sub(value.to_lower(), "", true)


func _empty_data() -> Dictionary:
	return {"version": SAVE_VERSION, "session_counter": 0, "canon_memories": []}

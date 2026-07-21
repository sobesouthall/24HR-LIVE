class_name AudienceCanonValidator
extends RefCounted

const STATUSES := ["created", "no_meaningful_canon"]
const TONES := ["comedic", "warm", "tense", "embarrassing", "mysterious", "triumphant"]
const STANCES := ["amused", "supportive", "concerned", "skeptical", "excited"]

const TITLE_MAX := 72
const SUMMARY_MAX := 280
const CALLBACK_MAX := 140
const EPISODE_TITLE_MAX := 72
const RECAP_MAX := 220
const UNRESOLVED_MAX := 180

const GROUNDED_CONCEPTS := [
	["fridge", "refrigerator"],
	["door", "entryway", "foyer", "hall"],
	["couch", "sofa", "lounge"],
	["stove", "hob", "kitchen", "kitchenette"],
	["sink"],
	["computer", "monitor"],
	["camera", "framing"],
	["mirror", "vanity"],
	["neon", "live sign"],
	["clue", "clue board"],
	["microphone", "karaoke mic"],
	["phone"],
	["ring light"],
	["surfboard"],
]


func validate_response(
	candidate: Variant,
	supplied_event_ids: Array,
	supplied_viewer_ids: Array,
	existing_canon_titles: Array,
	content_settings: Dictionary,
	supplied_events: Array = []
) -> Dictionary:
	var errors: Array[String] = []
	if not candidate is Dictionary:
		return _result(false, {}, ["response_not_object"])
	var source: Dictionary = candidate
	var status := str(source.get("status", ""))
	if status not in STATUSES:
		errors.append("invalid_status")

	var recap_result := _validate_recap(source.get("stream_recap"), errors)
	var canon_value: Variant = {}
	if status == "created":
		canon_value = _validate_canon_event(
			source.get("canon_event"), supplied_event_ids, supplied_viewer_ids,
			existing_canon_titles, errors
		)
	elif status == "no_meaningful_canon":
		canon_value = _validate_empty_canon_event(source.get("canon_event"), errors)

	var sanitized := {
		"status": status,
		"canon_event": canon_value,
		"stream_recap": recap_result,
	}
	if _violates_content_settings(sanitized, content_settings):
		errors.append("content_setting_violation")
	if not supplied_events.is_empty() and _has_ungrounded_known_concept(sanitized, supplied_events):
		errors.append("ungrounded_known_concept")
	return _result(errors.is_empty(), sanitized if errors.is_empty() else {}, errors)


func _validate_empty_canon_event(value: Variant, errors: Array[String]) -> Dictionary:
	if not value is Dictionary:
		errors.append("canon_event_not_object")
		return {}
	var source: Dictionary = value
	var expected_keys := [
		"canon_id", "title", "summary", "tone", "importance",
		"source_event_ids", "tags", "viewer_callbacks"
	]
	for key in expected_keys:
		if not source.has(key):
			errors.append("missing_" + key)
	if str(source.get("canon_id", "")) != "" or str(source.get("title", "")) != "" or str(source.get("summary", "")) != "":
		errors.append("no_meaningful_canon_text_not_empty")
	var tone := str(source.get("tone", ""))
	if tone not in TONES:
		errors.append("invalid_tone")
	var importance_value: Variant = source.get("importance")
	if typeof(importance_value) not in [TYPE_INT, TYPE_FLOAT] or float(importance_value) != 0.0:
		errors.append("no_meaningful_canon_importance_not_zero")
	for array_key in ["source_event_ids", "tags", "viewer_callbacks"]:
		var array_value: Variant = source.get(array_key)
		if not array_value is Array or not (array_value as Array).is_empty():
			errors.append("no_meaningful_canon_" + array_key + "_not_empty")
	return {
		"canon_id": "",
		"title": "",
		"summary": "",
		"tone": tone,
		"importance": 0.0,
		"source_event_ids": [],
		"tags": [],
		"viewer_callbacks": [],
	}


func _validate_canon_event(
	value: Variant,
	supplied_event_ids: Array,
	supplied_viewer_ids: Array,
	existing_titles: Array,
	errors: Array[String]
) -> Variant:
	if not value is Dictionary:
		errors.append("canon_event_not_object")
		return null
	var source: Dictionary = value
	var canon_id := _required_text(source, "canon_id", 80, errors)
	var title := _required_text(source, "title", TITLE_MAX, errors)
	var summary := _required_text(source, "summary", SUMMARY_MAX, errors)
	var tone := str(source.get("tone", ""))
	if tone not in TONES:
		errors.append("invalid_tone")

	var importance_value: Variant = source.get("importance")
	var importance := -1.0
	if typeof(importance_value) in [TYPE_INT, TYPE_FLOAT]:
		importance = float(importance_value)
	if importance < 0.0 or importance > 1.0:
		errors.append("importance_out_of_range")

	var source_ids := _validated_id_array(
		source.get("source_event_ids"), supplied_event_ids, 8,
		"source_event_ids", errors
	)
	if source_ids.is_empty():
		errors.append("source_event_ids_empty")

	var tags := _validated_tags(source.get("tags"), errors)
	var callbacks := _validated_callbacks(source.get("viewer_callbacks"), supplied_viewer_ids, errors)
	if callbacks.is_empty():
		errors.append("viewer_callbacks_empty")
	if _duplicates_existing_title(title, existing_titles):
		errors.append("duplicate_canon")

	return {
		"canon_id": canon_id,
		"title": title,
		"summary": summary,
		"tone": tone,
		"importance": importance,
		"source_event_ids": source_ids,
		"tags": tags,
		"viewer_callbacks": callbacks,
	}


func _validate_recap(value: Variant, errors: Array[String]) -> Dictionary:
	if not value is Dictionary:
		errors.append("stream_recap_not_object")
		return {}
	var source: Dictionary = value
	var episode_title := _required_text(source, "episode_title", EPISODE_TITLE_MAX, errors)
	var recap := _required_text(source, "one_sentence_recap", RECAP_MAX, errors)
	if not _is_one_sentence(recap):
		errors.append("recap_not_one_sentence")
	var unresolved: Variant = source.get("unresolved_thread")
	if unresolved != null:
		if not unresolved is String:
			errors.append("unresolved_thread_invalid")
			unresolved = null
		else:
			unresolved = (unresolved as String).strip_edges()
			if (unresolved as String).length() > UNRESOLVED_MAX:
				errors.append("unresolved_thread_too_long")
	return {
		"episode_title": episode_title,
		"one_sentence_recap": recap,
		"unresolved_thread": unresolved,
	}


func _validated_callbacks(value: Variant, supplied_ids: Array, errors: Array[String]) -> Array:
	var result: Array = []
	if not value is Array:
		errors.append("viewer_callbacks_not_array")
		return result
	var values: Array = value
	if values.size() > 3:
		errors.append("too_many_viewer_callbacks")
	var seen := {}
	for callback_value in values.slice(0, 3):
		if not callback_value is Dictionary:
			errors.append("viewer_callback_not_object")
			continue
		var callback: Dictionary = callback_value
		var viewer_id := str(callback.get("viewer_id", ""))
		if viewer_id not in supplied_ids:
			errors.append("unknown_viewer_id")
		if seen.has(viewer_id):
			errors.append("duplicate_viewer_callback")
		seen[viewer_id] = true
		var stance := str(callback.get("stance", ""))
		if stance not in STANCES:
			errors.append("invalid_callback_stance")
		var line := _required_text(callback, "callback_line", CALLBACK_MAX, errors)
		if not _is_one_sentence(line):
			errors.append("callback_not_one_sentence")
		result.append({"viewer_id": viewer_id, "stance": stance, "callback_line": line})
	return result


func _validated_id_array(
	value: Variant,
	allow_list: Array,
	max_count: int,
	field_name: String,
	errors: Array[String]
) -> Array[String]:
	var result: Array[String] = []
	if not value is Array:
		errors.append(field_name + "_not_array")
		return result
	var values: Array = value
	if values.size() > max_count:
		errors.append(field_name + "_too_many")
	for id_value in values.slice(0, max_count):
		var item := str(id_value)
		if item not in allow_list:
			errors.append("unknown_" + field_name.trim_suffix("s"))
		elif item not in result:
			result.append(item)
	return result


func _validated_tags(value: Variant, errors: Array[String]) -> Array[String]:
	var result: Array[String] = []
	if not value is Array:
		errors.append("tags_not_array")
		return result
	var values: Array = value
	if values.size() > 8:
		errors.append("too_many_tags")
	for tag_value in values.slice(0, 8):
		var tag := str(tag_value).strip_edges().to_lower()
		if tag.is_empty() or tag.length() > 32 or "\n" in tag or "\r" in tag:
			errors.append("invalid_tag")
		elif tag not in result:
			result.append(tag)
	return result


func _required_text(source: Dictionary, key: String, max_length: int, errors: Array[String]) -> String:
	if not source.has(key) or not source[key] is String:
		errors.append("missing_or_invalid_" + key)
		return ""
	var text := (source[key] as String).strip_edges()
	if text.is_empty():
		errors.append("empty_" + key)
	if text.length() > max_length:
		errors.append(key + "_too_long")
	if "\n" in text or "\r" in text:
		errors.append(key + "_contains_newline")
	return text


func _is_one_sentence(text: String) -> bool:
	if text.is_empty() or "\n" in text or "\r" in text:
		return false
	var terminal_groups := 0
	var inside_terminal := false
	for index in range(text.length()):
		var character := text.substr(index, 1)
		var terminal := character in [".", "!", "?"]
		if terminal and not inside_terminal:
			terminal_groups += 1
		inside_terminal = terminal
	return terminal_groups <= 1


func _duplicates_existing_title(title: String, existing_titles: Array) -> bool:
	var normalized := _normalize(title)
	var title_tokens := _token_set(normalized)
	for existing_value in existing_titles:
		var existing := _normalize(str(existing_value))
		if existing == normalized and not normalized.is_empty():
			return true
		var existing_tokens := _token_set(existing)
		var union_count := 0
		var intersection_count := 0
		var union := title_tokens.duplicate()
		for token in existing_tokens:
			union[token] = true
		for token in title_tokens:
			if existing_tokens.has(token):
				intersection_count += 1
		union_count = union.size()
		if union_count > 0 and float(intersection_count) / float(union_count) >= 0.75:
			return true
	return false


func _violates_content_settings(value: Dictionary, settings: Dictionary) -> bool:
	var serialized := JSON.stringify(value).to_lower()
	var normalized := " " + _normalize(serialized) + " "
	if not bool(settings.get("profanity", false)) and _contains_any(normalized, [
		"fuck", "shit", "bitch", "asshole", "bastard"
	]):
		return true
	if not bool(settings.get("flirting", false)) and _contains_any(normalized, [
		"sexy", "date me", "kiss me", "flirt", "hook up"
	]):
		return true
	if str(settings.get("horror", "off")) == "off" and _contains_any(normalized, [
		"gore", "corpse", "dismember", "blood soaked", "murder"
	]):
		return true
	if str(settings.get("conflict_level", "low")) in ["off", "low"] and _contains_any(normalized, [
		"idiot", "loser", "hate you", "shut up", "attack them", "fight them"
	]):
		return true
	return false


func _contains_any(normalized: String, terms: Array) -> bool:
	for term_value in terms:
		var term := str(term_value)
		if (" " + term + " ") in normalized:
			return true
	return false


func _has_ungrounded_known_concept(value: Dictionary, supplied_events: Array) -> bool:
	if str(value.get("status", "")) != "created":
		return false
	var canon: Dictionary = value.get("canon_event", {})
	var source_ids: Array = canon.get("source_event_ids", [])
	var source_events: Array = []
	for event_value in supplied_events:
		if event_value is Dictionary and str((event_value as Dictionary).get("event_id", "")) in source_ids:
			source_events.append(event_value)
	var callback_text := ""
	for callback_value in canon.get("viewer_callbacks", []):
		if callback_value is Dictionary:
			callback_text += " " + str((callback_value as Dictionary).get("callback_line", ""))
	var canon_text := _grounding_normalize("%s %s %s %s" % [
		canon.get("title", ""), canon.get("summary", ""), " ".join(canon.get("tags", [])), callback_text
	])
	var recap: Dictionary = value.get("stream_recap", {})
	var recap_text := _grounding_normalize("%s %s %s" % [
		recap.get("episode_title", ""), recap.get("one_sentence_recap", ""), recap.get("unresolved_thread", "")
	])
	var source_evidence := _grounding_events_text(source_events)
	var session_evidence := _grounding_events_text(supplied_events)
	for aliases_value in GROUNDED_CONCEPTS:
		var aliases: Array = aliases_value
		if _mentions_grounding_concept(canon_text, aliases) and not _mentions_grounding_concept(source_evidence, aliases):
			return true
		if _mentions_grounding_concept(recap_text, aliases) and not _mentions_grounding_concept(session_evidence, aliases):
			return true
	return false


func _grounding_events_text(events: Array) -> String:
	var text := ""
	for event_value in events:
		if not event_value is Dictionary:
			continue
		var event: Dictionary = event_value
		text += " %s %s %s %s %s %s" % [
			event.get("event_type", ""), event.get("room_id", ""), event.get("object_id", ""),
			event.get("action", ""), event.get("result", ""), " ".join(event.get("tags", []))
		]
	return _grounding_normalize(text)


func _grounding_normalize(value: String) -> String:
	return " " + _normalize(value) + " "


func _mentions_grounding_concept(text: String, aliases: Array) -> bool:
	for alias_value in aliases:
		if (" " + str(alias_value) + " ") in text:
			return true
	return false


func _normalize(value: String) -> String:
	var text := value.to_lower()
	var regex := RegEx.new()
	regex.compile("[^a-z0-9]+")
	text = regex.sub(text, " ", true).strip_edges()
	while text.contains("  "):
		text = text.replace("  ", " ")
	return text


func _token_set(value: String) -> Dictionary:
	var result := {}
	for token in value.split(" ", false):
		if token.length() >= 2:
			result[token] = true
	return result


func _result(valid: bool, value: Dictionary, errors: Array) -> Dictionary:
	return {"valid": valid, "value": value, "errors": errors.duplicate()}

class_name AudienceCanonFallback
extends RefCounted


func generate(
	session_id: String,
	session_context: Dictionary,
	events: Array,
	viewer_personas: Array,
	existing_canon_titles: Array
) -> Dictionary:
	var selection := _select_meaningful(events)
	if selection.is_empty():
		return _no_meaningful(session_context)

	var selected_events: Array = selection["events"]
	var primary: Dictionary = selection["primary"]
	var description := _describe(primary, selected_events)
	var title := str(description["title"])
	if _title_exists(title, existing_canon_titles):
		return _no_meaningful(session_context)

	var source_ids: Array[String] = []
	for event_value in selected_events:
		var event: Dictionary = event_value
		var event_id := str(event.get("event_id", ""))
		if not event_id.is_empty() and event_id not in source_ids:
			source_ids.append(event_id)
		if source_ids.size() >= 6:
			break

	var callbacks: Array = []
	for persona_value in viewer_personas:
		if not persona_value is Dictionary:
			continue
		var persona: Dictionary = persona_value
		var viewer_id := str(persona.get("viewer_id", ""))
		if viewer_id.is_empty():
			continue
		var line := "%s is going straight into the chat archives." % title
		if callbacks.size() == 1:
			line = "I knew %s would become stream lore." % title
		callbacks.append({
			"viewer_id": viewer_id,
			"stance": "amused" if str(description["tone"]) == "comedic" else "supportive",
			"callback_line": _limit(line, 140),
		})
		if callbacks.size() >= 2:
			break

	var canon_id := "canon_%s_%s" % [
		_safe_id(session_id, 36), _safe_id(str(primary.get("event_id", "moment")), 24)
	]
	return {
		"status": "created",
		"canon_event": {
			"canon_id": _limit(canon_id, 80),
			"title": _limit(title, 72),
			"summary": _limit(str(description["summary"]), 280),
			"tone": description["tone"],
			"importance": clampf(float(description["importance"]), 0.0, 1.0),
			"source_event_ids": source_ids,
			"tags": description["tags"],
			"viewer_callbacks": callbacks,
		},
		"stream_recap": {
			"episode_title": _limit("LIVE: " + title, 72),
			"one_sentence_recap": _limit("%s became the moment chat is most likely to remember." % title, 220),
			"unresolved_thread": null,
		},
	}


func _select_meaningful(events: Array) -> Dictionary:
	var candidates: Array = []
	var object_groups := {}
	for event_value in events:
		if not event_value is Dictionary:
			continue
		var event: Dictionary = event_value
		var event_type := str(event.get("event_type", ""))
		if event_type in ["stream_started", "stream_ended", "room_entered"]:
			continue
		candidates.append(event)
		if event_type in ["object_interacted", "interaction_repeated", "unusual_repeated_behavior"]:
			var object_id := str(event.get("object_id", ""))
			if not object_id.is_empty():
				if not object_groups.has(object_id):
					object_groups[object_id] = []
				(object_groups[object_id] as Array).append(event)

	var best_group: Array = []
	for object_id in object_groups:
		var group: Array = object_groups[object_id]
		var repetitions := 0
		for event_value in group:
			repetitions = maxi(repetitions, int((event_value as Dictionary).get("repetition_count", 1)))
		if group.size() >= 2 or repetitions >= 2:
			if group.size() > best_group.size():
				best_group = group
	if not best_group.is_empty():
		return {"primary": best_group.back(), "events": best_group}

	if candidates.is_empty():
		return {}
	var primary: Dictionary = candidates[0]
	var best_importance := float(primary.get("importance_hint", 0.0))
	for event_value in candidates:
		var event: Dictionary = event_value
		var importance := float(event.get("importance_hint", 0.0))
		if importance >= best_importance:
			primary = event
			best_importance = importance
	if best_importance < 0.35:
		return {}
	return {"primary": primary, "events": [primary]}


func _describe(primary: Dictionary, selected_events: Array) -> Dictionary:
	var event_type := str(primary.get("event_type", ""))
	var object_name := _friendly(str(primary.get("object_id", "stream")))
	var action := _friendly(str(primary.get("action", "visited")))
	var result := _friendly(str(primary.get("result", "")))
	var importance := maxf(0.45, float(primary.get("importance_hint", 0.5)))
	var repetition_count := maxi(selected_events.size(), int(primary.get("repetition_count", 1)))
	if repetition_count >= 2 and not str(primary.get("object_id", "")).is_empty():
		return {
			"title": "The %s Loop" % object_name.capitalize(),
			"summary": "The stream returned to the %s %d times, turning the repeated %s into a running bit." % [object_name, repetition_count, action],
			"tone": "comedic",
			"importance": maxf(importance, minf(0.85, 0.55 + repetition_count * 0.05)),
			"tags": ["repeated_behavior", _safe_id(str(primary.get("object_id", "object")), 32)],
		}
	match event_type:
		"major_minigame_result":
			return {
				"title": "%s Result" % object_name.capitalize(),
				"summary": "The %s mini-game ended with %s." % [object_name, result if not result.is_empty() else "a recorded result"],
				"tone": "triumphant" if result in ["perfect", "success", "won"] else "embarrassing",
				"importance": maxf(importance, 0.68),
				"tags": ["minigame", _safe_id(str(primary.get("object_id", "challenge")), 32)],
			}
		"stamina_critical":
			return {"title": "The Stamina Cliff", "summary": "Stamina reached the verified critical threshold during the stream.", "tone": "tense", "importance": maxf(importance, 0.7), "tags": ["low_stamina"]}
		"hype_high":
			return {"title": "Peak Chat Energy", "summary": "Hype reached the verified high threshold during the stream.", "tone": "triumphant", "importance": maxf(importance, 0.68), "tags": ["high_hype"]}
		"controversy_high":
			return {"title": "The Chat Temperature Spike", "summary": "Controversy reached the verified high threshold during the stream.", "tone": "tense", "importance": maxf(importance, 0.72), "tags": ["high_controversy"]}
		"hidden_object_discovered":
			return {"title": "The %s Discovery" % object_name.capitalize(), "summary": "The player discovered the verified hidden %s." % object_name, "tone": "mysterious", "importance": maxf(importance, 0.74), "tags": ["discovery"]}
		"moderator_choice_made", "challenge_accepted", "challenge_refused", "player_selected_calm", "player_selected_chaos":
			return {"title": "%s Decision" % action.capitalize(), "summary": "The player selected %s during a verified stream decision." % action, "tone": "warm" if event_type in ["challenge_refused", "player_selected_calm"] else "comedic", "importance": maxf(importance, 0.58), "tags": [event_type]}
		_:
			return {"title": "The %s Moment" % object_name.capitalize(), "summary": "The player %s the %s during the verified stream session." % [action, object_name], "tone": "warm", "importance": importance, "tags": [event_type]}


func _no_meaningful(_session_context: Dictionary) -> Dictionary:
	return {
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
			"episode_title": "Quiet Hours",
			"one_sentence_recap": "The stream ended without a standout audience-canon moment.",
			"unresolved_thread": null,
		},
	}


func _title_exists(title: String, existing_titles: Array) -> bool:
	var normalized := _friendly(title).to_lower()
	for existing in existing_titles:
		if _friendly(str(existing)).to_lower() == normalized:
			return true
	return false


func _friendly(value: String) -> String:
	return value.replace("_", " ").replace("-", " ").strip_edges()


func _safe_id(value: String, max_length: int) -> String:
	var regex := RegEx.new()
	regex.compile("[^a-zA-Z0-9_-]+")
	var safe := regex.sub(value, "_", true).to_lower().strip_edges()
	return _limit(safe.trim_prefix("_").trim_suffix("_"), max_length)


func _limit(value: String, max_length: int) -> String:
	return value.substr(0, mini(max_length, value.length())).strip_edges()

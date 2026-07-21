extends SceneTree

const RECAP_PANEL_SCRIPT := preload("res://scripts/audience_canon/audience_canon_recap_panel.gd")

const VALID_RESULT := {
	"status": "created",
	"canon_event": {
		"canon_id": "canon_fridge_standoff_001",
		"title": "The Fridge Standoff",
		"summary": "The player checked the refrigerator repeatedly but never took a snack.",
		"tone": "comedic",
		"importance": 0.74,
		"source_event_ids": ["event_14", "event_21", "event_32"],
		"tags": ["repeated_behavior", "late_night"],
		"viewer_callbacks": [
			{
				"viewer_id": "moonmilk",
				"stance": "amused",
				"callback_line": "Please don't start another Fridge Standoff tonight."
			},
			{
				"viewer_id": "cliphunter",
				"stance": "excited",
				"callback_line": "Fridge Standoff II incoming?"
			}
		]
	},
	"stream_recap": {
		"episode_title": "The Snack That Never Was",
		"one_sentence_recap": "A late-night snack check became chat's favorite unresolved standoff.",
		"unresolved_thread": "Will the player finally take a snack?"
	}
}

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var panel = RECAP_PANEL_SCRIPT.new()
	root.add_child(panel)
	await process_frame
	await process_frame

	_check(not panel.visible, "Recap panel must initialize hidden.")
	_check(panel.name == "AudienceCanonRecapOverlay", "Recap overlay has no stable node name.")
	_check(panel.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Recap overlay blocks unrelated UI input.")
	_check(panel.get_node_or_null("AudienceCanonRecapPanel") is PanelContainer, "Compact recap surface is missing.")
	_check(panel.get_node_or_null("AudienceCanonRecapPanel/RecapContent/EpisodeTitleLabel") is Label, "Episode title label is missing.")
	_check(panel.get_node_or_null("AudienceCanonRecapPanel/RecapContent/OneSentenceRecapLabel") is Label, "One-sentence recap label is missing.")
	_check(panel.find_child("NewCanonTitleLabel", true, false) is Label, "New canon label is missing.")
	_check(panel.find_child("RememberingViewersLabel", true, false) is Label, "Remembering viewers label is missing.")
	_check(panel.find_child("AudienceCanonRestartButton", true, false) is Button, "Visible restart action is missing.")

	panel.show_loading()
	await process_frame
	_check(panel.visible, "Loading state does not show the recap panel.")
	_check(str(panel.get_meta("presentation_state", "")) == "loading", "Loading state metadata is incorrect.")
	_check(panel.status_label.text.contains("ANALYZING VERIFIED EVENTS"), "Loading state is not explicit.")
	_check(not panel.remembering_viewers_label.text.is_empty(), "Loading state collapses the viewer row.")

	panel.show_result(VALID_RESULT, "validated_mock")
	await process_frame
	_check(str(panel.get_meta("presentation_state", "")) == "created", "Created result state is incorrect.")
	_check(panel.episode_title_label.text == "The Snack That Never Was", "Episode title was not presented exactly.")
	_check(panel.recap_label.text == "A late-night snack check became chat's favorite unresolved standoff.", "Recap was not presented exactly.")
	_check(panel.canon_title_label.text == "The Fridge Standoff", "Canon title was not presented exactly.")
	_check(panel.remembering_viewers_label.text.contains("@moonmilk"), "First approved viewer is missing.")
	_check(panel.remembering_viewers_label.text.contains("@cliphunter"), "Second approved viewer is missing.")
	_check(panel.status_label.text.contains("VALIDATED DEMO"), "Mock-source result is not identified safely.")
	_check(_only_restart_intercepts_mouse(panel), "A recap child other than restart intercepts mouse input.")

	var no_canon := VALID_RESULT.duplicate(true)
	no_canon.status = "no_meaningful_canon"
	no_canon.canon_event = {}
	panel.show_result(no_canon, "validated")
	await process_frame
	_check(str(panel.get_meta("presentation_state", "")) == "no_meaningful_canon", "No-canon state is incorrect.")
	_check(panel.canon_title_label.text == "No new audience canon tonight.", "No-canon copy is ambiguous.")
	_check(panel.remembering_viewers_label.text == "No callback scheduled.", "No-canon callback copy is ambiguous.")

	panel.show_result({"status": "created", "stream_recap": {"episode_title": "partial model text"}}, "validated")
	await process_frame
	_check(str(panel.get_meta("presentation_state", "")) == "fallback", "Malformed result did not enter the safe fallback.")
	_check("partial model text" not in panel.episode_title_label.text, "Partial model output leaked into fallback UI.")
	_check(panel.fallback_note_label.visible, "Fallback safety explanation is hidden.")
	_check(panel.status_label.text.contains("SAFE FALLBACK"), "Fallback state is not clearly identified.")

	var long_result := VALID_RESULT.duplicate(true)
	long_result.stream_recap.episode_title = ("A title with a forced newline\n" + "x".repeat(120))
	long_result.stream_recap.one_sentence_recap = "A\nrecap\twith\rcontrol spacing."
	panel.show_result(long_result, "validated")
	await process_frame
	_check(not panel.episode_title_label.text.contains("\n"), "Episode title retained a forced newline.")
	_check(panel.episode_title_label.text.length() <= 80, "Episode title exceeds the presentation bound.")
	_check(not panel.recap_label.text.contains("\n"), "Recap retained a forced newline.")

	panel.hide_panel()
	_check(not panel.visible, "hide_panel() did not hide the overlay.")
	_check(str(panel.get_meta("presentation_state", "")) == "hidden", "Hidden state metadata is incorrect.")

	panel.queue_free()
	await process_frame
	if failures.is_empty():
		print("AUDIENCE_CANON_RECAP_PANEL_ACCEPTANCE PASS")
		quit(0)
	else:
		for failure in failures:
			push_error("AUDIENCE_CANON_RECAP_PANEL_ACCEPTANCE FAIL: " + failure)
		quit(1)


func _only_restart_intercepts_mouse(node: Node) -> bool:
	if node is Control:
		var control := node as Control
		if control.name == "AudienceCanonRestartButton":
			if control.mouse_filter != Control.MOUSE_FILTER_STOP:
				return false
		elif control.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			return false
	for child in node.get_children():
		if not _only_restart_intercepts_mouse(child):
			return false
	return true


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

class_name AudienceCanonRecapPanel
extends Control

signal restart_requested

## Compact, non-blocking recap presentation for the Audience Canon Engine.
##
## This control deliberately owns presentation only. It never performs a network
## request, writes save data, changes gameplay state, or trusts model output. The
## caller supplies an already validated result (or a scripted fallback) and may
## keep the existing restart/continue controls usable while this panel is shown.

const MIDNIGHT_NAVY := Color("#0b1320")
const DEEP_NAVY := Color("#071019")
const OCEAN_TEAL := Color("#008b8b")
const NEON_CYAN := Color("#00f5ff")
const SEAFOAM_GREEN := Color("#7ee9d7")
const SOFT_AQUA := Color("#b3f2e6")
const WARM_CREAM := Color("#f4efe6")
const DRIFTWOOD_TAUPE := Color("#8b7b6b")
const WARM_AMBER := Color("#ffb66f")

const FONT_UI := preload("res://assets/ui/fonts/InterVariable.ttf")
const MAX_EPISODE_TITLE := 80
const MAX_RECAP := 240
const MAX_CANON_TITLE := 80
const MAX_VIEWER_LINE := 150

var surface: PanelContainer
var status_label: Label
var episode_title_label: Label
var recap_label: Label
var canon_title_label: Label
var remembering_viewers_label: Label
var fallback_note_label: Label
var restart_button: Button
var _built := false


func _init() -> void:
	name = "AudienceCanonRecapOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 200
	hide()


func _ready() -> void:
	_ensure_built()


func show_loading() -> void:
	_ensure_built()
	set_meta("presentation_state", "loading")
	set_meta("result_source", "pending")
	status_label.text = "AUDIENCE CANON  •  ANALYZING VERIFIED EVENTS"
	status_label.add_theme_color_override("font_color", NEON_CYAN)
	episode_title_label.text = "Compiling tonight's lore…"
	recap_label.text = "The stream is over. You can continue while the recap is prepared."
	canon_title_label.text = "Waiting for a fully validated result."
	remembering_viewers_label.text = "No callback is selected until validation passes."
	fallback_note_label.hide()
	show()


func show_result(result: Dictionary, source: String = "validated") -> void:
	_ensure_built()
	var status := str(result.get("status", ""))
	var stream_recap_value = result.get("stream_recap", {})
	if status not in ["created", "no_meaningful_canon"] or not stream_recap_value is Dictionary:
		show_fallback()
		return

	var stream_recap: Dictionary = stream_recap_value
	var episode_title := _bounded_text(stream_recap.get("episode_title", ""), MAX_EPISODE_TITLE)
	var recap := _bounded_text(stream_recap.get("one_sentence_recap", ""), MAX_RECAP)
	if episode_title.is_empty() or recap.is_empty():
		show_fallback()
		return

	set_meta("presentation_state", status)
	set_meta("result_source", _bounded_text(source, 32))
	status_label.text = _source_heading(source)
	status_label.add_theme_color_override("font_color", SEAFOAM_GREEN)
	episode_title_label.text = episode_title
	recap_label.text = recap
	fallback_note_label.hide()

	if status == "created":
		var canon_value = result.get("canon_event", {})
		if not canon_value is Dictionary:
			show_fallback()
			return
		var canon_event: Dictionary = canon_value
		var canon_title := _bounded_text(canon_event.get("title", ""), MAX_CANON_TITLE)
		if canon_title.is_empty():
			show_fallback()
			return
		canon_title_label.text = canon_title
		remembering_viewers_label.text = _viewer_line(canon_event.get("viewer_callbacks", []))
	else:
		canon_title_label.text = "No new audience canon tonight."
		remembering_viewers_label.text = "No callback scheduled."
	show()


func show_fallback(fallback_result: Dictionary = {}) -> void:
	_ensure_built()
	var episode_title := "One More Night Online"
	var recap := "The stream ended with chat intact and the apartment still standing."
	var stream_recap_value = fallback_result.get("stream_recap", {})
	if stream_recap_value is Dictionary:
		var stream_recap: Dictionary = stream_recap_value
		var supplied_title := _bounded_text(stream_recap.get("episode_title", ""), MAX_EPISODE_TITLE)
		var supplied_recap := _bounded_text(stream_recap.get("one_sentence_recap", ""), MAX_RECAP)
		if not supplied_title.is_empty():
			episode_title = supplied_title
		if not supplied_recap.is_empty():
			recap = supplied_recap

	set_meta("presentation_state", "fallback")
	set_meta("result_source", "scripted_fallback")
	status_label.text = "SCRIPTED RECAP  •  SAFE FALLBACK"
	status_label.add_theme_color_override("font_color", WARM_AMBER)
	episode_title_label.text = episode_title
	recap_label.text = recap
	canon_title_label.text = "No new audience canon saved."
	remembering_viewers_label.text = "No callback scheduled."
	fallback_note_label.text = "The stream remains playable; no partial or unvalidated response was shown."
	fallback_note_label.show()
	show()


func show_error_safe() -> void:
	show_fallback()


func hide_panel() -> void:
	set_meta("presentation_state", "hidden")
	hide()


func _ensure_built() -> void:
	if _built:
		return
	_built = true

	var veil := ColorRect.new()
	veil.name = "AudienceCanonVeil"
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.008, 0.024, 0.035, 0.58)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

	surface = PanelContainer.new()
	surface.name = "AudienceCanonRecapPanel"
	surface.anchor_left = 0.5
	surface.anchor_top = 0.5
	surface.anchor_right = 0.5
	surface.anchor_bottom = 0.5
	surface.offset_left = -370.0
	surface.offset_top = -225.0
	surface.offset_right = 370.0
	surface.offset_bottom = 225.0
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface.add_theme_stylebox_override("panel", _panel_style())
	add_child(surface)

	var content := VBoxContainer.new()
	content.name = "RecapContent"
	content.add_theme_constant_override("separation", 11)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface.add_child(content)

	var header := HBoxContainer.new()
	header.name = "RecapHeader"
	header.add_theme_constant_override("separation", 8)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(header)

	var live_dot := Label.new()
	live_dot.name = "CanonStatusDot"
	live_dot.text = "●"
	live_dot.add_theme_font_override("font", FONT_UI)
	live_dot.add_theme_font_size_override("font_size", 11)
	live_dot.add_theme_color_override("font_color", NEON_CYAN)
	live_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(live_dot)

	status_label = Label.new()
	status_label.name = "CanonStatusLabel"
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.add_theme_font_override("font", FONT_UI)
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_color", SEAFOAM_GREEN)
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(status_label)

	var guardrail := Label.new()
	guardrail.name = "ScriptAuthorityBadge"
	guardrail.text = "SCRIPT-VALIDATED"
	guardrail.add_theme_font_override("font", FONT_UI)
	guardrail.add_theme_font_size_override("font_size", 10)
	guardrail.add_theme_color_override("font_color", DRIFTWOOD_TAUPE)
	guardrail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(guardrail)

	content.add_child(_rule(SEAFOAM_GREEN, 0.20))
	content.add_child(_section_heading("TONIGHT'S EPISODE", "EpisodeHeading"))

	episode_title_label = Label.new()
	episode_title_label.name = "EpisodeTitleLabel"
	episode_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	episode_title_label.add_theme_font_override("font", FONT_UI)
	episode_title_label.add_theme_font_size_override("font_size", 29)
	episode_title_label.add_theme_color_override("font_color", WARM_CREAM)
	episode_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(episode_title_label)

	recap_label = Label.new()
	recap_label.name = "OneSentenceRecapLabel"
	recap_label.custom_minimum_size.y = 48.0
	recap_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recap_label.add_theme_font_override("font", FONT_UI)
	recap_label.add_theme_font_size_override("font_size", 15)
	recap_label.add_theme_color_override("font_color", Color("#c7dfdc"))
	recap_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(recap_label)

	var canon_card := PanelContainer.new()
	canon_card.name = "NewCanonCard"
	canon_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canon_card.add_theme_stylebox_override("panel", _canon_card_style())
	content.add_child(canon_card)
	var canon_box := VBoxContainer.new()
	canon_box.add_theme_constant_override("separation", 4)
	canon_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canon_card.add_child(canon_box)
	canon_box.add_child(_section_heading("NEW AUDIENCE CANON", "CanonHeading"))
	canon_title_label = Label.new()
	canon_title_label.name = "NewCanonTitleLabel"
	canon_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	canon_title_label.add_theme_font_override("font", FONT_UI)
	canon_title_label.add_theme_font_size_override("font_size", 20)
	canon_title_label.add_theme_color_override("font_color", SEAFOAM_GREEN)
	canon_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canon_box.add_child(canon_title_label)

	content.add_child(_section_heading("REGULARS WHO MAY REMEMBER", "RememberingHeading"))
	remembering_viewers_label = Label.new()
	remembering_viewers_label.name = "RememberingViewersLabel"
	remembering_viewers_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	remembering_viewers_label.add_theme_font_override("font", FONT_UI)
	remembering_viewers_label.add_theme_font_size_override("font_size", 14)
	remembering_viewers_label.add_theme_color_override("font_color", SOFT_AQUA)
	remembering_viewers_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(remembering_viewers_label)

	fallback_note_label = Label.new()
	fallback_note_label.name = "FallbackSafetyLabel"
	fallback_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fallback_note_label.add_theme_font_override("font", FONT_UI)
	fallback_note_label.add_theme_font_size_override("font_size", 11)
	fallback_note_label.add_theme_color_override("font_color", WARM_AMBER)
	fallback_note_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(fallback_note_label)
	fallback_note_label.hide()

	var footer := Label.new()
	footer.name = "AuthorityFooter"
	footer.text = "Scripts validate, save, and decide when callbacks appear. Gameplay rules remain authoritative."
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_override("font", FONT_UI)
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", Color(DRIFTWOOD_TAUPE, 0.86))
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(footer)

	restart_button = Button.new()
	restart_button.name = "AudienceCanonRestartButton"
	restart_button.text = "RUN IT BACK"
	restart_button.custom_minimum_size = Vector2(220, 44)
	restart_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	restart_button.add_theme_font_override("font", FONT_UI)
	restart_button.add_theme_font_size_override("font_size", 13)
	restart_button.add_theme_color_override("font_color", DEEP_NAVY)
	restart_button.add_theme_color_override("font_hover_color", DEEP_NAVY)
	restart_button.add_theme_stylebox_override("normal", _restart_style(SEAFOAM_GREEN))
	restart_button.add_theme_stylebox_override("hover", _restart_style(NEON_CYAN))
	restart_button.add_theme_stylebox_override("pressed", _restart_style(SOFT_AQUA))
	restart_button.mouse_filter = Control.MOUSE_FILTER_STOP
	restart_button.pressed.connect(_on_restart_pressed)
	content.add_child(restart_button)


func _source_heading(source: String) -> String:
	match source.strip_edges().to_lower():
		"scripted", "scripted_fallback", "fallback":
			return "SCRIPTED RECAP  •  VALIDATED"
		"mock", "local_mock", "validated_mock":
			return "AUDIENCE CANON  •  VALIDATED DEMO"
		_:
			return "AUDIENCE CANON  •  VALIDATED"


func _viewer_line(callback_value: Variant) -> String:
	if not callback_value is Array:
		return "No callback scheduled."
	var viewer_ids: Array[String] = []
	for callback_value_item in callback_value:
		if not callback_value_item is Dictionary:
			continue
		var callback: Dictionary = callback_value_item
		var viewer_id := _bounded_text(callback.get("viewer_id", ""), 32)
		if not viewer_id.is_empty() and viewer_id not in viewer_ids:
			viewer_ids.append(viewer_id)
		if viewer_ids.size() == 3:
			break
	if viewer_ids.is_empty():
		return "No callback scheduled."
	var handles: Array[String] = []
	for viewer_id in viewer_ids:
		handles.append("@" + viewer_id)
	return _bounded_text("  •  ".join(handles), MAX_VIEWER_LINE)


func _bounded_text(value: Variant, max_characters: int = 120) -> String:
	var text := str(value)
	text = text.replace("\r", " ").replace("\n", " ").replace("\t", " ").strip_edges()
	while "  " in text:
		text = text.replace("  ", " ")
	if text.length() > max_characters:
		return text.left(maxi(1, max_characters - 1)).strip_edges() + "…"
	return text


func _section_heading(text: String, node_name: String) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = text
	label.add_theme_font_override("font", FONT_UI)
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", NEON_CYAN)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _rule(color: Color, alpha: float) -> ColorRect:
	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1.0
	rule.color = Color(color, alpha)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rule


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(DEEP_NAVY, 0.965)
	style.border_color = Color(SOFT_AQUA, 0.22)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 28.0
	style.content_margin_top = 23.0
	style.content_margin_right = 28.0
	style.content_margin_bottom = 20.0
	style.shadow_color = Color(0, 0, 0, 0.58)
	style.shadow_size = 18
	style.shadow_offset = Vector2(0, 8)
	return style


func _canon_card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(OCEAN_TEAL, 0.105)
	style.border_color = Color(SEAFOAM_GREEN, 0.32)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14.0
	style.content_margin_top = 10.0
	style.content_margin_right = 14.0
	style.content_margin_bottom = 10.0
	return style


func _restart_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(WARM_CREAM, 0.35)
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	return style


func _on_restart_pressed() -> void:
	restart_requested.emit()

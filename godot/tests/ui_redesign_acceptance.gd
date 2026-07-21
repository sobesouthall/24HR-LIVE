extends SceneTree

const MAIN_SCENE := preload("res://main.tscn")
const REQUIRED_RESOURCES := [
	"res://assets/ui/fonts/SpicedRumSupernova.ttf",
	"res://assets/ui/fonts/InterVariable.ttf",
	"res://assets/ui/fonts/GrandstanderVariable.ttf",
	"res://assets/ui/icons/kenney/multiplayer.png",
	"res://assets/ui/icons/kenney/star.png",
	"res://assets/ui/icons/kenney/power.png",
	"res://assets/ui/icons/kenney/warning.png",
	"res://assets/ui/icons/kenney/signal3.png",
	"res://assets/ui/icons/kenney/plus.png",
	"res://assets/ui/icons/kenney/video.png",
	"res://assets/ui/icons/kenney/exclamation.png",
	"res://assets/ui/icons/kenney/20px/video.png",
	"res://assets/ui/icons/kenney/20px/gear.png",
	"res://assets/ui/icons/kenney/20px/exit.png",
]

var failures: Array[String] = []
var canon_test_save_path := ""


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for resource_path in REQUIRED_RESOURCES:
		_check(ResourceLoader.exists(resource_path), "Missing resource: " + resource_path)
		_check(ResourceLoader.load(resource_path) != null, "Resource failed to load: " + resource_path)

	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(10)
	canon_test_save_path = "user://audience_canon_ui_acceptance_%s.json" % str(Time.get_ticks_usec())
	var canon_manager: Node = game.get("audience_canon_manager")
	if canon_manager:
		canon_manager.call("set_storage_path_for_tests", canon_test_save_path)

	var intro := game.get("intro") as Control
	var gameplay_hud := game.get("gameplay_hud_root") as Control
	var player := game.get("player") as Node
	var primary := game.get("intro_primary_button") as Button
	var settings_button := game.get("intro_settings_button") as Button
	var contract_panel := game.get("intro_contract_panel") as Control
	var settings_panel := game.get("intro_settings_panel") as Control
	_check(intro != null and intro.visible, "Opening menu is not visible after reset")
	_check(gameplay_hud != null and not gameplay_hud.visible, "Gameplay HUD leaks behind opening menu")
	_check(primary != null and primary.text.contains("GO LIVE"), "Primary Go Live action is missing or ambiguous")
	_check(primary != null and primary.get_signal_connection_list("pressed").size() == 1, "Go Live signal is not wired exactly once")
	_check(settings_button != null and settings_button.get_signal_connection_list("pressed").size() == 1, "Settings signal is not wired")
	_check(game.find_child("QuitButton", true, false) is Button, "Quit action is missing")
	_check(game.find_child("Logo24HR", true, false) is Label, "24HR logo treatment is missing")
	_check(game.find_child("LogoLIVE", true, false) is Label, "LIVE logo treatment is missing")

	game.call("_show_intro_settings", true)
	await _wait_frames(2)
	_check(settings_panel.visible and not contract_panel.visible, "Settings action does not open the settings view")
	_check(game.find_child("MasterVolumeSlider", true, false) is HSlider, "Master volume setting is missing")
	_check(game.find_child("MouseSensitivitySlider", true, false) is HSlider, "Mouse sensitivity setting is missing")
	game.call("_show_intro_settings", false)
	await _wait_frames(2)
	_check(contract_panel.visible and not settings_panel.visible, "Settings back action does not restore the contract")

	game.call("_start_run")
	await _wait_frames(4)
	_check(not intro.visible and gameplay_hud.visible, "Start transition does not swap menu and gameplay HUD")
	_check(bool(game.get("active")) and not bool(game.get("ui_paused")), "Start transition has incorrect active/pause state")
	_check(bool(player.get("controls_enabled")), "Gameplay controls are not enabled after Go Live")
	game.set_process(false)

	var state: Dictionary = game.get("state")
	state.viewers = 9362.0
	state.hype = 96.0
	state.stamina = 7.0
	state.controversy = 94.0
	state.quality = 14.0
	state.money = 189.0
	game.call("_update_hud")
	var stat_labels: Dictionary = game.get("stat_labels")
	var stat_bars: Dictionary = game.get("stat_bars")
	_check(stat_labels.viewers.text == "9,362", "Viewer counter lost formatting")
	_check(stat_labels.hype.text == "96", "Hype value is incorrect")
	_check(stat_labels.stamina.text == "7", "Stamina value is incorrect")
	_check(stat_labels.controversy.text == "94", "Controversy value is incorrect")
	_check(stat_labels.quality.text == "14", "Quality value is incorrect")
	_check(stat_labels.money.text == "$189", "Donation total is incorrect")
	_check(is_equal_approx(stat_bars.hype.value, 96.0), "Hype bar is incorrect")
	_check(is_equal_approx(stat_bars.stamina.value, 7.0), "Stamina bar is incorrect")
	_check(is_equal_approx(stat_bars.controversy.value, 94.0), "Controversy bar is incorrect")
	_check(is_equal_approx(stat_bars.quality.value, 14.0), "Quality bar is incorrect")

	game.call("_clear_chat")
	for i in range(27):
		var body := "viewer message %02d" % i
		if i == 24:
			body = "This is a deliberately long chat message that must wrap cleanly inside the panel without clipping, escaping, or hiding the newest social activity during a busy stream state."
		game.call("_add_chat", "viewer_%02d" % i, body, false)
	game.call("_add_chat", "DONATION +$20", "for the LIVE sign electric bill", true)
	game.call("_add_chat", "mod_moss", "Keep it civil, chat.", false)
	game.call("_add_chat", "mod_moss", "Streamer chose: PIN THE CORRECTION", false, "choice")
	await _wait_frames(8)
	var chat_box := game.get("chat_box") as VBoxContainer
	var chat_scroll := game.get("chat_scroll") as ScrollContainer
	_check(chat_box.get_child_count() == 24, "Chat history cap is not stable at 24 rows")
	var kinds := {}
	for row in chat_box.get_children():
		kinds[str(row.get_meta("chat_kind", "missing"))] = true
		var message_label := row.find_child("Message", true, false) as Label
		_check(message_label != null, "Chat row is missing a message label")
		if message_label and message_label.text.length() > 100:
			_check(message_label.autowrap_mode != TextServer.AUTOWRAP_OFF, "Long chat row has wrapping disabled")
	_check(kinds.has("donation"), "Donation chat style is missing")
	_check(kinds.has("moderator"), "Moderator chat style is missing")
	_check(kinds.has("choice"), "Choice chat style is missing")
	var chat_bar := chat_scroll.get_v_scroll_bar()
	_check(chat_bar.max_value > chat_bar.page, "Busy chat never becomes scrollable")
	_check(
		float(chat_scroll.scroll_vertical) >= chat_bar.max_value - chat_bar.page - 2.0,
		"Busy chat does not follow the newest message"
	)

	game.set("active", true)
	game.set("ui_paused", false)
	game.call("_on_target_changed", "MIDNIGHT INDUCTION HOB")
	await _wait_frames(3)
	var prompt := game.get("prompt_panel") as Control
	_check(prompt.visible, "Interaction prompt does not appear")
	_check((game.get("prompt_target_label") as Label).text == "MIDNIGHT INDUCTION HOB", "Interaction target text is incorrect")

	game.set("event_index", 3)
	game.call("_show_event")
	await _wait_frames(4)
	var decision_panel := game.get("event_panel") as Control
	var event_choices := game.get("event_choices") as HBoxContainer
	_check(decision_panel.visible, "Decision panel does not appear")
	_check(event_choices.get_child_count() == 2, "Decision panel does not expose exactly two choices")
	_check(not prompt.visible, "Interaction prompt remains visible under a decision")
	_check(not bool(player.get("controls_enabled")), "Player controls remain enabled during a decision")
	if event_choices.get_child_count() == 2:
		var choice_one := event_choices.get_child(0) as Button
		var choice_two := event_choices.get_child(1) as Button
		_check(choice_one.text.begins_with("[1]"), "Choice one input is ambiguous")
		_check(choice_two.text.begins_with("[2]"), "Choice two input is ambiguous")
		_check(not choice_one.disabled and not choice_two.disabled, "A decision choice is unexpectedly disabled")
	var key_one := InputEventKey.new()
	key_one.pressed = true
	key_one.keycode = KEY_1
	game.call("_unhandled_input", key_one)
	await _wait_frames(3)
	_check(not decision_panel.visible and (game.get("current_event") as Dictionary).is_empty(), "Keyboard choice does not resolve the decision")
	_check(bool(player.get("controls_enabled")) and not bool(game.get("ui_paused")), "Decision resolution does not restore gameplay")

	game.call("_on_target_changed", "Ocean Teal Hero Couch")
	game.call("_begin_minigame", "cook")
	await _wait_frames(2)
	_check(not bool(player.get("controls_enabled")) and not prompt.visible, "Minigame transition leaves controls or prompt active")
	game.set("minigame_position", 0.65)
	game.call("_resolve_minigame")
	await _wait_frames(3)
	_check(bool(player.get("controls_enabled")) and not bool(game.get("ui_paused")), "Minigame completion does not restore gameplay")

	game.call("_on_target_changed", "Ocean Teal Hero Couch")
	await _wait_frames(3)
	_check(prompt.visible, "Interaction prompt does not restore after blocking UI")
	_validate_rects(game)

	game.call("_end_game", "success")
	await _wait_frames(2)
	_check(not bool(player.get("controls_enabled")), "Ending transition leaves gameplay controls enabled")
	_check((game.get("ending_panel") as Control).visible, "Ending panel does not appear")
	game.call("_reset_state")
	await _wait_frames(3)
	_check(intro.visible and not gameplay_hud.visible, "Reset does not restore the opening menu cleanly")
	_check(not bool(player.get("controls_enabled")), "Reset leaves gameplay controls enabled")

	game.queue_free()
	await process_frame
	if not canon_test_save_path.is_empty() and FileAccess.file_exists(canon_test_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(canon_test_save_path))
	if failures.is_empty():
		print("UI_REDESIGN_ACCEPTANCE PASS: zero hard failures")
		quit(0)
	else:
		for failure in failures:
			push_error("UI_REDESIGN_ACCEPTANCE FAIL: " + failure)
		quit(1)


func _validate_rects(game: Node) -> void:
	var stats := game.find_child("StatsPanel", true, false) as Control
	var chat := game.find_child("ChatPanel", true, false) as Control
	var shot := game.find_child("CurrentShotPanel", true, false) as Control
	var prompt := game.find_child("InteractionPrompt", true, false) as Control
	var decision := game.find_child("DecisionPanel", true, false) as Control
	var controls := [stats, chat, shot, prompt, decision]
	for control in controls:
		_check(control != null, "A required UI panel is missing")
		if control:
			var rect: Rect2 = control.get_global_rect()
			_check(rect.position.x >= 24.0 and rect.position.y >= 18.0, control.name + " violates top/left safe margins")
			_check(rect.end.x <= 1256.0 and rect.end.y <= 702.0, control.name + " violates right/bottom safe margins")
	if stats and chat:
		_check(not stats.get_global_rect().intersects(chat.get_global_rect()), "Stats and chat overlap")
	if shot and prompt:
		_check(not shot.get_global_rect().intersects(prompt.get_global_rect()), "Current-shot panel and prompt overlap")
	if chat and prompt:
		_check(not chat.get_global_rect().intersects(prompt.get_global_rect()), "Chat and prompt overlap")
	if decision and stats:
		_check(not decision.get_global_rect().intersects(stats.get_global_rect()), "Decision and stats overlap")
	if decision and chat:
		_check(not decision.get_global_rect().intersects(chat.get_global_rect()), "Decision and chat overlap")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await process_frame

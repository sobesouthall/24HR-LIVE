extends SceneTree

## Fixed-state, production-code baseline capture for the 24HR LIVE UI redesign.
## This harness is additive: it instantiates the shipping main scene, calls its
## existing public/internal UI paths, and never saves a production resource.

const MAIN_SCENE := preload("res://main.tscn")
const OUTPUT_DIR := "res://audit_typography_gui/screenshots/redesign_comparison/before"
const EXPECTED_SIZE := Vector2i(1280, 720)

var _capture_failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_capture_all")


func _capture_all() -> void:
	var mkdir_error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)
	if mkdir_error != OK:
		push_error("Could not create redesign baseline folder: " + error_string(mkdir_error))
		quit(2)
		return

	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await _wait_frames(16)
	await _capture_state("01_opening_menu_before.png")

	# Start through production logic, then freeze simulation so every comparison
	# uses the same camera, values, timing, and chat content.
	game.call("_start_run")
	await _wait_frames(4)
	game.set_process(false)
	var player := game.get("player") as Node
	if player and player.has_method("set_controls_enabled"):
		player.call("set_controls_enabled", false)
	game.set("active", true)
	game.set("ui_paused", false)
	game.call("_on_target_changed", "")
	_set_state(game, {
		"viewers": 3609.0,
		"peak_viewers": 3609.0,
		"hype": 62.0,
		"stamina": 78.0,
		"controversy": 12.0,
		"quality": 84.0,
		"money": 24.0,
		"appeal": 76.0,
		"chaos": 0.0,
		"clips": 0,
	})
	await _replace_chat(game, [
		["mod_moss", "Welcome to hour one. Be normal (optional).", false],
		["pixelpigeon", "THE LOFT??? hello cinematic lighting department", false],
		["cyanstatic", "Ocean Teal Hero Couch is carrying the frame", false],
	])
	await _capture_state("02_normal_gameplay_hud_before.png")

	await _replace_chat(game, [
		["nightowl88", "did the LIVE sign just blink or am I becoming lore", false],
		["emotionalwifi", "CLIP IT BEFORE THE VOD GETS MEMORY-HOLED", false],
		["softlaunch", "the warm lamp and cyan spill are in a custody battle", false],
		["mod_moss", "Chat is getting weird. Keep it kind and keep it indoors.", false],
		["lurkmode", "first time here and the plant already has a backstory", false],
		["pixelpigeon", "ROOM TOUR ROOM TOUR ROOM TOUR", false],
		["DONATION +$20", "for the LIVE sign electric bill", true],
		["cyanstatic", "show us the cable drawer, coward", false],
		["moonmilk", "coastal night chaos is my favorite genre", false],
	])
	await _capture_state("03_busy_chat_before.png")

	await _replace_chat(game, [
		["pixelpigeon", "the couch framing is immaculate", false],
		["DONATION +$20", "Chat is getting weird", true],
		["mod_moss", "Thank you. Please do not finance additional wall tapping.", false],
	])
	await _capture_state("04_donation_state_before.png")

	# Production event index 3 is the authored MOD ALERT.
	game.set("event_index", 3)
	game.call("_show_event")
	await _wait_frames(4)
	await _capture_state("05_moderator_alert_before.png")
	game.call("_choose_event", 0)
	await _wait_frames(3)

	# A second production event proves the generic two-choice decision state.
	game.set("event_index", 0)
	game.call("_show_event")
	await _wait_frames(4)
	await _capture_state("06_two_choice_decision_before.png")
	game.call("_choose_event", 0)
	await _wait_frames(3)

	game.set("active", true)
	game.set("ui_paused", false)
	game.call("_on_target_changed", "Ocean Teal Hero Couch")
	await _wait_frames(3)
	await _capture_state("07_interaction_prompt_before.png")
	game.call("_on_target_changed", "")

	_set_state(game, {
		"viewers": 842.0,
		"hype": 31.0,
		"stamina": 7.0,
		"controversy": 18.0,
		"quality": 70.0,
	})
	await _wait_frames(3)
	await _capture_state("08_low_stamina_before.png")

	_set_state(game, {
		"viewers": 4892.0,
		"hype": 96.0,
		"stamina": 64.0,
		"controversy": 24.0,
		"quality": 87.0,
	})
	await _wait_frames(3)
	await _capture_state("09_high_hype_before.png")

	_set_state(game, {
		"viewers": 4201.0,
		"hype": 83.0,
		"stamina": 46.0,
		"controversy": 94.0,
		"quality": 72.0,
	})
	await _wait_frames(3)
	await _capture_state("10_high_controversy_before.png")

	await _replace_chat(game, [
		["mod_moss", "Chat is getting weird. This is a deliberately long moderator message used to verify word wrapping, line spacing, internal padding, and whether the newest message remains readable without escaping the live-chat panel at recording resolution.", false],
		["oceanbyte", "I arrived for the couch and stayed because every stream creates lore.", false],
	])
	await _capture_state("11_long_chat_message_before.png")

	# Stress composition: hot stats, dense social feed, donation, and a decision.
	_set_state(game, {
		"viewers": 9362.0,
		"hype": 100.0,
		"stamina": 9.0,
		"controversy": 91.0,
		"quality": 43.0,
		"money": 189.0,
	})
	await _replace_chat(game, [
		["nightowl88", "THE TAPPER ARC RETURNS", false],
		["softlaunch", "room appeal survived but barely", false],
		["DONATION +$20", "open the door, coward", true],
		["mod_moss", "Final warning: no doxxing the fictional neighbor.", false],
		["emotionalwifi", "this choice is absolutely going in the recap", false],
		["cyanstatic", "HYPE 100 and stamina in single digits is cinema", false],
	])
	game.set("event_index", 3)
	game.call("_show_event")
	await _wait_frames(4)
	await _capture_state("12_multiple_simultaneous_states_before.png")

	if _capture_failures.is_empty():
		print("REDESIGN_BASELINE_CAPTURE PASS (12/12) -> ", OUTPUT_DIR)
		game.queue_free()
		await process_frame
		quit(0)
	else:
		for failure in _capture_failures:
			push_error(failure)
		game.queue_free()
		await process_frame
		quit(10)


func _set_state(game: Node, values: Dictionary) -> void:
	var state: Dictionary = game.get("state")
	for key in values:
		state[key] = values[key]
	game.call("_update_hud")


func _replace_chat(game: Node, entries: Array) -> void:
	game.call("_clear_chat")
	await _wait_frames(2)
	for entry in entries:
		game.call("_add_chat", entry[0], entry[1], entry[2])
	await _wait_frames(3)


func _capture_state(filename: String) -> void:
	await _wait_frames(2)
	var image := root.get_texture().get_image()
	if image.is_empty():
		_capture_failures.append("Viewport capture was empty for " + filename)
		return
	if image.get_size() != EXPECTED_SIZE:
		_capture_failures.append(
			"%s resolution was %s, expected %s" % [filename, image.get_size(), EXPECTED_SIZE]
		)
		return
	var output_path := "%s/%s" % [OUTPUT_DIR, filename]
	var save_error := image.save_png(ProjectSettings.globalize_path(output_path))
	if save_error != OK:
		_capture_failures.append(
			"Could not save %s: %s" % [output_path, error_string(save_error)]
		)
		return
	print("REDESIGN_BASELINE_CAPTURE -> ", output_path, " (", image.get_width(), "x", image.get_height(), ")")


func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await process_frame

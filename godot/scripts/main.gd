extends Node3D

const RUN_DURATION := 360.0
const DEFAULT_LOUNGE_VARIANT := "A"
const CHAT_MAX_ROWS := 24
const DEBUG_OVERLAY_POLICY := preload("res://scripts/debug_overlay_policy.gd")
const MIDNIGHT_NAVY := Color("#0b1320")
const OCEAN_TEAL := Color("#008b8b")
const NEON_CYAN := Color("#00f5ff")
const SEAFOAM_GREEN := Color("#7ee9d7")
const SOFT_AQUA := Color("#b3f2e6")
const WARM_CREAM := Color("#f4efe6")
const DRIFTWOOD_TAUPE := Color("#8b7b6b")
const FOLIAGE_GREEN := Color("#2e7d32")
const WALNUT := Color("#4b3025")
const CHARCOAL := Color("#151c22")
const BLACKENED_METAL := Color("#11171c")
const BRUSHED_STEEL := Color("#7a878e")
const CABINET_FACE := Color("#16313a")
const WARM_AMBER := Color("#ffb66f")

const MAT_WALNUT := preload("res://coastal_teal_rebuild/_shared/materials/walnut_wood.tres")
const MAT_DRIFTWOOD := preload("res://coastal_teal_rebuild/_shared/materials/driftwood_wood.tres")
const MAT_BLACKENED_METAL := preload("res://coastal_teal_rebuild/_shared/materials/blackened_metal.tres")
const MAT_BRUSHED_STEEL := preload("res://coastal_teal_rebuild/_shared/materials/brushed_steel.tres")
const MAT_CHARCOAL := preload("res://coastal_teal_rebuild/_shared/materials/charcoal_soft_matte.tres")
const MAT_MIDNIGHT := preload("res://coastal_teal_rebuild/_shared/materials/midnight_navy_matte.tres")
const MAT_MIDNIGHT_WALL := preload("res://coastal_teal_rebuild/_shared/materials/midnight_navy_wall.tres")
const MAT_OCEAN_MATTE := preload("res://coastal_teal_rebuild/_shared/materials/ocean_teal_matte.tres")
const MAT_FOLIAGE := preload("res://coastal_teal_rebuild/_shared/materials/foliage_green.tres")
const MAT_SCREEN_GLASS := preload("res://coastal_teal_rebuild/_shared/materials/screen_glass.tres")
const MAT_DEEP_TEAL_WOVEN := preload("res://coastal_teal_rebuild/_shared/materials/deep_teal_woven.tres")
const MAT_MIDNIGHT_WOVEN := preload("res://coastal_teal_rebuild/_shared/materials/midnight_navy_woven.tres")
const MAT_WARM_CREAM_FABRIC := preload("res://coastal_teal_rebuild/_shared/materials/warm_cream_fabric.tres")
const AUDIENCE_CANON_MANAGER_SCRIPT := preload("res://scripts/audience_canon/audience_canon_manager.gd")
const AUDIENCE_CANON_RECAP_PANEL_SCRIPT := preload("res://scripts/audience_canon/audience_canon_recap_panel.gd")

const AUDIENCE_CONTENT_SETTINGS := {
	"profanity": false,
	"flirting": false,
	"conflict_level": "low",
	"horror": "off",
}

const FONT_UI_SOURCE := preload("res://assets/ui/fonts/InterVariable.ttf")
const FONT_ACCENT_SOURCE := preload("res://assets/ui/fonts/GrandstanderVariable.ttf")

const ICON_VIEWERS := preload("res://assets/ui/icons/kenney/multiplayer.png")
const ICON_HYPE := preload("res://assets/ui/icons/kenney/star.png")
const ICON_STAMINA := preload("res://assets/ui/icons/kenney/power.png")
const ICON_CONTROVERSY := preload("res://assets/ui/icons/kenney/warning.png")
const ICON_QUALITY := preload("res://assets/ui/icons/kenney/signal3.png")
const ICON_DONATION := preload("res://assets/ui/icons/kenney/plus.png")
const ICON_CURRENT_SHOT := preload("res://assets/ui/icons/kenney/video.png")
const ICON_ALERT := preload("res://assets/ui/icons/kenney/exclamation.png")
const ICON_SETTINGS := preload("res://assets/ui/icons/kenney/gear.png")
const ICON_EXIT := preload("res://assets/ui/icons/kenney/exit.png")
const ICON_BUTTON_VIDEO := preload("res://assets/ui/icons/kenney/20px/video.png")
const ICON_BUTTON_SETTINGS := preload("res://assets/ui/icons/kenney/20px/gear.png")
const ICON_BUTTON_EXIT := preload("res://assets/ui/icons/kenney/20px/exit.png")

var player: StreamerPlayer
var state := {}
var elapsed := 0.0
var next_event := 28.0
var chat_clock := 0.0
var active := false
var ui_paused := false
var current_zone := "STREAM CORNER"
var last_zone := ""
var current_target_label := ""
var interaction_cooldowns := {}
var content_history: Array[String] = []
var event_index := 0
var current_event := {}
var event_deadline := 0.0
var minigame_type := ""
var minigame_position := 0.1
var minigame_direction := 1.0
var room_lights := {"ring": true, "neon": true, "kitchen": true, "vanity": true}
var active_lounge_variant := DEFAULT_LOUNGE_VARIANT
var audience_canon_manager: Node
var audience_canon_recap_panel: Control
var audience_canon_thresholds := {}
var audience_canon_pending_recall := {}
var audience_canon_last_result := {}
var show_debug_overlays := false

var hud: CanvasLayer
var gameplay_hud_root: Control
var ui_theme: Theme
var font_display: FontVariation
var font_ui_regular: FontVariation
var font_ui_medium: FontVariation
var font_ui_semibold: FontVariation
var font_ui_bold: FontVariation
var font_ui_numeric: FontVariation
var font_accent: FontVariation
var stat_labels := {}
var stat_bars := {}
var stat_icons := {}
var chat_box: VBoxContainer
var chat_scroll: ScrollContainer
var prompt_panel: PanelContainer
var prompt_label: Label
var prompt_target_label: Label
var prompt_tween: Tween
var zone_label: Label
var appeal_label: Label
var shot_bar: ProgressBar
var clock_label: Label
var mood_label: Label
var toast_label: Label
var event_panel: PanelContainer
var event_tag: Label
var event_title: Label
var event_body: Label
var event_timer: Label
var event_choices: HBoxContainer
var mini_panel: PanelContainer
var mini_title: Label
var mini_copy: Label
var mini_track: ProgressBar
var ending_panel: PanelContainer
var ending_title: Label
var ending_body: Label
var ending_stats: Label
var intro: ColorRect
var intro_contract_panel: PanelContainer
var intro_settings_panel: PanelContainer
var intro_primary_button: Button
var intro_settings_button: Button
var reduced_motion := false

var ring_light: SpotLight3D
var neon_light: OmniLight3D
var neon_sign_visual: Node3D
var kitchen_light: OmniLight3D
var vanity_light: OmniLight3D

var chat_messages := [
	["pixelpigeon", "wait this place looks like the ocean got fiber internet"],
	["doomscroll_unit", "hydration check but make it legally binding"],
	["cyanstatic", "ROOM TOUR. show us the cable drawer, coward"],
	["softlaunch", "the warm lamp and cyan spill are in a custody battle"],
	["mod_moss", "please stop telling new viewers the surfboard is load-bearing"],
	["latte.exe", "this stream has late-night-loft-with-consequences energy"],
	["rentdue", "the kitchen island has entered the cinematic universe"],
	["parasocialite", "blink twice if the LIVE sign knows too much"],
	["lurkmode", "first time here. the plant lore is already hostile. followed."],
	["glittertax", "The Tapper is becoming a recurring character"],
	["buffering_entity", "is the wifi powered by seafoam and denial"],
	["emotionalwifi", "CLIP IT BEFORE THE VOD GETS MEMORY-HOLED"],
	["chaircritic", "chair posture patch notes when"],
	["soupfan", "cook something!! no not the emotional-support noodles"],
	["nightmod", "chat, indoor voices. the neighbor has lore armor"],
	["ambientrat", "the LIVE neon is carrying production"],
	["tabhoarder", "I looked away for ONE second and the surfboard moved"],
	["irlNPC", "this is either iconic or evidence"],
	["mildpanic", "the room score went up because of one lamp??"],
	["moonmilk", "coastal night chaos is my favorite genre"]
]

var events := [
	{
		"tag": "CHAT DEMAND", "title": "Chat demands the full loft tour",
		"body": "They want the streamer corner, kitchen, and suspicious surfboard. The cable tray has requested legal counsel.",
		"choices": [
			["SHOW EVERYTHING", "Big hype, visible cable crimes", {"hype": 16, "viewers": 170, "appeal": -12, "controversy": 6, "stamina": -5}],
			["CURATE THE ANGLES", "Warm lamps, clean sightlines", {"hype": 5, "viewers": 55, "appeal": 7, "controversy": -2}]
		]
	},
	{
		"tag": "SPONSOR PING", "title": "A sponsor wants an organic product moment",
		"body": "The brief says spontaneous. The teal shaker arrived with a twelve-page script.",
		"choices": [
			["DO THE AD READ", "Money up, cool factor down", {"money": 45, "hype": -8, "viewers": -60}],
			["TURN IT INTO LORE", "Risk the contract for a clip", {"money": 15, "hype": 14, "controversy": 13, "viewers": 150, "clips": 1}]
		]
	},
	{
		"tag": "WALL IMPACT", "title": "The neighbor taps on the wall",
		"body": "Three precise knocks. Chat has named the unseen neighbor The Tapper.",
		"choices": [
			["TURN IT DOWN", "Responsible, tragically", {"hype": -6, "controversy": -8, "quality": 4}],
			["TAP BACK", "Escalate The Tapper lore", {"hype": 18, "controversy": 17, "viewers": 190, "chaos": 18, "clips": 1}]
		]
	},
	{
		"tag": "MOD ALERT", "title": "Chat invents an apartment conspiracy",
		"body": "Half of chat insists the LIVE sign blinked in Morse code. The other half is making diagrams.",
		"choices": [
			["PIN THE CORRECTION", "Calm the room", {"hype": -6, "controversy": -18, "quality": 5}],
			["FEED THE THEORY", "Engagement at a price", {"hype": 13, "controversy": 16, "viewers": 145}]
		]
	},
	{
		"tag": "CONNECTION", "title": "Internet instability warning",
		"body": "Dropped frames are climbing. The router is blinking in lowercase.",
		"choices": [
			["LOWER QUALITY", "Stable but less glamorous", {"quality": 15, "appeal": -7, "hype": -3}],
			["TRUST THE FIBER", "Hope is not a network plan", {"quality": -18, "hype": 8, "viewers": 70, "chaos": 10}]
		]
	},
	{
		"tag": "TREND ALERT", "title": "The one-take desk reset is everywhere",
		"body": "Chat wants a sixty-second transformation with no cuts. The cable drawer is not emotionally prepared.",
		"choices": [
			["COMMIT TO THE RESET", "Clip-worthy, ergonomically hostile", {"hype": 22, "stamina": -17, "controversy": 9, "viewers": 220, "clips": 1}],
			["CALL IT PERFORMANCE ART", "Strange enough to work", {"hype": 9, "stamina": -3, "viewers": 90, "appeal": 4}]
		]
	},
	{
		"tag": "FRONT DOOR", "title": "Someone is at the door",
		"body": "No delivery notification. The doorknob moved just enough for chat to notice.",
		"choices": [
			["CHECK THE HALL ON STREAM", "Maximum content potential", {"hype": 15, "controversy": 12, "viewers": 165, "chaos": 15}],
			["BECOME FURNITURE", "Protect the vibe", {"hype": -5, "controversy": -3, "stamina": 3}]
		]
	},
	{
		"tag": "CHAT POLL", "title": "Rate the Coastal Teal setup",
		"body": "Chat agrees the couch is elite. Everything else has entered committee review.",
		"choices": [
			["INVITE THE ROAST", "Lose dignity, gain viewers", {"hype": 14, "appeal": -5, "viewers": 140, "stamina": -4}],
			["DEFEND EVERY PURCHASE", "Lamp discourse begins", {"hype": 8, "controversy": 11, "viewers": 80, "appeal": 5}]
		]
	}
]

var interactions := {
	"computer": {"label": "STREAM CONTROLS", "cooldown": 24.0, "effects": {"quality": 18, "hype": -3, "viewers": 45}, "toast": "BITRATE RESCUED"},
	"ring": {"label": "RING LIGHT", "cooldown": 22.0, "effects": {"appeal": 14, "quality": 8, "hype": 4, "viewers": 55}, "toast": "GLOW UP"},
	"camera": {"label": "CAMERA FRAMING", "cooldown": 26.0, "effects": {"appeal": 10, "quality": 12, "viewers": 75}, "toast": "REFRAMED"},
	"stove": {"label": "MIDNIGHT INDUCTION HOB", "cooldown": 35.0, "minigame": "cook"},
	"food": {"label": "MIDNIGHT SNACK", "cooldown": 28.0, "effects": {"stamina": 22, "hype": 5, "appeal": -3, "viewers": 80}, "toast": "SNACK CAM"},
	"sink": {"label": "SINK OF CONSEQUENCES", "cooldown": 30.0, "effects": {"appeal": 17, "stamina": -7, "hype": -3, "controversy": -5}, "toast": "CLEAN STREAM"},
	"phone": {"label": "PHONE", "cooldown": 24.0, "effects": {"hype": 12, "stamina": -5, "controversy": 9, "viewers": 120}, "toast": "TEA SPILLED"},
	"mirror": {"label": "VANITY MIRROR", "cooldown": 25.0, "effects": {"hype": 8, "stamina": -2, "appeal": 8, "viewers": 65}, "toast": "FIT CHECK"},
	"neon": {"label": "CYAN LIVE NEON", "cooldown": 20.0, "effects": {"hype": 9, "appeal": 12, "quality": -4, "viewers": 85}, "toast": "AESTHETIC SHIFT"},
	"clue": {"label": "NIGHT-SHIFT CLUE BOARD", "cooldown": 30.0, "effects": {"hype": 12, "quality": 7, "chaos": 6, "viewers": 95}, "toast": "THREAD CONNECTED"},
	"door": {"label": "FRONT DOOR", "cooldown": 32.0, "minigame": "door"},
	"couch": {"label": "Ocean Teal Hero Couch", "cooldown": 30.0, "effects": {"stamina": 18, "hype": -8, "appeal": 5, "viewers": -45}, "toast": "COZY BREAK"},
	"mic": {"label": "KARAOKE MIC", "cooldown": 34.0, "effects": {"hype": 19, "stamina": -12, "controversy": 7, "viewers": 160, "clips": 1}, "toast": "KARAOKE ARC"}
}


func _ready() -> void:
	show_debug_overlays = DEBUG_OVERLAY_POLICY.is_enabled()
	DEBUG_OVERLAY_POLICY.apply(self, show_debug_overlays)
	_build_environment()
	_build_apartment()
	_build_player()
	_build_ui_fonts()
	_build_ui()
	_build_audience_canon()
	# Run once more after procedural geometry, imported furniture, interaction
	# proxies, and the player collider exist.
	DEBUG_OVERLAY_POLICY.apply(self, show_debug_overlays)
	_reset_state()


func _process(delta: float) -> void:
	# Editor debug options can be changed while a remote game is running. Keep
	# the playable view authoritative even if such a flag is toggled later.
	if not show_debug_overlays:
		DEBUG_OVERLAY_POLICY.enforce_engine_flags(self, false)
	if active:
		elapsed += delta
		if minigame_type != "":
			_update_minigame(delta)
		elif not ui_paused:
			_update_simulation(delta)
		elif not current_event.is_empty():
			event_timer.text = "%02ds" % maxi(0, ceili(event_deadline - elapsed))
			if elapsed >= event_deadline:
				_choose_event(1)
	_update_zone_and_framing(delta)
	_update_hud()


func _unhandled_input(event: InputEvent) -> void:
	if minigame_type != "" and event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		_resolve_minigame()
	elif not current_event.is_empty() and event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			_choose_event(0)
		elif event.keycode == KEY_2:
			_choose_event(1)


func _reset_state() -> void:
	if audience_canon_manager and audience_canon_manager.has_method("cancel_current_session"):
		audience_canon_manager.call("cancel_current_session")
	if audience_canon_recap_panel:
		audience_canon_recap_panel.call("hide_panel")
	state = {
		"viewers": 1248.0, "peak_viewers": 1248.0, "hype": 62.0,
		"stamina": 78.0, "controversy": 12.0, "quality": 84.0,
		"money": 24.0, "appeal": 76.0, "chaos": 0.0, "clips": 0
	}
	elapsed = 0.0
	next_event = 28.0
	chat_clock = 0.0
	event_index = 0
	active = false
	ui_paused = true
	current_event = {}
	minigame_type = ""
	current_zone = "STREAM CORNER"
	last_zone = ""
	room_lights = {"ring": true, "neon": true, "kitchen": true, "vanity": true}
	interaction_cooldowns.clear()
	content_history.clear()
	audience_canon_thresholds.clear()
	audience_canon_pending_recall.clear()
	audience_canon_last_result.clear()
	if ring_light:
		ring_light.visible = true
	if neon_light:
		neon_light.visible = true
	_set_live_sign_illuminated(true)
	if kitchen_light:
		kitchen_light.visible = true
	if vanity_light:
		vanity_light.visible = true
	player.global_position = Vector3(-3.15, 0.05, 2.15)
	player.rotation = Vector3(0, -0.25, 0)
	player.set_controls_enabled(false)
	intro.show()
	if gameplay_hud_root:
		gameplay_hud_root.hide()
	if intro_contract_panel:
		intro_contract_panel.show()
	if intro_settings_panel:
		intro_settings_panel.hide()
	if intro_primary_button:
		intro_primary_button.grab_focus()
	ending_panel.hide()
	event_panel.hide()
	mini_panel.hide()
	prompt_panel.hide()
	_clear_chat()
	_add_chat("mod_moss", "Welcome to hour one. Be normal (optional).")
	_add_chat("pixelpigeon", "THE LOFT??? hello cinematic lighting department")


func _start_run() -> void:
	DEBUG_OVERLAY_POLICY.apply(self, show_debug_overlays)
	intro.hide()
	if gameplay_hud_root:
		gameplay_hud_root.show()
	active = true
	ui_paused = false
	player.set_controls_enabled(true)
	_show_toast("YOU ARE LIVE")
	if audience_canon_manager:
		audience_canon_manager.call(
			"begin_session",
			_audience_stat_snapshot(),
			_audience_zone_id(current_zone),
			{
				"local_time_bucket": _audience_local_time_bucket(),
				"selected_vibe": "balanced",
			},
			AUDIENCE_CONTENT_SETTINGS
		)


func _update_simulation(delta: float) -> void:
	state.stamina = clampf(state.stamina - delta * (0.075 + (0.12 if player.sprinting else 0.0)), 0.0, 100.0)
	state.quality = clampf(state.quality - delta * (0.045 + state.chaos * 0.0008), 0.0, 100.0)
	state.controversy = clampf(state.controversy - delta * 0.018, 0.0, 100.0)
	var framing_bonus := _framing_score() / 100.0
	state.hype = clampf(state.hype - delta * (0.07 - framing_bonus * 0.035), 0.0, 100.0)
	var viewer_rate: float = (state.hype - 45.0) / 14.0 + (state.appeal - 50.0) / 35.0
	viewer_rate -= state.controversy * 0.014
	if state.quality < 30.0:
		viewer_rate -= 2.5
	state.viewers = maxf(0.0, state.viewers + viewer_rate * delta)
	state.peak_viewers = maxf(state.peak_viewers, state.viewers)
	_audit_audience_thresholds()
	chat_clock += delta
	if chat_clock > maxf(2.7, 5.2 - state.hype / 45.0):
		chat_clock = 0.0
		var chat = chat_messages.pick_random()
		_add_chat(chat[0], chat[1])
		if randf() < 0.12 + state.hype / 500.0:
			_donation()
	if elapsed >= next_event:
		_show_event()
	var ending := _get_ending()
	if ending != "":
		_end_game(ending)


func _update_zone_and_framing(delta: float) -> void:
	if not player:
		return
	var p := player.global_position
	if p.x < -1.0 and p.z > 0.0:
		current_zone = "STREAM CORNER"
	elif p.x > 2.1 and p.z > 0.0:
		current_zone = "KITCHENETTE"
	elif p.x < -1.0 and p.z < -1.5:
		current_zone = "VANITY"
	elif p.x > 2.2 and p.z < -1.4:
		current_zone = "ENTRYWAY"
	else:
		current_zone = "LOUNGE NOOK"
	if active and current_zone != last_zone:
		last_zone = current_zone
		state.hype = clampf(state.hype + 2.5, 0.0, 100.0)
		_add_chat("shotcaller", "new angle: " + current_zone.to_lower())
		_record_audience_event(
			"room_entered", _audience_zone_id(current_zone), "room", "entered", "active_view",
			["camera_angle"], 0.28
		)
	if active and not ui_paused:
		state.appeal = clampf(state.appeal + (_framing_score() - state.appeal) * delta * 0.035, 0.0, 100.0)


func _framing_score() -> float:
	var score := 44.0
	if room_lights.ring:
		score += 18.0
	if room_lights.neon:
		score += 12.0
	if current_zone == "STREAM CORNER":
		score += 20.0
	elif current_zone == "VANITY" and room_lights.vanity:
		score += 14.0
	elif current_zone == "KITCHENETTE" and room_lights.kitchen:
		score += 12.0
	elif current_zone == "ENTRYWAY":
		score += 5.0
	elif current_zone == "LOUNGE NOOK" and room_lights.neon:
		score += 12.0
	return clampf(score, 0.0, 100.0)


func _on_interacted(id: String) -> void:
	if not active or ui_paused or not interactions.has(id):
		return
	var data: Dictionary = interactions[id]
	if interaction_cooldowns.has(id) and elapsed - float(interaction_cooldowns[id]) < float(data.cooldown):
		_record_audience_event(
			"interaction_repeated", _audience_zone_id(current_zone), id, "repeated", "cooldown_blocked",
			["repeated_behavior"], 0.66
		)
		_apply_effects({"hype": -4, "viewers": -20})
		_show_toast("CHAT HAS SEEN THIS BIT")
		_add_chat("mod_moss", "maybe give that bit a minute")
		return
	var first_interaction := not interaction_cooldowns.has(id)
	interaction_cooldowns[id] = elapsed
	if data.has("minigame"):
		_record_audience_event(
			"object_interacted", _audience_zone_id(current_zone), id, "started", "minigame_pending",
			["interactive_object"], 0.52
		)
		_begin_minigame(data.minigame)
		return
	if id == "ring":
		room_lights.ring = not room_lights.ring
		ring_light.visible = room_lights.ring
	if id == "neon":
		room_lights.neon = not room_lights.neon
		neon_light.visible = room_lights.neon
		_set_live_sign_illuminated(room_lights.neon)
	_perform_content(id, data.effects, data.toast)
	var interaction_result := "completed"
	var interaction_action := "used"
	if id == "ring":
		interaction_action = "toggled"
		interaction_result = "enabled" if room_lights.ring else "disabled"
	elif id == "neon":
		interaction_action = "toggled"
		interaction_result = "enabled" if room_lights.neon else "disabled"
	_record_audience_event(
		"object_interacted", _audience_zone_id(current_zone), id, interaction_action, interaction_result,
		["interactive_object"], 0.48
	)
	if id == "clue" and first_interaction:
		_record_audience_event(
			"hidden_object_discovered", _audience_zone_id(current_zone), id, "discovered", "clue_revealed",
			["discovery", "unresolved_mystery"], 0.86
		)


func _perform_content(id: String, effects: Dictionary, message: String) -> void:
	var adjusted := effects.duplicate()
	if content_history.size() > 0 and content_history.back() == id:
		adjusted.hype = float(adjusted.get("hype", 0)) - 7.0
		adjusted.viewers = float(adjusted.get("viewers", 0)) - 45.0
	content_history.append(id)
	if content_history.size() > 6:
		content_history.pop_front()
	_apply_effects(adjusted)
	_show_toast(message)
	_add_chat("clipfarm", _reaction_for(id))


func _apply_effects(effects: Dictionary) -> void:
	for key in ["hype", "stamina", "controversy", "quality", "appeal", "chaos"]:
		if effects.has(key):
			state[key] = clampf(float(state[key]) + float(effects[key]), 0.0, 100.0)
	for key in ["viewers", "money"]:
		if effects.has(key):
			state[key] = maxf(0.0, float(state[key]) + float(effects[key]))
	if effects.has("clips"):
		state.clips += int(effects.clips)
	state.peak_viewers = maxf(state.peak_viewers, state.viewers)


func _reaction_for(id: String) -> String:
	var reactions := {
		"computer": "THE PIXELS HAVE RETURNED",
		"ring": "ring light diff is undefeated",
		"camera": "new angle just dropped",
		"stove": "THE PAN HAS AN EDIT NOW",
		"food": "oh no the snack discourse begins",
		"sink": "DISHWASHING ARC. WE USED TO PRAY FOR THIS",
		"phone": "PUT THE PHONE DOWN (keep reading)",
		"mirror": "FIT CHECK CLEARED THE CHAT POLL",
		"neon": "the cyan LIVE sign is carrying production",
		"clue": "02:17 AGAIN?? chat, the thread is officially a plot device",
		"door": "THE TAPPER LORE DEEPENS",
		"couch": "teal couch intermission unlocked",
		"mic": "that note broke containment"
	}
	return reactions.get(id, "content has occurred, technically")


func _begin_minigame(type: String) -> void:
	minigame_type = type
	minigame_position = randf_range(0.05, 0.3)
	minigame_direction = 1.0
	ui_paused = true
	player.set_controls_enabled(false)
	prompt_panel.hide()
	mini_panel.show()
	if type == "cook":
		mini_title.text = "FLIP IT AT THE PERFECT MOMENT"
		mini_copy.text = "Press SPACE when the marker is between 58 and 74."
	else:
		mini_title.text = "TIME THE STEALTHY DOOR CHECK"
		mini_copy.text = "Press SPACE when the marker is between 26 and 42."


func _update_minigame(delta: float) -> void:
	minigame_position += minigame_direction * delta * 0.78
	if minigame_position > 0.98 or minigame_position < 0.02:
		minigame_direction *= -1.0
	mini_track.value = minigame_position * 100.0


func _resolve_minigame() -> void:
	var type := minigame_type
	var perfect := false
	if type == "cook":
		perfect = minigame_position >= 0.58 and minigame_position <= 0.74
	else:
		perfect = minigame_position >= 0.26 and minigame_position <= 0.42
	minigame_type = ""
	mini_panel.hide()
	ui_paused = false
	player.set_controls_enabled(true)
	_on_target_changed(current_target_label)
	if type == "cook":
		_perform_content("stove",
			{"hype": 17 if perfect else -8, "stamina": 12 if perfect else 5, "viewers": 190 if perfect else 35, "controversy": 0 if perfect else 8, "clips": 1 if perfect else 0},
			"PERFECT FLIP" if perfect else "BURNT, BUT WATCHABLE")
	else:
		_perform_content("door",
			{"hype": 15 if perfect else 8, "controversy": -4 if perfect else 14, "viewers": 145 if perfect else 95, "chaos": 0 if perfect else 18, "clips": 1 if perfect else 0},
			"CRISIS HANDLED" if perfect else "NEIGHBOR LORE ESCALATES")
	var minigame_object := "stove" if type == "cook" else "door"
	_record_audience_event(
		"major_minigame_result", _audience_zone_id(current_zone), minigame_object,
		type, "perfect" if perfect else "missed_window",
		["minigame", "successful" if perfect else "imperfect"], 0.84 if perfect else 0.69
	)


func _show_event() -> void:
	current_event = events[event_index % events.size()]
	event_index += 1
	ui_paused = true
	player.set_controls_enabled(false)
	prompt_panel.hide()
	event_deadline = elapsed + 12.0
	event_tag.text = current_event.tag
	event_title.text = current_event.title
	event_body.text = current_event.body
	event_timer.text = "12s"
	for child in event_choices.get_children():
		event_choices.remove_child(child)
		child.queue_free()
	for i in range(2):
		var choice = current_event.choices[i]
		var button := Button.new()
		button.name = "Choice%d" % (i + 1)
		button.text = "[%d]  %s\n      %s" % [i + 1, choice[0], choice[1]]
		button.custom_minimum_size = Vector2(205, 72)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.clip_text = false
		_style_button(button, "choice_safe" if i == 0 else "choice_risk", 72)
		button.pressed.connect(_choose_event.bind(i))
		event_choices.add_child(button)
	event_panel.show()
	_reveal_panel(event_panel)
	if event_choices.get_child_count() > 0:
		(event_choices.get_child(0) as Button).grab_focus()


func _choose_event(index: int) -> void:
	if current_event.is_empty():
		return
	var choice = current_event.choices[index]
	_apply_effects(choice[2])
	_add_chat("mod_moss", "Streamer chose: " + choice[0], false, "choice")
	var choice_effects: Dictionary = choice[2]
	var choice_importance := 0.82 if int(choice_effects.get("clips", 0)) > 0 else 0.58
	_record_audience_event(
		"moderator_choice_made", _audience_zone_id(current_zone), str(current_event.get("tag", "stream_event")),
		str(choice[0]), "choice_%d" % (index + 1), ["scripted_event"], choice_importance
	)
	if float(choice_effects.get("chaos", 0.0)) > 0.0:
		_record_audience_event(
			"player_selected_chaos", _audience_zone_id(current_zone), "stream_event", str(choice[0]), "chaos",
			["player_choice"], choice_importance
		)
	elif float(choice_effects.get("controversy", 0.0)) < 0.0 or float(choice_effects.get("quality", 0.0)) > 0.0:
		_record_audience_event(
			"player_selected_calm", _audience_zone_id(current_zone), "stream_event", str(choice[0]), "calm",
			["player_choice"], choice_importance
		)
	if int(choice[2].get("clips", 0)) > 0:
		_show_toast("CLIP-WORTHY DECISION")
	current_event = {}
	event_panel.hide()
	ui_paused = false
	player.set_controls_enabled(true)
	_on_target_changed(current_target_label)
	next_event = elapsed + maxf(22.0, 38.0 - state.chaos * 0.14)


func _donation() -> void:
	var amount: int = [2, 3, 5, 10, 20].pick_random()
	state.money += amount
	state.hype = clampf(state.hype + 1.0, 0.0, 100.0)
	_add_chat("DONATION +$%d" % amount, [
		"open the door, coward",
		"for the LIVE sign electric bill",
		"put this toward cable management",
		"stay awake, legend",
		"the plant asked me to send this"
	].pick_random(), true)
	var donation_tier := "large" if amount >= 20 else "medium" if amount >= 10 else "small"
	_record_audience_event(
		"donation_received", _audience_zone_id(current_zone), "live_chat", "received", donation_tier,
		["audience_support"], 0.38 if amount < 20 else 0.55
	)


func _get_ending() -> String:
	if state.stamina <= 0.0:
		return "collapse"
	if state.controversy >= 100.0:
		return "cancelled"
	if state.hype <= 0.0 or state.viewers < 50.0:
		return "bored"
	if state.quality <= 0.0:
		return "offline"
	if elapsed >= RUN_DURATION:
		return "success"
	return ""


func _end_game(type: String) -> void:
	active = false
	ui_paused = true
	player.set_controls_enabled(false)
	var endings := {
		"success": ["YOU MADE IT TO DAWN.", "Against all odds, the apartment survived. So did your brand."],
		"bored": ["CHAT WANDERED OFF.", "The room got quiet. Somewhere, a cooking stream gained 1,200 viewers."],
		"cancelled": ["THE BIT WENT TOO FAR.", "Your mod pulled the plug. The apology-notes draft is already open."],
		"collapse": ["YOU BECAME THE CONTENT.", "The final clip is you falling asleep into a decorative pillow."],
		"offline": ["THE WI-FI GAVE UP FIRST.", "The router blinked one final time and chose peace."]
	}
	ending_title.text = endings[type][0]
	ending_body.text = endings[type][1]
	ending_stats.text = "PEAK  %s     EARNED  $%d     CLIPS  %d" % [_format_number(state.peak_viewers), int(state.money), int(state.clips)]
	ending_panel.show()
	if audience_canon_recap_panel:
		audience_canon_recap_panel.call("show_loading")
	if audience_canon_manager:
		audience_canon_manager.call("set_selected_vibe", _audience_selected_vibe())
		audience_canon_manager.call("finish_session", elapsed, _audience_stat_snapshot(), type)
	elif audience_canon_recap_panel:
		audience_canon_recap_panel.call("show_fallback")


func _build_audience_canon() -> void:
	audience_canon_manager = AUDIENCE_CANON_MANAGER_SCRIPT.new()
	audience_canon_manager.name = "AudienceCanonManager"
	add_child(audience_canon_manager)
	audience_canon_manager.connect("canonization_started", _on_audience_canonization_started)
	audience_canon_manager.connect("canonization_finished", _on_audience_canonization_finished)
	audience_canon_manager.connect("recall_ready", _on_audience_canon_recall_ready)
	audience_canon_manager.connect("non_sensitive_error", _on_audience_canon_error)

	var configured_mode := str(ProjectSettings.get_setting("audience_canon/runtime_mode", "scripted"))
	var environment_mode := OS.get_environment("AUDIENCE_CANON_CLIENT_MODE").strip_edges().to_lower()
	if not environment_mode.is_empty():
		configured_mode = environment_mode
	var endpoint := str(ProjectSettings.get_setting(
		"audience_canon/backend_endpoint",
		"http://127.0.0.1:8787/api/audience/canonize"
	))
	var environment_endpoint := OS.get_environment("AUDIENCE_CANON_ENDPOINT").strip_edges()
	if not environment_endpoint.is_empty():
		endpoint = environment_endpoint
	audience_canon_manager.call("configure_runtime", configured_mode, endpoint)

	audience_canon_recap_panel = AUDIENCE_CANON_RECAP_PANEL_SCRIPT.new()
	hud.add_child(audience_canon_recap_panel)
	audience_canon_recap_panel.connect("restart_requested", _reset_state)


func _on_audience_canonization_started(_session_id: String) -> void:
	if audience_canon_recap_panel:
		audience_canon_recap_panel.call("show_loading")


func _on_audience_canonization_finished(result: Dictionary) -> void:
	audience_canon_last_result = result.duplicate(true)
	if audience_canon_recap_panel:
		audience_canon_recap_panel.call("show_result", result, str(result.get("source", "validated")))


func _on_audience_canon_recall_ready(recall: Dictionary) -> void:
	audience_canon_pending_recall = recall.duplicate(true)
	call_deferred("_present_audience_canon_recall")


func _present_audience_canon_recall() -> void:
	if not active or audience_canon_pending_recall.is_empty():
		return
	var callbacks: Variant = audience_canon_pending_recall.get("viewer_callbacks", [])
	if not callbacks is Array or callbacks.is_empty():
		audience_canon_pending_recall.clear()
		return
	_add_chat("system", "A regular remembers something from the last stream.", false, "system")
	for callback_value in (callbacks as Array).slice(0, 2):
		if callback_value is Dictionary:
			var callback: Dictionary = callback_value
			_add_chat(str(callback.get("viewer_id", "viewer")), str(callback.get("callback_line", "")))
	audience_canon_pending_recall.clear()


func _on_audience_canon_error(code: String) -> void:
	var allowed_codes := [
		"backend_unavailable", "backend_rejected", "backend_response_too_large",
		"configuration_unavailable", "invalid_model_output", "malformed_response",
		"model_timeout", "request_start_failed", "transport_failure", "validation_failed",
	]
	var safe_code := code if code in allowed_codes else "canonization_failed"
	push_warning("Audience canon used a safe fallback (%s)." % safe_code)


func _record_audience_event(
	event_type: String,
	room_id: String,
	object_id: String,
	action: String,
	result: String,
	tags: Array = [],
	importance_hint := 0.5
) -> void:
	if not audience_canon_manager:
		return
	audience_canon_manager.call(
		"record_verified_event", event_type, elapsed, room_id, object_id, action, result,
		_audience_stat_snapshot(), tags, importance_hint
	)


func _audit_audience_thresholds() -> void:
	if float(state.stamina) <= 20.0 and not audience_canon_thresholds.has("stamina_critical"):
		audience_canon_thresholds["stamina_critical"] = true
		_record_audience_event(
			"stamina_critical", _audience_zone_id(current_zone), "stamina", "fell_below_threshold", "critical",
			["low_stamina"], 0.82
		)
	if float(state.hype) >= 80.0 and not audience_canon_thresholds.has("hype_high"):
		audience_canon_thresholds["hype_high"] = true
		_record_audience_event(
			"hype_high", _audience_zone_id(current_zone), "hype", "reached_threshold", "high",
			["high_hype"], 0.76
		)
	if float(state.controversy) >= 75.0 and not audience_canon_thresholds.has("controversy_high"):
		audience_canon_thresholds["controversy_high"] = true
		_record_audience_event(
			"controversy_high", _audience_zone_id(current_zone), "controversy", "reached_threshold", "high",
			["high_controversy"], 0.84
		)


func _audience_stat_snapshot() -> Dictionary:
	return {
		"stamina": clampi(roundi(float(state.get("stamina", 0.0))), 0, 100),
		"hype": clampi(roundi(float(state.get("hype", 0.0))), 0, 100),
		"controversy": clampi(roundi(float(state.get("controversy", 0.0))), 0, 100),
		"viewers": maxi(0, roundi(float(state.get("viewers", 0.0)))),
	}


func _audience_zone_id(zone: String) -> String:
	var zone_ids := {
		"STREAM CORNER": "stream_corner",
		"KITCHENETTE": "kitchen",
		"VANITY": "vanity",
		"ENTRYWAY": "entryway",
		"LOUNGE NOOK": "lounge",
	}
	return str(zone_ids.get(zone, "apartment"))


func _audience_local_time_bucket() -> String:
	var hour := int(Time.get_time_dict_from_system().get("hour", 23))
	if hour >= 5 and hour < 12:
		return "morning"
	if hour >= 12 and hour < 18:
		return "daytime"
	if hour >= 18 and hour < 22:
		return "evening"
	return "late_night"


func _audience_selected_vibe() -> String:
	var chaos := float(state.get("chaos", 0.0))
	if chaos >= 45.0:
		return "chaos"
	if chaos <= 15.0:
		return "calm"
	return "balanced"


func _build_environment() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#080d12")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8b9c99")
	env.ambient_light_energy = 0.52
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.34
	environment.environment = env
	add_child(environment)

	var moon := DirectionalLight3D.new()
	moon.name = "CoastalMoonFill"
	moon.light_color = Color("#bdcbc7")
	moon.light_energy = 0.18
	moon.rotation_degrees = Vector3(-48, -34, 0)
	moon.shadow_enabled = false
	add_child(moon)

	# Broad, low-energy fills establish midtones. They are authored as indirect
	# sources so cyan fixtures can remain accents instead of carrying exposure.
	_add_omni("WarmIndirectRoomBase", Vector3(-0.65, 2.58, 0.15), Color("#ffd1a6"), 0.46, 8.0, false)
	_add_omni("NeutralMidtoneFill", Vector3(0.55, 1.82, -0.15), Color("#d8dfda"), 0.32, 8.6, false)
	_add_omni("StreamerSoftFill", Vector3(-4.0, 1.72, 2.95), Color("#d9ded8"), 0.55, 4.2, false)
	_add_omni("KitchenSoftFill", Vector3(3.72, 1.72, 3.45), Color("#ffe0bd"), 0.34, 4.0, false)
	_add_omni("EntrySoftFill", Vector3(4.35, 1.65, -3.15), Color("#d6ddd9"), 0.27, 4.2, false)


func _build_apartment() -> void:
	# Architectural shell: deep matte walls and warm dark timber establish the coastal-night loft.
	_add_box("Floor", Vector3(12, 0.18, 10), Vector3(0, -0.1, 0), Color("#2b211c"), true)
	_add_box("Ceiling", Vector3(12, 0.16, 10), Vector3(0, 3.35, 0), Color("#101820"), true)
	_add_box("NorthWall", Vector3(12, 3.5, 0.18), Vector3(0, 1.65, -5), Color("#0b1c27"), true)
	_add_box("SouthWall", Vector3(12, 3.5, 0.18), Vector3(0, 1.65, 5), Color("#10232b"), true)
	_add_box("WestWall", Vector3(0.18, 3.5, 10), Vector3(-6, 1.65, 0), Color("#102832"), true)
	_add_box("EastWall", Vector3(0.18, 3.5, 10), Vector3(6, 1.65, 0), Color("#111c25"), true)
	# The former warm driftwood strip read as a room-sized orange collision
	# outline. Keep proper architectural trim, but let it recede into the shell.
	_add_box_material("BaseboardNorth", Vector3(11.7, 0.12, 0.08), Vector3(0, 0.06, -4.87), MAT_CHARCOAL)
	_add_box_material("BaseboardSouth", Vector3(11.7, 0.12, 0.08), Vector3(0, 0.06, 4.87), MAT_CHARCOAL)
	_add_box_material("BaseboardWest", Vector3(0.08, 0.12, 9.7), Vector3(-5.87, 0.06, 0), MAT_CHARCOAL)
	_add_box_material("BaseboardEast", Vector3(0.08, 0.12, 9.7), Vector3(5.87, 0.06, 0), MAT_CHARCOAL)

	# Low-profile timber battens break up the ceiling plane without acting as
	# overhead illumination.
	var batten_positions := [-4.5, -1.5, 1.5, 4.5]
	for batten_index in range(batten_positions.size()):
		var x_pos: float = batten_positions[batten_index]
		_add_box_material(
			"CeilingTimberBatten_%02d" % batten_index, Vector3(0.075, 0.08, 9.9),
			Vector3(x_pos, 3.23, 0), MAT_WALNUT)

	# Concealed cove emitters provide the indirect ambient layer without visible diode strips.
	_add_box("CoveFasciaNorth", Vector3(11.55, 0.14, 0.12), Vector3(0, 2.83, -4.78), MIDNIGHT_NAVY)
	_add_box("CoveLEDNorth", Vector3(11.25, 0.025, 0.028), Vector3(0, 2.86, -4.86), NEON_CYAN, false, true)
	_add_box("CoveFasciaWest", Vector3(0.12, 0.14, 9.55), Vector3(-5.78, 2.83, 0), MIDNIGHT_NAVY)
	_add_box("CoveLEDWest", Vector3(0.028, 0.025, 9.25), Vector3(-5.86, 2.86, 0), OCEAN_TEAL, false, true)
	_add_omni("CoveCyanBounce", Vector3(-1.2, 2.72, -3.85), NEON_CYAN, 0.34, 7.0, false)
	_add_omni("CoveSeafoamBounce", Vector3(-4.8, 2.45, 0.2), SEAFOAM_GREEN, 0.24, 5.4, false)

	# East-wall night window gives the room a cool depth layer and a believable loft edge.
	_add_box("WindowGlass", Vector3(0.025, 1.75, 2.7), Vector3(5.88, 2.02, 0.1), Color("#061722"))
	_add_box("WindowFrameTop", Vector3(0.08, 0.07, 2.9), Vector3(5.83, 2.92, 0.1), BLACKENED_METAL)
	_add_box("WindowFrameBottom", Vector3(0.08, 0.07, 2.9), Vector3(5.83, 1.12, 0.1), BLACKENED_METAL)
	_add_box("WindowMullion", Vector3(0.08, 1.8, 0.06), Vector3(5.82, 2.02, 0.1), BLACKENED_METAL)
	_add_box_material("WindowCurtainNorth", Vector3(0.07, 2.02, 0.32), Vector3(5.78, 2.0, -1.48), MAT_MIDNIGHT_WOVEN)
	_add_box_material("WindowCurtainSouth", Vector3(0.07, 2.02, 0.32), Vector3(5.78, 2.0, 1.68), MAT_MIDNIGHT_WOVEN)
	_add_box_material("WindowValance", Vector3(0.07, 0.10, 3.50), Vector3(5.78, 2.96, 0.1), MAT_MIDNIGHT_WOVEN)
	_add_box_material("WindowSill", Vector3(0.16, 0.1, 3.05), Vector3(5.75, 1.08, 0.1), MAT_WALNUT)
	_add_omni("WindowMoonBounce", Vector3(5.1, 2.15, 0.1), SOFT_AQUA, 0.2, 4.0, false)

	# Subtle wear and floor variation keep the blockout inhabited without filling the walk paths.
	for seam_index in range(5):
		var z_pos: float = [-3.6, -1.6, 0.4, 2.4, 4.4][seam_index]
		var floor_guide := _add_box(
			"FloorBoardGuide_%02d" % seam_index,
			Vector3(11.45, 0.006, 0.012), Vector3(0, 0.005, z_pos), Color("#171513"))
		DEBUG_OVERLAY_POLICY.register_visual(floor_guide, show_debug_overlays)
	_add_box("DeskChairWear", Vector3(1.5, 0.008, 1.05), Vector3(-4.0, 0.008, 2.85), Color("#342a24"))
	_add_box("KitchenWear", Vector3(1.25, 0.008, 0.5), Vector3(3.75, 0.008, 3.35), Color("#3a2d25"))
	_add_box("EntryScuff", Vector3(0.55, 0.008, 0.32), Vector3(4.65, 0.008, -3.95), Color("#241d1a"))

	_build_stream_corner_details()
	_build_kitchen_details()
	_build_lounge_details()
	_build_vanity_details()
	_build_entry_details()


func _build_stream_corner_details() -> void:
	# A textile-backed slat panel gives the workstation a finished broadcast wall.
	_add_box_material(
		"StreamerWallTextilePanel", Vector3(2.65, 1.36, 0.035),
		Vector3(-4.05, 1.78, 4.87), MAT_MIDNIGHT_WOVEN)
	for x_pos in [-5.32, -4.68, -4.04, -3.4, -2.78]:
		_add_box_material(
			"StreamerWallWalnutSlat", Vector3(0.055, 1.38, 0.04),
			Vector3(x_pos, 1.78, 4.84), MAT_WALNUT)

	# Selected creator setup: real normalized kit assets replace the primitive blockout heroes.
	_add_asset_scene(
		"res://coastal_teal_rebuild/Supporting/Desk/CoastalTeal_Streamer_Desk_v3_A_Walnut_Black_Cyan.tscn",
		"SelectedWalnutStreamerDesk", Vector3(-4.05, 0, 4.08))
	_add_asset_scene(
		"res://coastal_teal_rebuild/StreamerChair/Variants/CoastalTeal_StreamerChair_B_Teal_Circuit.tscn",
		"SelectedTealCircuitChair", Vector3(-4.05, 0, 2.78), Vector3(0, 180, 0))
	_add_box("DeskRug", Vector3(2.45, 0.012, 1.8), Vector3(-4.05, 0.012, 3.08), Color("#123b42"))
	_add_box("DeskMat", Vector3(1.18, 0.012, 0.42), Vector3(-4.02, 0.77, 3.72), CHARCOAL)

	for monitor_data in [
		["LeftMonitor", Vector3(-4.42, 0.77, 4.02), Vector3(0, -7, 0)],
		["RightMonitor", Vector3(-3.76, 0.77, 4.02), Vector3(0, 7, 0)]
	]:
		_add_asset_scene(
			"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Gaming_Monitor_Selected.tscn",
			monitor_data[0], monitor_data[1], monitor_data[2], Vector3.ONE, false)
	_add_asset_scene(
		"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Gaming_Keyboard_Selected.tscn",
		"SelectedKeyboard", Vector3(-4.05, 0.79, 3.68), Vector3.ZERO, Vector3.ONE, false)
	_add_asset_scene(
		"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Headset_A_Teal_Black.tscn",
		"SelectedHeadset", Vector3(-4.82, 0.79, 3.73), Vector3(0, -18, 0), Vector3.ONE, false)
	_add_asset_scene(
		"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Webcam_A_Cyan_Glass.tscn",
		"SelectedWebcam", Vector3(-4.1, 1.29, 4.0), Vector3.ZERO, Vector3.ONE, false)
	_add_asset_scene(
		"res://coastal_teal_rebuild/Props/StreamerSetup/CoastalTeal_Retro_Microphone_Selected.tscn",
		"SelectedDeskMicrophone", Vector3(-3.3, 0.78, 3.7), Vector3(0, -12, 0), Vector3.ONE, false)
	_add_interaction_proxy("computer", "STREAM CONTROLS", Vector3(1.35, 0.68, 0.28), Vector3(-4.08, 1.06, 4.0))
	_add_interaction_proxy("mic", "CREATOR MICROPHONE", Vector3(0.34, 0.48, 0.34), Vector3(-3.3, 0.98, 3.7))

	# Ring light and gameplay camera keep framing as a physical, actionable system.
	_add_interactable_ring_light()
	_add_asset_scene(
		"res://coastal_teal_rebuild/Decor/SourceModels/camera_cc0.glb",
		"CreatorCameraCC0", Vector3(-2.18, 1.43, 2.62), Vector3(0, 180, 0), Vector3.ONE, false)
	_add_box("CameraTripod", Vector3(0.055, 1.18, 0.055), Vector3(-2.18, 0.84, 2.62), BLACKENED_METAL)
	_add_box("TripodFootA", Vector3(0.04, 0.04, 0.58), Vector3(-2.18, 0.23, 2.58), BLACKENED_METAL)
	_add_box("TripodFootB", Vector3(0.58, 0.04, 0.04), Vector3(-2.18, 0.23, 2.58), BLACKENED_METAL)
	_add_interaction_proxy("camera", "CAMERA FRAMING", Vector3(0.52, 0.46, 0.52), Vector3(-2.18, 1.5, 2.62))

	# Concealed desk and monitor LEDs add depth instead of flooding the room.
	_add_box("MonitorBackLED", Vector3(1.35, 0.035, 0.025), Vector3(-4.08, 1.07, 4.17), NEON_CYAN, false, true)
	_add_omni("MonitorBounce", Vector3(-4.05, 1.25, 3.35), NEON_CYAN, 0.3, 3.0, false)

	# Acoustic treatment gives the stream wall professional visual rhythm.
	for row in range(2):
		for column in range(3):
			_add_box("AcousticPanel", Vector3(0.055, 0.48, 0.58),
				Vector3(-5.84, 1.45 + row * 0.54, 2.05 + column * 0.66),
				OCEAN_TEAL if (row + column) % 2 == 0 else MIDNIGHT_NAVY)

	# Authored shelf cluster: books, creator award, plant, and an old camera body.
	_add_asset_scene(
		"res://coastal_teal_rebuild/Supporting/Shelf/CoastalTeal_Shelf_Set_v3_B_Walnut_Driftwood.tscn",
		"CreatorDisplayShelf", Vector3(-5.68, 0.96, 0.92), Vector3(0, -90, 0), Vector3.ONE, false)
	_add_asset_scene(
		"res://coastal_teal_rebuild/Decor/Scenes/ShelfDecorCluster.tscn",
		"CreatorShelfDecorCluster", Vector3(-5.65, 1.595, 0.38), Vector3(0, -90, 0), Vector3.ONE, false)

	# Workstation-specific mundane clutter and managed cabling.
	_add_asset_scene(
		"res://coastal_teal_rebuild/Decor/Scenes/FramedPoster_Music.tscn",
		"WorkstationMusicPoster", Vector3(-5.84, 2.4, 4.02), Vector3(0, 90, 0), Vector3(1.05, 1.05, 1.05), false)
	_add_box("CableTray", Vector3(1.28, 0.11, 0.16), Vector3(-4.06, 0.56, 4.34), BLACKENED_METAL)
	for x_pos in [-4.43, -3.78]:
		_add_box("ManagedCable", Vector3(0.025, 0.55, 0.025), Vector3(x_pos, 0.64, 4.28), BLACKENED_METAL)
	_add_box("PowerStrip", Vector3(0.58, 0.08, 0.14), Vector3(-4.05, 0.12, 4.31), CHARCOAL)


func _build_kitchen_details() -> void:
	# Matte midnight cabinetry and walnut counters define the supporting kitchen zone.
	_add_box("KitchenBase", Vector3(4.15, 0.9, 0.72), Vector3(3.72, 0.45, 4.38), MIDNIGHT_NAVY, true)
	_add_box("WalnutCounter", Vector3(4.25, 0.08, 0.82), Vector3(3.72, 0.94, 4.34), WALNUT)
	for i in range(4):
		_add_box("LowerCabinet", Vector3(0.9, 0.7, 0.04), Vector3(2.32 + i * 0.94, 0.47, 3.99), CABINET_FACE)
		_add_box("CabinetPull", Vector3(0.3, 0.025, 0.035), Vector3(2.32 + i * 0.94, 0.61, 3.96), BRUSHED_STEEL)
	for i in range(3):
		_add_box("UpperCabinet", Vector3(1.08, 0.82, 0.43), Vector3(2.58 + i * 1.2, 2.15, 4.58), MIDNIGHT_NAVY)
		_add_box("UpperCabinetInset", Vector3(0.94, 0.68, 0.025), Vector3(2.58 + i * 1.2, 2.15, 4.35), CABINET_FACE)
		_add_box("UpperCabinetPull", Vector3(0.28, 0.025, 0.025), Vector3(2.58 + i * 1.2, 1.87, 4.31), BRUSHED_STEEL)
	_add_box("Backsplash", Vector3(4.05, 0.66, 0.035), Vector3(3.72, 1.34, 4.7), Color("#0b4b54"))
	for tile in range(7):
		_add_box("BacksplashGrout", Vector3(0.015, 0.62, 0.012), Vector3(1.82 + tile * 0.62, 1.34, 4.675), Color("#173640"))
	_add_box("UnderCabinetFascia", Vector3(3.72, 0.12, 0.12), Vector3(3.72, 1.7, 4.36), CHARCOAL)
	_add_box("WarmUnderCabinetLED", Vector3(3.5, 0.022, 0.025), Vector3(3.72, 1.65, 4.28), WARM_AMBER, false, true)

	# Back-counter interactions remain physical and readable without oversized primitive props.
	_add_box("InductionHob", Vector3(1.08, 0.035, 0.58), Vector3(4.75, 1.0, 4.28), Color("#071116"))
	for x_offset in [-0.3, 0.3]:
		for z_offset in [-0.14, 0.14]:
			_add_torus("HobRing", 0.075, 0.105, Vector3(4.75 + x_offset, 1.025, 4.28 + z_offset), OCEAN_TEAL)
	_add_interaction_proxy("stove", "MIDNIGHT INDUCTION HOB", Vector3(1.15, 0.24, 0.68), Vector3(4.75, 1.04, 4.28))

	_add_box("SinkBasin", Vector3(0.9, 0.08, 0.5), Vector3(3.5, 0.98, 4.28), BRUSHED_STEEL)
	_add_cylinder("SinkFaucet", 0.035, 0.44, Vector3(3.5, 1.2, 4.55), BLACKENED_METAL)
	_add_torus("SinkArc", 0.12, 0.155, Vector3(3.5, 1.42, 4.46), BLACKENED_METAL, Vector3(0, 0, 90))
	_add_interaction_proxy("sink", "SINK OF CONSEQUENCES", Vector3(1.0, 0.34, 0.65), Vector3(3.5, 1.04, 4.3))

	# Island and stools create the authored kitchen camera angle and a clear foreground edge.
	_add_box("KitchenIsland", Vector3(3.08, 0.88, 0.84), Vector3(3.72, 0.44, 2.42), CHARCOAL, true)
	_add_box("IslandWalnutTop", Vector3(3.22, 0.08, 0.96), Vector3(3.72, 0.92, 2.42), WALNUT)
	_add_box("IslandCyanReveal", Vector3(2.72, 0.025, 0.028), Vector3(3.72, 0.22, 2.035), NEON_CYAN, false, true)
	_add_box("IslandRevealFascia", Vector3(2.9, 0.12, 0.065), Vector3(3.72, 0.2, 1.985), CHARCOAL)
	_add_omni("IslandCyanBounce", Vector3(3.72, 0.38, 1.83), NEON_CYAN, 0.23, 3.0, false)
	for stool_data in [
		["IndustrialStoolA", Vector3(3.15, 0, 1.56)],
		["IndustrialStoolB", Vector3(4.28, 0, 1.56)]
	]:
		_add_asset_scene(
			"res://coastal_teal_rebuild/Supporting/BarStool/CoastalTeal_Bar_Stool_Industrial_Selected.tscn",
			stool_data[0], stool_data[1], Vector3(0, 180, 0))

	# A camera-readable CC0 snack cluster keeps the island's right half open.
	_add_asset_scene(
		"res://coastal_teal_rebuild/Decor/Scenes/KitchenIslandSnackCluster.tscn",
		"KitchenIslandSnackCluster", Vector3(2.72, 0.98, 2.38), Vector3.ZERO, Vector3.ONE, false)
	_add_interaction_proxy("food", "MIDNIGHT SNACK", Vector3(0.72, 0.34, 0.62), Vector3(2.7, 1.08, 2.4))

	# Fridge and preparation cluster add believable kitchen routine.
	_add_box("Fridge", Vector3(0.92, 2.18, 0.72), Vector3(5.35, 1.09, 4.15), BRUSHED_STEEL, true)
	_add_box("FridgeDoor", Vector3(0.82, 1.94, 0.045), Vector3(5.35, 1.12, 3.77), CHARCOAL)
	_add_box("FridgeHandle", Vector3(0.035, 0.62, 0.035), Vector3(5.65, 1.22, 3.72), BRUSHED_STEEL)
	_add_asset_scene(
		"res://coastal_teal_rebuild/gameplay_cleanup/props/CoastalCuttingBoard.tscn",
		"SelectedCoastalCuttingBoard", Vector3(2.35, 0.985, 4.56), Vector3.ZERO, Vector3.ONE, false)
	_add_asset_scene(
		"res://coastal_teal_rebuild/Decor/Scenes/KitchenPrepCluster.tscn",
		"KitchenPrepCluster", Vector3(2.82, 0.99, 4.27), Vector3.ZERO, Vector3.ONE, false)
	_add_box("KitchenDishTowel", Vector3(0.42, 0.5, 0.022), Vector3(3.05, 0.53, 3.95), SOFT_AQUA)
	for seam_y in [0.35, 0.43]:
		_add_box("DishTowelStripe", Vector3(0.38, 0.016, 0.008), Vector3(3.05, seam_y, 3.934), OCEAN_TEAL)
	_add_cylinder("Kettle", 0.18, 0.34, Vector3(2.25, 1.15, 4.23), CHARCOAL)
	for i in range(3):
		var jar_height := 0.22 + i * 0.04
		_add_cylinder("PantryJar", 0.075, jar_height, Vector3(2.66 + i * 0.21, 0.98 + jar_height * 0.5, 4.4), WARM_CREAM)
	_add_sphere("KitchenHerb", 0.2, Vector3(4.08, 1.9, 4.32), FOLIAGE_GREEN)
	_add_cylinder("KitchenHerbPot", 0.11, 0.18, Vector3(4.08, 1.76, 4.32), DRIFTWOOD_TAUPE)

	# Two warm pendants read as practical fixtures; one controlled light supplies their gameplay illumination.
	for x_pos in [3.15, 4.3]:
		_add_cylinder("PendantCord", 0.012, 0.54, Vector3(x_pos, 2.97, 2.42), BLACKENED_METAL)
		_add_cylinder("PendantShade", 0.19, 0.28, Vector3(x_pos, 2.62, 2.42), WARM_CREAM)
		_add_cylinder("PendantBulb", 0.065, 0.11, Vector3(x_pos, 2.46, 2.42), WARM_AMBER, false, true)
	kitchen_light = _add_omni("KitchenPracticalGlow", Vector3(3.72, 2.38, 2.72), WARM_AMBER, 0.8, 4.3, true)


func _build_lounge_details() -> void:
	# Both candidates use the same measured layout algorithm. Sofa width drives
	# chair scale, lateral separation, lamp/table offsets, and rug width so an A/B
	# capture cannot accidentally favor one candidate through manual staging.
	active_lounge_variant = _requested_lounge_variant()
	var couch_scene_path := (
		"res://coastal_teal_rebuild/lounge_anchor/variant_b/CoastalTeal_Lounge_Variant_B_RollPillow.tscn"
		if active_lounge_variant == "B"
		else "res://coastal_teal_rebuild/lounge_anchor/variant_a/CoastalTeal_Lounge_Anchor_Variant_A.tscn"
	)
	var couch_origin := Vector3(0, 0, -1.62)
	var couch := _add_asset_scene(
		couch_scene_path, "Ocean Teal Hero Couch", couch_origin,
		Vector3(0, 180, 0))
	if couch:
		couch.set_meta("lounge_variant", active_lounge_variant)
	var couch_bounds := _combined_world_mesh_aabb(couch) if couch else AABB(
		Vector3(-1.5, 0, -2.1), Vector3(3.0, 0.8, 1.0))
	var couch_width := couch_bounds.size.x
	var couch_depth := couch_bounds.size.z
	_add_interaction_proxy(
		"couch", "Ocean Teal Hero Couch",
		Vector3(couch_width, couch_bounds.size.y, couch_depth),
		Vector3(couch_bounds.get_center().x, couch_bounds.get_center().y, couch_bounds.get_center().z))

	var chair_scale := clampf(couch_width / 4.35, 0.68, 0.76)
	var chair_visual_footprint := 1.99572 * chair_scale
	var chair_origin := Vector3(
		-(couch_width * 0.5 + chair_visual_footprint * 0.5 + 0.24),
		0, couch_origin.z - 0.72)
	var side_table_origin := Vector3(-(couch_width * 0.5 + 0.45), 0, couch_origin.z + 0.50)
	var lamp_origin := Vector3(chair_origin.x - 0.58, 0, couch_origin.z + 0.32)
	var coffee_table_origin := Vector3(0, 0, couch_bounds.end.z + 0.82 + 0.3323)
	var rug_scale_x := maxf(1.18, (couch_width + 0.72) / 3.2)
	var rug_scale_z := maxf(1.12, (couch_depth + 1.35) / 1.9415)
	var rug_origin := Vector3(0, 0.012, clampf(coffee_table_origin.z - 0.22, -0.35, -0.20))

	_add_asset_scene(
		"res://coastal_teal_rebuild/Supporting/Rug/CoastalTeal_Rug_Seafoam_Woven.tscn",
		"SelectedSeafoamLoungeRug", rug_origin, Vector3.ZERO,
		Vector3(rug_scale_x, 1, rug_scale_z), false)
	_add_asset_scene(
		"res://coastal_teal_rebuild/Supporting/CoffeeTable/CoastalTeal_Coffee_Table_v3_A_Walnut_Glass_Harbor.tscn",
		"SelectedWalnutCoffeeTable", coffee_table_origin, Vector3.ZERO,
		Vector3(1.08, 1, 1.05))
	_add_asset_scene(
		"res://coastal_teal_rebuild/AccentChair/Variants/CoastalTeal_AccentChair_A_Harbor_Velvet.tscn",
		"SelectedHarborAccentChair", chair_origin, Vector3(0, -132, 0),
		Vector3.ONE * chair_scale, false)
	_add_world_collision_box(
		"RebalancedAccentChairCollision",
		Vector3(chair_visual_footprint * 0.82, 1.04575 * chair_scale, chair_visual_footprint * 0.82),
		chair_origin + Vector3(0, 1.04575 * chair_scale * 0.5, 0))
	_add_asset_scene(
		"res://coastal_teal_rebuild/Supporting/SideTable/CoastalTeal_Side_Table_v3_A_Driftwood_Smoked_Black.tscn",
		"SelectedDriftwoodSideTable", side_table_origin, Vector3(0, 12, 0))
	_add_asset_scene(
		"res://coastal_teal_rebuild/Supporting/FloorLamp/CoastalTeal_Floor_Lamp_v3_A_Cream_Black_Warm.tscn",
		"SelectedWarmFloorLamp", lamp_origin, Vector3(0, 18, 0))

	# The one warm practical is both a landmark and the only shadow-casting lounge source.
	_add_omni("WarmFloorPracticalKey", lamp_origin + Vector3(0.17, 1.55, 0.17), WARM_AMBER, 0.48, 3.8, true)
	# The couch LED is physically concealed; only its indirect seafoam bounce is visible.
	_add_omni("LoungeSeafoamBounce", couch_origin + Vector3(0, 0.82, -0.50), SEAFOAM_GREEN, 0.24, 3.8, false)

	# Coffee-table cluster: authored CC0 books and a used mug, with half the surface open.
	_add_asset_scene(
		"res://coastal_teal_rebuild/Decor/Scenes/CoffeeTableClutterCluster.tscn",
		"CoffeeTableClutterCluster", coffee_table_origin + Vector3(0, 0.368, 0), Vector3.ZERO, Vector3.ONE, false)
	_add_box("StreamRemote", Vector3(0.25, 0.035, 0.08), coffee_table_origin + Vector3(0.25, 0.384, -0.03), CHARCOAL)
	_add_cylinder("Candle", 0.065, 0.15, coffee_table_origin + Vector3(0.33, 0.441, 0.15), WARM_CREAM, false, true, Vector3.ZERO, 0.28)

	# Supporting wall furniture, greenery, and one restrained coastal cue.
	_add_asset_scene(
		"res://coastal_teal_rebuild/Supporting/MediaConsole/CoastalTeal_Media_Console_v3_A_Navy_Driftwood_Cyan.tscn",
		"SelectedMediaConsole", Vector3(2.25, 0, -4.48), Vector3.ZERO)
	_add_asset_scene(
		"res://coastal_teal_rebuild/Props/Decor/CoastalTeal_Gramophone_A_Walnut_Black.tscn",
		"CreatorGramophone", Vector3(1.68, 0.645, -4.34), Vector3(0, -8, 0), Vector3.ONE, false)
	_build_transition_clue_wall()

	# The ocean picture and clue board are the intentional left/right anchors for
	# the LIVE landmark. Instantiate both before the sign so its X position can
	# be derived from their actual facing edges rather than from the wall width.
	_add_asset_scene(
		"res://coastal_teal_rebuild/Decor/Scenes/FramedPoster_OceanNight.tscn",
		"OceanNightHeroPoster", Vector3(-2.85, 2.08, -4.84), Vector3.ZERO, Vector3(1.22, 1.22, 1.22), false)

	# ONE signature neon is the visual and gameplay focal point.
	_add_signature_neon()
	var sign_x := -0.3051
	if neon_sign_visual and neon_sign_visual.get_parent() is Node3D:
		sign_x = (neon_sign_visual.get_parent() as Node3D).position.x
	neon_light = _add_omni("CyanLiveNeonGlow", Vector3(sign_x, 1.85, -4.08), NEON_CYAN, 0.96, 4.7, false)


func _requested_lounge_variant() -> String:
	var requested := DEFAULT_LOUNGE_VARIANT
	var args := OS.get_cmdline_user_args()
	for index in range(args.size()):
		if args[index] == "--lounge-variant" and index + 1 < args.size():
			requested = args[index + 1].to_upper()
		elif args[index].begins_with("--lounge-variant="):
			requested = args[index].trim_prefix("--lounge-variant=").to_upper()
	if requested not in ["A", "B"]:
		push_warning("Unknown lounge variant '%s'; using %s." % [requested, DEFAULT_LOUNGE_VARIANT])
		return DEFAULT_LOUNGE_VARIANT
	return requested


func _build_transition_clue_wall() -> void:
	# The wall between LIVE and the front door now has one job: a readable
	# investigation vignette. The console is its evidence table, not general
	# storage, and the restrained cluster leaves the door silhouette untouched.
	_add_box("ClueBoardBacking", Vector3(1.34, 0.78, 0.045), Vector3(2.25, 1.94, -4.755), CHARCOAL)
	_add_box_material("ClueBoardFrameTop", Vector3(1.46, 0.055, 0.07), Vector3(2.25, 2.36, -4.70), MAT_WALNUT)
	_add_box_material("ClueBoardFrameBottom", Vector3(1.46, 0.055, 0.07), Vector3(2.25, 1.52, -4.70), MAT_WALNUT)
	_add_box_material("ClueBoardFrameLeft", Vector3(0.055, 0.84, 0.07), Vector3(1.55, 1.94, -4.70), MAT_WALNUT)
	_add_box_material("ClueBoardFrameRight", Vector3(0.055, 0.84, 0.07), Vector3(2.95, 1.94, -4.70), MAT_WALNUT)

	var board_title := Label3D.new()
	board_title.name = "ClueBoardTitle"
	board_title.text = "CASE 24 / 02:17"
	board_title.position = Vector3(2.25, 2.25, -4.65)
	board_title.font_size = 30
	board_title.pixel_size = 0.0026
	board_title.modulate = SOFT_AQUA
	board_title.outline_size = 6
	board_title.outline_modulate = MIDNIGHT_NAVY
	add_child(board_title)

	# Three unambiguous paper notes and a still frame form one authored cluster.
	_add_box("ClueStillFrame", Vector3(0.34, 0.25, 0.018), Vector3(1.83, 1.94, -4.66), BLACKENED_METAL)
	_add_box("ClueStillImage", Vector3(0.29, 0.20, 0.012), Vector3(1.83, 1.94, -4.642), Color("#31515a"))
	_add_box("ClueNoteTime", Vector3(0.30, 0.20, 0.012), Vector3(2.36, 2.02, -4.645), WARM_CREAM)
	_add_box("ClueNoteHall", Vector3(0.25, 0.18, 0.012), Vector3(2.69, 1.78, -4.645), SOFT_AQUA)
	_add_box("ClueNoteChat", Vector3(0.27, 0.18, 0.012), Vector3(2.20, 1.70, -4.645), Color("#d8c8b6"))
	for pin_position in [
		Vector3(1.83, 2.04, -4.625), Vector3(2.36, 2.10, -4.625),
		Vector3(2.69, 1.86, -4.625), Vector3(2.20, 1.78, -4.625)
	]:
		_add_sphere("CluePin", 0.018, pin_position, WARM_AMBER)
	_add_clue_thread(Vector2(1.83, 2.04), Vector2(2.36, 2.10), -4.618)
	_add_clue_thread(Vector2(2.36, 2.10), Vector2(2.69, 1.86), -4.618)
	_add_clue_thread(Vector2(2.69, 1.86), Vector2(2.20, 1.78), -4.618)
	_add_clue_thread(Vector2(2.20, 1.78), Vector2(1.83, 2.04), -4.618)

	_add_asset_scene(
		"res://coastal_teal_rebuild/gameplay_cleanup/props/SideboardClueCluster.tscn",
		"SideboardClueCluster", Vector3(2.54, 0.645, -4.34), Vector3.ZERO, Vector3.ONE, false)
	_add_interaction_proxy("clue", "NIGHT-SHIFT CLUE BOARD", Vector3(1.46, 0.9, 0.2), Vector3(2.25, 1.94, -4.62))


func _add_clue_thread(start: Vector2, finish: Vector2, z_position: float) -> void:
	var delta := finish - start
	var segment := _add_box(
		"ClueThread", Vector3(delta.length(), 0.012, 0.012),
		Vector3((start.x + finish.x) * 0.5, (start.y + finish.y) * 0.5, z_position),
		WARM_AMBER)
	segment.rotation_degrees.z = rad_to_deg(atan2(delta.y, delta.x))


func _build_vanity_details() -> void:
	# Getting-ready station doubles as the authored mirror angle.
	_add_box("VanityTable", Vector3(2.0, 0.12, 0.66), Vector3(-4.45, 0.79, -3.88), WALNUT, true)
	_add_box("VanityDrawer", Vector3(1.75, 0.28, 0.54), Vector3(-4.45, 0.62, -3.92), MIDNIGHT_NAVY)
	_add_box("VanityHandle", Vector3(0.42, 0.025, 0.035), Vector3(-4.45, 0.64, -3.62), BLACKENED_METAL)
	_add_box("MirrorFrame", Vector3(1.42, 1.65, 0.07), Vector3(-4.42, 1.86, -4.79), DRIFTWOOD_TAUPE)
	_add_box("MirrorGlass", Vector3(1.24, 1.47, 0.03), Vector3(-4.42, 1.86, -4.73), Color("#0b2933"))
	_add_interaction_proxy("mirror", "VANITY MIRROR", Vector3(1.42, 1.65, 0.16), Vector3(-4.42, 1.86, -4.72))
	for i in range(5):
		_add_sphere("MirrorBulb", 0.05, Vector3(-5.0 + i * 0.29, 2.6, -4.68), WARM_CREAM, true)
	_add_box("VanityStool", Vector3(0.68, 0.16, 0.54), Vector3(-4.1, 0.45, -3.02), OCEAN_TEAL, true)
	_add_cylinder("VanityStoolBase", 0.045, 0.4, Vector3(-4.1, 0.21, -3.02), BLACKENED_METAL)

	# Deliberate counter cluster: phone, grooming bottles, jewelry tray, and a notebook.
	_add_box("Phone", Vector3(0.22, 0.045, 0.44), Vector3(-3.82, 0.89, -3.82), CHARCOAL)
	_add_box("PhoneScreen", Vector3(0.18, 0.012, 0.36), Vector3(-3.82, 0.92, -3.82), OCEAN_TEAL, false, true)
	_add_interaction_proxy("phone", "PHONE", Vector3(0.42, 0.28, 0.56), Vector3(-3.82, 0.98, -3.82))
	for i in range(4):
		var bottle_radius := 0.045 + i * 0.008
		var bottle_height := 0.15 + i * 0.045
		var bottle_x := -5.05 + i * 0.19
		_add_cylinder("BeautyBottle", bottle_radius, bottle_height,
			Vector3(bottle_x, 0.855 + bottle_height * 0.5, -3.83),
			[SOFT_AQUA, SEAFOAM_GREEN, WARM_CREAM][i % 3])
		_add_cylinder("BeautyBottleCap", bottle_radius * 0.62, 0.032,
			Vector3(bottle_x, 0.871 + bottle_height, -3.83), BRUSHED_STEEL)

	# The former primitive clothes rack crossed the ocean print and read as
	# placeholder wardrobe logic. The personal wall is intentionally simplified
	# to mirror + framed art + a wall-mounted personal-history object. The board
	# has no collision and remains completely outside the walking lane.
	_add_asset_scene(
		"res://coastal_teal_rebuild/gameplay_cleanup/surfboard/CoastalTeal_Patterned_Surfboard.tscn",
		"SelectedPatternedSurfboard", Vector3(-5.84, 1.22, -1.85), Vector3(0, 90, 0), Vector3.ONE, false)
	_add_box("MirrorAngleRunner", Vector3(2.55, 0.012, 1.4), Vector3(-4.18, 0.012, -3.05), Color("#21434a"))
	vanity_light = _add_omni("MirrorAngleBounce", Vector3(-4.2, 2.15, -3.7), SOFT_AQUA, 0.38, 3.5, false)


func _build_entry_details() -> void:
	# Door angle keeps a clear approach while still reading as lived-in on camera.
	_add_asset_scene(
		"res://coastal_teal_rebuild/gameplay_cleanup/door/CoastalTeal_FrontDoor_1m_Right.tscn",
		"SelectedCoastalTealFrontDoor", Vector3(4.25, 0, -4.82))
	_add_interaction_proxy("door", "FRONT DOOR", Vector3(1.25, 2.52, 0.28), Vector3(4.25, 1.26, -4.56))
	_add_box("EntryRunner", Vector3(1.62, 0.012, 2.7), Vector3(4.35, 0.012, -3.18), Color("#17454b"))

	# The bulky sideboard, block shoes, fake jacket, and hooks occupied the door
	# approach or door silhouette. A slimmer semantic drop zone is added during
	# the curated entry pass; the swing/approach remains completely clear here.
	_add_asset_scene(
		"res://coastal_teal_rebuild/Decor/Scenes/FramedPoster_Pride.tscn",
		"EntryPridePoster", Vector3(5.84, 1.9, -3.52), Vector3(0, -90, 0), Vector3(1.2, 1.2, 1.2), false)
	_add_asset_scene(
		"res://coastal_teal_rebuild/Props/Greenery/CoastalTeal_Potted_Monstera_Selected.tscn",
		"EntryMonstera", Vector3(5.25, 0, -1.3), Vector3(0, 18, 0), Vector3(0.62, 0.62, 0.62), false)
	_add_omni("EntrySeafoamBounce", Vector3(4.75, 1.65, -2.85), SEAFOAM_GREEN, 0.24, 4.2, false)


func _add_signature_neon() -> void:
	var anchors := _live_wall_anchor_measurements()
	var sign_x := float(anchors.midpoint_x)
	var sign := _add_asset_scene(
		"res://coastal_teal_rebuild/lounge_anchor/live_sign/CoastalTeal_LIVE_InRoom.tscn",
		"SignatureCyanLiveNeon", Vector3(sign_x, 1.82, -4.70),
		Vector3.ZERO, Vector3(0.82, 0.82, 0.82))
	if sign:
		neon_sign_visual = sign.get_node_or_null("OutlinedLiveVisual") as Node3D
		sign.set_meta("left_anchor_inner_x", anchors.left_inner_x)
		sign.set_meta("right_anchor_inner_x", anchors.right_inner_x)
		sign.set_meta("frame_midpoint_x", sign_x)
		var beam := get_node_or_null("CoveFasciaNorth") as Node3D
		if beam and neon_sign_visual:
			var beam_bounds := _combined_world_mesh_aabb(beam)
			var local_tube_top := float(neon_sign_visual.get_meta("main_word_local_top_y", 0.994))
			var beam_gap := 0.135
			sign.position.y = beam_bounds.position.y - beam_gap - local_tube_top * sign.scale.y
			sign.set_meta("beam_bottom_y", beam_bounds.position.y)
			sign.set_meta("beam_clearance_m", beam_gap)


func _live_wall_anchor_measurements() -> Dictionary:
	var fallback := {
		"left_inner_x": -2.1302,
		"right_inner_x": 1.5200,
		"midpoint_x": -0.3051,
	}
	var left_anchor := get_node_or_null("OceanNightHeroPoster") as Node3D
	if not left_anchor:
		return fallback
	var left_bounds := _combined_world_mesh_aabb(left_anchor)
	var right_bounds := AABB()
	var found_right := false
	for frame_name in [
		"ClueBoardFrameTop", "ClueBoardFrameBottom",
		"ClueBoardFrameLeft", "ClueBoardFrameRight"
	]:
		var frame := get_node_or_null(frame_name) as Node3D
		if not frame:
			continue
		var frame_bounds := _combined_world_mesh_aabb(frame)
		if not found_right:
			right_bounds = frame_bounds
			found_right = true
		else:
			right_bounds = right_bounds.merge(frame_bounds)
	if not found_right:
		return fallback
	var left_inner_x := left_bounds.end.x
	var right_inner_x := right_bounds.position.x
	return {
		"left_inner_x": left_inner_x,
		"right_inner_x": right_inner_x,
		"midpoint_x": (left_inner_x + right_inner_x) * 0.5,
	}


func _set_live_sign_illuminated(enabled: bool) -> void:
	if not neon_sign_visual:
		return
	neon_sign_visual.set("illuminated", enabled)
	if neon_sign_visual.has_method("_rebuild"):
		neon_sign_visual.call("_rebuild")


func _build_player() -> void:
	player = StreamerPlayer.new()
	player.name = "Player"
	player.position = Vector3(-3.15, 0.05, 2.15)
	add_child(player)
	player.target_changed.connect(_on_target_changed)
	player.interacted.connect(_on_interacted)


func _build_ui_fonts() -> void:
	var display_font_source: Font = FONT_ACCENT_SOURCE
	var licensed_display_font_path := "res://assets/ui/fonts/SpicedRumSupernova.ttf"
	if ResourceLoader.exists(licensed_display_font_path):
		display_font_source = load(licensed_display_font_path) as Font
	font_display = FontVariation.new()
	font_display.base_font = display_font_source
	font_display.spacing_glyph = 1
	font_ui_regular = _font_variant(FONT_UI_SOURCE, 430.0, 16.0)
	font_ui_medium = _font_variant(FONT_UI_SOURCE, 540.0, 16.0)
	font_ui_semibold = _font_variant(FONT_UI_SOURCE, 660.0, 16.0)
	font_ui_bold = _font_variant(FONT_UI_SOURCE, 790.0, 18.0)
	font_ui_numeric = _font_variant(FONT_UI_SOURCE, 720.0, 16.0, 0, true)
	font_accent = _font_variant(FONT_ACCENT_SOURCE, 650.0)

	ui_theme = Theme.new()
	ui_theme.default_font = font_ui_regular
	ui_theme.default_font_size = 14
	ui_theme.set_font("font", "Label", font_ui_regular)
	ui_theme.set_font("font", "Button", font_ui_semibold)
	ui_theme.set_font("font", "CheckButton", font_ui_medium)
	ui_theme.set_color("font_color", "Label", WARM_CREAM)
	ui_theme.set_color("font_color", "Button", WARM_CREAM)
	ui_theme.set_color("font_hover_color", "Button", WARM_CREAM)
	ui_theme.set_color("font_pressed_color", "Button", WARM_CREAM)
	ui_theme.set_color("font_focus_color", "Button", WARM_CREAM)
	ui_theme.set_color("font_disabled_color", "Button", _alpha(DRIFTWOOD_TAUPE, 0.62))
	ui_theme.set_font_size("font_size", "Button", 14)
	ui_theme.set_constant("outline_size", "Label", 0)


func _font_variant(
	base_font: Font,
	weight: float,
	optical_size := -1.0,
	spacing := 0,
	tabular := false
) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = base_font
	var text_server := TextServerManager.get_primary_interface()
	var axes := {}
	if weight >= 0.0:
		axes[text_server.name_to_tag("wght")] = weight
	if optical_size >= 0.0:
		axes[text_server.name_to_tag("opsz")] = optical_size
	variation.variation_opentype = axes
	variation.spacing_glyph = spacing
	if tabular:
		variation.opentype_features = {text_server.name_to_tag("tnum"): 1}
	return variation


func _alpha(color: Color, value: float) -> Color:
	return Color(color.r, color.g, color.b, value)


func _style_box(
	background: Color,
	border: Color,
	radius := 8,
	border_width := 1,
	content_margin := 10,
	left_rail := 0,
	shadow := false
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(border_width)
	if left_rail > border_width:
		style.border_width_left = left_rail
	style.set_corner_radius_all(radius)
	style.content_margin_left = content_margin + maxi(0, left_rail - border_width)
	style.content_margin_right = content_margin
	style.content_margin_top = content_margin
	style.content_margin_bottom = content_margin
	if shadow:
		style.shadow_color = Color(0.0, 0.0, 0.0, 0.34)
		style.shadow_size = 7
		style.shadow_offset = Vector2(0, 3)
	return style


func _style_button(button: Button, kind := "default", minimum_height := 46) -> void:
	var normal_bg := Color(0.035, 0.095, 0.125, 0.94)
	var normal_border := _alpha(SOFT_AQUA, 0.22)
	var hover_bg := _alpha(SOFT_AQUA, 0.13)
	var hover_border := _alpha(SOFT_AQUA, 0.62)
	var pressed_bg := _alpha(OCEAN_TEAL, 0.55)
	var active_color := NEON_CYAN
	if kind == "primary":
		normal_bg = _alpha(OCEAN_TEAL, 0.56)
		normal_border = _alpha(NEON_CYAN, 0.58)
		hover_bg = _alpha(OCEAN_TEAL, 0.82)
		hover_border = NEON_CYAN
	elif kind == "danger":
		hover_bg = _alpha(WARM_AMBER, 0.14)
		hover_border = _alpha(WARM_AMBER, 0.72)
		active_color = WARM_AMBER
	elif kind == "choice_safe":
		normal_border = _alpha(SEAFOAM_GREEN, 0.35)
		hover_bg = _alpha(SEAFOAM_GREEN, 0.16)
		hover_border = SEAFOAM_GREEN
		active_color = SEAFOAM_GREEN
	elif kind == "choice_risk":
		normal_border = _alpha(WARM_AMBER, 0.34)
		hover_bg = _alpha(WARM_AMBER, 0.15)
		hover_border = WARM_AMBER
		active_color = WARM_AMBER

	button.custom_minimum_size.y = minimum_height
	button.add_theme_font_override("font", font_ui_semibold)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", WARM_CREAM)
	button.add_theme_color_override("font_hover_color", WARM_CREAM)
	button.add_theme_color_override("font_pressed_color", WARM_CREAM)
	button.add_theme_color_override("font_focus_color", WARM_CREAM)
	button.add_theme_color_override("icon_normal_color", _alpha(SOFT_AQUA, 0.9))
	button.add_theme_color_override("icon_hover_color", active_color)
	button.add_theme_color_override("icon_pressed_color", active_color)
	button.add_theme_stylebox_override("normal", _style_box(normal_bg, normal_border, 7, 1, 11))
	button.add_theme_stylebox_override("hover", _style_box(hover_bg, hover_border, 7, 1, 11))
	button.add_theme_stylebox_override("pressed", _style_box(pressed_bg, active_color, 7, 1, 11))
	button.add_theme_stylebox_override("focus", _style_box(Color(0, 0, 0, 0), active_color, 7, 2, 10))
	button.add_theme_stylebox_override("disabled", _style_box(_alpha(DRIFTWOOD_TAUPE, 0.12), _alpha(DRIFTWOOD_TAUPE, 0.18), 7, 1, 11))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_constant_override("icon_max_width", 18)
	button.expand_icon = false


func _make_icon(texture: Texture2D, size := 18, tint := SOFT_AQUA) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(size, size)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.self_modulate = tint
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


func _stat_icon_texture(key: String) -> Texture2D:
	match key:
		"viewers": return ICON_VIEWERS
		"hype": return ICON_HYPE
		"stamina": return ICON_STAMINA
		"controversy": return ICON_CONTROVERSY
		"quality": return ICON_QUALITY
		"money": return ICON_DONATION
	return ICON_VIEWERS


func _stat_color(key: String) -> Color:
	match key:
		"hype": return NEON_CYAN
		"stamina": return SEAFOAM_GREEN
		"controversy": return WARM_AMBER
		"quality": return SOFT_AQUA
		"money": return WARM_AMBER
	return SOFT_AQUA


func _build_ui() -> void:
	hud = CanvasLayer.new()
	hud.layer = 10
	add_child(hud)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = ui_theme
	hud.add_child(root)

	gameplay_hud_root = Control.new()
	gameplay_hud_root.name = "GameplayHUD"
	gameplay_hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(gameplay_hud_root)

	var live_pill := PanelContainer.new()
	live_pill.position = Vector2(24, 18)
	live_pill.size = Vector2(154, 32)
	live_pill.add_theme_stylebox_override(
		"panel", _style_box(Color(0.02, 0.065, 0.09, 0.9), _alpha(NEON_CYAN, 0.28), 16, 1, 7)
	)
	gameplay_hud_root.add_child(live_pill)
	var live_row := HBoxContainer.new()
	live_row.alignment = BoxContainer.ALIGNMENT_CENTER
	live_row.add_theme_constant_override("separation", 7)
	live_pill.add_child(live_row)
	var live_dot := Label.new()
	live_dot.text = "●"
	live_dot.add_theme_font_override("font", font_ui_bold)
	live_dot.add_theme_font_size_override("font_size", 11)
	live_dot.add_theme_color_override("font_color", NEON_CYAN)
	live_row.add_child(live_dot)
	var live := Label.new()
	live.text = "LIVE"
	live.add_theme_font_override("font", font_ui_bold)
	live.add_theme_font_size_override("font_size", 12)
	live.add_theme_color_override("font_color", SOFT_AQUA)
	live_row.add_child(live)
	clock_label = Label.new()
	clock_label.add_theme_font_override("font", font_ui_numeric)
	clock_label.add_theme_font_size_override("font_size", 12)
	clock_label.add_theme_color_override("font_color", WARM_CREAM)
	live_row.add_child(clock_label)

	var stats_panel := _panel(Vector2(24, 64), Vector2(220, 318), "stats")
	stats_panel.name = "StatsPanel"
	gameplay_hud_root.add_child(stats_panel)
	var stats_box := VBoxContainer.new()
	stats_box.add_theme_constant_override("separation", 6)
	stats_panel.add_child(stats_box)
	var stats_header := HBoxContainer.new()
	stats_header.add_theme_constant_override("separation", 7)
	stats_box.add_child(stats_header)
	stats_header.add_child(_make_icon(ICON_QUALITY, 15, _alpha(SOFT_AQUA, 0.82)))
	var stats_title := Label.new()
	stats_title.text = "STREAM PULSE"
	stats_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_title.add_theme_font_override("font", font_ui_bold)
	stats_title.add_theme_font_size_override("font_size", 11)
	stats_title.add_theme_color_override("font_color", SOFT_AQUA)
	stats_header.add_child(stats_title)
	var stats_status := Label.new()
	stats_status.text = "ACTIVE"
	stats_status.add_theme_font_override("font", font_ui_semibold)
	stats_status.add_theme_font_size_override("font_size", 9)
	stats_status.add_theme_color_override("font_color", NEON_CYAN)
	stats_header.add_child(stats_status)
	var stats_rule := ColorRect.new()
	stats_rule.custom_minimum_size.y = 1
	stats_rule.color = _alpha(SOFT_AQUA, 0.16)
	stats_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_box.add_child(stats_rule)
	_add_stat_row(stats_box, "VIEWERS", "viewers", false)
	_add_stat_row(stats_box, "HYPE", "hype")
	_add_stat_row(stats_box, "STAMINA", "stamina")
	_add_stat_row(stats_box, "CONTROVERSY", "controversy", true)
	_add_stat_row(stats_box, "STREAM QUALITY", "quality")
	_add_stat_row(stats_box, "DONATIONS", "money", false)

	var chat_panel := _panel(Vector2(918, 64), Vector2(338, 378), "brand")
	chat_panel.name = "ChatPanel"
	gameplay_hud_root.add_child(chat_panel)
	var chat_outer := VBoxContainer.new()
	chat_outer.add_theme_constant_override("separation", 7)
	chat_panel.add_child(chat_outer)
	var chat_header := HBoxContainer.new()
	chat_header.add_theme_constant_override("separation", 7)
	chat_outer.add_child(chat_header)
	var chat_live_dot := Label.new()
	chat_live_dot.text = "●"
	chat_live_dot.add_theme_font_size_override("font_size", 9)
	chat_live_dot.add_theme_color_override("font_color", NEON_CYAN)
	chat_header.add_child(chat_live_dot)
	var chat_title := Label.new()
	chat_title.text = "LIVE CHAT"
	chat_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_title.add_theme_font_override("font", font_ui_bold)
	chat_title.add_theme_font_size_override("font_size", 13)
	chat_title.add_theme_color_override("font_color", WARM_CREAM)
	chat_header.add_child(chat_title)
	mood_label = Label.new()
	mood_label.add_theme_font_override("font", font_accent)
	mood_label.add_theme_font_size_override("font_size", 11)
	mood_label.add_theme_color_override("font_color", NEON_CYAN)
	chat_header.add_child(mood_label)
	var chat_rule := ColorRect.new()
	chat_rule.custom_minimum_size.y = 1
	chat_rule.color = _alpha(SOFT_AQUA, 0.16)
	chat_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chat_outer.add_child(chat_rule)
	chat_scroll = ScrollContainer.new()
	chat_scroll.name = "ChatScroll"
	chat_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	chat_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	chat_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_outer.add_child(chat_scroll)
	chat_box = VBoxContainer.new()
	chat_box.name = "ChatRows"
	chat_box.custom_minimum_size.x = 292
	chat_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_box.add_theme_constant_override("separation", 5)
	chat_scroll.add_child(chat_box)

	var zone_panel := _panel(Vector2(24, 588), Vector2(220, 108), "compact")
	zone_panel.name = "CurrentShotPanel"
	gameplay_hud_root.add_child(zone_panel)
	var zone_box := VBoxContainer.new()
	zone_box.add_theme_constant_override("separation", 4)
	zone_panel.add_child(zone_box)
	var shot_header := HBoxContainer.new()
	shot_header.add_theme_constant_override("separation", 7)
	zone_box.add_child(shot_header)
	shot_header.add_child(_make_icon(ICON_CURRENT_SHOT, 17, SOFT_AQUA))
	var current_shot := Label.new()
	current_shot.text = "CURRENT SHOT"
	current_shot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	current_shot.add_theme_font_override("font", font_ui_bold)
	current_shot.add_theme_color_override("font_color", SOFT_AQUA)
	current_shot.add_theme_font_size_override("font_size", 10)
	shot_header.add_child(current_shot)
	var shot_dot := Label.new()
	shot_dot.text = "●"
	shot_dot.add_theme_font_size_override("font_size", 8)
	shot_dot.add_theme_color_override("font_color", NEON_CYAN)
	shot_header.add_child(shot_dot)
	zone_label = Label.new()
	zone_label.add_theme_font_override("font", font_ui_bold)
	zone_label.add_theme_font_size_override("font_size", 15)
	zone_box.add_child(zone_label)
	appeal_label = Label.new()
	appeal_label.add_theme_font_override("font", font_ui_numeric)
	appeal_label.add_theme_font_size_override("font_size", 10)
	appeal_label.add_theme_color_override("font_color", _alpha(SOFT_AQUA, 0.82))
	zone_box.add_child(appeal_label)
	shot_bar = ProgressBar.new()
	shot_bar.show_percentage = false
	shot_bar.min_value = 0
	shot_bar.max_value = 100
	shot_bar.custom_minimum_size.y = 4
	shot_bar.add_theme_stylebox_override("background", _style_box(_alpha(DRIFTWOOD_TAUPE, 0.18), Color(0, 0, 0, 0), 2, 0, 0))
	shot_bar.add_theme_stylebox_override("fill", _style_box(_alpha(SEAFOAM_GREEN, 0.9), Color(0, 0, 0, 0), 2, 0, 0))
	zone_box.add_child(shot_bar)

	prompt_panel = _panel(Vector2(480, 626), Vector2(320, 64), "prompt")
	prompt_panel.name = "InteractionPrompt"
	gameplay_hud_root.add_child(prompt_panel)
	var prompt_row := HBoxContainer.new()
	prompt_row.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_row.add_theme_constant_override("separation", 11)
	prompt_panel.add_child(prompt_row)
	var keycap := PanelContainer.new()
	keycap.custom_minimum_size = Vector2(40, 36)
	keycap.add_theme_stylebox_override("panel", _style_box(_alpha(NEON_CYAN, 0.08), _alpha(NEON_CYAN, 0.72), 6, 1, 4))
	prompt_row.add_child(keycap)
	var key_label := Label.new()
	key_label.text = "E"
	key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	key_label.add_theme_font_override("font", font_ui_bold)
	key_label.add_theme_font_size_override("font_size", 16)
	key_label.add_theme_color_override("font_color", NEON_CYAN)
	keycap.add_child(key_label)
	var prompt_copy := VBoxContainer.new()
	prompt_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_copy.add_theme_constant_override("separation", 0)
	prompt_row.add_child(prompt_copy)
	prompt_label = Label.new()
	prompt_label.text = "INTERACT"
	prompt_label.add_theme_font_override("font", font_ui_bold)
	prompt_label.add_theme_font_size_override("font_size", 10)
	prompt_label.add_theme_color_override("font_color", SOFT_AQUA)
	prompt_copy.add_child(prompt_label)
	prompt_target_label = Label.new()
	prompt_target_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	prompt_target_label.add_theme_font_override("font", font_ui_semibold)
	prompt_target_label.add_theme_font_size_override("font_size", 13)
	prompt_target_label.add_theme_color_override("font_color", WARM_CREAM)
	prompt_copy.add_child(prompt_target_label)
	prompt_panel.hide()

	toast_label = Label.new()
	toast_label.position = Vector2(440, 95)
	toast_label.size = Vector2(400, 50)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_override("font", font_ui_bold)
	toast_label.add_theme_color_override("font_color", WARM_AMBER)
	toast_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.72))
	toast_label.add_theme_constant_override("shadow_offset_x", 2)
	toast_label.add_theme_constant_override("shadow_offset_y", 2)
	toast_label.add_theme_font_size_override("font_size", 18)
	toast_label.modulate.a = 0.0
	gameplay_hud_root.add_child(toast_label)

	_build_event_ui(root)
	_build_minigame_ui(root)
	_build_ending_ui(root)
	_build_intro_ui(root)


func _build_event_ui(root: Control) -> void:
	event_panel = _panel(Vector2(374, 186), Vector2(532, 338), "alert")
	event_panel.name = "DecisionPanel"
	root.add_child(event_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 11)
	event_panel.add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	box.add_child(top)
	top.add_child(_make_icon(ICON_ALERT, 18, WARM_AMBER))
	event_tag = Label.new()
	event_tag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	event_tag.add_theme_font_override("font", font_ui_bold)
	event_tag.add_theme_font_size_override("font_size", 11)
	event_tag.add_theme_color_override("font_color", WARM_AMBER)
	top.add_child(event_tag)
	var deadline_label := Label.new()
	deadline_label.text = "DECIDE"
	deadline_label.add_theme_font_override("font", font_ui_semibold)
	deadline_label.add_theme_font_size_override("font_size", 10)
	deadline_label.add_theme_color_override("font_color", _alpha(SOFT_AQUA, 0.7))
	top.add_child(deadline_label)
	event_timer = Label.new()
	event_timer.custom_minimum_size.x = 42
	event_timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	event_timer.add_theme_font_override("font", font_ui_numeric)
	event_timer.add_theme_color_override("font_color", WARM_AMBER)
	event_timer.add_theme_font_size_override("font_size", 17)
	top.add_child(event_timer)
	var rule := ColorRect.new()
	rule.custom_minimum_size.y = 1
	rule.color = _alpha(WARM_AMBER, 0.22)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(rule)
	event_title = Label.new()
	event_title.add_theme_font_override("font", font_ui_bold)
	event_title.add_theme_font_size_override("font_size", 25)
	event_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(event_title)
	event_body = Label.new()
	event_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_body.add_theme_font_override("font", font_ui_regular)
	event_body.add_theme_font_size_override("font_size", 14)
	event_body.add_theme_color_override("font_color", Color("#c7dfdc"))
	event_body.custom_minimum_size.y = 54
	box.add_child(event_body)
	event_choices = HBoxContainer.new()
	event_choices.add_theme_constant_override("separation", 12)
	event_choices.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(event_choices)
	event_panel.hide()


func _build_minigame_ui(root: Control) -> void:
	mini_panel = _panel(Vector2(374, 220), Vector2(532, 260), "alert")
	root.add_child(mini_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	mini_panel.add_child(box)
	var eyebrow := Label.new()
	eyebrow.text = "LIVE SKILL CHECK"
	eyebrow.add_theme_font_override("font", font_ui_bold)
	eyebrow.add_theme_font_size_override("font_size", 11)
	eyebrow.add_theme_color_override("font_color", NEON_CYAN)
	box.add_child(eyebrow)
	mini_title = Label.new()
	mini_title.add_theme_font_override("font", font_ui_bold)
	mini_title.add_theme_font_size_override("font_size", 24)
	box.add_child(mini_title)
	mini_copy = Label.new()
	mini_copy.add_theme_font_override("font", font_ui_regular)
	mini_copy.add_theme_font_size_override("font_size", 14)
	mini_copy.add_theme_color_override("font_color", Color("#c7dfdc"))
	box.add_child(mini_copy)
	mini_track = ProgressBar.new()
	mini_track.min_value = 0
	mini_track.max_value = 100
	mini_track.show_percentage = false
	mini_track.custom_minimum_size = Vector2(0, 32)
	mini_track.add_theme_stylebox_override("background", _style_box(_alpha(DRIFTWOOD_TAUPE, 0.2), _alpha(SOFT_AQUA, 0.14), 5, 1, 0))
	mini_track.add_theme_stylebox_override("fill", _style_box(_alpha(NEON_CYAN, 0.78), Color(0, 0, 0, 0), 5, 0, 0))
	box.add_child(mini_track)
	var key := Label.new()
	key.text = "[ SPACE ]  LOCK IT IN"
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key.add_theme_font_override("font", font_ui_semibold)
	key.add_theme_color_override("font_color", WARM_AMBER)
	box.add_child(key)
	mini_panel.hide()


func _build_ending_ui(root: Control) -> void:
	ending_panel = _panel(Vector2(300, 160), Vector2(680, 400), "modal")
	root.add_child(ending_panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	ending_panel.add_child(box)
	var stamp := Label.new()
	stamp.text = "STREAM ENDED"
	stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamp.add_theme_font_override("font", font_ui_bold)
	stamp.add_theme_color_override("font_color", WARM_AMBER)
	box.add_child(stamp)
	ending_title = Label.new()
	ending_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ending_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ending_title.add_theme_font_override("font", font_ui_bold)
	ending_title.add_theme_font_size_override("font_size", 35)
	box.add_child(ending_title)
	ending_body = Label.new()
	ending_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ending_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ending_body.add_theme_font_override("font", font_ui_regular)
	ending_body.add_theme_color_override("font_color", Color("#c7dfdc"))
	box.add_child(ending_body)
	ending_stats = Label.new()
	ending_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ending_stats.add_theme_font_override("font", font_ui_numeric)
	ending_stats.add_theme_color_override("font_color", NEON_CYAN)
	box.add_child(ending_stats)
	var restart := Button.new()
	restart.text = "RUN IT BACK"
	restart.custom_minimum_size = Vector2(220, 52)
	restart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_button(restart, "primary", 52)
	restart.pressed.connect(_reset_state)
	box.add_child(restart)
	ending_panel.hide()


func _build_intro_ui(root: Control) -> void:
	intro = ColorRect.new()
	intro.name = "OpeningMenu"
	intro.color = Color(0.012, 0.04, 0.058, 0.94)
	intro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(intro)

	var identity_surface := PanelContainer.new()
	identity_surface.position = Vector2(64, 52)
	identity_surface.size = Vector2(610, 616)
	identity_surface.add_theme_stylebox_override(
		"panel", _style_box(Color(0.025, 0.07, 0.095, 0.62), _alpha(SOFT_AQUA, 0.12), 10, 1, 20, 5, true)
	)
	intro.add_child(identity_surface)

	var eyebrow := Label.new()
	eyebrow.text = "A COZY-CHAOTIC STREAMER SURVIVAL GAME"
	eyebrow.position = Vector2(104, 78)
	eyebrow.size = Vector2(520, 28)
	eyebrow.add_theme_font_override("font", font_ui_bold)
	eyebrow.add_theme_font_size_override("font_size", 12)
	eyebrow.add_theme_color_override("font_color", SEAFOAM_GREEN)
	intro.add_child(eyebrow)

	var logo_24 := Label.new()
	logo_24.name = "Logo24HR"
	logo_24.text = "24HR"
	logo_24.position = Vector2(101, 112)
	logo_24.size = Vector2(530, 80)
	logo_24.add_theme_font_override("font", font_display)
	logo_24.add_theme_font_size_override("font_size", 65)
	logo_24.add_theme_color_override("font_color", SOFT_AQUA)
	logo_24.add_theme_color_override("font_outline_color", _alpha(MIDNIGHT_NAVY, 0.95))
	logo_24.add_theme_constant_override("outline_size", 3)
	intro.add_child(logo_24)

	var logo_glow := Label.new()
	logo_glow.text = "LIVE"
	logo_glow.position = Vector2(95, 174)
	logo_glow.size = Vector2(560, 142)
	logo_glow.add_theme_font_override("font", font_display)
	logo_glow.add_theme_font_size_override("font_size", 116)
	logo_glow.add_theme_color_override("font_color", Color(0, 0, 0, 0))
	logo_glow.add_theme_color_override("font_outline_color", _alpha(NEON_CYAN, 0.12))
	logo_glow.add_theme_constant_override("outline_size", 9)
	logo_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro.add_child(logo_glow)

	var logo_live := Label.new()
	logo_live.name = "LogoLIVE"
	logo_live.text = "LIVE"
	logo_live.position = Vector2(102, 174)
	logo_live.size = Vector2(552, 142)
	logo_live.add_theme_font_override("font", font_display)
	logo_live.add_theme_font_size_override("font_size", 116)
	logo_live.add_theme_color_override("font_color", Color(0.018, 0.06, 0.08, 0.98))
	logo_live.add_theme_color_override("font_outline_color", NEON_CYAN)
	logo_live.add_theme_constant_override("outline_size", 3)
	intro.add_child(logo_live)

	var sign_subtitle := Label.new()
	sign_subtitle.text = "FOCUS. CREATE. CONNECT."
	sign_subtitle.position = Vector2(106, 322)
	sign_subtitle.size = Vector2(520, 32)
	sign_subtitle.add_theme_font_override("font", font_ui_semibold)
	sign_subtitle.add_theme_font_size_override("font_size", 17)
	sign_subtitle.add_theme_color_override("font_color", WARM_CREAM)
	intro.add_child(sign_subtitle)

	var promise := Label.new()
	promise.text = "SURVIVE THE STREAM. CHAT REACTS."
	promise.position = Vector2(105, 372)
	promise.size = Vector2(520, 30)
	promise.add_theme_font_override("font", font_ui_bold)
	promise.add_theme_font_size_override("font_size", 16)
	promise.add_theme_color_override("font_color", SEAFOAM_GREEN)
	intro.add_child(promise)
	var premise := Label.new()
	premise.text = "Every choice becomes content. Every stream creates lore."
	premise.position = Vector2(105, 405)
	premise.size = Vector2(500, 42)
	premise.add_theme_font_override("font", font_ui_regular)
	premise.add_theme_font_size_override("font_size", 14)
	premise.add_theme_color_override("font_color", _alpha(SOFT_AQUA, 0.82))
	intro.add_child(premise)

	intro_primary_button = Button.new()
	intro_primary_button.name = "GoLiveButton"
	intro_primary_button.text = "GO LIVE  /  NEW STREAM"
	intro_primary_button.icon = ICON_BUTTON_VIDEO
	intro_primary_button.position = Vector2(104, 475)
	intro_primary_button.size = Vector2(310, 54)
	intro_primary_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_style_button(intro_primary_button, "primary", 54)
	intro_primary_button.pressed.connect(_start_run)
	intro.add_child(intro_primary_button)

	intro_settings_button = Button.new()
	intro_settings_button.name = "SettingsButton"
	intro_settings_button.text = "SETTINGS"
	intro_settings_button.icon = ICON_BUTTON_SETTINGS
	intro_settings_button.position = Vector2(104, 541)
	intro_settings_button.size = Vector2(150, 46)
	intro_settings_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_style_button(intro_settings_button)
	intro_settings_button.pressed.connect(_show_intro_settings.bind(true))
	intro.add_child(intro_settings_button)

	var quit_button := Button.new()
	quit_button.name = "QuitButton"
	quit_button.text = "QUIT"
	quit_button.icon = ICON_BUTTON_EXIT
	quit_button.position = Vector2(264, 541)
	quit_button.size = Vector2(150, 46)
	quit_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_style_button(quit_button, "danger")
	quit_button.pressed.connect(_quit_from_menu)
	intro.add_child(quit_button)

	var controls := Label.new()
	controls.text = "WASD  MOVE     MOUSE  LOOK     E  INTERACT"
	controls.position = Vector2(106, 612)
	controls.size = Vector2(500, 26)
	controls.add_theme_font_override("font", font_ui_semibold)
	controls.add_theme_font_size_override("font_size", 11)
	controls.add_theme_color_override("font_color", _alpha(DRIFTWOOD_TAUPE, 0.96))
	intro.add_child(controls)

	intro_contract_panel = _panel(Vector2(720, 70), Vector2(496, 580), "menu")
	intro_contract_panel.name = "ContractPanel"
	intro.add_child(intro_contract_panel)
	var contract_box := VBoxContainer.new()
	contract_box.add_theme_constant_override("separation", 13)
	intro_contract_panel.add_child(contract_box)
	var contract_kicker := Label.new()
	contract_kicker.text = "TONIGHT'S CONTRACT"
	contract_kicker.add_theme_font_override("font", font_ui_bold)
	contract_kicker.add_theme_font_size_override("font_size", 11)
	contract_kicker.add_theme_color_override("font_color", NEON_CYAN)
	contract_box.add_child(contract_kicker)
	var contract_title := Label.new()
	contract_title.text = "MAKE IT TO DAWN"
	contract_title.add_theme_font_override("font", font_ui_bold)
	contract_title.add_theme_font_size_override("font_size", 26)
	contract_box.add_child(contract_title)
	var contract_copy := Label.new()
	contract_copy.text = "01  KEEP CHAT ENTERTAINED\n     Explore. Perform. Turn the room into content.\n\n02  PROTECT THE STREAM\n     Balance stamina, hype, quality, and controversy.\n\n03  SURVIVE THE APARTMENT\n     Dares, decisions, discoveries, and consequences."
	contract_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	contract_copy.add_theme_font_override("font", font_ui_medium)
	contract_copy.add_theme_font_size_override("font_size", 13)
	contract_copy.add_theme_color_override("font_color", _alpha(WARM_CREAM, 0.9))
	contract_copy.custom_minimum_size.y = 218
	contract_box.add_child(contract_copy)
	var contract_rule := ColorRect.new()
	contract_rule.custom_minimum_size.y = 1
	contract_rule.color = _alpha(SOFT_AQUA, 0.16)
	contract_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contract_box.add_child(contract_rule)
	var already_here := Label.new()
	already_here.text = "CHAT IS ALREADY HERE"
	already_here.add_theme_font_override("font", font_ui_bold)
	already_here.add_theme_font_size_override("font_size", 11)
	already_here.add_theme_color_override("font_color", SEAFOAM_GREEN)
	contract_box.add_child(already_here)
	contract_box.add_child(_menu_chat_preview("pixelpigeon", "if you blink, we clip it"))
	contract_box.add_child(_menu_chat_preview("mod_moss  MOD", "every choice becomes content"))
	var social_pressure := Label.new()
	social_pressure.text = "SINGLE-PLAYER. MULTIPLAYER-LIKE PRESSURE."
	social_pressure.add_theme_font_override("font", font_ui_semibold)
	social_pressure.add_theme_font_size_override("font_size", 10)
	social_pressure.add_theme_color_override("font_color", _alpha(SOFT_AQUA, 0.72))
	contract_box.add_child(social_pressure)

	intro_settings_panel = _panel(Vector2(720, 70), Vector2(496, 580), "menu")
	intro_settings_panel.name = "SettingsPanel"
	intro.add_child(intro_settings_panel)
	var settings_box := VBoxContainer.new()
	settings_box.add_theme_constant_override("separation", 15)
	intro_settings_panel.add_child(settings_box)
	var settings_kicker := Label.new()
	settings_kicker.text = "SESSION SETTINGS"
	settings_kicker.add_theme_font_override("font", font_ui_bold)
	settings_kicker.add_theme_font_size_override("font_size", 11)
	settings_kicker.add_theme_color_override("font_color", NEON_CYAN)
	settings_box.add_child(settings_kicker)
	var settings_title := Label.new()
	settings_title.text = "SET THE VIBE"
	settings_title.add_theme_font_override("font", font_ui_bold)
	settings_title.add_theme_font_size_override("font_size", 26)
	settings_box.add_child(settings_title)
	var settings_note := Label.new()
	settings_note.text = "Changes apply immediately and do not interrupt the stream."
	settings_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	settings_note.add_theme_color_override("font_color", _alpha(SOFT_AQUA, 0.78))
	settings_box.add_child(settings_note)
	settings_box.add_child(_settings_label("MASTER VOLUME"))
	var volume_slider := HSlider.new()
	volume_slider.name = "MasterVolumeSlider"
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.value = 0.8
	volume_slider.custom_minimum_size.y = 30
	volume_slider.value_changed.connect(_on_master_volume_changed)
	settings_box.add_child(volume_slider)
	settings_box.add_child(_settings_label("MOUSE SENSITIVITY"))
	var sensitivity_slider := HSlider.new()
	sensitivity_slider.name = "MouseSensitivitySlider"
	sensitivity_slider.min_value = 0.001
	sensitivity_slider.max_value = 0.005
	sensitivity_slider.step = 0.0001
	sensitivity_slider.value = player.mouse_sensitivity
	sensitivity_slider.custom_minimum_size.y = 30
	sensitivity_slider.value_changed.connect(_on_mouse_sensitivity_changed)
	settings_box.add_child(sensitivity_slider)
	var reduced_motion_toggle := CheckButton.new()
	reduced_motion_toggle.name = "ReducedMotionToggle"
	reduced_motion_toggle.text = "REDUCED MOTION"
	reduced_motion_toggle.add_theme_font_override("font", font_ui_semibold)
	reduced_motion_toggle.toggled.connect(_on_reduced_motion_toggled)
	settings_box.add_child(reduced_motion_toggle)
	var settings_spacer := Control.new()
	settings_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_box.add_child(settings_spacer)
	var back_button := Button.new()
	back_button.name = "SettingsBackButton"
	back_button.text = "BACK TO CONTRACT"
	_style_button(back_button)
	back_button.pressed.connect(_show_intro_settings.bind(false))
	settings_box.add_child(back_button)
	intro_settings_panel.hide()
	intro_primary_button.grab_focus()


func _menu_chat_preview(username: String, message: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override(
		"panel", _style_box(_alpha(SOFT_AQUA, 0.04), _alpha(SOFT_AQUA, 0.14), 6, 1, 8, 3)
	)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	card.add_child(box)
	var user_label := Label.new()
	user_label.text = username
	user_label.add_theme_font_override("font", font_ui_semibold)
	user_label.add_theme_font_size_override("font_size", 10)
	user_label.add_theme_color_override("font_color", NEON_CYAN if "MOD" in username else SEAFOAM_GREEN)
	box.add_child(user_label)
	var message_label := Label.new()
	message_label.text = message
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.add_theme_font_override("font", font_ui_regular)
	message_label.add_theme_font_size_override("font_size", 12)
	message_label.add_theme_color_override("font_color", _alpha(WARM_CREAM, 0.88))
	box.add_child(message_label)
	return card


func _settings_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", font_ui_semibold)
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", SOFT_AQUA)
	return label


func _show_intro_settings(show_settings: bool) -> void:
	intro_contract_panel.visible = not show_settings
	intro_settings_panel.visible = show_settings
	if show_settings:
		var back_button := intro_settings_panel.get_node_or_null("VBoxContainer/SettingsBackButton") as Button
		if back_button:
			back_button.grab_focus()
	else:
		intro_settings_button.grab_focus()


func _on_master_volume_changed(value: float) -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_volume_db(master_bus, linear_to_db(maxf(value, 0.001)))
		AudioServer.set_bus_mute(master_bus, value <= 0.001)


func _on_mouse_sensitivity_changed(value: float) -> void:
	if player:
		player.mouse_sensitivity = value


func _on_reduced_motion_toggled(enabled: bool) -> void:
	reduced_motion = enabled


func _reveal_panel(panel: Control) -> void:
	panel.pivot_offset = panel.size * 0.5
	if reduced_motion:
		panel.modulate.a = 1.0
		panel.scale = Vector2.ONE
		return
	panel.modulate.a = 0.88
	panel.scale = Vector2(0.985, 0.985)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(panel, "modulate:a", 1.0, 0.14)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _quit_from_menu() -> void:
	get_tree().quit()


func _panel(screen_position: Vector2, panel_size: Vector2, kind := "default") -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = screen_position
	panel.size = panel_size
	var style: StyleBoxFlat
	match kind:
		"brand":
			style = _style_box(Color(0.018, 0.06, 0.085, 0.95), _alpha(SOFT_AQUA, 0.2), 8, 1, 11, 5, true)
		"stats":
			style = _style_box(Color(0.018, 0.06, 0.085, 0.95), _alpha(SOFT_AQUA, 0.18), 8, 1, 11, 3, true)
		"alert":
			style = _style_box(Color(0.022, 0.065, 0.085, 0.97), _alpha(WARM_AMBER, 0.34), 8, 1, 17, 5, true)
		"prompt":
			style = _style_box(Color(0.025, 0.075, 0.1, 0.96), _alpha(SOFT_AQUA, 0.42), 18, 1, 9, 3, true)
		"compact":
			style = _style_box(Color(0.018, 0.06, 0.085, 0.94), _alpha(SOFT_AQUA, 0.18), 8, 1, 9, 3, true)
		"menu":
			style = _style_box(Color(0.022, 0.065, 0.09, 0.94), _alpha(SOFT_AQUA, 0.2), 10, 1, 22, 4, true)
		"modal":
			style = _style_box(Color(0.018, 0.055, 0.078, 0.98), _alpha(NEON_CYAN, 0.28), 10, 1, 22, 4, true)
		_:
			style = _style_box(Color(0.02, 0.065, 0.09, 0.94), _alpha(SOFT_AQUA, 0.18), 8, 1, 12)
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _add_stat_row(parent: VBoxContainer, title: String, key: String, bar := true) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	parent.add_child(row)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	row.add_child(top)
	var icon := _make_icon(_stat_icon_texture(key), 16, _alpha(_stat_color(key), 0.88))
	stat_icons[key] = icon
	top.add_child(icon)
	var stat_name := Label.new()
	stat_name.text = title
	stat_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stat_name.add_theme_font_override("font", font_ui_semibold)
	stat_name.add_theme_font_size_override("font_size", 9)
	stat_name.add_theme_color_override("font_color", _alpha(SOFT_AQUA, 0.8))
	top.add_child(stat_name)
	var value := Label.new()
	value.custom_minimum_size.x = 48
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.add_theme_font_override("font", font_ui_numeric)
	value.add_theme_font_size_override("font_size", 15)
	value.add_theme_color_override("font_color", WARM_CREAM)
	top.add_child(value)
	stat_labels[key] = value
	if bar:
		var progress := ProgressBar.new()
		progress.show_percentage = false
		progress.custom_minimum_size.y = 6
		progress.max_value = 100
		progress.add_theme_stylebox_override(
			"background", _style_box(_alpha(DRIFTWOOD_TAUPE, 0.18), Color(0, 0, 0, 0), 3, 0, 0)
		)
		progress.add_theme_stylebox_override(
			"fill", _style_box(_alpha(_stat_color(key), 0.88), Color(0, 0, 0, 0), 3, 0, 0)
		)
		row.add_child(progress)
		stat_bars[key] = progress


func _update_hud() -> void:
	if stat_labels.is_empty():
		return
	stat_labels.viewers.text = _format_number(state.viewers)
	stat_labels.hype.text = str(roundi(state.hype))
	stat_labels.stamina.text = str(roundi(state.stamina))
	stat_labels.controversy.text = str(roundi(state.controversy))
	stat_labels.quality.text = str(roundi(state.quality))
	stat_labels.money.text = "$%d" % roundi(state.money)
	for key in stat_bars:
		stat_bars[key].value = state[key]
	var stamina_alert := float(state.stamina) <= 20.0
	var hype_active := float(state.hype) >= 80.0
	var controversy_alert := float(state.controversy) >= 75.0
	var quality_alert := float(state.quality) <= 25.0
	stat_labels.stamina.add_theme_color_override("font_color", WARM_AMBER if stamina_alert else WARM_CREAM)
	stat_labels.hype.add_theme_color_override("font_color", NEON_CYAN if hype_active else WARM_CREAM)
	stat_labels.controversy.add_theme_color_override("font_color", WARM_AMBER if controversy_alert else WARM_CREAM)
	stat_labels.quality.add_theme_color_override("font_color", WARM_AMBER if quality_alert else WARM_CREAM)
	stat_icons.stamina.self_modulate = WARM_AMBER if stamina_alert else SEAFOAM_GREEN
	stat_icons.hype.self_modulate = NEON_CYAN if hype_active else SEAFOAM_GREEN
	stat_icons.controversy.self_modulate = WARM_AMBER if controversy_alert else _alpha(WARM_AMBER, 0.78)
	stat_icons.quality.self_modulate = WARM_AMBER if quality_alert else SOFT_AQUA
	clock_label.text = _format_time(elapsed)
	zone_label.text = current_zone
	var frame_score := _framing_score()
	appeal_label.text = "ROOM APPEAL %d%%   FRAME %d%%" % [roundi(state.appeal), roundi(frame_score)]
	shot_bar.value = frame_score
	mood_label.text = "MOOD: " + ("FERAL" if state.hype > 75 else "LOCKED IN" if state.hype > 48 else "RESTLESS" if state.hype > 25 else "BORED")


func _on_target_changed(label: String) -> void:
	current_target_label = label
	var should_show := not label.is_empty() and active and not ui_paused
	if prompt_tween and prompt_tween.is_valid():
		prompt_tween.kill()
	if not should_show:
		prompt_panel.hide()
		return
	prompt_target_label.text = label
	var was_visible := prompt_panel.visible
	prompt_panel.show()
	if not was_visible and not reduced_motion:
		prompt_panel.modulate.a = 0.0
		prompt_panel.position.y = 632.0
		prompt_tween = create_tween().set_parallel(true)
		prompt_tween.tween_property(prompt_panel, "modulate:a", 1.0, 0.12)
		prompt_tween.tween_property(prompt_panel, "position:y", 626.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		prompt_panel.modulate.a = 1.0
		prompt_panel.position.y = 626.0


func _show_toast(message: String) -> void:
	toast_label.text = message
	var tween := create_tween()
	toast_label.modulate.a = 1.0
	tween.tween_interval(1.7)
	tween.tween_property(toast_label, "modulate:a", 0.0, 0.16 if reduced_motion else 0.42)


func _add_chat(user: String, message: String, donation := false, kind_override := "") -> void:
	if not chat_box:
		return
	var kind := kind_override
	if kind.is_empty():
		if donation:
			kind = "donation"
		elif (user == "mod_moss" or user == "nightmod") and message.begins_with("Streamer chose:"):
			kind = "choice"
		elif user == "mod_moss" or user == "nightmod" or user.begins_with("mod_"):
			kind = "moderator"
		elif user == "shotcaller" or user == "system":
			kind = "system"
		else:
			kind = "viewer"

	var row := PanelContainer.new()
	row.name = "ChatRow_%d" % chat_box.get_child_count()
	row.set_meta("chat_kind", kind)
	row.custom_minimum_size.x = 282
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_stylebox_override("panel", _chat_row_style(kind, chat_box.get_child_count()))
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 2)
	row.add_child(content)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 5)
	content.add_child(header)
	if kind == "donation":
		header.add_child(_make_icon(ICON_DONATION, 12, WARM_AMBER))
	var badge := Label.new()
	badge.add_theme_font_override("font", font_ui_bold)
	badge.add_theme_font_size_override("font_size", 9)
	match kind:
		"donation":
			badge.text = "DONATION"
			badge.add_theme_color_override("font_color", WARM_AMBER)
		"moderator":
			badge.text = "MOD"
			badge.add_theme_color_override("font_color", NEON_CYAN)
		"choice":
			badge.text = "CHOICE"
			badge.add_theme_color_override("font_color", SEAFOAM_GREEN)
		"system":
			badge.text = "SYSTEM"
			badge.add_theme_color_override("font_color", _alpha(SOFT_AQUA, 0.7))
		_:
			badge.text = user
			badge.add_theme_color_override("font_color", SEAFOAM_GREEN)
	header.add_child(badge)
	if kind != "viewer":
		var identity := Label.new()
		identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		identity.text = user.trim_prefix("DONATION ") if kind == "donation" else user
		identity.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		identity.add_theme_font_override("font", font_ui_semibold)
		identity.add_theme_font_size_override("font_size", 10)
		identity.add_theme_color_override("font_color", WARM_CREAM if kind == "donation" else _alpha(SOFT_AQUA, 0.82))
		header.add_child(identity)
	var body := Label.new()
	body.name = "Message"
	body.text = message
	body.custom_minimum_size.x = 265
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_override("font", font_ui_medium if kind in ["donation", "choice"] else font_ui_regular)
	body.add_theme_font_size_override("font_size", 12)
	body.add_theme_color_override("font_color", WARM_CREAM if kind in ["donation", "choice"] else _alpha(SOFT_AQUA, 0.9))
	content.add_child(body)
	chat_box.add_child(row)
	while chat_box.get_child_count() > CHAT_MAX_ROWS:
		var oldest := chat_box.get_child(0)
		chat_box.remove_child(oldest)
		oldest.queue_free()
	if reduced_motion:
		row.modulate.a = 1.0
	else:
		row.modulate.a = 0.0
		create_tween().tween_property(row, "modulate:a", 1.0, 0.12)
	call_deferred("_scroll_chat_to_bottom")


func _chat_row_style(kind: String, index: int) -> StyleBoxFlat:
	match kind:
		"donation":
			return _style_box(_alpha(WARM_AMBER, 0.09), _alpha(WARM_AMBER, 0.42), 6, 1, 6, 3)
		"moderator":
			return _style_box(_alpha(NEON_CYAN, 0.055), _alpha(NEON_CYAN, 0.24), 6, 1, 6, 3)
		"choice":
			return _style_box(_alpha(SEAFOAM_GREEN, 0.08), _alpha(SEAFOAM_GREEN, 0.36), 6, 1, 6, 3)
		"system":
			return _style_box(_alpha(DRIFTWOOD_TAUPE, 0.08), _alpha(SOFT_AQUA, 0.12), 6, 1, 6)
	return _style_box(_alpha(SOFT_AQUA, 0.025 if index % 2 == 0 else 0.04), Color(0, 0, 0, 0), 5, 0, 6)


func _scroll_chat_to_bottom() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not chat_scroll:
		return
	chat_scroll.scroll_vertical = ceili(chat_scroll.get_v_scroll_bar().max_value)


func _clear_chat() -> void:
	if chat_box:
		for child in chat_box.get_children():
			chat_box.remove_child(child)
			child.queue_free()
	if chat_scroll:
		chat_scroll.scroll_vertical = 0


func _format_time(seconds: float) -> String:
	var world_minutes := floori(seconds * 4.0)
	return "%02d:%02d" % [floori(world_minutes / 60.0), world_minutes % 60]


func _format_number(value: float) -> String:
	var text := str(roundi(value))
	var result := ""
	while text.length() > 3:
		result = "," + text.right(3) + result
		text = text.left(-3)
	return text + result


func _add_asset_scene(
	scene_path: String,
	asset_name: String,
	world_position: Vector3,
	world_rotation_degrees := Vector3.ZERO,
	asset_scale := Vector3.ONE,
	keep_world_collision := true
) -> Node3D:
	var packed_resource := load(scene_path)
	if not packed_resource is PackedScene:
		push_error("Coastal Teal asset failed to load: " + scene_path)
		return null
	var instance := (packed_resource as PackedScene).instantiate()
	if not instance is Node3D:
		push_error("Coastal Teal asset is not a Node3D: " + scene_path)
		instance.queue_free()
		return null
	var asset := instance as Node3D
	asset.name = asset_name
	asset.position = world_position
	asset.rotation_degrees = world_rotation_degrees
	asset.scale = asset_scale
	if not keep_world_collision:
		_disable_collision_tree(asset)
	add_child(asset)
	return asset


func _disable_collision_tree(node: Node) -> void:
	if node is CollisionObject3D:
		var collision_object := node as CollisionObject3D
		collision_object.collision_layer = 0
		collision_object.collision_mask = 0
	for child in node.get_children():
		_disable_collision_tree(child)


func _combined_world_mesh_aabb(node: Node3D) -> AABB:
	var found := false
	var combined := AABB()
	var candidates: Array[Node] = [node]
	candidates.append_array(node.find_children("*", "MeshInstance3D", true, false))
	for candidate in candidates:
		if candidate is MeshInstance3D:
			var mesh_instance := candidate as MeshInstance3D
			if not mesh_instance.mesh:
				continue
			var world_bounds: AABB = mesh_instance.global_transform * mesh_instance.mesh.get_aabb()
			if not found:
				combined = world_bounds
				found = true
			else:
				combined = combined.merge(world_bounds)
	return combined


func _add_world_collision_box(node_name: String, size: Vector3, world_position: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 1
	body.position = world_position
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	return body


func _add_interaction_proxy(id: String, label: String, size: Vector3, world_position: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "InteractionProxy_" + id
	body.collision_layer = 2
	body.collision_mask = 1
	body.set_meta("interaction_id", id)
	body.set_meta("interaction_label", label)
	body.position = world_position
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	return body


func _add_box(node_name: String, size: Vector3, world_position: Vector3, color: Color, collision := false, emission := false) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.position = world_position
	mesh_instance.material_override = _material(color, emission)
	add_child(mesh_instance)
	if collision:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		body.position = world_position
		body.add_child(collider)
		add_child(body)
	return mesh_instance


func _add_interactable_box(id: String, label: String, size: Vector3, world_position: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = id.capitalize()
	body.collision_layer = 3
	body.collision_mask = 1
	body.set_meta("interaction_id", id)
	body.set_meta("interaction_label", label)
	body.position = world_position
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _material(color, color == NEON_CYAN or color == OCEAN_TEAL)
	body.add_child(mesh)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	add_child(body)


func _add_interactable_ring_light() -> void:
	var body := StaticBody3D.new()
	body.name = "RingLight"
	body.collision_layer = 2
	body.collision_mask = 1
	body.set_meta("interaction_id", "ring")
	body.set_meta("interaction_label", "RING LIGHT")
	body.position = Vector3(-2.62, 1.46, 3.42)
	var torus_mesh := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.16
	torus.outer_radius = 0.235
	torus_mesh.mesh = torus
	torus_mesh.rotation_degrees.x = 90
	torus_mesh.material_override = _material(Color("#ffd7b0"), true, 0.32)
	body.add_child(torus_mesh)
	var collider := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.3
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	_add_box("RingStand", Vector3(0.05, 1.4, 0.05), Vector3(-2.62, 0.7, 3.42), BLACKENED_METAL)
	_add_box("RingFootA", Vector3(0.48, 0.035, 0.04), Vector3(-2.62, 0.08, 3.42), BLACKENED_METAL)
	_add_box("RingFootB", Vector3(0.04, 0.035, 0.48), Vector3(-2.62, 0.08, 3.42), BLACKENED_METAL)
	ring_light = SpotLight3D.new()
	ring_light.position = Vector3(0, 0, -0.05)
	ring_light.rotation_degrees.x = -5
	ring_light.light_color = WARM_CREAM
	ring_light.light_energy = 0.9
	ring_light.spot_range = 4.8
	ring_light.spot_angle = 48.0
	ring_light.shadow_enabled = true
	ring_light.visible = true
	body.add_child(ring_light)


func _add_cylinder(
	node_name: String,
	radius: float,
	height: float,
	world_position: Vector3,
	color: Color,
	collision := false,
	emission := false,
	rotation_degrees := Vector3.ZERO,
	emission_energy := 1.05
) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 16
	mesh_instance.mesh = cylinder
	mesh_instance.position = world_position
	mesh_instance.rotation_degrees = rotation_degrees
	mesh_instance.material_override = _material(color, emission, emission_energy)
	add_child(mesh_instance)
	if collision:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		collider.shape = shape
		body.position = world_position
		body.rotation_degrees = rotation_degrees
		body.add_child(collider)
		add_child(body)
	return mesh_instance


func _add_box_material(
	node_name: String,
	size: Vector3,
	world_position: Vector3,
	material: Material,
	collision := false
) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.position = world_position
	mesh_instance.material_override = material
	add_child(mesh_instance)
	if collision:
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		body.position = world_position
		body.add_child(collider)
		add_child(body)
	return mesh_instance


func _add_sphere(node_name: String, radius: float, world_position: Vector3, color: Color, emission := false) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 12
	sphere.rings = 6
	mesh_instance.mesh = sphere
	mesh_instance.position = world_position
	mesh_instance.material_override = _material(color, emission)
	add_child(mesh_instance)
	return mesh_instance


func _add_torus(node_name: String, inner_radius: float, outer_radius: float, world_position: Vector3, color: Color, rotation_degrees := Vector3.ZERO) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var torus := TorusMesh.new()
	torus.inner_radius = inner_radius
	torus.outer_radius = outer_radius
	torus.rings = 12
	torus.ring_segments = 8
	mesh_instance.mesh = torus
	mesh_instance.position = world_position
	mesh_instance.rotation_degrees = rotation_degrees
	mesh_instance.material_override = _material(color, false)
	add_child(mesh_instance)
	return mesh_instance


func _add_omni(node_name: String, world_position: Vector3, color: Color, energy: float, light_range: float, shadows := true) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = node_name
	light.position = world_position
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	light.shadow_enabled = shadows
	if shadows:
		light.shadow_opacity = 0.48
	add_child(light)
	return light


func _material(color: Color, emission := false, emission_energy := 1.05) -> Material:
	if not emission:
		if color == WALNUT:
			return MAT_WALNUT
		if color == DRIFTWOOD_TAUPE:
			return MAT_DRIFTWOOD
		if color == BLACKENED_METAL:
			return MAT_BLACKENED_METAL
		if color == BRUSHED_STEEL:
			return MAT_BRUSHED_STEEL
		if color == CHARCOAL:
			return MAT_CHARCOAL
		if color == MIDNIGHT_NAVY:
			return MAT_MIDNIGHT
		if color == OCEAN_TEAL:
			return MAT_OCEAN_MATTE
		if color == FOLIAGE_GREEN:
			return MAT_FOLIAGE
		if color == Color("#071116") or color == Color("#061722") or color == Color("#06131b"):
			return MAT_SCREEN_GLASS
		if color in [
			Color("#101820"),
			Color("#0b1c27"),
			Color("#10232b"),
			Color("#102832"),
			Color("#111c25"),
		]:
			var wall_material := MAT_MIDNIGHT_WALL.duplicate() as StandardMaterial3D
			wall_material.albedo_color = color.lightened(0.09)
			return wall_material
		if color == Color("#2b211c"):
			var floor_material := MAT_WALNUT.duplicate() as StandardMaterial3D
			floor_material.albedo_color = Color("#675044")
			floor_material.uv1_scale = Vector3(6.0, 1.0, 5.0)
			return floor_material

	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if color == CABINET_FACE:
		material.roughness = 0.76
		material.metallic = 0.02
	elif color == Color("#0b4b54"):
		material.roughness = 0.28
		material.metallic = 0.06
		material.clearcoat_enabled = true
		material.clearcoat_roughness = 0.16
	else:
		material.roughness = 0.7
		material.metallic = 0.0
	if emission:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission_energy
	return material

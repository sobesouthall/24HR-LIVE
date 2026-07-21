class_name AudienceViewerPersonas
extends RefCounted

## Fixed, authored MVP audience identities. These are game data, not model-created
## identities, and every outbound request receives this same bounded allow-list.

const PERSONAS := [
	{
		"viewer_id": "moonmilk",
		"display_name": "moonmilk",
		"archetype": "supportive_regular",
		"tone": "warm_dry_humor",
		"interests": ["cozy_routines", "room_design"],
		"dislikes": ["reckless_dares"],
		"chat_frequency": "medium",
		"boundary_style": "respectful",
	},
	{
		"viewer_id": "cliphunter",
		"display_name": "cliphunter",
		"archetype": "clip_archivist",
		"tone": "quick_observational",
		"interests": ["running_jokes", "challenge_results"],
		"dislikes": ["manufactured_drama"],
		"chat_frequency": "high",
		"boundary_style": "playful_not_personal",
	},
	{
		"viewer_id": "cyanstatic",
		"display_name": "cyanstatic",
		"archetype": "setup_enthusiast",
		"tone": "curious_deadpan",
		"interests": ["stream_technology", "lighting", "camera_angles"],
		"dislikes": ["unsafe_cable_chaos"],
		"chat_frequency": "medium",
		"boundary_style": "constructive",
	},
	{
		"viewer_id": "mod_moss",
		"display_name": "mod_moss",
		"archetype": "calm_moderator",
		"tone": "firm_kind_dry",
		"interests": ["community_safety", "stream_lore"],
		"dislikes": ["boundary_pushing", "pile_ons"],
		"chat_frequency": "low",
		"boundary_style": "clear_and_respectful",
	},
]


func all() -> Array:
	return PERSONAS.duplicate(true)


func ids() -> Array[String]:
	var result: Array[String] = []
	for persona_value in PERSONAS:
		var persona: Dictionary = persona_value
		result.append(str(persona["viewer_id"]))
	return result


func has_id(viewer_id: String) -> bool:
	return viewer_id in ids()


func get_persona(viewer_id: String) -> Dictionary:
	for persona_value in PERSONAS:
		var persona: Dictionary = persona_value
		if str(persona["viewer_id"]) == viewer_id:
			return persona.duplicate(true)
	return {}

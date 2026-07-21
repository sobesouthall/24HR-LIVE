export const MODEL_ID = "gpt-5.6-luna";
export const OPENAI_RESPONSES_URL = "https://api.openai.com/v1/responses";

export const LIMITS = Object.freeze({
  maxBodyBytes: 65_536,
  maxEvents: 64,
  maxPersonas: 5,
  maxExistingCanonTitles: 50,
  maxCallbacks: 3,
  maxSourceEvents: 8,
  maxTags: 8,
  maxOutputBytes: 131_072,
  timeoutMs: 12_000,
  rateLimitMax: 8,
  rateLimitWindowMs: 60_000,
});

export const EVENT_TYPES = Object.freeze([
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
]);

export const CANON_STATUSES = Object.freeze([
  "created",
  "no_meaningful_canon",
]);

export const CANON_TONES = Object.freeze([
  "comedic",
  "warm",
  "tense",
  "embarrassing",
  "mysterious",
  "triumphant",
]);

export const VIEWER_STANCES = Object.freeze([
  "amused",
  "supportive",
  "concerned",
  "skeptical",
  "excited",
]);

export const CONTENT_ENUMS = Object.freeze({
  conflict_level: ["low", "medium", "high"],
  horror: ["off", "mild", "on"],
});

export const TIME_BUCKETS = Object.freeze([
  "morning",
  "daytime",
  "evening",
  "late_night",
  "unknown",
]);

export const VIBES = Object.freeze(["calm", "chaos", "balanced", "unspecified"]);

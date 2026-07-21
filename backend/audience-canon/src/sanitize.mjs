import { LIMITS } from "./constants.mjs";

function stringOr(value, fallback = "") {
  return typeof value === "string" ? value.trim() : fallback;
}

function numberOr(value, fallback = null) {
  return typeof value === "number" && Number.isFinite(value) ? value : fallback;
}

function booleanOr(value, fallback = false) {
  return typeof value === "boolean" ? value : fallback;
}

function stringArray(value, detectionLimit) {
  if (!Array.isArray(value)) return [];
  return value.slice(0, detectionLimit).map((item) => stringOr(item));
}

function sanitizeStats(value) {
  const input = value && typeof value === "object" && !Array.isArray(value) ? value : {};
  return {
    stamina: numberOr(input.stamina, 0),
    hype: numberOr(input.hype, 0),
    controversy: numberOr(input.controversy, 0),
    viewers: numberOr(input.viewers, 0),
  };
}

function sanitizeEvent(value) {
  const input = value && typeof value === "object" && !Array.isArray(value) ? value : {};
  const result = {
    event_id: stringOr(input.event_id),
    event_type: stringOr(input.event_type),
    timestamp_seconds: numberOr(input.timestamp_seconds),
    room_id: stringOr(input.room_id),
    object_id: stringOr(input.object_id),
    action: stringOr(input.action),
    result: stringOr(input.result),
    stat_snapshot: sanitizeStats(input.stat_snapshot),
    tags: stringArray(input.tags, LIMITS.maxTags + 1),
    repetition_count: numberOr(input.repetition_count, 1),
    importance_hint: numberOr(input.importance_hint, 0.5),
  };
  return result;
}

function sanitizePersona(value) {
  const input = value && typeof value === "object" && !Array.isArray(value) ? value : {};
  return {
    viewer_id: stringOr(input.viewer_id),
    display_name: stringOr(input.display_name),
    archetype: stringOr(input.archetype),
    tone: stringOr(input.tone),
    interests: stringArray(input.interests, 9),
    dislikes: stringArray(input.dislikes, 9),
    chat_frequency: stringOr(input.chat_frequency),
    boundary_style: stringOr(input.boundary_style),
  };
}

export function sanitizeCanonRequest(value) {
  const input = value && typeof value === "object" && !Array.isArray(value) ? value : {};
  const context = input.session_context && typeof input.session_context === "object"
    ? input.session_context
    : {};
  const settings = input.content_settings && typeof input.content_settings === "object"
    ? input.content_settings
    : {};

  return {
    session_id: stringOr(input.session_id),
    session_context: {
      local_time_bucket: stringOr(context.local_time_bucket, "unknown"),
      session_duration_minutes: numberOr(context.session_duration_minutes, 0),
      selected_vibe: stringOr(context.selected_vibe, "unspecified"),
      ending_stats: sanitizeStats(context.ending_stats),
    },
    events: Array.isArray(input.events)
      ? input.events.slice(0, LIMITS.maxEvents + 1).map(sanitizeEvent)
      : [],
    viewer_personas: Array.isArray(input.viewer_personas)
      ? input.viewer_personas.slice(0, LIMITS.maxPersonas + 1).map(sanitizePersona)
      : [],
    existing_canon_titles: stringArray(
      input.existing_canon_titles,
      LIMITS.maxExistingCanonTitles + 1,
    ),
    content_settings: {
      profanity: booleanOr(settings.profanity, false),
      flirting: booleanOr(settings.flirting, false),
      conflict_level: stringOr(settings.conflict_level, "low"),
      horror: stringOr(settings.horror, "off"),
    },
  };
}


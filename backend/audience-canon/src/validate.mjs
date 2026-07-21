import {
  CANON_STATUSES,
  CANON_TONES,
  CONTENT_ENUMS,
  EVENT_TYPES,
  LIMITS,
  TIME_BUCKETS,
  VIBES,
  VIEWER_STANCES,
} from "./constants.mjs";

const SAFE_ID = /^[a-zA-Z0-9][a-zA-Z0-9_.:-]*$/;
const CANON_ID = /^[a-z0-9][a-z0-9_-]*$/;
const CHAT_FREQUENCIES = ["low", "medium", "high"];

function isObject(value) {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function allowedKeys(value, allowed) {
  return isObject(value) && Object.keys(value).every((key) => allowed.includes(key));
}

function validString(value, min, max, oneLine = true) {
  return typeof value === "string"
    && value.length >= min
    && value.length <= max
    && (!oneLine || !/[\r\n]/.test(value));
}

function validNumber(value, min, max) {
  return typeof value === "number" && Number.isFinite(value) && value >= min && value <= max;
}

function validId(value, max = 80) {
  return validString(value, 1, max) && SAFE_ID.test(value);
}

function validateStats(stats, path, errors) {
  if (!allowedKeys(stats, ["stamina", "hype", "controversy", "viewers"])) {
    errors.push(`${path} has unexpected or missing structure`);
    return;
  }
  for (const name of ["stamina", "hype", "controversy"]) {
    if (!validNumber(stats[name], 0, 100)) errors.push(`${path}.${name} must be 0..100`);
  }
  if (!validNumber(stats.viewers, 0, 100_000_000)) errors.push(`${path}.viewers is out of range`);
}

export function validateCanonRequest(request) {
  const errors = [];
  if (!allowedKeys(request, [
    "session_id",
    "session_context",
    "events",
    "viewer_personas",
    "existing_canon_titles",
    "content_settings",
  ])) {
    errors.push("request structure is invalid");
    return { valid: false, errors };
  }

  if (!validId(request.session_id, 64)) errors.push("session_id is invalid");

  const context = request.session_context;
  if (!allowedKeys(context, [
    "local_time_bucket",
    "session_duration_minutes",
    "selected_vibe",
    "ending_stats",
  ])) {
    errors.push("session_context is invalid");
  } else {
    if (!TIME_BUCKETS.includes(context.local_time_bucket)) errors.push("local_time_bucket is invalid");
    if (!validNumber(context.session_duration_minutes, 0, 1_440)) errors.push("session duration is invalid");
    if (!VIBES.includes(context.selected_vibe)) errors.push("selected_vibe is invalid");
    validateStats(context.ending_stats, "ending_stats", errors);
  }

  if (!Array.isArray(request.events) || request.events.length > LIMITS.maxEvents) {
    errors.push(`events must contain at most ${LIMITS.maxEvents} items`);
  } else {
    const eventIds = new Set();
    for (const [index, event] of request.events.entries()) {
      const path = `events[${index}]`;
      if (!allowedKeys(event, [
        "event_id",
        "event_type",
        "timestamp_seconds",
        "room_id",
        "object_id",
        "action",
        "result",
        "stat_snapshot",
        "tags",
        "repetition_count",
        "importance_hint",
      ])) {
        errors.push(`${path} structure is invalid`);
        continue;
      }
      if (!validId(event.event_id)) errors.push(`${path}.event_id is invalid`);
      if (eventIds.has(event.event_id)) errors.push(`${path}.event_id is duplicated`);
      eventIds.add(event.event_id);
      if (!EVENT_TYPES.includes(event.event_type)) errors.push(`${path}.event_type is not approved`);
      if (!validNumber(event.timestamp_seconds, 0, 172_800)) errors.push(`${path}.timestamp_seconds is invalid`);
      for (const field of ["room_id", "object_id", "action", "result"]) {
        if (!validString(event[field], 0, 80)) errors.push(`${path}.${field} is too long`);
      }
      validateStats(event.stat_snapshot, `${path}.stat_snapshot`, errors);
      if (!Array.isArray(event.tags) || event.tags.length > LIMITS.maxTags
          || event.tags.some((tag) => !validString(tag, 1, 32))) {
        errors.push(`${path}.tags are invalid`);
      }
      if (!Number.isInteger(event.repetition_count) || !validNumber(event.repetition_count, 1, 999)) {
        errors.push(`${path}.repetition_count is invalid`);
      }
      if (!validNumber(event.importance_hint, 0, 1)) errors.push(`${path}.importance_hint is invalid`);
    }
  }

  if (!Array.isArray(request.viewer_personas)
      || request.viewer_personas.length < 1
      || request.viewer_personas.length > LIMITS.maxPersonas) {
    errors.push(`viewer_personas must contain 1..${LIMITS.maxPersonas} items`);
  } else {
    const viewerIds = new Set();
    for (const [index, persona] of request.viewer_personas.entries()) {
      const path = `viewer_personas[${index}]`;
      if (!allowedKeys(persona, [
        "viewer_id",
        "display_name",
        "archetype",
        "tone",
        "interests",
        "dislikes",
        "chat_frequency",
        "boundary_style",
      ])) {
        errors.push(`${path} structure is invalid`);
        continue;
      }
      if (!validId(persona.viewer_id, 64)) errors.push(`${path}.viewer_id is invalid`);
      if (viewerIds.has(persona.viewer_id)) errors.push(`${path}.viewer_id is duplicated`);
      viewerIds.add(persona.viewer_id);
      for (const field of ["display_name", "archetype", "tone", "boundary_style"]) {
        if (!validString(persona[field], 1, 80)) errors.push(`${path}.${field} is invalid`);
      }
      for (const field of ["interests", "dislikes"]) {
        if (!Array.isArray(persona[field]) || persona[field].length > 8
            || persona[field].some((item) => !validString(item, 1, 48))) {
          errors.push(`${path}.${field} is invalid`);
        }
      }
      if (!CHAT_FREQUENCIES.includes(persona.chat_frequency)) errors.push(`${path}.chat_frequency is invalid`);
    }
  }

  if (!Array.isArray(request.existing_canon_titles)
      || request.existing_canon_titles.length > LIMITS.maxExistingCanonTitles
      || request.existing_canon_titles.some((title) => !validString(title, 1, 80))) {
    errors.push("existing_canon_titles are invalid");
  }

  const settings = request.content_settings;
  if (!allowedKeys(settings, ["profanity", "flirting", "conflict_level", "horror"])) {
    errors.push("content_settings are invalid");
  } else {
    if (typeof settings.profanity !== "boolean") errors.push("profanity setting is invalid");
    if (typeof settings.flirting !== "boolean") errors.push("flirting setting is invalid");
    if (!CONTENT_ENUMS.conflict_level.includes(settings.conflict_level)) errors.push("conflict_level is invalid");
    if (!CONTENT_ENUMS.horror.includes(settings.horror)) errors.push("horror setting is invalid");
  }

  return { valid: errors.length === 0, errors };
}

function normalizeTitle(value) {
  return value
    .toLowerCase()
    .replace(/[^a-z0-9\s]/g, " ")
    .replace(/^(the|a|an)\s+/, "")
    .replace(/\s+/g, " ")
    .trim();
}

function levenshtein(left, right) {
  if (left === right) return 0;
  if (!left.length) return right.length;
  if (!right.length) return left.length;
  const previous = Array.from({ length: right.length + 1 }, (_, index) => index);
  for (let i = 1; i <= left.length; i += 1) {
    let diagonal = previous[0];
    previous[0] = i;
    for (let j = 1; j <= right.length; j += 1) {
      const above = previous[j];
      previous[j] = Math.min(
        previous[j] + 1,
        previous[j - 1] + 1,
        diagonal + (left[i - 1] === right[j - 1] ? 0 : 1),
      );
      diagonal = above;
    }
  }
  return previous[right.length];
}

export function titlesAreNearDuplicates(left, right) {
  const a = normalizeTitle(left);
  const b = normalizeTitle(right);
  if (!a || !b) return false;
  if (a === b) return true;
  const ratio = 1 - (levenshtein(a, b) / Math.max(a.length, b.length));
  const aTokens = new Set(a.split(" "));
  const bTokens = new Set(b.split(" "));
  const intersection = [...aTokens].filter((token) => bTokens.has(token)).length;
  const union = new Set([...aTokens, ...bTokens]).size;
  return ratio >= 0.82 || (union > 0 && intersection / union >= 0.8);
}

const PROFANITY = /\b(fuck|shit|bitch|asshole|damn)\b/i;
const FLIRTING = /\b(sexy|kiss me|date me|flirt(?:ing)?|hot for you|crush on you)\b/i;
const HIGH_CONFLICT = /\b(idiot|hate you|shut up|fight me|destroy you|stupid)\b/i;
const HORROR = /\b(gore|bloody corpse|murdered|haunted|demon|severed)\b/i;

const GROUNDED_CONCEPTS = [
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
];

function normalizeGroundingText(value) {
  return ` ${String(value ?? "").toLowerCase().replace(/[^a-z0-9]+/g, " ").trim()} `;
}

function mentionsConcept(text, aliases) {
  return aliases.some((alias) => text.includes(` ${alias} `));
}

function groundingTextForEvents(events) {
  return normalizeGroundingText(events.map((event) => [
    event.event_type,
    event.room_id,
    event.object_id,
    event.action,
    event.result,
    ...(event.tags ?? []),
  ].join(" ")).join(" "));
}

function hasUngroundedKnownConcept(output, request) {
  if (output.status !== "created" || !isObject(output.canon_event)) return false;
  const sourceIds = new Set(output.canon_event.source_event_ids ?? []);
  const sourceEvents = request.events.filter((event) => sourceIds.has(event.event_id));
  const canonText = normalizeGroundingText([
    output.canon_event.title,
    output.canon_event.summary,
    ...(output.canon_event.tags ?? []),
    ...(output.canon_event.viewer_callbacks ?? []).map((callback) => callback.callback_line),
  ].join(" "));
  const recapText = normalizeGroundingText([
    output.stream_recap?.episode_title,
    output.stream_recap?.one_sentence_recap,
    output.stream_recap?.unresolved_thread,
  ].join(" "));
  const sourceEvidence = groundingTextForEvents(sourceEvents);
  const sessionEvidence = groundingTextForEvents(request.events);
  return GROUNDED_CONCEPTS.some((aliases) => (
    (mentionsConcept(canonText, aliases) && !mentionsConcept(sourceEvidence, aliases))
    || (mentionsConcept(recapText, aliases) && !mentionsConcept(sessionEvidence, aliases))
  ));
}

function violatesContentSettings(text, settings) {
  if (!settings.profanity && PROFANITY.test(text)) return true;
  if (!settings.flirting && FLIRTING.test(text)) return true;
  if (settings.conflict_level === "low" && HIGH_CONFLICT.test(text)) return true;
  if (settings.horror === "off" && HORROR.test(text)) return true;
  return false;
}

function isOneSentence(value, maximumLength) {
  if (!validString(value, 1, maximumLength)) return false;
  const endings = value.match(/[.!?]+(?=\s|$)/g) ?? [];
  return endings.length <= 1;
}

function allText(output) {
  const canon = output.canon_event ?? {};
  const recap = output.stream_recap ?? {};
  return [
    canon.title,
    canon.summary,
    ...(Array.isArray(canon.tags) ? canon.tags : []),
    ...(Array.isArray(canon.viewer_callbacks)
      ? canon.viewer_callbacks.map((callback) => callback.callback_line)
      : []),
    recap.episode_title,
    recap.one_sentence_recap,
    recap.unresolved_thread,
  ].filter((value) => typeof value === "string").join(" ");
}

export function validateCanonOutput(output, request) {
  const errors = [];
  if (!allowedKeys(output, ["status", "canon_event", "stream_recap"])) {
    return { valid: false, errors: ["output structure is invalid"] };
  }
  if (!CANON_STATUSES.includes(output.status)) errors.push("status is invalid");

  const canon = output.canon_event;
  const canonKeys = [
    "canon_id",
    "title",
    "summary",
    "tone",
    "importance",
    "source_event_ids",
    "tags",
    "viewer_callbacks",
  ];
  if (!allowedKeys(canon, canonKeys) || !canonKeys.every((key) => Object.hasOwn(canon, key))) {
    errors.push("canon_event structure is invalid");
  } else if (output.status === "no_meaningful_canon") {
    if (canon.canon_id !== "" || canon.title !== "" || canon.summary !== ""
        || canon.importance !== 0 || !Array.isArray(canon.source_event_ids)
        || canon.source_event_ids.length !== 0 || !Array.isArray(canon.tags)
        || canon.tags.length !== 0 || !Array.isArray(canon.viewer_callbacks)
        || canon.viewer_callbacks.length !== 0) {
      errors.push("no_meaningful_canon must have an empty canon_event");
    }
    if (!CANON_TONES.includes(canon.tone)) errors.push("canon tone is invalid");
  } else {
    if (!validString(canon.canon_id, 1, 80) || !CANON_ID.test(canon.canon_id)) errors.push("canon_id is invalid");
    if (!validString(canon.title, 1, 80)) errors.push("canon title is invalid");
    if (!validString(canon.summary, 1, 280)) errors.push("canon summary is invalid");
    if (!CANON_TONES.includes(canon.tone)) errors.push("canon tone is invalid");
    if (!validNumber(canon.importance, 0, 1)) errors.push("canon importance is invalid");

    const eventIds = new Set(request.events.map((event) => event.event_id));
    if (!Array.isArray(canon.source_event_ids)
        || canon.source_event_ids.length < 1
        || canon.source_event_ids.length > LIMITS.maxSourceEvents
        || new Set(canon.source_event_ids).size !== canon.source_event_ids.length
        || canon.source_event_ids.some((id) => !eventIds.has(id))) {
      errors.push("source_event_ids are invalid or ungrounded");
    }

    if (!Array.isArray(canon.tags) || canon.tags.length > LIMITS.maxTags
        || new Set(canon.tags).size !== canon.tags.length
        || canon.tags.some((tag) => !validString(tag, 1, 32))) {
      errors.push("canon tags are invalid");
    }

    const viewerIds = new Set(request.viewer_personas.map((persona) => persona.viewer_id));
    if (!Array.isArray(canon.viewer_callbacks)
        || canon.viewer_callbacks.length < 1
        || canon.viewer_callbacks.length > LIMITS.maxCallbacks) {
      errors.push("viewer_callbacks are invalid");
    } else {
      const callbackViewerIds = new Set();
      for (const callback of canon.viewer_callbacks) {
        if (!allowedKeys(callback, ["viewer_id", "stance", "callback_line"])
            || !Object.hasOwn(callback, "viewer_id")
            || !Object.hasOwn(callback, "stance")
            || !Object.hasOwn(callback, "callback_line")) {
          errors.push("callback structure is invalid");
          continue;
        }
        if (!viewerIds.has(callback.viewer_id)) errors.push("callback viewer_id is not supplied");
        if (callbackViewerIds.has(callback.viewer_id)) errors.push("callback viewer_id is duplicated");
        callbackViewerIds.add(callback.viewer_id);
        if (!VIEWER_STANCES.includes(callback.stance)) errors.push("callback stance is invalid");
        if (!isOneSentence(callback.callback_line, 140)) errors.push("callback line is not one short sentence");
      }
    }

    if (request.existing_canon_titles.some((title) => titlesAreNearDuplicates(canon.title, title))) {
      errors.push("canon title duplicates existing canon");
    }
  }

  const recap = output.stream_recap;
  if (!allowedKeys(recap, ["episode_title", "one_sentence_recap", "unresolved_thread"])
      || !Object.hasOwn(recap, "episode_title")
      || !Object.hasOwn(recap, "one_sentence_recap")
      || !Object.hasOwn(recap, "unresolved_thread")) {
    errors.push("stream_recap structure is invalid");
  } else {
    if (!validString(recap.episode_title, 1, 80)) errors.push("episode_title is invalid");
    if (!isOneSentence(recap.one_sentence_recap, 220)) {
      errors.push("one_sentence_recap is invalid");
    }
    if (recap.unresolved_thread !== null && !validString(recap.unresolved_thread, 1, 180)) {
      errors.push("unresolved_thread is invalid");
    }
  }

  if (violatesContentSettings(allText(output), request.content_settings)) {
    errors.push("output violates content settings");
  }
  if (hasUngroundedKnownConcept(output, request)) {
    errors.push("output mentions a known apartment concept absent from its verified events");
  }

  return { valid: errors.length === 0, errors };
}

import { titlesAreNearDuplicates } from "./validate.mjs";

const MAJOR_TYPES = new Set([
  "challenge_accepted",
  "challenge_refused",
  "moderator_choice_made",
  "stamina_critical",
  "hype_high",
  "controversy_high",
  "hidden_object_discovered",
  "player_selected_calm",
  "player_selected_chaos",
  "unusual_repeated_behavior",
  "major_minigame_result",
]);

function words(value) {
  return String(value || "").replace(/[_-]+/g, " ").replace(/\s+/g, " ").trim();
}

function titleCase(value) {
  return words(value).replace(/\b\w/g, (letter) => letter.toUpperCase());
}

function slug(value) {
  return words(value)
    .toLowerCase()
    .replace(/[^a-z0-9 ]/g, "")
    .trim()
    .replace(/\s+/g, "_")
    .slice(0, 58) || "stream_moment";
}

function clamp(value, minimum, maximum) {
  return Math.min(maximum, Math.max(minimum, value));
}

export function buildNoMeaningfulCanon(request) {
  const duration = Math.round(request?.session_context?.session_duration_minutes ?? 0);
  return {
    status: "no_meaningful_canon",
    canon_event: {
      canon_id: "",
      title: "",
      summary: "",
      tone: "warm",
      importance: 0,
      source_event_ids: [],
      tags: [],
      viewer_callbacks: [],
    },
    stream_recap: {
      episode_title: duration > 0 ? "A Quiet Shift" : "Stream Check-In",
      one_sentence_recap: "The stream ended without one verified event becoming lasting audience canon.",
      unresolved_thread: null,
    },
  };
}

function eventGroupKey(event) {
  return [event.event_type, event.room_id, event.object_id, event.action].join("|");
}

function chooseGroup(events) {
  const groups = new Map();
  for (const event of events) {
    const key = eventGroupKey(event);
    const group = groups.get(key) ?? [];
    group.push(event);
    groups.set(key, group);
  }

  let winner = null;
  let winnerScore = -1;
  for (const group of groups.values()) {
    const maxImportance = Math.max(...group.map((event) => event.importance_hint));
    const repetitions = Math.max(...group.map((event) => event.repetition_count));
    const score = maxImportance + Math.min(group.length, 4) * 0.22 + Math.min(repetitions - 1, 4) * 0.12
      + (MAJOR_TYPES.has(group[0].event_type) ? 0.25 : 0);
    if (score > winnerScore) {
      winner = group;
      winnerScore = score;
    }
  }
  return { group: winner ?? [], score: winnerScore };
}

function isMeaningful(group) {
  if (group.length === 0) return false;
  const first = group[0];
  const repeated = group.length >= 2 || group.some((event) => event.repetition_count >= 2);
  const major = MAJOR_TYPES.has(first.event_type)
    && group.some((event) => event.importance_hint >= 0.72);
  return repeated || major;
}

function titleFor(group) {
  const event = group[0];
  const object = words(event.object_id).toLowerCase();
  if (/fridge|refrigerator/.test(object)) return "The Fridge Standoff";
  if (/door/.test(object)) return "The Door Loop";
  if (/surfboard/.test(object)) return "The Surfboard Secret";
  if (event.event_type === "stamina_critical") return "Running on Empty";
  if (event.event_type === "hype_high") return "The Hype Spike";
  if (event.event_type === "controversy_high") return "The Controversy Turn";
  if (event.event_type === "hidden_object_discovered") return `The ${titleCase(object || "Hidden Object")} Discovery`;
  if (event.event_type === "major_minigame_result") return `The ${titleCase(event.result || "Minigame")} Moment`;
  const subject = object || event.action || event.event_type;
  return `The ${titleCase(subject)} ${group.length >= 2 ? "Loop" : "Moment"}`.slice(0, 80);
}

function summaryFor(group) {
  const event = group[0];
  const repeats = Math.max(group.length, ...group.map((item) => item.repetition_count));
  const action = words(event.action || event.event_type);
  const object = words(event.object_id);
  const room = words(event.room_id);
  const result = words(event.result);
  let sentence = repeats >= 2
    ? `The verified log recorded ${action}${object ? ` with ${object}` : ""} ${repeats} times`
    : `The verified log recorded ${action}${object ? ` with ${object}` : ""}`;
  if (room) sentence += ` in ${room}`;
  if (result) sentence += `, ending with ${result}`;
  return `${sentence}.`.slice(0, 280);
}

function toneFor(event) {
  if (event.event_type === "hidden_object_discovered") return "mysterious";
  if (event.event_type === "major_minigame_result" || event.event_type === "hype_high") return "triumphant";
  if (event.event_type === "controversy_high") return "tense";
  if (event.event_type === "stamina_critical") return "warm";
  return "comedic";
}

function callbacksFor(title, personas) {
  const templates = [
    () => `Still thinking about ${title}.`,
    () => `${title} sequel incoming?`,
    () => `The chat still remembers ${title}.`,
  ];
  return personas.slice(0, 2).map((persona, index) => ({
    viewer_id: persona.viewer_id,
    stance: index === 0 ? "supportive" : "amused",
    callback_line: templates[index]().slice(0, 140),
  }));
}

export function buildScriptedCanon(request) {
  const { group, score } = chooseGroup(request.events);
  if (!isMeaningful(group)) return buildNoMeaningfulCanon(request);

  const selected = group.slice(0, 8);
  const title = titleFor(selected);
  if (request.existing_canon_titles.some((existing) => titlesAreNearDuplicates(title, existing))) {
    return buildNoMeaningfulCanon(request);
  }

  const event = selected[0];
  const tags = [...new Set(selected.flatMap((item) => item.tags))].slice(0, 8);
  if (selected.length >= 2 && !tags.includes("repeated_behavior")) tags.unshift("repeated_behavior");
  const importance = Number(clamp(0.45 + score * 0.18, 0.5, 0.88).toFixed(2));

  return {
    status: "created",
    canon_event: {
      canon_id: `canon_${slug(title)}_${slug(request.session_id).slice(-16)}`.slice(0, 80),
      title,
      summary: summaryFor(selected),
      tone: toneFor(event),
      importance,
      source_event_ids: selected.map((item) => item.event_id),
      tags: tags.slice(0, 8),
      viewer_callbacks: callbacksFor(title, request.viewer_personas),
    },
    stream_recap: {
      episode_title: title,
      one_sentence_recap: `${title} became the session's strongest verified audience moment.`.slice(0, 220),
      unresolved_thread: `Will ${title} return in a future stream?`.slice(0, 180),
    },
  };
}

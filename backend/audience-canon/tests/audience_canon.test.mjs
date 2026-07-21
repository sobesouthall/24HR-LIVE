import test from "node:test";
import assert from "node:assert/strict";
import { Readable } from "node:stream";

import { LIMITS, MODEL_ID, OPENAI_RESPONSES_URL } from "../src/constants.mjs";
import { buildScriptedCanon } from "../src/fallback.mjs";
import {
  createAudienceCanonHttpHandler,
  createInMemoryRateLimiter,
} from "../src/http_handler.mjs";
import { buildOpenAIRequestBody } from "../src/openai_responses.mjs";
import { sanitizeCanonRequest } from "../src/sanitize.mjs";
import { canonizeAudience } from "../src/service.mjs";
import { validateCanonOutput, validateCanonRequest } from "../src/validate.mjs";

function event(overrides = {}) {
  return {
    event_id: "event_14",
    event_type: "interaction_repeated",
    timestamp_seconds: 1_142,
    room_id: "kitchen",
    object_id: "refrigerator",
    action: "opened",
    result: "no_item_taken",
    stat_snapshot: { stamina: 18, hype: 57, controversy: 12, viewers: 3_274 },
    tags: ["repeated_behavior", "low_stamina", "late_night"],
    repetition_count: 3,
    importance_hint: 0.78,
    ...overrides,
  };
}

function persona(overrides = {}) {
  return {
    viewer_id: "moonmilk",
    display_name: "moonmilk",
    archetype: "supportive_regular",
    tone: "warm_dry_humor",
    interests: ["cozy_routines", "room_design"],
    dislikes: ["reckless_dares"],
    chat_frequency: "medium",
    boundary_style: "respectful",
    ...overrides,
  };
}

function request(overrides = {}) {
  return {
    session_id: "session_004",
    session_context: {
      local_time_bucket: "late_night",
      session_duration_minutes: 72,
      selected_vibe: "calm",
      ending_stats: { stamina: 18, hype: 57, controversy: 12, viewers: 3_274 },
    },
    events: [event(), event({ event_id: "event_21", timestamp_seconds: 1_422 })],
    viewer_personas: [persona(), persona({
      viewer_id: "cliphunter",
      display_name: "cliphunter",
      archetype: "clip_archivist",
      tone: "quick_observational",
    })],
    existing_canon_titles: [],
    content_settings: {
      profanity: false,
      flirting: false,
      conflict_level: "low",
      horror: "off",
    },
    ...overrides,
  };
}

function output(overrides = {}) {
  const base = {
    status: "created",
    canon_event: {
      canon_id: "canon_fridge_standoff_001",
      title: "The Fridge Standoff",
      summary: "The verified log recorded repeated refrigerator checks without an item being taken.",
      tone: "comedic",
      importance: 0.74,
      source_event_ids: ["event_14", "event_21"],
      tags: ["repeated_behavior", "late_night"],
      viewer_callbacks: [
        {
          viewer_id: "moonmilk",
          stance: "amused",
          callback_line: "Please do not start another Fridge Standoff tonight.",
        },
        {
          viewer_id: "cliphunter",
          stance: "excited",
          callback_line: "Fridge Standoff II incoming?",
        },
      ],
    },
    stream_recap: {
      episode_title: "The Fridge Standoff",
      one_sentence_recap: "Repeated refrigerator checks became the night's defining audience joke.",
      unresolved_thread: "Will a snack finally be taken next stream?",
    },
  };
  return {
    ...base,
    ...overrides,
    canon_event: { ...base.canon_event, ...(overrides.canon_event ?? {}) },
    stream_recap: { ...base.stream_recap, ...(overrides.stream_recap ?? {}) },
  };
}

function openAIResponse(structuredOutput) {
  return {
    ok: true,
    async text() {
      return JSON.stringify({
        output: [{
          type: "message",
          content: [{ type: "output_text", text: JSON.stringify(structuredOutput) }],
        }],
      });
    },
  };
}

function collectKeys(value, result = new Set()) {
  if (!value || typeof value !== "object") return result;
  for (const [key, child] of Object.entries(value)) {
    result.add(key);
    collectKeys(child, result);
  }
  return result;
}

async function invokeHandler(handler, options = {}) {
  const rawBody = options.rawBody ?? JSON.stringify(options.body ?? request());
  const req = Readable.from([rawBody]);
  req.method = options.method ?? "POST";
  req.url = "/api/audience/canonize";
  req.headers = {
    "content-type": "application/json",
    "content-length": String(Buffer.byteLength(rawBody)),
    ...(options.headers ?? {}),
  };
  req.socket = { remoteAddress: options.ip ?? "127.0.0.1" };

  return new Promise((resolve) => {
    const headers = new Map();
    const res = {
      statusCode: 200,
      setHeader(name, value) { headers.set(name.toLowerCase(), String(value)); },
      end(body = "") {
        resolve({
          status: this.statusCode,
          headers,
          rawBody: String(body),
          body: body ? JSON.parse(String(body)) : null,
        });
      },
    };
    handler(req, res);
  });
}

test("request sanitizer strips unexpected fields and privacy-unsafe extras", () => {
  const sanitized = sanitizeCanonRequest({
    ...request(),
    api_key: "must-not-pass",
    device_information: "must-not-pass",
    events: [{ ...event(), raw_microphone_data: "must-not-pass" }],
    viewer_personas: [{ ...persona(), personal_identifier: "must-not-pass" }],
  });
  const serialized = JSON.stringify(sanitized);
  assert.doesNotMatch(serialized, /must-not-pass/);
  assert.equal(validateCanonRequest(sanitized).valid, true);
});

test("Responses request uses GPT-5.6 Luna, store false, and strict dynamic Structured Outputs", () => {
  const sanitized = sanitizeCanonRequest(request());
  const body = buildOpenAIRequestBody(sanitized);
  assert.equal(body.model, MODEL_ID);
  assert.equal(body.model, "gpt-5.6-luna");
  assert.equal(body.store, false);
  assert.equal(body.safety_identifier.length, 64);
  assert.notEqual(body.safety_identifier, sanitized.session_id);
  assert.deepEqual(body.reasoning, { effort: "low" });
  assert.equal(body.text.format.type, "json_schema");
  assert.equal(body.text.format.strict, true);
  assert.deepEqual(
    body.text.format.schema.properties.canon_event.properties.source_event_ids.items.enum,
    ["event_14", "event_21"],
  );
  assert.deepEqual(
    body.text.format.schema.properties.canon_event.properties.viewer_callbacks.items
      .properties.viewer_id.enum,
    ["moonmilk", "cliphunter"],
  );
  const keys = collectKeys(body.text.format.schema);
  for (const unsupported of ["minLength", "maxLength", "uniqueItems", "oneOf", "allOf"]) {
    assert.equal(keys.has(unsupported), false, `schema contains unsupported keyword ${unsupported}`);
  }
});

test("valid structured response is accepted", async () => {
  let outbound;
  let endpoint;
  const result = await canonizeAudience(request(), {
    mode: "openai",
    apiKey: "test-server-key",
    fetchImpl: async (url, init) => {
      endpoint = url;
      outbound = JSON.parse(init.body);
      return openAIResponse(output());
    },
  });
  assert.equal(result.httpStatus, 200);
  assert.equal(result.body.ok, true);
  assert.equal(result.body.source, "luna");
  assert.equal(result.body.data.canon_event.title, "The Fridge Standoff");
  assert.equal(outbound.store, false);
  assert.equal(endpoint, OPENAI_RESPONSES_URL);
  assert.doesNotMatch(JSON.stringify(result.body), /test-server-key/);
});

test("model timeout returns a complete scripted fallback", async () => {
  const result = await canonizeAudience(request(), {
    mode: "openai",
    apiKey: "test-server-key",
    timeoutMs: 5,
    fetchImpl: async (_url, init) => new Promise((_resolve, reject) => {
      init.signal.addEventListener("abort", () => {
        const error = new Error("aborted");
        error.name = "AbortError";
        reject(error);
      });
    }),
  });
  assert.equal(result.body.ok, false);
  assert.equal(result.body.source, "scripted_fallback");
  assert.equal(result.body.error_code, "model_timeout");
  assert.equal(result.body.data.status, "created");
});

test("malformed response returns fallback without raw model text", async () => {
  const result = await canonizeAudience(request(), {
    mode: "openai",
    apiKey: "test-server-key",
    fetchImpl: async () => openAIResponse("not a structured object"),
  });
  assert.equal(result.body.ok, false);
  assert.equal(result.body.error_code, "invalid_model_output");
  assert.doesNotMatch(JSON.stringify(result.body), /not a structured object/);
});

test("unknown viewer ID is rejected", async () => {
  const invalid = output({
    canon_event: {
      viewer_callbacks: [{
        viewer_id: "invented_viewer",
        stance: "amused",
        callback_line: "I remember that moment.",
      }],
    },
  });
  const result = await canonizeAudience(request(), { mode: "mock", mockOutput: invalid });
  assert.equal(result.body.ok, false);
  assert.equal(result.body.error_code, "invalid_model_output");
});

test("unknown source event ID is rejected", async () => {
  const invalid = output({ canon_event: { source_event_ids: ["event_not_supplied"] } });
  const result = await canonizeAudience(request(), { mode: "mock", mockOutput: invalid });
  assert.equal(result.body.ok, false);
  assert.equal(result.body.error_code, "invalid_model_output");
});

test("known apartment concept absent from verified events is rejected", async () => {
  const invalid = output({
    canon_event: {
      title: "The Surfboard Standoff",
      summary: "The surfboard became the defining moment.",
    },
  });
  const result = await canonizeAudience(request(), { mode: "mock", mockOutput: invalid });
  assert.equal(result.body.ok, false);
  assert.equal(result.body.error_code, "invalid_model_output");
});

test("near-duplicate canon title is rejected", async () => {
  const result = await canonizeAudience(request({ existing_canon_titles: ["Fridge Standoff"] }), {
    mode: "mock",
    mockOutput: output(),
  });
  assert.equal(result.body.ok, false);
  assert.equal(result.body.error_code, "invalid_model_output");
  assert.equal(result.body.data.status, "no_meaningful_canon");
});

test("content-setting violation is rejected", async () => {
  const invalid = output({
    canon_event: {
      viewer_callbacks: [{
        viewer_id: "moonmilk",
        stance: "amused",
        callback_line: "Shut up, idiot.",
      }],
    },
  });
  const result = await canonizeAudience(request(), { mode: "mock", mockOutput: invalid });
  assert.equal(result.body.ok, false);
  assert.equal(result.body.error_code, "invalid_model_output");
});

test("no meaningful event is accepted with a complete empty canon object", async () => {
  const noMeaningful = {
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
      episode_title: "A Quiet Shift",
      one_sentence_recap: "The stream ended without one moment becoming lasting canon.",
      unresolved_thread: null,
    },
  };
  const result = await canonizeAudience(request(), { mode: "mock", mockOutput: noMeaningful });
  assert.equal(result.body.ok, true);
  assert.equal(result.body.data.status, "no_meaningful_canon");
});

test("empty event log avoids any upstream call", async () => {
  let called = false;
  const result = await canonizeAudience(request({ events: [] }), {
    mode: "openai",
    apiKey: "test-server-key",
    fetchImpl: async () => { called = true; throw new Error("should not run"); },
  });
  assert.equal(called, false);
  assert.equal(result.body.ok, true);
  assert.equal(result.body.data.status, "no_meaningful_canon");
});

test("backend unavailable returns fallback and keeps the response playable", async () => {
  const result = await canonizeAudience(request(), {
    mode: "openai",
    apiKey: "test-server-key",
    fetchImpl: async () => { throw new Error("network down"); },
  });
  assert.equal(result.body.ok, false);
  assert.equal(result.body.error_code, "backend_unavailable");
  assert.equal(validateCanonOutput(result.body.data, sanitizeCanonRequest(request())).valid, true);
});

test("overly long event log is rejected before model use", async () => {
  const events = Array.from({ length: LIMITS.maxEvents + 1 }, (_, index) => event({
    event_id: `event_${index}`,
    timestamp_seconds: index,
  }));
  const result = await canonizeAudience(request({ events }), { mode: "mock" });
  assert.equal(result.httpStatus, 400);
  assert.equal(result.body.error_code, "invalid_request");
});

test("backend accepts the Godot event-name contract", () => {
  const godotTypes = [
    "donation_received",
    "player_selected_calm",
    "player_selected_chaos",
    "major_minigame_result",
  ];
  const payload = sanitizeCanonRequest(request({
    events: godotTypes.map((eventType, index) => event({
      event_id: `godot_event_${index}`,
      event_type: eventType,
      timestamp_seconds: 100 + index,
      object_id: "",
      action: eventType,
      result: "recorded",
    })),
  }));
  assert.deepEqual(validateCanonRequest(payload), { valid: true, errors: [] });
});

test("scripted mode creates only valid, grounded output", async () => {
  const sanitized = sanitizeCanonRequest(request());
  const scripted = buildScriptedCanon(sanitized);
  const validation = validateCanonOutput(scripted, sanitized);
  assert.deepEqual(validation, { valid: true, errors: [] });
  assert.deepEqual(scripted.canon_event.source_event_ids, ["event_14", "event_21"]);
});

test("HTTP handler enforces body size", async () => {
  const handler = createAudienceCanonHttpHandler({
    mode: "mock",
    config: {
      maxBodyBytes: 100,
      rateLimitMax: 8,
      rateLimitWindowMs: 60_000,
      allowedOrigins: [],
      sharedToken: "",
    },
  });
  const response = await invokeHandler(handler, { rawBody: JSON.stringify(request()) });
  assert.equal(response.status, 413);
  assert.equal(response.body.error_code, "request_too_large");
});

test("HTTP handler supports optional bearer auth without exposing the token", async () => {
  const handler = createAudienceCanonHttpHandler({
    mode: "mock",
    config: {
      maxBodyBytes: LIMITS.maxBodyBytes,
      rateLimitMax: 8,
      rateLimitWindowMs: 60_000,
      allowedOrigins: [],
      sharedToken: "server-only-token",
    },
  });
  const denied = await invokeHandler(handler);
  assert.equal(denied.status, 401);
  assert.doesNotMatch(denied.rawBody, /server-only-token/);
  const accepted = await invokeHandler(handler, {
    headers: { authorization: "Bearer server-only-token" },
  });
  assert.equal(accepted.status, 200);
});

test("HTTP handler enforces CORS allowlist for browser origins", async () => {
  const handler = createAudienceCanonHttpHandler({
    mode: "mock",
    config: {
      maxBodyBytes: LIMITS.maxBodyBytes,
      rateLimitMax: 8,
      rateLimitWindowMs: 60_000,
      allowedOrigins: ["https://allowed.example"],
      sharedToken: "",
    },
  });
  const denied = await invokeHandler(handler, { headers: { origin: "https://evil.example" } });
  assert.equal(denied.status, 403);
  const accepted = await invokeHandler(handler, { headers: { origin: "https://allowed.example" } });
  assert.equal(accepted.status, 200);
  assert.equal(accepted.headers.get("access-control-allow-origin"), "https://allowed.example");
});

test("HTTP handler rate-limits repeated requests", async () => {
  const rateLimiter = createInMemoryRateLimiter(1, 60_000, () => 1_000);
  const handler = createAudienceCanonHttpHandler({
    mode: "mock",
    rateLimiter,
    config: {
      maxBodyBytes: LIMITS.maxBodyBytes,
      rateLimitMax: 1,
      rateLimitWindowMs: 60_000,
      allowedOrigins: [],
      sharedToken: "",
    },
  });
  assert.equal((await invokeHandler(handler)).status, 200);
  const limited = await invokeHandler(handler);
  assert.equal(limited.status, 429);
  assert.equal(limited.body.error_code, "rate_limited");
  assert.equal(limited.headers.get("retry-after"), "60");
});

import {
  CANON_STATUSES,
  CANON_TONES,
  LIMITS,
  VIEWER_STANCES,
} from "./constants.mjs";

// OpenAI Structured Outputs supports a deliberately bounded JSON Schema subset.
// String lengths and array uniqueness are enforced again by validate.mjs rather
// than sent as unsupported schema keywords.
const stringSchema = () => ({ type: "string" });

export const AUDIENCE_CANON_OUTPUT_SCHEMA = Object.freeze({
  type: "object",
  additionalProperties: false,
  required: ["status", "canon_event", "stream_recap"],
  properties: {
    status: { type: "string", enum: [...CANON_STATUSES] },
    canon_event: {
      type: "object",
      additionalProperties: false,
      required: [
        "canon_id",
        "title",
        "summary",
        "tone",
        "importance",
        "source_event_ids",
        "tags",
        "viewer_callbacks",
      ],
      properties: {
        canon_id: stringSchema(),
        title: stringSchema(),
        summary: stringSchema(),
        tone: { type: "string", enum: [...CANON_TONES] },
        importance: { type: "number", minimum: 0, maximum: 1 },
        source_event_ids: {
          type: "array",
          maxItems: LIMITS.maxSourceEvents,
          items: stringSchema(),
        },
        tags: {
          type: "array",
          maxItems: LIMITS.maxTags,
          items: stringSchema(),
        },
        viewer_callbacks: {
          type: "array",
          maxItems: LIMITS.maxCallbacks,
          items: {
            type: "object",
            additionalProperties: false,
            required: ["viewer_id", "stance", "callback_line"],
            properties: {
              viewer_id: stringSchema(),
              stance: { type: "string", enum: [...VIEWER_STANCES] },
              callback_line: stringSchema(),
            },
          },
        },
      },
    },
    stream_recap: {
      type: "object",
      additionalProperties: false,
      required: ["episode_title", "one_sentence_recap", "unresolved_thread"],
      properties: {
        episode_title: stringSchema(),
        one_sentence_recap: stringSchema(),
        unresolved_thread: { type: ["string", "null"] },
      },
    },
  },
});

export function buildResponseTextFormat(request) {
  const schema = structuredClone(AUDIENCE_CANON_OUTPUT_SCHEMA);
  schema.properties.canon_event.properties.source_event_ids.items.enum = request.events
    .map((event) => event.event_id);
  schema.properties.canon_event.properties.viewer_callbacks.items
    .properties.viewer_id.enum = request.viewer_personas.map((persona) => persona.viewer_id);
  return {
    type: "json_schema",
    name: "audience_canon",
    strict: true,
    schema,
  };
}

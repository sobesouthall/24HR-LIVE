import { createHash } from "node:crypto";
import {
  LIMITS,
  MODEL_ID,
  OPENAI_RESPONSES_URL,
} from "./constants.mjs";
import { AUDIENCE_CANON_INSTRUCTIONS } from "./instructions.mjs";
import { buildResponseTextFormat } from "./schema.mjs";

export class CanonUpstreamError extends Error {
  constructor(code) {
    super(code);
    this.name = "CanonUpstreamError";
    this.code = code;
  }
}

function extractOutputText(response) {
  if (typeof response?.output_text === "string") return response.output_text;
  if (!Array.isArray(response?.output)) return null;
  for (const item of response.output) {
    if (item?.type !== "message" || !Array.isArray(item.content)) continue;
    for (const content of item.content) {
      if (content?.type === "output_text" && typeof content.text === "string") return content.text;
    }
  }
  return null;
}

export function buildOpenAIRequestBody(request) {
  return {
    model: MODEL_ID,
    store: false,
    safety_identifier: createHash("sha256").update(request.session_id).digest("hex"),
    reasoning: { effort: "low" },
    max_output_tokens: 1_200,
    input: [
      {
        role: "developer",
        content: [{ type: "input_text", text: AUDIENCE_CANON_INSTRUCTIONS }],
      },
      {
        role: "user",
        content: [{
          type: "input_text",
          text: `Verified session payload:\n${JSON.stringify(request)}`,
        }],
      },
    ],
    text: { format: buildResponseTextFormat(request) },
  };
}

export async function callOpenAIResponses(request, options = {}) {
  const apiKey = options.apiKey;
  if (!apiKey) throw new CanonUpstreamError("configuration_unavailable");
  const fetchImpl = options.fetchImpl ?? globalThis.fetch;
  if (typeof fetchImpl !== "function") throw new CanonUpstreamError("backend_unavailable");
  const timeoutMs = options.timeoutMs ?? LIMITS.timeoutMs;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);

  try {
    const response = await fetchImpl(OPENAI_RESPONSES_URL, {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${apiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify(buildOpenAIRequestBody(request)),
      signal: controller.signal,
    });
    if (!response?.ok) throw new CanonUpstreamError("upstream_unavailable");
    const raw = await response.text();
    if (Buffer.byteLength(raw, "utf8") > LIMITS.maxOutputBytes) {
      throw new CanonUpstreamError("upstream_response_too_large");
    }
    let responseJson;
    try {
      responseJson = JSON.parse(raw);
    } catch {
      throw new CanonUpstreamError("malformed_upstream_response");
    }
    const outputText = extractOutputText(responseJson);
    if (!outputText) throw new CanonUpstreamError("malformed_upstream_response");
    try {
      return JSON.parse(outputText);
    } catch {
      throw new CanonUpstreamError("malformed_model_output");
    }
  } catch (error) {
    if (error instanceof CanonUpstreamError) throw error;
    if (error?.name === "AbortError") throw new CanonUpstreamError("model_timeout");
    throw new CanonUpstreamError("backend_unavailable");
  } finally {
    clearTimeout(timer);
  }
}

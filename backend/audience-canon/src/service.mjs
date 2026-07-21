import { LIMITS } from "./constants.mjs";
import { buildNoMeaningfulCanon, buildScriptedCanon } from "./fallback.mjs";
import { callOpenAIResponses, CanonUpstreamError } from "./openai_responses.mjs";
import { sanitizeCanonRequest } from "./sanitize.mjs";
import { validateCanonOutput, validateCanonRequest } from "./validate.mjs";

function safeErrorCode(error) {
  if (error instanceof CanonUpstreamError) return error.code;
  return "canonization_failed";
}

function envelope(ok, source, data, errorCode = null) {
  return {
    ok,
    source,
    data,
    error_code: errorCode,
  };
}

function safeScriptedCanon(request) {
  const scripted = buildScriptedCanon(request);
  return validateCanonOutput(scripted, request).valid
    ? scripted
    : buildNoMeaningfulCanon(request);
}

export async function canonizeAudience(rawRequest, options = {}) {
  const request = sanitizeCanonRequest(rawRequest);
  const requestValidation = validateCanonRequest(request);
  if (!requestValidation.valid) {
    return {
      httpStatus: 400,
      body: envelope(false, "scripted_fallback", buildNoMeaningfulCanon(request), "invalid_request"),
    };
  }

  if (request.events.length === 0) {
    return {
      httpStatus: 200,
      body: envelope(true, "scripted", buildNoMeaningfulCanon(request)),
    };
  }

  const env = options.env ?? process.env;
  const mode = String(options.mode ?? env.AUDIENCE_CANON_MODE ?? "scripted").toLowerCase();
  if (mode === "scripted") {
    const output = safeScriptedCanon(request);
    return { httpStatus: 200, body: envelope(true, "scripted", output) };
  }
  if (mode === "mock") {
    const output = options.mockOutput ?? buildScriptedCanon(request);
    const validation = validateCanonOutput(output, request);
    if (validation.valid) return { httpStatus: 200, body: envelope(true, "mock", output) };
    return {
      httpStatus: 200,
      body: envelope(false, "scripted_fallback", safeScriptedCanon(request), "invalid_model_output"),
    };
  }
  if (mode !== "openai") {
    return {
      httpStatus: 200,
      body: envelope(false, "scripted_fallback", safeScriptedCanon(request), "invalid_backend_mode"),
    };
  }

  try {
    const output = await callOpenAIResponses(request, {
      apiKey: options.apiKey ?? env.OPENAI_API_KEY,
      fetchImpl: options.fetchImpl,
      timeoutMs: Number(options.timeoutMs ?? env.AUDIENCE_CANON_TIMEOUT_MS ?? LIMITS.timeoutMs),
    });
    const validation = validateCanonOutput(output, request);
    if (!validation.valid) {
      return {
        httpStatus: 200,
        body: envelope(false, "scripted_fallback", safeScriptedCanon(request), "invalid_model_output"),
      };
    }
    return { httpStatus: 200, body: envelope(true, "luna", output) };
  } catch (error) {
    return {
      httpStatus: 200,
      body: envelope(false, "scripted_fallback", safeScriptedCanon(request), safeErrorCode(error)),
    };
  }
}

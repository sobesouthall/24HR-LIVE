import { timingSafeEqual } from "node:crypto";
import { LIMITS } from "./constants.mjs";
import { buildNoMeaningfulCanon } from "./fallback.mjs";
import { canonizeAudience } from "./service.mjs";

function boundedInteger(value, fallback, minimum, maximum) {
  const parsed = Number(value);
  if (!Number.isFinite(parsed)) return fallback;
  return Math.min(maximum, Math.max(minimum, Math.trunc(parsed)));
}

export function loadHttpConfig(env = process.env) {
  return {
    maxBodyBytes: boundedInteger(
      env.AUDIENCE_CANON_MAX_BODY_BYTES,
      LIMITS.maxBodyBytes,
      4_096,
      262_144,
    ),
    rateLimitMax: boundedInteger(
      env.AUDIENCE_CANON_RATE_LIMIT_MAX,
      LIMITS.rateLimitMax,
      1,
      1_000,
    ),
    rateLimitWindowMs: boundedInteger(
      env.AUDIENCE_CANON_RATE_LIMIT_WINDOW_MS,
      LIMITS.rateLimitWindowMs,
      1_000,
      3_600_000,
    ),
    allowedOrigins: String(env.AUDIENCE_CANON_ALLOWED_ORIGINS ?? "")
      .split(",")
      .map((origin) => origin.trim())
      .filter(Boolean),
    sharedToken: String(env.AUDIENCE_CANON_SHARED_TOKEN ?? ""),
  };
}

export function createInMemoryRateLimiter(maxRequests, windowMs, now = () => Date.now()) {
  const buckets = new Map();
  return {
    allow(key) {
      const time = now();
      const current = buckets.get(key);
      if (!current || current.resetAt <= time) {
        buckets.set(key, { count: 1, resetAt: time + windowMs });
        return { allowed: true, retryAfterSeconds: 0 };
      }
      if (current.count >= maxRequests) {
        return {
          allowed: false,
          retryAfterSeconds: Math.max(1, Math.ceil((current.resetAt - time) / 1_000)),
        };
      }
      current.count += 1;
      return { allowed: true, retryAfterSeconds: 0 };
    },
  };
}

function header(request, name) {
  const value = request.headers?.[name.toLowerCase()];
  return Array.isArray(value) ? value[0] : value;
}

function originAllowed(origin, allowlist) {
  if (!origin) return true;
  return allowlist.includes("*") || allowlist.includes(origin);
}

function addCorsHeaders(response, origin, allowlist) {
  if (!origin || !originAllowed(origin, allowlist)) return;
  response.setHeader("Access-Control-Allow-Origin", allowlist.includes("*") ? "*" : origin);
  response.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
  response.setHeader("Access-Control-Allow-Headers", "Authorization, Content-Type");
  response.setHeader("Access-Control-Max-Age", "600");
  response.setHeader("Vary", "Origin");
}

function tokensMatch(left, right) {
  const leftBytes = Buffer.from(left);
  const rightBytes = Buffer.from(right);
  return leftBytes.length === rightBytes.length && timingSafeEqual(leftBytes, rightBytes);
}

function authorized(request, sharedToken) {
  if (!sharedToken) return true;
  const authorization = String(header(request, "authorization") ?? "");
  if (!authorization.startsWith("Bearer ")) return false;
  return tokensMatch(authorization.slice(7), sharedToken);
}

function clientKey(request) {
  return request.socket?.remoteAddress || String(header(request, "x-real-ip") ?? "unknown");
}

function safeFallback(errorCode) {
  return {
    ok: false,
    source: "scripted_fallback",
    data: buildNoMeaningfulCanon(),
    error_code: errorCode,
  };
}

function sendJson(response, status, body, extraHeaders = {}) {
  for (const [name, value] of Object.entries(extraHeaders)) response.setHeader(name, value);
  response.statusCode = status;
  response.setHeader("Content-Type", "application/json; charset=utf-8");
  response.setHeader("Cache-Control", "no-store");
  response.end(JSON.stringify(body));
}

async function readJsonBody(request, maxBytes) {
  const contentLength = Number(header(request, "content-length") ?? 0);
  if (Number.isFinite(contentLength) && contentLength > maxBytes) {
    const error = new Error("request_too_large");
    error.code = "request_too_large";
    throw error;
  }

  if (request.body !== undefined) {
    const raw = Buffer.isBuffer(request.body)
      ? request.body
      : Buffer.from(typeof request.body === "string" ? request.body : JSON.stringify(request.body));
    if (raw.byteLength > maxBytes) {
      const error = new Error("request_too_large");
      error.code = "request_too_large";
      throw error;
    }
    try {
      return JSON.parse(raw.toString("utf8"));
    } catch {
      const error = new Error("invalid_json");
      error.code = "invalid_json";
      throw error;
    }
  }

  const chunks = [];
  let bytes = 0;
  for await (const chunk of request) {
    const buffer = Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk);
    bytes += buffer.byteLength;
    if (bytes > maxBytes) {
      const error = new Error("request_too_large");
      error.code = "request_too_large";
      throw error;
    }
    chunks.push(buffer);
  }
  try {
    return JSON.parse(Buffer.concat(chunks).toString("utf8"));
  } catch {
    const error = new Error("invalid_json");
    error.code = "invalid_json";
    throw error;
  }
}

export function createAudienceCanonHttpHandler(options = {}) {
  const env = options.env ?? process.env;
  const config = { ...loadHttpConfig(env), ...(options.config ?? {}) };
  const rateLimiter = options.rateLimiter ?? createInMemoryRateLimiter(
    config.rateLimitMax,
    config.rateLimitWindowMs,
  );

  return async function audienceCanonHttpHandler(request, response) {
    const origin = String(header(request, "origin") ?? "");
    addCorsHeaders(response, origin, config.allowedOrigins);

    if (!originAllowed(origin, config.allowedOrigins)) {
      sendJson(response, 403, safeFallback("origin_forbidden"));
      return;
    }
    if (request.method === "OPTIONS") {
      response.statusCode = 204;
      response.setHeader("Cache-Control", "no-store");
      response.end();
      return;
    }
    if (request.method !== "POST") {
      sendJson(response, 405, safeFallback("method_not_allowed"), { Allow: "POST, OPTIONS" });
      return;
    }
    if (!authorized(request, config.sharedToken)) {
      sendJson(response, 401, safeFallback("unauthorized"));
      return;
    }

    const rate = rateLimiter.allow(clientKey(request));
    if (!rate.allowed) {
      sendJson(response, 429, safeFallback("rate_limited"), {
        "Retry-After": String(rate.retryAfterSeconds),
      });
      return;
    }

    let body;
    try {
      body = await readJsonBody(request, config.maxBodyBytes);
    } catch (error) {
      const code = error?.code === "request_too_large" ? "request_too_large" : "invalid_json";
      sendJson(response, code === "request_too_large" ? 413 : 400, safeFallback(code));
      return;
    }

    const result = await canonizeAudience(body, {
      env,
      mode: options.mode,
      apiKey: options.apiKey,
      fetchImpl: options.fetchImpl,
      timeoutMs: options.timeoutMs,
      mockOutput: options.mockOutput,
    });
    sendJson(response, result.httpStatus, result.body);
  };
}


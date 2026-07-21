# 24HR LIVE Audience Canon Backend

This directory is the server-only boundary for the GPT-5.6 Luna Audience Canon Engine. It accepts a compact verified event log at `POST /api/audience/canonize`, asks the OpenAI Responses API for strict structured output, validates the result again, and returns either approved canon or a complete deterministic fallback.

The backend cannot modify game stats, rewards, progression, event eligibility, save data, UI, or chat timing. Godot remains authoritative and decides whether returned canon is accepted or saved.

## Security boundary

- `OPENAI_API_KEY` is read only from the backend process environment.
- Requests to OpenAI set `store: false`.
- The API key, raw upstream body, prompts, and validation details are never returned to the client.
- Input is rebuilt from an allowlist; unexpected fields are discarded.
- The HTTP body is capped at 64 KiB by default and the event log at 64 events.
- Browser origins are denied unless explicitly allowlisted. Native Godot requests normally have no `Origin` header.
- An optional bearer token is supported for trusted development clients.
- A best-effort per-process/IP rate limit is enabled.
- `.env` files below this directory are ignored. Never put the API key in Godot project settings, GDScript, exported resources, screenshots, or repository history.

Do not embed `AUDIENCE_CANON_SHARED_TOKEN` in a publicly distributed Godot build. For a public release, authenticate players through a platform identity or first-party session service and rate-limit at the hosting gateway. The included in-memory limiter resets on process restart and is not a substitute for a distributed production limiter.

## Runtime modes

`AUDIENCE_CANON_MODE` selects one bounded behavior:

- `openai` — calls `https://api.openai.com/v1/responses` with model `gpt-5.6-luna`.
- `mock` — produces deterministic validated canon locally, without a key or network.
- `scripted` — uses only the deterministic fallback. This is also the safe default when no mode is set.

All three modes return the same envelope:

```json
{
  "ok": true,
  "source": "luna",
  "data": {
    "status": "created",
    "canon_event": {},
    "stream_recap": {}
  },
  "error_code": null
}
```

If OpenAI times out, is unavailable, returns malformed JSON, fails grounding checks, violates content settings, or duplicates existing canon, `ok` becomes `false`, `source` becomes `scripted_fallback`, and `data` remains a complete schema-valid result. Partial model output is never returned.

## Local setup

Requirements: Node.js 20 or newer. No npm dependencies are required.

1. Copy `.env.example` to `.env` inside this directory.
2. Keep `AUDIENCE_CANON_MODE=mock` for a no-network demo.
3. Start the backend:

   ```powershell
   node --env-file=.env server.mjs
   ```

4. Confirm `http://127.0.0.1:8787/health` returns an OK response.
5. POST `examples/canonize.request.json` to `http://127.0.0.1:8787/api/audience/canonize`.

PowerShell example:

```powershell
Invoke-RestMethod `
  -Method Post `
  -Uri http://127.0.0.1:8787/api/audience/canonize `
  -ContentType application/json `
  -InFile examples/canonize.request.json
```

For a real Luna call, set these server process values without committing them:

```text
AUDIENCE_CANON_MODE=openai
OPENAI_API_KEY=<server-only secret>
```

The Godot client needs only the backend URL. The URL is configuration, not a secret.

## OpenAI Structured Outputs

`src/openai_responses.mjs` sends:

- model `gpt-5.6-luna`;
- the stable Audience Canon developer instruction;
- the sanitized verified request as user input;
- `store: false`;
- an anonymous SHA-256 `safety_identifier` derived from the already-safe session ID;
- low reasoning effort to bound latency and cost;
- `text.format.type: json_schema`;
- `text.format.strict: true`;
- a root object with every field required and `additionalProperties: false`.

The schema is generated per request. `source_event_ids.items.enum` is limited to supplied event IDs and callback `viewer_id` is limited to supplied viewer IDs. Length, one-sentence, uniqueness, duplicate-title, and content-setting checks are enforced after parsing by `src/validate.mjs`, avoiding Structured Outputs keywords that are unsupported by the API subset.

## Validation and fallback

The backend rejects or falls back on:

- unknown or duplicate source event IDs;
- unknown or duplicate viewer IDs;
- invalid enums, missing fields, unexpected output fields, or excess callbacks;
- text over the documented limits or multiline callback text;
- profanity, flirting, high-conflict language, or horror blocked by content settings;
- near-duplicate canon titles;
- empty or over-limit input structures;
- malformed, oversized, timed-out, or unavailable upstream responses.

An empty event log is resolved locally as `no_meaningful_canon` and never spends an API call. Scripted fallback selects only verified event IDs and supplied viewer IDs.

## Tests

Run from this directory:

```powershell
node --test tests/*.test.mjs
```

The suite covers valid strict output, model timeout, malformed output, unknown viewers, unknown source events, duplicate canon, content-setting violations, no meaningful event, backend outage, empty/over-limit event logs, privacy-field stripping, schema keyword compatibility, request size, optional auth, CORS, rate limiting, and fallback validity. Network access and an OpenAI key are not used by tests.

## Deployment

### Node service (lowest-risk repository-compatible option)

Deploy this directory as the service root on a Node 20+ host. There is no build step. Use:

```text
node server.mjs
```

Set `HOST=0.0.0.0`, the provider's `PORT`, `AUDIENCE_CANON_MODE=openai`, `OPENAI_API_KEY`, the production origin allowlist, timeout, and rate-limit values in the provider's encrypted environment configuration. Terminate TLS at the provider and configure an external request/body/rate limit at the gateway.

### Serverless Node handler

`api/audience/canonize.mjs` exports a standard Node request/response handler suitable for serverless hosts that map the `api/` directory to routes. Configure this directory as the deployment root and Node 20+ as the runtime; the resulting route is `/api/audience/canonize`. Set the same encrypted environment values in the platform dashboard.

Serverless instances do not share the included in-memory limiter. Enable the platform's rate limiter or API gateway before a public launch.

## Files

- `server.mjs` — local/long-running Node server and health route.
- `api/audience/canonize.mjs` — serverless adapter.
- `src/http_handler.mjs` — size, auth, CORS, rate-limit, and safe-envelope boundary.
- `src/service.mjs` — mode selection and fallback orchestration.
- `src/openai_responses.mjs` — Responses API call, timeout, and safe parsing.
- `src/schema.mjs` — strict Structured Outputs schema.
- `src/sanitize.mjs` — request allowlist and unexpected-field removal.
- `src/validate.mjs` — request/output grounding and safety validation.
- `src/fallback.mjs` — deterministic no-network canon and recap.
- `tests/audience_canon.test.mjs` — dependency-free `node:test` coverage.
- `examples/canonize.request.json` — privacy-safe local demo payload.

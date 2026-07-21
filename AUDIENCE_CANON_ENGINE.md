# GPT-5.6 Luna Audience Canon Engine

## Product purpose

The Audience Canon Engine turns a bounded, verified 24HR LIVE session event log into reusable audience memory. At stream end it may create one canon moment, an episode title, a one-sentence recap, and up to three persona-specific callback lines. Approved canon is saved locally. At the beginning of a later stream, scripts may display one saved memory without making another API call.

The feature is additive. It does not replace the authored game loop, chat cadence, event system, or progression.

```text
Authoritative Godot gameplay
        |
        v
bounded verified SessionEventLog (64 retained, 24 sent)
        |
        v
server-only POST /api/audience/canonize
        |
        v
GPT-5.6 Luna + strict Structured Outputs
        |
        v
backend validation -> Godot validation -> canon-only save
        |
        v
script-selected callback in a future stream (no API call)
```

## Phase 1 architecture audit

The active game is the Godot project under `godot/`. Before this integration:

- `godot/scripts/main.gd` owned all runtime state, stats, interactions, authored events, chat, stream start/end, and UI.
- `godot/scripts/player.gd` owned first-person movement, look, ray targeting, and interaction signals.
- there was no active save/load layer, persona data model, `HTTPRequest`, Supabase integration, backend API, autoload, or standalone game-state manager;
- root `server.mjs` served only the older browser prototype.

The smallest stable seam was therefore one additive `AudienceCanonManager` child owned by `Main`, with narrow calls from existing lifecycle functions. No working gameplay system was rewritten and the existing 13-interaction contract remains unchanged.

## Responsibility boundary

Scripts remain authoritative for:

- stats, viewers, rewards, penalties, progression, and save acceptance;
- event and minigame rules, eligibility, cooldowns, and outcomes;
- chat speed and when a saved callback is eligible;
- content settings, UI state, timeouts, and fallback behavior.

GPT-5.6 Luna may only interpret supplied verified events, select a meaningful pattern, summarize it, assign an approved tone, choose supplied persona IDs, write short callback lines, and write the end-of-stream title/recap. Its schema has no gameplay-effect fields. Model output is never applied to game stats.

## Runtime components

### Godot

- `session_event_log.gd` — privacy-safe allowlist, 64-event retention bound, 24-event request bound, deduplication, repetition counters, and importance selection.
- `viewer_personas.gd` — four fixed authored personas; the model cannot create viewers.
- `audience_canon_client.gd` — bounded HTTP client with backend, test-mock, and scripted modes. It never reads an OpenAI key.
- `canon_validator.gd` — second validation boundary for schema, IDs, lengths, enums, callbacks, duplicates, and content settings.
- `canon_fallback.gd` — deterministic canon/recap generation from verified events only.
- `canon_save_store.gd` — versioned canon-only persistence at `user://audience_canon_v1.json`.
- `audience_canon_manager.gd` — session orchestration, stale-request cancellation, save acceptance, and recall selection.
- `audience_canon_recap_panel.gd` — loading, validated, no-canon, and safe-fallback presentation with an always-available restart action.

`main.gd` records only approved events at stream start/end, zone transitions, accepted/repeated interactions, decisions, minigame results, donations, clue discovery, and stat thresholds. A late network response is cancelled/ignored when a new run begins or the player resets.

### Backend

The server-only implementation is `backend/audience-canon/`.

- Endpoint: `POST /api/audience/canonize`
- Local server: `backend/audience-canon/server.mjs`
- Serverless adapter: `backend/audience-canon/api/audience/canonize.mjs`
- OpenAI call: `backend/audience-canon/src/openai_responses.mjs`
- Strict schema: `backend/audience-canon/src/schema.mjs`
- Request/output validation: `backend/audience-canon/src/validate.mjs`

The backend uses the OpenAI Responses API model `gpt-5.6-luna`, `store: false`, low reasoning effort, a SHA-256 anonymous `safety_identifier`, a 12-second default timeout, and strict `text.format` JSON Schema. The event-ID and viewer-ID enums are generated from each sanitized request. See the official [GPT-5.6 Luna model page](https://developers.openai.com/api/docs/models/gpt-5.6-luna) and [Structured Outputs guide](https://developers.openai.com/api/docs/guides/structured-outputs).

## Event contract

Approved event types are:

- `stream_started`
- `stream_ended`
- `room_entered`
- `object_interacted`
- `interaction_repeated`
- `challenge_accepted`
- `challenge_refused`
- `moderator_choice_made`
- `donation_received`
- `donation_acknowledged`
- `donation_ignored`
- `stamina_critical`
- `hype_high`
- `controversy_high`
- `hidden_object_discovered`
- `player_selected_calm`
- `player_selected_chaos`
- `unusual_repeated_behavior`
- `major_minigame_result`

The current game emits only types supported by actual gameplay. It does not fabricate donation acknowledgement/refusal or challenge outcomes that the current loop does not expose.

Each retained event contains only:

```json
{
  "event_id": "event_014",
  "event_type": "object_interacted",
  "timestamp_seconds": 114,
  "room_id": "kitchen",
  "object_id": "stove",
  "action": "started",
  "result": "minigame_pending",
  "stat_snapshot": {
    "stamina": 18,
    "hype": 57,
    "controversy": 12,
    "viewers": 3274
  },
  "tags": ["interactive_object"],
  "repetition_count": 1,
  "importance_hint": 0.52
}
```

Frames, movement samples, microphone data, device data, precise location, account identity, prompts, and unrelated user data are never logged or sent.

## Viewer personas

The MVP allowlist is fixed:

| Viewer ID | Archetype | Tone | Boundary |
| --- | --- | --- | --- |
| `moonmilk` | supportive regular | warm dry humor | respectful |
| `cliphunter` | clip archivist | quick observational | playful, not personal |
| `cyanstatic` | setup enthusiast | curious deadpan | constructive |
| `mod_moss` | calm moderator | firm, kind, dry | clear and respectful |

Personas use interests, dislikes, frequency, and boundary style rather than demographic stereotypes. Luna can select only IDs included in the request.

## Request schema

Godot sends at most the 24 highest-value events:

```json
{
  "session_id": "session_safe_random_id",
  "session_context": {
    "local_time_bucket": "late_night",
    "session_duration_minutes": 6,
    "selected_vibe": "calm",
    "ending_stats": {
      "stamina": 18,
      "hype": 57,
      "controversy": 12,
      "viewers": 3274
    }
  },
  "events": [],
  "viewer_personas": [],
  "existing_canon_titles": [],
  "content_settings": {
    "profanity": false,
    "flirting": false,
    "conflict_level": "low",
    "horror": "off"
  }
}
```

The HTTP body is limited to 64 KiB. Backend sanitization reconstructs the allowlisted shape and discards unexpected fields before validation or model use.

## Strict response schema

Luna must return one object with all fields present:

```json
{
  "status": "created",
  "canon_event": {
    "canon_id": "canon_fridge_standoff_001",
    "title": "The Fridge Standoff",
    "summary": "The verified refrigerator checks became a running chat bit.",
    "tone": "comedic",
    "importance": 0.74,
    "source_event_ids": ["event_014", "event_021"],
    "tags": ["repeated_behavior"],
    "viewer_callbacks": [
      {
        "viewer_id": "moonmilk",
        "stance": "amused",
        "callback_line": "Please do not start another Fridge Standoff tonight."
      }
    ]
  },
  "stream_recap": {
    "episode_title": "The Fridge Standoff",
    "one_sentence_recap": "A repeated kitchen check became the stream's strongest verified audience moment.",
    "unresolved_thread": null
  }
}
```

Approved enums:

- status: `created`, `no_meaningful_canon`
- tone: `comedic`, `warm`, `tense`, `embarrassing`, `mysterious`, `triumphant`
- stance: `amused`, `supportive`, `concerned`, `skeptical`, `excited`

For `no_meaningful_canon`, `canon_event` retains the same required object shape with empty strings/arrays, `importance: 0`, and an approved neutral tone. This avoids conditional/partial objects and keeps all runtime modes on one strict contract.

## Validation and grounding

The backend validates first; Godot validates again before displaying or saving. Checks include:

- exact required shape and approved enums;
- one to eight source event IDs, all present in the supplied log;
- one to three callbacks for `created`, all using supplied viewer IDs;
- unique source IDs, callback viewers, and tags;
- importance range and text limits;
- one-sentence callback and recap limits;
- near-duplicate comparison against existing canon titles;
- content-setting blocklists and authored model instructions;
- no unexpected gameplay-effect fields.

Strict Structured Outputs dynamically constrains provenance IDs and viewer IDs before generation. Deterministic validation remains required because schema conformance alone cannot prove every prose claim. The verified event log is stated as the sole source of truth; any invalid, ungrounded, unsafe, malformed, duplicate, or oversized result is discarded in full. Partial model text is never shown.

## Fallback behavior

Fallback is complete and non-blocking:

1. The existing scripted ending appears immediately.
2. The recap panel shows a loading state.
3. On timeout, transport error, invalid output, missing configuration, or rejected content, deterministic code creates a grounded recap/canon or `no_meaningful_canon`.
4. The same validator runs over the fallback.
5. The player can select **RUN IT BACK** while loading; reset cancels the stale request.

An empty event log avoids an API call. The game remains playable when the backend is offline.

## Save and future recall

Only approved canon is saved. Raw prompts, model responses, event logs, API metadata, and errors are not persisted.

Stored records include canon ID, title, summary, tone, importance, source IDs, created session ID/index, validated callbacks, `times_recalled`, and `last_recalled_session_index`.

At the next stream start, scripts:

- select at most one eligible memory;
- choose at most two saved callbacks;
- inject them through the existing chat renderer after Go Live;
- increment `times_recalled`;
- apply a one-session cooldown and a three-recall cap.

Recall does not call the backend or OpenAI.

## Secret management and authentication

Copy `backend/audience-canon/.env.example` to `.env` only on the backend host. `.env` is ignored.

```text
AUDIENCE_CANON_MODE=openai
OPENAI_API_KEY=<server-only value>
```

Never place `OPENAI_API_KEY` in `project.godot`, GDScript, an exported resource, a screenshot, or a client launch environment. The Godot tree contains no OpenAI key lookup.

The backend supports `AUDIENCE_CANON_SHARED_TOKEN` for trusted local/internal use, and Godot can read a gateway credential from `AUDIENCE_CANON_AUTH_TOKEN`. Do not embed a shared token in a public export. Production should use platform identity or a first-party short-lived session token plus a gateway/distributed rate limiter.

## Local demo

Node.js 20+ is required for the backend; there are no npm dependencies.

### Scripted offline mode

The committed Godot default is `scripted`. Play normally. End a stream after repeating meaningful interactions or completing a major minigame. The same validated save/recall/UI flow runs without a server.

### Local mock backend

In one shell:

```powershell
Set-Location backend/audience-canon
$env:AUDIENCE_CANON_MODE = "mock"
node server.mjs
```

In a second shell at repository root:

```powershell
$env:AUDIENCE_CANON_CLIENT_MODE = "backend"
$env:AUDIENCE_CANON_ENDPOINT = "http://127.0.0.1:8787/api/audience/canonize"
.\PLAY_GODOT_24HR_LIVE.bat
```

The mock path crosses the real Godot HTTP boundary but makes no OpenAI call.

### Live Luna backend

Set `AUDIENCE_CANON_MODE=openai` and `OPENAI_API_KEY` only in the deployed backend environment, then point Godot at its HTTPS endpoint with `AUDIENCE_CANON_ENDPOINT`. The client mode remains `backend`.

## Cost and rate-limit controls

- one request maximum per completed session;
- no request for an empty event log;
- 24 selected events maximum, 64 KiB request maximum;
- 1,200 output-token ceiling;
- 12-second backend timeout and 10-second Godot timeout;
- default per-process/IP limit of eight requests per minute;
- `store: false` on Responses API calls.

Use current pricing from the official model page rather than hard-coding a cost estimate. Public deployment needs provider-level distributed rate limiting because the included in-memory limiter resets when a process/serverless instance restarts.

## Tests

Backend:

```powershell
node --test backend/audience-canon/tests/*.test.mjs
```

Godot:

```powershell
.\.tools\godot\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://tests/audience_canon_core_test.gd
.\.tools\godot\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://tests/audience_canon_game_integration_test.gd
.\.tools\godot\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://tests/audience_canon_recap_panel_acceptance.gd
```

The suites cover valid output, timeout, malformed output, unknown viewer/event IDs, duplicate canon, content-setting violations, no meaningful event, unavailable backend, empty/oversized logs, save/reload, next-session callback, cooldown, input sanitization, auth, CORS, rate limiting, request schema compatibility, and existing gameplay regressions.

Screenshot outputs:

- `godot/polish/audience_canon/screenshots/recap_validated.png`
- `godot/polish/audience_canon/screenshots/future_callback_in_chat.png`
- `godot/polish/audience_canon/screenshots/recap_and_callback_contact_sheet.png`

## Remaining limitations

- A live Luna request requires a server-side key and model entitlement; repository tests use mock/fake upstreams and never need a secret.
- There was no broader pre-existing save system, so canon uses an isolated versioned save file.
- Content-setting validation is deliberately conservative and lexical; a future production service may add a dedicated policy classifier/evaluation layer.
- In-memory rate limiting is suitable for local/single-instance demos, not a public distributed launch.
- The MVP has four fixed personas and one canon candidate per session.

## Rollback

The safest runtime rollback is to leave `audience_canon/runtime_mode="scripted"` or disable the Main integration hooks. Gameplay remains functional because all effects and endings are still authored scripts. The isolated `user://audience_canon_v1.json` file may be retained for a later re-enable; removing the manager/presenter calls does not invalidate any existing gameplay state.

## Roadmap

Possible later work, outside this MVP:

- first-party player/session authentication and distributed throttling;
- migration into a future unified save manager;
- offline evals for grounding, persona consistency, and content settings;
- more authored personas and memory eligibility rules;
- player-facing canon history and deletion controls;
- server-side idempotency for retried session IDs.

# OpenAI Build Week Submission Brief — 24HR LIVE

## Submission thesis

**24HR LIVE** is a first-person cozy-chaotic streamer-survival game where the player must keep a live audience entertained while managing hype, stamina, controversy, stream quality, donations, framing, and escalating apartment events.

The strongest contest framing is:

> **Single-player gameplay with multiplayer-like social pressure.**

The apartment is not only a backdrop. Its zones, lighting, camera framing, objects, and interactions affect the stream. Chat, donations, moderator decisions, minigames, and environmental events form the core loop.

Recommended track: **Apps for Your Life**. The project is a consumer game/experience, not a developer tool, even though Codex was central to building it.

## What the current repository proves

### Working product

The root README documents a playable Godot 4.7 build with:

- first-person movement, mouse look, sprinting, collision, and interaction ray;
- a Coastal Teal creator loft with streamer, lounge, kitchen/bar, mirror, and entry zones;
- interactive ring light and cyan `LIVE` sign;
- reactive chat, donations, troll-lore messages, and timed viral events;
- camera-framing bonuses, stats, cooking and door minigames, and multiple endings;
- a six-minute challenge run with explicit success/failure conditions.

Evidence: `README.md`, `DESIGN.md`, `godot/scripts/main.gd`, `godot/main.tscn`, `godot/tests/`.

### Design and UX evidence

The repository contains a completed UI implementation report with a **93/100** rubric score and **zero hard failures**. It documents:

- a branded opening menu and two-part `24HR LIVE` title treatment;
- structured chat cards for normal, donation, moderator, choice, and system messages;
- stats for viewers, hype, stamina, controversy, stream quality, and donations;
- moderator alerts and explicit `[1]`/`[2]` choices;
- interaction prompts, current-shot/framing panel, settings, and reduced-motion support;
- fixed before/after captures across 12 required states;
- headless acceptance, movement smoke, gameplay cleanup, and LIVE-sign tests.

Evidence: `audit/ui_implementation/UI_IMPLEMENTATION_REPORT.md`, `godot/audit_typography_gui/screenshots/redesign_comparison/`, `godot/tests/final_ui_redesign_acceptance.log`.

### Visual and production workflow

Codex was used across a real project workflow rather than a one-shot code dump:

- browser prototype → Godot migration;
- game-loop and state-system implementation;
- first-person interaction and apartment scene construction;
- Unity/Blender/Godot asset extraction and portability work;
- furniture candidate audits and Top-3 comparisons;
- Cherry Luxe and Coastal Teal material/lighting systems;
- poster, book, decor, icon, GUI, and font audits;
- screenshot-based reference comparison;
- regression harnesses and reports;
- cinematic camera paths and gameplay-recording sequences.

Evidence: `ASSET_CONVERSION_REPORT.md`, `audit/scene_audit/SCENE_REFERENCE_AUDIT.md`, `audit/font_audit/FONT_AUDIT_REPORT.md`, `audit/gui_audit/GUI_ASSET_AUDIT.md`, `COASTAL_TEAL_POLISH_REPORT.md`, `COASTAL_TEAL_GAMEPLAY_CLEANUP_REPORT.md`, `godot/trailer_exports/README.md`.

## Criteria mapping

### 1. Technological Implementation

**Claim to make:** Codex helped implement and validate a non-trivial real-time Godot game with interacting spatial, simulation, UI, content, and production systems.

Evidence to show:

- player movement, camera, collision, ray interaction, and zone logic;
- continuous stream-state simulation and metric changes;
- timed events, donations, minigames, endings, and reset flow;
- runtime-built HUD with structured chat and choice states;
- asset intake/conversion pipeline across Unity, Blender, and Godot;
- automated acceptance and smoke tests;
- visual audit reports and fixed-state screenshot comparisons.

**Do not argue:** “A game is automatically more technical than an app.” The stronger argument is the depth and interaction of this particular implementation.

### 2. Design and user experience

**Claim to make:** The game has one coherent loop: explore/interact → create stream content → audience/state reacts → make a timed decision → survive the next escalation.

Show this from menu to gameplay, not as a furniture walkthrough. The room supports the loop through framing, lighting, zones, and object interactions.

### 3. Potential Impact

**Claim to make:** 24HR LIVE gives cozy-simulation, emergent-story, and social-pressure players a replayable audience experience without requiring real multiplayer participants or the player to be a real streamer.

Keep this grounded. Present it as an entertainment and creative-simulation opportunity, not as an AI-companion or mental-health product.

### 4. Quality of the Idea

**Claim to make:** The differentiated idea is not “a streamer simulator.” It is that the simulated audience is the game mechanic: chat, donations, moderation, room appeal, and player decisions are connected in one survival loop.

Use the concise hook:

> **Go live. Chat reacts. Survive the stream.**

## Codex collaboration narrative

Use this as a factual starting point, then rewrite it in the entrant’s own voice:

> I used Codex as a persistent implementation partner across a Godot project. I directed the product thesis, gameplay loop, audience mechanics, art direction, evaluation rubrics, and final accept/reject decisions. Codex helped scaffold the playable prototype, implement movement and interactions, build the stream-state and HUD systems, assemble and validate environment scenes, process portable assets, create audit/report tooling, and run iterative tests. The work moved through focused passes: browser prototype, Godot gameplay, environment/asset preparation, Coastal Teal restyling, UI/typography implementation, validation, and recording preparation.

The README should distinguish:

- **Codex:** repository implementation, refactors, tests, asset tooling, scene generation, debugging, and iteration;
- **ChatGPT/GPT-5.6:** only the work that can be evidenced as actual GPT-5.6 usage or runtime integration;
- **Human direction:** product concept, game loop, art direction, reference selection, rubrics, scope decisions, and final review.

## Critical GPT-5.6 eligibility check

The official FAQ requires meaningful use of both Codex and GPT-5.6 and says the video and repository should explain how GPT-5.6 is integrated and what it does. A repository search currently finds no OpenAI SDK, Responses API, model identifier, API call, or runtime LLM integration in the active project. The chat content and test fixtures appear authored/simulated in Godot code.

Therefore, do **not** claim that GPT-5.6 currently powers live chat, persona memory, or runtime audience generation unless that is implemented elsewhere and can be shown in the submitted repository/build.

Before submission, choose one honest path:

1. **If GPT-5.6 was meaningfully used in the build process but not at runtime:** document the concrete GPT-5.6 Codex work in the README and video, and explain that runtime chat is deterministic authored simulation in this submission slice.
2. **If the rules require a project/runtime use of GPT-5.6 beyond development assistance:** add a small, reliable, clearly demonstrable GPT-5.6 feature only if it can be completed and tested without destabilizing the build. Do not fake or imply one.
3. **If you cannot verify GPT-5.6 usage or integration:** treat eligibility as unresolved and ask the official Build Week/Devpost support channel before relying on the submission.

This is the highest-risk issue in the current evidence, more important than additional room polish.

## Submission package checklist

- [ ] Choose **Apps for Your Life**.
- [ ] Public YouTube demo, **3 minutes or less**, with English voiceover.
- [ ] Video clearly explains what was built, how Codex was used, and how GPT-5.6 was used/integrated.
- [ ] Public repository, or private repository shared with `testing@devpost.com` and `build-week-event@openai.com`.
- [ ] README with setup, test path, sample data if needed, Codex collaboration, key decisions, GPT-5.6 role, and third-party asset disclosures.
- [ ] `/feedback` Session ID from the primary Codex thread containing most core functionality.
- [ ] Build launches from documented instructions.
- [ ] Third-party asset licenses are documented; questionable source packs are not redistributed publicly.
- [ ] Distinguish pre-existing work from work meaningfully added during the Submission Period with dated evidence.
- [ ] Test every public link in a logged-out browser before submitting.

## Three-minute video structure

**0:00–0:15 — Hook**

Show the title/menu and immediately enter the loft.

> “24HR LIVE is a first-person social-survival game where the audience is the mechanic.”

**0:15–1:25 — Complete loop**

Go live, move to an interaction, show chat/state change, trigger a donation or event, make a choice, and show the consequence.

**1:25–2:05 — Build story**

Briefly show Codex/project evidence: core implementation, asset pipeline, UI/testing pass, and one before/after iteration.

**2:05–2:30 — GPT-5.6 truth**

State exactly what GPT-5.6 did. If it was development-only, say so precisely. If runtime-integrated, show the request → structured result → in-game effect.

**2:30–2:50 — Why it matters**

Name the audience and the differentiator: social pressure and emergent stream stories in a single-player format.

**2:50–3:00 — Close**

> “Every choice becomes content. Go live. Chat reacts.”

## Official requirements checked

The current official Devpost FAQ says the submission needs a working project built with Codex and GPT-5.6, a chosen track, text description, public YouTube demo, code repository, README/setup guidance, and the primary-thread `/feedback` Session ID. It also requires the demo video to be three minutes or less, public on YouTube, include a clear working-project demo, and include voiceover covering what was built, Codex usage, and GPT-5.6 usage. It says prior projects are allowed when new work is clearly documented, and third-party/open-source tools are allowed with applicable licensing and disclosure.

Sources:

- https://openai.devpost.com/details/faqs
- https://openai.com/build-week/


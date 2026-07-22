# 24HR LIVE

A playable Godot 4.7 first-person streamer-survival prototype set inside a dark Coastal Teal creator loft.

## Download the Windows playtest

Open the repository's **Releases** page and download `24HR-LIVE-v0.1.0-build-week-windows-x86_64.zip`. Extract the entire ZIP, then run `24HR LIVE.exe`.

The standalone playtest does not require Godot, an OpenAI key, a backend, or an internet connection. See [PLAYTEST.md](PLAYTEST.md) for controls, troubleshooting, and feedback guidance.

## Local development

With the repository's local Godot 4.7 tooling installed, double-click `PLAY_GODOT_24HR_LIVE.bat`. You can also open `godot/project.godot` in Godot 4.7.

On the intro screen, click **GO LIVE**. Then:

- `W A S D` — move
- Mouse — look
- `Shift` — sprint
- `E` — interact with the targeted object
- `Esc` — release the mouse
- `1` / `2` — answer timed stream events
- `Space` — lock in minigame timing

## Goal

Survive the six-minute challenge stream. Keep hype, stamina, and stream quality above zero while preventing controversy from maxing out. Camera framing, zone choice, lighting, repeated bits, and physical apartment interactions all affect the stream.

## Current prototype

- First-person movement, mouse look, sprinting, collision, and interaction ray
- Coastal Teal apartment with streamer, lounge, kitchen/bar, mirror, and entry zones
- Selected modular furniture and props from `assets/coastal_teal_rebuild`
- Interactive ring light and signature cyan `LIVE` neon
- Reactive gender-neutral chat, donations, troll lore, and timed viral events
- Camera-framing bonuses, stats, cooking/door minigames, and multiple endings

## GPT-5.6 Luna Audience Canon

GPT-5.6 Luna interprets verified session events and converts them into structured audience canon, persona-specific callbacks, and an end-of-stream recap. The model does not control player stats, rewards, progression, or event rules.

The OpenAI key exists only on the optional backend. The committed game defaults to a deterministic scripted mode; a local mock backend exercises the same secure HTTP boundary without a key. Validated canon is saved locally and one eligible callback may appear after a later stream begins, with no additional API call.

See [AUDIENCE_CANON_ENGINE.md](AUDIENCE_CANON_ENGINE.md) for architecture, schemas, setup, deployment, tests, limitations, and rollback.

## Validate

From the repository root:

```powershell
.\.tools\godot\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://coastal_teal_rebuild/_review/validate_coastal_teal.gd
.\.tools\godot\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://tests/coastal_teal_smoke_test.gd
.\.tools\godot\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://tests/movement_smoke_test.gd
.\.tools\godot\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://tests/audience_canon_core_test.gd
.\.tools\godot\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://tests/audience_canon_game_integration_test.gd
node --test backend/audience-canon/tests/*.test.mjs
```

The older browser prototype remains in the repository for reference; the Godot project is the active playable build.

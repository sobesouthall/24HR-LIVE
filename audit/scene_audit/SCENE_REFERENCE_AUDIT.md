# 24HR LIVE — Scene, Reference, and Current-UI Audit

Scope: read-only inspection of the active Godot build, legacy browser prototype, and workspace-stored visual baselines. No production scene, script, resource, or UI was modified.

## Source of truth

- Active product: `godot/project.godot` (Godot 4.7, GL Compatibility, 1280 × 720 viewport, `canvas_items` stretch).
- Launch scene: `godot/main.tscn`. This is only a `Node3D` shell loading `godot/scripts/main.gd`.
- Current gameplay, apartment assembly, simulation, HUD, modal UI, ending UI, and opening menu are all built programmatically in `godot/scripts/main.gd`; there are no separate production HUD/menu `.tscn` scenes to restyle in isolation.
- Player/camera targeting and the interaction ray are in `godot/scripts/player.gd`.
- The current apartment uses Coastal Teal scene resources under `godot/coastal_teal_rebuild/`; the in-game wall centerpiece is instantiated from `godot/coastal_teal_rebuild/lounge_anchor/live_sign/CoastalTeal_LIVE_InRoom.tscn`.
- `README.md` explicitly identifies Godot as the active playable build. Root `index.html`, `styles.css`, and `game.js` are the older browser prototype and are reference material only.
- Current runtime baseline captures produced for this audit are in `godot/audit_typography_gui/screenshots/current_ui_baseline/` (menu, active HUD, interaction prompt, and mod decision). These should be the before images for later variant comparisons.

## Required information architecture to preserve

Persistent gameplay:

- top-left live state and elapsed stream clock;
- left statistics: viewers, hype, stamina, controversy, stream quality, donations;
- right live chat with mood state and up to 12 recent messages;
- bottom-left current shot, current zone, room appeal, and framing score;
- bottom-center contextual `[ E ] INTERACT` prompt plus target name;
- centered transient content-result toast.

Blocking/transient gameplay:

- timed event/mod decision: category tag, countdown, title, explanatory copy, two choices, mouse and `1`/`2` input;
- skill-check/minigame: category, title, instruction, timing track, and Space prompt;
- ending: outcome, explanation, peak viewers, earnings, clips, and restart;
- opening: game title, product promise, Go Live action, tonight's contract, and controls.

These elements expose working systems and should not be removed merely to fit a kit. `ROOM APPEAL` and `FRAME` are mechanically distinct even though they currently share the Current Shot card.

## 1280 × 720 screen-space constraints

The current layout is fixed in pixels in `godot/scripts/main.gd`:

| Element | Position | Size | Constraint |
|---|---:|---:|---|
| Stats | 24, 66 | 205 × 300 | Long labels already approach the narrow width; font metrics are a regression risk. |
| Chat | 922, 66 | 334 × 356 | Largest persistent HUD surface; all message variants must wrap inside roughly 306 px after margins. |
| Current Shot | 24, 586 | 205 × 110 | Occupies the lower-left traversal view and ends 24 px above the bottom edge. |
| Interaction | 515, 620 | 250 × 58 | Two-line prompt; long target names such as `MIDNIGHT INDUCTION HOB` and `Ocean Teal Hero Couch` are the stress cases. |
| Toast | 440, 95 | 400 × 50 | Must stay legible over both warm practical lights and cyan emissive areas. |
| Event/mod decision | 374, 190 | 532 × 330 | Central, time-critical, and input-critical; typography cannot alter choice-button hit areas or timer visibility. |
| Minigame | 374, 220 | 532 × 260 | Timing track and key instruction require immediate visual priority. |
| Ending | 300, 160 | 680 × 400 | Less urgent than moment-to-moment HUD and menu. |

The clean central gameplay aperture is approximately x=229–922 while the upper side panels are visible. The interaction prompt consumes the bottom center, so future HUD work should not add a persistent lower-third. Because only the root stretches while child positions/sizes are hard-coded, 1280 × 720 is the authoritative audit size; test any later implementation at that size before considering broader responsive work.

## Current typography and styling evidence

- The active Godot UI does not load a project font or production `Theme`; labels and buttons use Godot defaults plus local size/color overrides.
- Key sizes are very small: stat labels and chat are 11 px, stat values 14 px, live/clock 16 px, current zone 16 px, prompt 15 px, event title 27 px, and menu title 86 px.
- Every panel uses the same helper-created `StyleBoxFlat`: near-black teal at 90% opacity, 1 px cyan border at 30% opacity, 9 px corners, and 12–14 px content margins. This explains the current visual uniformity.
- Progress bars and buttons are not given a branded component skin; they inherit Godot's default presentation.
- Chat username and message are concatenated into one 11 px `Label`. Ordinary chat is soft aqua, moderator text is cyan only for `mod_moss`, and donation messages are amber text only. There is no badge, avatar, username weight change, or donation container.
- The opening menu is a full-screen dark teal `ColorRect` with a plain two-line `24HR\nLIVE` label and a default `GO LIVE` button. It has hierarchy by scale, but no memorable logo construction.
- The legacy browser CSS names `DM Mono`, `Playfair Display`, and `Manrope`, but contains no `@font-face` declarations or external font imports; those names are not reliable proof that the fonts rendered. It also belongs to the obsolete cherry/pink direction. Its useful reference value is semantic geometry (keycap prompt, distinct donation card, separated stat rows), not its palette or type choices.

## Visual-reference classification

Use the references in this order:

1. **Current runtime baselines — functional source of truth.** `godot/audit_typography_gui/screenshots/current_ui_baseline/` shows the actual menu, HUD density, prompt, and mod decision at the target resolution.
2. **Final gameplay-room captures — contrast and composition source of truth.** Best paths are:
   - `godot/polish/gameplay_cleanup/screenshots/pass_03_final/streamer_corner.png`
   - `godot/polish/gameplay_cleanup/screenshots/pass_03_final/lounge.png`
   - `godot/polish/gameplay_cleanup/screenshots/pass_03_final/kitchen.png`
   - `godot/polish/gameplay_cleanup/screenshots/pass_03_final/entryway.png`
   - `godot/polish/gameplay_cleanup/screenshots/pass_03_final/vanity_personal.png`
   These omit HUD, so they are not evidence for functional UI layout; they are the correct backgrounds for readability/glow tests.
3. **LIVE-sign reference — wordmark construction source of truth.** `godot/polish/lounge_anchor/screenshots/live_sign_precision/precision_contact_sheet.png` verifies the forward-italic hollow cyan outline and upright `FOCUS. CREATE. CONNECT.` subtitle across front, wide, lounge, and gameplay-like angles. Preserve this construction even if a font is used only as a drafting reference.
4. **Advertising/promotional imagery — mood and hierarchy only.** `godot/coastal_teal_rebuild/_review/screenshots/promotional_wide_angle.png`, `lounge_vignette.png`, and `streamer_station_vignette.png` communicate aspirational lighting and brand energy, not HUD density or placement.
5. **Older review capture — historical only.** `godot/coastal_teal_rebuild/_review/screenshots/gameplay_camera_view.png` predates the final room/sign polish and should not override the later gameplay-cleanup or LIVE-sign precision sets.

No separately named advertising/menu/reference bundle was found in the workspace outside the above audit and polish sets; conversation-supplied images should retain the roles defined in the brief and should not be treated as literal gameplay layouts.

## Evidence-based priority and risk

| Priority | Surface | Why now | Principal risk |
|---|---|---|---|
| P0 | Opening menu/logo | First impression is currently a default-font title and default button; highest brand gain. | Building a logo that conflicts with the already-authoritative in-world LIVE construction or loses readability at 1280 × 720. |
| P0 | Live chat | Largest persistent panel and the product's primary mechanic; current rows lack username/message/donation/mod hierarchy. | New font metrics can reduce visible history, cause wrapping/vertical overflow, or obscure room content. Test longest supplied chat lines and 12-row load. |
| P0 | Stats | Continuous survival information, currently six visually equal rows with unstyled 5 px bars. | `CONTROVERSY` and `STREAM QUALITY` are width stress cases; color-only state must not become the only cue. Numeric alignment must remain stable. |
| P1 | Mod/event decision | Central, timed, consequential, and already supports tag/title/body/two choices. | Any decorative frame or font expansion can squeeze choice copy, timer, hit targets, or keyboard affordances. Preserve behavior exactly. |
| P1 | Interaction prompt | Repeated throughout exploration and central to apartment-as-gameplay. | Fixed 250 × 58 footprint versus variable target-name length; prompt must read over every room zone. |
| P2 | Current Shot, live pill, toasts, icons | Valuable supporting identity after the core surfaces are coherent. | Expanding peripheral chrome reduces the clear first-person view and competes with the LIVE wall landmark. |

The chief implementation risk is architectural: `godot/scripts/main.gd` owns world construction, simulation, and all UI in one large script. A broad UI-scene refactor is out of deadline scope. After audit approval, make backed-up, localized changes (font resources/theme/component helpers) and compare additive 1280 × 720 captures for menu, ordinary HUD, dense chat/donation, mod decision, and longest interaction target before touching production behavior.


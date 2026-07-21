# 24HR LIVE - Font, GUI, Icon, and Button Audit

**Status:** Phase 1 and Phase 2 complete. This is an additive audit. No production UI font, theme, scene, panel, icon, button, gameplay system, or import setting was replaced.

## Executive decision

Use the following restrained three-family typography system:

- **Logo/display:** Spiced Rum Supernova
- **UI/readability:** Inter Variable
- **Optional chaos/social accent:** Grandstander Variable at approximately weight 650

Build the interface from a small native Godot Coastal Teal component system:

- Recreate the Audacious kit's strongest `StyleBoxFlat` geometry and button-state logic in short, project-owned resources.
- Use Kenney CC0 icons now for generic controls, warning, signal, camera, and status needs.
- Use SunGraphica Minimal solid icons only after the commercial license or purchase evidence is retained with the project.
- Use native Godot progress bars and a text-built `[E]` keycap.
- Do not import a whole GUI kit, persistent blur, full-screen sci-fi layouts, mobile bevels, trivia assets, rank badges, real-platform logos, or mixed unlabeled icon packs.

The result should read as a real broadcast overlay and a polished game HUD through hierarchy, spacing, state, and semantic color - not through universal cyan glow.

## Source-of-truth hierarchy

| Evidence | Authority in this audit | Decision |
|---|---|---|
| Current gameplay and opening-screen captures | Function, required information, overlap, and 1280 x 720 screen-space constraints | Preserve the current information architecture and safe central view |
| Current Godot UI construction | Existing behavior, node relationships, and implementation risk | Restyle components; do not rewrite working gameplay systems |
| Advertising renders | Aspirational energy, social pressure, identity, and type hierarchy | Borrow energy and hierarchy only; do not copy their density into the HUD |
| Supplied LIVE reference | Hollow, forward-italic cyan-outline centerpiece | Treat as authoritative for the in-world wordmark |
| Existing in-room LIVE implementation | Production geometry and placement | Keep it; it is already hand-built native geometry rather than a font |

The existing sign uses closed native tube paths with a consistent 12-degree affine slant and the exact upright subtitle `FOCUS. CREATE. CONNECT.`. A font may guide proportions, but should not replace that production centerpiece.

Visual evidence:

- [Scene, reference, and current-UI audit](scene_audit/SCENE_REFERENCE_AUDIT.md)
- [Reference hierarchy board](visual_evidence/reference_hierarchy_board.png)
- [Current UI baseline contact sheet](visual_evidence/current_ui_baseline_contact_sheet.png)
- [Individual reproducible baseline captures](../godot/audit_typography_gui/screenshots/current_ui_baseline)
- [LIVE-sign source and design notes](../godot/coastal_teal_rebuild/lounge_anchor/live_sign/SOURCE_AND_DESIGN_NOTES.md)

## Current UI diagnosis

The production UI is functional and uses the correct dark Coastal Teal palette, but almost every component shares the same panel treatment: a dark translucent fill, one thin cyan border, a 9 px corner radius, and similar text emphasis. This creates visual uniformity where the game needs social and gameplay priority.

| System | What works | Current issue | Audit priority |
|---|---|---|---:|
| Opening menu | Clear contract and start action | Plain stacked sans title; weak logo/first impression; HUD ghosts behind the overlay | 1 |
| Live chat | Correct identities, reactions, donations, and mood content | Username and message collapse into one line; donation/mod states are mostly color-only; little scanning hierarchy | 2 |
| Stats | All required values fit a compact column | Generic bars, no semantic grouping, and weak numeric emphasis | 3 |
| Mod decision | Central, readable, and functionally complete | Same panel language as passive HUD; choices do not feel consequential enough | 4 |
| Interaction prompt | Safe center-bottom placement and readable action | Generic pill/card; key and verb lack a designed relationship | 5 |
| Donation row | Visible in chat | Plain amber text instead of a distinct but compact event state | 6 |
| Current shot | Compact and useful | Text-only, low hierarchy, and visually detached from camera/framing mechanics | 7 |

The current layout establishes important limits: stats at the upper left, chat at the upper right, current shot at the lower left, prompt at center-bottom, and major decisions in the center. These placements should remain unless testing proves a specific overlap or localization failure.

The active build has no separate production HUD or menu scene: `godot/main.tscn` is a thin shell and `godot/scripts/main.gd` constructs the apartment, simulation, HUD, opening menu, decisions, minigame, and ending at runtime. That monolithic ownership makes a broad UI-scene refactor inappropriate before the deadline. Future implementation should use backed-up, localized font/theme/component helpers and preserve behavior.

---

# Phase 1 - Font audit and typography system

## Inventory result

The audit indexed the entire repository so downloaded GUI-kit fonts and generated editor/package-cache fonts could not be missed.

| Measure | Result |
|---|---:|
| Font files/faces indexed | 1,306 |
| Successfully parsed | 1,306 (0 failures, including all 4 WOFF2 files) |
| Deployable files under `assets/` | 1,291 |
| Files in `assets/third_party/fonts/` | 1,273 |
| Internal family names | 1,255 |
| Family/source dispositions | 1,256 |
| OTF / TTF / WOFF / WOFF2 | 1,045 / 253 / 4 / 4 |
| Variable-font faces | 6 |
| Exact duplicate binaries after the first copy | 4 |
| Faces missing at least one required specimen character | 51 |
| Faces with restricted-embedding OS/2 bit | 0 |
| Generated Unity PackageCache files rejected as non-deployable | 15 |

The inventory records the real name tables rather than trusting filenames. It includes source path, SHA-256, file/container/outline format, family and subfamily, weight and width class, italic/condensed flags, glyph and Unicode coverage, required-text coverage, variable axes, OpenType features, embedding flags, embedded license strings, provenance, and Godot-readiness notes.

Complete evidence:

- [File-level font inventory (CSV)](font_audit/generated/inventory/font_inventory.csv)
- [File-level font inventory (JSON)](font_audit/generated/inventory/font_inventory.json)
- [Family inventory](font_audit/generated/inventory/family_inventory.csv)
- [Complete rejected/disposition list](font_audit/generated/inventory/rejected_fonts.csv)
- [Inventory summary](font_audit/generated/inventory/inventory_summary.md)
- [License evidence](font_audit/LICENSE_EVIDENCE.md)
- [Full Phase 1 report](font_audit/FONT_AUDIT_REPORT.md)

## Font scoring rubric

Every serious candidate was scored out of 100:

| Criterion | Weight |
|---|---:|
| Brand fit | 20 |
| Small-size readability | 20 |
| Numeric clarity | 15 |
| Logo potential | 15 |
| Streamer/social-interface fit | 10 |
| Coastal Teal compatibility | 10 |
| Technical readiness | 5 |
| Licensing confidence | 5 |

All subscores and reasons are in [candidate_scores.csv](font_audit/candidate_scores.csv).

## Category 1 - Top title/logo fonts

| Rank | Font | Style | Small-size readability | Best use | Strengths | Weaknesses | Score |
|---:|---|---|---|---|---|---|---:|
| 1 | **Spiced Rum Supernova** | Forward-drawn techno display; energetic without military styling | Fair; display sizes only | `24HR LIVE` logo, menu hero, rare major stinger | Most ownable silhouette; strong `2`, `4`, `R`, and `E`; complete required English text; direct TTF | One Regular face; too stylized for body UI; outline construction needs care | **86** |
| 2 | **Venite Adoremus** | Clean forward-slanted display sans | Fair-to-good at headings | Safer logo, menu hero, event heading | Clearest conventional letterforms; complete required text and printable ASCII | Less distinctive than Spiced Rum; one face only | **83** |
| 3 | **Gnaw Hard Italic** | Rounded, fast, high-energy techno display | Fair; logo only | Conditional alternate logo | Excellent large silhouette and streamer energy | Narrower coverage; internal metadata is not a true italic; NALGames copyright requires purchase-scope confirmation | **82** |

**Reserve:** Barking at Stars, 81/100. It is a safer blocky fallback but has less forward motion and reads more like a generic game font.

The filenames are not reliable metadata. For example, `Gnaw Hard Italic.otf` internally reports a Regular subfamily, italic angle 0, and no italic flag. The slant is drawn into the glyphs. Spiced Rum and Venite also look slanted but internally report Regular, width class 5, and no italic/condensed flag.

## Category 2 - Top UI/readability fonts

| Rank | Font | Style | Small-size readability | Best use | Strengths | Weaknesses | Score |
|---:|---|---|---|---|---|---|---:|
| 1 | **Inter Variable** | Neutral modern UI sans | Excellent | All HUD, chat, stats, menu copy, prompts, buttons, alerts | Best density; 100-900 weight and 14-32 optical-size axes; very broad coverage; clear counters; `tnum` and slashed-zero support | Identity must come from hierarchy, layout, color, and the logo | **86** |
| 2 | **Montserrat Variable** | Geometric modern sans | Very good | Headings, buttons, larger stats | Strong hierarchy and numerics; 100-900 weight axis | Wider and less efficient for rapid chat; defaults to Thin unless weight is set | **82** |
| 3 | **Roboto Flex** | Highly configurable variable sans | Excellent | Full UI alternate | Excellent clarity; weight, width, grade, optical-size, and slant control | Thirteen axes and a long source path add needless deadline QA versus Inter | **81** |

**Reserves:** JetBrains Mono for isolated numerics/debug texture only; Varela Round for a friendlier single-face alternate; Source Code Pro only for rare data/code texture. None should replace Inter across the full HUD.

## Category 3 - Top accent/stylized fonts

| Rank | Font | Style | Small-size readability | Best use | Strengths | Weaknesses | Score |
|---:|---|---|---|---|---|---|---:|
| 1 | **Grandstander Variable** | Human, playful, slightly unhinged | Good in short phrases at 600-700 | `MOOD: FERAL`, dare titles, rare escalation/callback tags | Expresses social comedy and chaos; variable weight; clear enough for brief callouts | Becomes childish/noisy when used for messages, controls, or persistent HUD | **82** |
| 2 | **Juliett Bold Italic** | Handwritten/editorial human accent | Good for short phrases | Personal note, viewer callback, softer seasonal accent | Coherent Regular/Bold/Italic/Bold Italic family; explicit local OFL | Too editorial and narrow for dense real-time UI; incomplete edge punctuation | **80** |

**Reserve:** Tilt Neon, 78/100. It is readable and palette-compatible, but too literally makes neon the identity.

## Three proposed pairings

1. **Recommended:** Spiced Rum Supernova + Inter Variable + Grandstander 650. Best split between recognizable brand, frictionless gameplay reading, and rare social chaos.
2. **Sharper conditional alternate:** Gnaw Hard Italic + Roboto Flex + Juliett Bold Italic. Strong, but requires more font-axis QA and explicit purchase-scope confirmation for Gnaw Hard.
3. **Readable block fallback:** Barking at Stars + Montserrat 500 + Tilt Neon. Cohesive and readable, but less ownable and more likely to drift into generic tech-game styling.

Visual specimens use the actual required game text:

- [Three-pairing comparison](font_audit/generated/specimens/pairings_comparison.png)
- [Recommended full specimen](font_audit/generated/specimens/pairing_a_spiced_rum_inter_grandstander.png)
- [Recommended hollow-outline construction test](font_audit/generated/specimens/pairing_a_outline_wordmark_variant.png)
- [Pairing B specimen](font_audit/generated/specimens/pairing_b_gnaw_hard_roboto_flex_juliett.png)
- [Pairing C specimen](font_audit/generated/specimens/pairing_c_barking_stars_montserrat_tilt_neon.png)
- [All category contact sheets](font_audit/generated/contact_sheets)

Every full specimen includes:

`24HR LIVE` / `FOCUS. CREATE. CONNECT.` / `LIVE CHAT` / `MOOD: FERAL` / `VIEWERS 3,609` / `HYPE 100` / `DONATION +$20` / `Chat is getting weird` / `[E] INTERACT` / `Ocean Teal Hero Couch`

## Recommended typography role map

| Role | Recommendation |
|---|---|
| Primary game logo | Spiced Rum Supernova, custom outline/inline construction; hero sizes only |
| In-world LIVE sign | Keep existing native geometry; use the font only as an optional proportion reference |
| `FOCUS. CREATE. CONNECT.` | Inter 600, upright, modest tracking, no glow dependency |
| Main-menu headings | Inter 750-800; Spiced Rum only for title and one major state/stinger |
| HUD labels | Inter 600-700 uppercase |
| Chat usernames / messages | Inter 650 / Inter 400-450 |
| Numeric statistics | Inter 700 with tabular numerals (`tnum`) |
| Donation and mod emphasis | Inter 750-800; optional Grandstander 650 for one very short reaction line |
| Buttons and prompts | Inter 650-750 |
| Seasonal/chaos accent | Grandstander 600-700, short lines only |

Normal gameplay can operate with only Spiced Rum and Inter. Grandstander is optional and must remain rare.

## Rejected-font summary

- Blackletter, western, world, horror, and stencil faces carry the wrong genre.
- Brush, grunge, handwriting, pictorial, and most cartoon faces lose clarity during fast play.
- Pixel faces are resolution-sensitive and conflict with the polished cinematic loft.
- Most sci-fi, square, and computer faces are single-style novelty displays that push the HUD toward generic cyberpunk.
- Most heavy/light sans folders contain one-off display faces rather than a real hierarchy-capable family.
- Any face missing a required specimen character is rejected for current production UI.
- Fonts with unclear local or embedded license evidence remain blocked until documented.
- Redundant web containers are unnecessary when a parsed TTF/OTF is supplied.
- Unity PackageCache fonts are non-deployable provenance even when visually useful.

The complete family-by-family decision and reason is in [rejected_fonts.csv](font_audit/generated/inventory/rejected_fonts.csv).

## Font licensing and Godot readiness

- The supplied Chequered Ink All Fonts Pack agreement permits commercial video-game use subject to its stated payment, company-size/turnover, licensed-unit, anti-extraction, no-redistribution, and no-AI-training conditions. The user states that a commercial license was purchased. Retain the receipt, verify release-time eligibility, and include a no-reuse notice for bundled commercial fonts. This is an asset-management recommendation, not legal advice.
- Juliett has an explicit local SIL Open Font License 1.1 file.
- The selected GUI-kit Google fonts contain embedded SIL OFL 1.1 statements and installable-embedding flags. Retain the OFL text and copyright notices in third-party notices.
- Godot 4.7 supports TTF, OTF, WOFF, and WOFF2 dynamic fonts, and `FontVariation` supports OpenType variation axes and features: [official font loading documentation](https://docs.godotengine.org/en/4.7/tutorials/io/runtime_file_loading_and_saving.html#fonts) and [official FontVariation documentation](https://docs.godotengine.org/en/4.7/classes/class_fontvariation.html).
- The project's own Godot 4.7 runtime directly loaded all eight shortlisted TTF/OTF binaries successfully (8/8, error 0). Evidence: [compatibility log](../godot/audit_typography_gui/font_compatibility.log) and [additive validation harness](../godot/audit_typography_gui/validate_font_compatibility.gd).
- Prefer the supplied TTF files for the recommended system. Set Inter's `wght` and `opsz` explicitly and Grandstander's `wght` to approximately 650; do not rely on raw variable-font defaults.

---

# Phase 2 - GUI, icon, and button asset audit

## Inventory result

The GUI audit recursively inspected the unpacked assets and top-level archives under `assets/third_party/gui, icons, and buttons/`.

| Measure | Result |
|---|---:|
| Enumerated entries | 22,557 |
| Unpacked files | 22,534 |
| Top-level ZIP archives | 23 |
| Unpacked size | 2,584.92 MiB |
| Component groups | 524 |
| Raster files | 19,919 |
| Vector files | 240 |
| Layered source files | 272 |
| Godot-native files | 166 |
| Paths over 260 characters | 230 |

Complete evidence:

- [All-file GUI inventory](gui_audit/all_files_inventory.csv)
- [Kit inventory](gui_audit/kit_inventory.csv)
- [Component inventory](gui_audit/component_inventory.csv)
- [Archive inventory](gui_audit/archive_inventory.csv)
- [License evidence matrix](gui_audit/license_evidence.csv)
- [Full Phase 2 report](gui_audit/GUI_ASSET_AUDIT.md)

## GUI scoring rubric

| Criterion | Weight |
|---|---:|
| Gameplay readability | 25 |
| Visual hierarchy | 20 |
| 24HR LIVE brand fit | 15 |
| Typography compatibility | 10 |
| Implementation efficiency | 10 |
| Scalability/responsiveness | 10 |
| Originality/platform independence | 5 |
| Technical readiness | 5 |

All candidate subscores, source paths, technical notes, platform-copy risk, license status, and estimates are in [candidate_scores.csv](gui_audit/candidate_scores.csv).

## Top UI system choices

| Rank | Candidate | Score | Use | Decision |
|---:|---|---:|---|---|
| 1 | Audacious Glassmorphism `StyleBoxFlat` subset | **89** | Panels and button states | Recreate selected scalable geometry in Coastal Teal; do not copy the whole project or use persistent blur |
| 2 | Kenney Game Icons | **86** | Generic controls, warning, signal, camera/status | Use a curated 8-12 glyph CC0 subset now |
| 3 | SunGraphica Minimal solid icons | **84** | Chat, audience, donation, quality, stamina | Best semantic match, but block production use until license/purchase proof is retained |
| 4 | SunGraphica outline icons | **81** | Secondary larger icons | Conditional; use only at 20 px or larger after license clearance |
| 5 | Audacious blur shader | **72** | Rare future menu/modal experiment | Defer and profile; its default loop reaches a 21 x 21, 441-sample kernel per pixel |
| 6 | Game UI Collection fragments | **70** | Geometry reference only | Do not ship the fixed raster system |

The strongest solution is a coherent mixture of a scalable native surface system and a tiny curated icon vocabulary. No full downloaded kit should define the whole interface.

## Selected components by UI function

| Function | Component and treatment | Scale/technical plan | Estimate | Deadline |
|---|---|---|---:|---|
| Opening menu | Audacious button-state logic; Spiced Rum logo and Inter hierarchy carry identity | Native `StyleBoxFlat`; 6-8 px radius; no blur | 4-6 h | Must |
| Live chat | Audacious compact panel with one 4-6 px Ocean Teal identity rail | Native containers; local donation/mod row variants; no raster stretch | 4-6 h | Must |
| Stats | Compact native card plus Godot `ProgressBar` style boxes | Inter tabular numerals; Seafoam fill, taupe track | 3-4 h | Must |
| Mod alert/decisions | Native alert card and compact two-button group; Kenney warning icon | Strong arrival state and one pulse maximum | 3-5 h | Must |
| Interaction prompt | Short native pill with text-built `[E]` keycap | Content-sized and localization-safe | 1.5-2.5 h | Must |
| Donation | Semantic row inside chat rather than a separate ornamental frame | Reuse chat StyleBox with local accent | 2-3 h | If chat is open |
| Current shot | Compact card; optional Kenney movie/signal icon | Horizontal native layout; 18-20 px icon | 2-3 h | If time remains |
| Shared buttons | Recreated normal/hover/pressed/disabled states | 44-48 px minimum height; 100-160 ms transition | 2-3 h | Prerequisite |
| Shared icons | Kenney now; Minimal solid after clearance | Import 8-12 named glyphs; normalize optical bounds | 2-4 h | Prerequisite |

The exact source references, alternatives, restyles, license gates, and scalability notes are in [function_selection_matrix.csv](gui_audit/function_selection_matrix.csv).

## Proposed 24HR LIVE UI design system

### Surfaces

- Two persistent levels only: near-opaque Midnight Navy HUD surface and a slightly lighter inset/alert surface.
- One 4-6 px Ocean Teal identity rail on brand-defining panels such as chat.
- Selective 1 px Seafoam or Soft Aqua lines at 30-50% opacity; do not outline every nested element.
- Standard cards use 6-8 px radii. Reserve 20 px pills for prompts or short status chips.
- Do not stack multiple translucent cards or use persistent gameplay blur.

### Semantic color

- Neon Cyan means live, focused, selected, or newly arrived.
- Warm Cream carries primary content.
- Seafoam carries positive structure and readable fills.
- Driftwood Taupe carries disabled states, tracks, and secondary information.
- Donation and moderator color is local to the affected row/card, not a tint over the entire HUD.

### Buttons and interaction states

- Minimum primary height: 44-48 px.
- Normal: dark surface and subtle line.
- Hover/focus: Soft Aqua 10-15% fill plus an explicit focus outline.
- Pressed: Ocean Teal 30-40% fill.
- Disabled: Taupe around 20% with reduced text contrast.
- One short 100-160 ms transition. Only high-priority arrivals may pulse once.
- Keep labels live and typeset; never ship raster buttons with baked text.

### Icons

- Import only 8-12 glyphs, never complete packs or sprite sheets.
- Use one icon style per panel; do not mix solid and outline glyphs.
- Outline icons require 20 px minimum and small-size stroke QA.
- Exclude Twitch, YouTube, Steam, and all other real-platform marks.
- Prefer text when it scans faster: `[E] INTERACT`, stat abbreviations, and donation amounts remain text-led.

## Elements to discard or keep only as reference

- **Full sci-fi screens/dialogue frames:** polished in isolation but too dense, fixed, generic-cyberpunk, and deadline-heavy.
- **Game UI raster fragments:** some geometry is useful reference, but baked effects and missing slice metadata make them fragile.
- **Sci-fi progress sheets:** huge source sheets with no runtime-ready slicing; native bars are clearer and responsive.
- **Mobile dark-bevel kit:** dated, inset-heavy, fixed-raster, and not locally license-documented.
- **Kenney ranks:** technically excellent and cleared, but military progression is the wrong semantic language for moderation.
- **Unlabeled 128 px sets:** mixed styles, poor naming, inconsistent bounds, and weak provenance.
- **Dmochas trivia template:** an unrelated Ren'Py application/runtime, not a Godot component library.
- **Real-platform icons:** reject regardless of visual quality to preserve platform independence.
- **Persistent blur:** too expensive and contrary to fast gameplay legibility.

## Contact sheets and comparison screenshots

- [GUI-system previews](gui_audit/contact_sheet_01_gui_system_previews.png)
- [Panels, buttons, and progress bars](gui_audit/contact_sheet_02_panels_buttons_bars.png)
- [Solid social/stream icons](gui_audit/contact_sheet_03_social_stream_icons.png)
- [Outline icon candidates](gui_audit/contact_sheet_03b_outline_icons.png)
- [Input and reaction candidates](gui_audit/contact_sheet_04_input_and_reactions.png)
- [Glass source values and Coastal Teal reconstruction](gui_audit/contact_sheet_05_glass_stylebox_reference.png)
- [Functional variant comparison board](gui_audit/variant_comparison_board.png)

These are audit-only images and do not overwrite gameplay screenshots.

## Deadline recommendation

The core pass is approximately **18-29 hours**:

1. Shared native surface, button, and focus tokens.
2. Opening menu/logo hierarchy.
3. Chat, donation-row, and moderator-row variants.
4. Stats card and native progress bars.
5. Mod decision card.
6. Text-built interaction prompt.
7. Curated icons only where they improve recognition.

Donation and current-shot variants add approximately **4-6 hours** if their base panels are already being edited. Defer blur experiments, broad settings polish, full-kit adaptation, and large icon-family normalization.

## Production gates before implementation

- Retain the Chequered Ink receipt and verify the supplied license conditions at release.
- Confirm that Gnaw Hard is inside the purchased license scope before considering it.
- Retain SIL OFL notices for Inter, Grandstander, and any other selected OFL font.
- Do not use SunGraphica or other vendor-note-only assets until the actual use-rights evidence is stored locally.
- Recreate selected Audacious styles under short production paths; do not import its cache/project wholesale.
- Back up production UI files before Phase 3.
- Test at the real 1280 x 720 gameplay size, then at narrower/localized layouts and with alert/prompt overlap states.

## Final recommendation

The best pre-deadline visual upgrade is not more decoration. It is a sharper identity stack:

1. **Spiced Rum Supernova** makes the opening screen recognizable.
2. **Inter Variable** makes chat, stats, choices, and numerics fast to read.
3. A **native Coastal Teal surface system** creates hierarchy with rails, insets, state, and semantic color.
4. **Kenney's curated CC0 icons** cover immediate generic needs; stronger social icons remain a documented-license upgrade.
5. The existing **native in-world LIVE sign stays unchanged** and remains the authoritative centerpiece.

That system is cohesive, scalable, platform-independent, and implementable without rewriting gameplay.

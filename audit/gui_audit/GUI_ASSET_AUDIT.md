# Phase 2 — GUI, Icon, and Button Asset Audit

**Status:** Complete. This is an additive audit only. No production scene, theme, script, gameplay asset, or import setting was changed.

## Recommendation

The strongest deadline-safe direction is a **native Godot Coastal Teal component system**, not the wholesale adoption of any downloaded GUI kit:

1. Recreate a small, short-path subset of the Audacious glass kit's `StyleBoxFlat` geometry and button-state logic. It is the best scalable foundation, but persistent blur should not be used.
2. Use Kenney's CC0 icons immediately for generic controls, warning, signal, and camera/status needs.
3. Treat SunGraphica Minimal solid icons as the preferred semantic set for chat, donation, audience, and stream-state symbols **only after the commercial license/purchase evidence is retained locally**.
4. Build stat fills with native Godot `ProgressBar` style boxes and the interaction keycap with text. The downloaded raster progress bars and key art offer less clarity and more implementation risk.
5. Reject the full-screen sci-fi, mobile-bevel, trivia-template, rank, and unlabeled icon systems for production. They are either off-brand, fixed-resolution, visually dated, weakly documented, or too expensive to normalize before the deadline.

This approach preserves the current information architecture while giving 24HR LIVE a recognizable visual grammar: quiet dark surfaces, restrained Seafoam structure, a small Ocean Teal identity rail, cyan reserved for live/active states, and Warm Cream for readable content.

## Audit scope and method

The audit recursively inspected `assets/third_party/gui, icons, and buttons/`, including unpacked folders and the top-level ZIP archives. File headers—not filenames alone—were used for raster format, size, and alpha detection. Files were grouped into 524 component families, visually sampled, scored, and compared against the supplied Coastal Teal brief and current functional priorities.

The score is out of 100 using the requested rubric:

- gameplay readability: 25
- visual hierarchy: 20
- 24HR LIVE brand fit: 15
- typography compatibility: 10
- implementation effort: 10, where a higher score means faster/lower-risk implementation
- scalability/responsiveness: 10
- originality/platform independence: 5
- technical readiness: 5

License findings below report only evidence present in the supplied files; they are an asset-management gate, not legal advice.

## Inventory snapshot

| Measure | Result |
|---|---:|
| Total enumerated entries | 22,557 |
| Unpacked files | 22,534 |
| Top-level ZIP archives | 23 |
| Unpacked size | 2,584.92 MiB |
| Archive size, compressed | 548.31 MiB |
| Archive size, uncompressed | 2,594.56 MiB |
| Component groups | 524 |
| Raster files | 19,919 |
| Vector files | 240 |
| Layered source files | 272 |
| Godot-native files | 166 |
| Assets declaring alpha | 19,830 |
| Paths above 260 characters | 230 |

Twenty-two of the 23 archives have a matching unpacked directory. `Juliett_Font_0_7.zip` is the unmatched archive in this asset area and belongs in the font audit, not this GUI recommendation.

### Package-family inventory

| Family | Unpacked files | Size | Notable formats/content | Audit disposition |
|---|---:|---:|---|---|
| Audacious Glassmorphism | 1,080 | 32.63 MiB | 43 `.tres`, 73 `.res`, 27 scenes, 58 SVG, blur shader, Godot cache | **Select a recreated StyleBox subset**; do not import the whole project/cache |
| Kenney Game Icons | 434 | 3.88 MiB | PNG sizes plus SVG/AI masters | **Select a curated CC0 subset** |
| Kenney Game Icons Expansion | 810 | 7.00 MiB | PNG sizes plus SVG/AI masters | **Select only if a needed semantic glyph is absent in base set** |
| Kenney Ranks | 644 | 0.78 MiB | PNG/SVG rank and badge imagery | Reject for current social HUD |
| SunGraphica Minimal Icons | 3,813 | 179.48 MiB | 3,753 raster, 35 vector, 24 layered | **Conditional semantic favorite**; license evidence required |
| SunGraphica Outline Icons | 1,665 | 139.81 MiB | 1,630 raster, 25 vector, 9 layered | Conditional secondary set at 20 px or larger |
| Game UI Collection | 3,043 | 317.64 MiB | 2,979 raster, 46 vector, 17 layered | Geometry reference only |
| Sci Fi Game UI | 7,429 | 1,569.98 MiB | 7,185 raster, 51 vector, 190 layered | Reject as a system |
| Sci Fi Game UI Free | 304 | 42.87 MiB | Raster/layered sample kit | Reject |
| Mobile Game UI Maker | 854 | 98.38 MiB | 830 raster, 23 PSD | Reject |
| FREE icon collection | 541 | 27.79 MiB | 534 raster plus masters | Reject/duplicate-family noise; license gate |
| Icon Collection Free Version | 266 | 20.80 MiB | 261 raster plus masters | Reject/duplicate-family noise; license gate |
| Nine unlabeled 128 px folders | 508 | 7.15 MiB | Mostly PNG, mixed styles, one PSD | Reject |
| Dmochas Trivia Template | 1,143 | 136.73 MiB | Ren'Py runtime/executables plus 85 PNG | Reject entirely |

The complete machine-readable inventories are in [all_files_inventory.csv](all_files_inventory.csv), [kit_inventory.csv](kit_inventory.csv), [component_inventory.csv](component_inventory.csv), and [archive_inventory.csv](archive_inventory.csv).

## License and provenance gate

| Asset family | Local evidence | Confidence for production use | Decision |
|---|---|---|---|
| Audacious Glassmorphism | Explicit local license permits commercial use and modification; no attribution required; redistribution/resale prohibited | High | Usable within the product; retain the license |
| Kenney icons, expansion, ranks | Explicit `CC0` local license; credit optional | High | Usable; ranks are rejected for art-direction reasons, not rights |
| SunGraphica families | Vendor/info notes are present, but no local usage-rights grant was found | Pending documentation | Do not import into production until purchase/license evidence is retained |
| Mobile Game UI Maker | No matching local license document found | Pending documentation | Do not use until documented |
| Unlabeled 128 px sets | No provenance map or license found | Low | Do not use |
| Dmochas Trivia Template | Ren'Py engine license is present; it does not establish artwork rights | Low | Do not import |

The detailed record is [license_evidence.csv](license_evidence.csv). A missing local grant is not a claim that the user lacks rights; it is a reproducibility and handoff risk that should be closed before production use.

## Candidate scorecard

| Rank | Candidate | Score | Verdict |
|---:|---|---:|---|
| 1 | Audacious Glassmorphism `StyleBoxFlat` subset | **89** | Select geometry and state logic; recreate only the needed short-path resources |
| 2 | Kenney Game Icons | **86** | Select for generic controls and fallback status symbols |
| 3 | SunGraphica Minimal solid icons | **84** | Conditional select after license evidence is retained |
| 4 | SunGraphica outline icons | **81** | Conditional secondary; too thin for many 16 px HUD slots |
| 5 | Audacious blur shader | **72** | Limit to a later, profiled menu/modal experiment |
| 6 | Game UI Collection fragments | **70** | Reference only; do not ship the raster system as-is |
| 7 | Sci Fi dialogue/frame fragments | **67** | Reject as a system; generic-cyberpunk conflict |
| 8 | Kenney Ranks | **65** | Reject for current scope; military progression language |
| 9 | Mobile dark-bevel panels | **61** | Reject; dated and fixed-raster |
| 10 | Sci Fi HUD progress sheets | **55** | Reject; use native progress bars |
| 11 | Unlabeled 128 px subsets | **54** | Reject; inconsistent style and provenance |
| 12 | Sci Fi full-screen layouts | **50** | Reject; off-brand, nonresponsive, deadline-heavy |
| 13 | Dmochas trivia-template GUI | **47** | Reject entirely |

Every subscore, source path, function, license note, scalability assessment, platform-copy risk, and effort estimate is recorded in [candidate_scores.csv](candidate_scores.csv).

## Selected components by UI function

| Function | Recommended component | Coastal Teal treatment | Estimate | Priority |
|---|---|---|---:|---:|
| Opening menu | Audacious button-state logic only; allow the Phase 1 logo, typography, and room art to carry identity | Midnight Navy 92–96% surface; 1 px Seafoam line at 35–50%; cyan only on hover/selection; 6–8 px radius | 4–6 h | 1 |
| Live chat | Audacious scalable panel with a 4–6 px Ocean Teal identity rail | Dark 88–94% panel; restrained username colors; donation/mod accents remain local; no blur | 4–6 h | 2 |
| Stats panel | Audacious compact card plus native Godot `ProgressBar` style boxes | Warm Cream numerals, Seafoam fill, low-opacity Taupe track; cyan reserved for live/quality | 3–4 h | 3 |
| Mod alert and choices | Audacious card plus compact two-button group; Kenney warning icon | Warm Cream/Taupe warning band, Seafoam confirm, muted dismiss; one soft arrival pulse maximum | 3–5 h | 4 |
| Interaction prompt | Native short pill derived from Audacious geometry; text-built `[E]` keycap | Midnight Navy 90%, 1 px Soft Aqua line, tiny cyan focus tick, no bloom | 1.5–2.5 h | 5 |
| Donation message | Semantic variant inside chat, not a separate full frame | Cyan amount/left rail, Warm Cream message, background only 6–10% lighter than chat | 2–3 h | 6 |
| Current-shot panel | Audacious compact card; Kenney movie/signal or cleared Minimal camera/network icon | Seafoam label, cyan active dot, no decorative brackets | 2–3 h | 7 |
| Shared buttons | Recreated Audacious normal/hover/pressed state logic | Dark normal; Soft Aqua 10–15% hover fill; Ocean Teal 30–40% pressed; Taupe disabled | 2–3 h | Shared prerequisite |
| Shared icon set | Kenney now; Minimal solid after clearance | Soft Aqua/Seafoam default, cyan active; 16–20 px HUD, 24 px button, 28–32 px alert | 2–4 h | Shared prerequisite |

The expanded implementation matrix—including exact source references, rejected alternatives, scalability, and license gates—is in [function_selection_matrix.csv](function_selection_matrix.csv).

## Proposed 24HR LIVE UI design system

### Surfaces and hierarchy

- Use two persistent surface levels: a near-opaque Midnight Navy HUD surface and a slightly lighter inset/alert surface. Avoid stacking multiple translucent cards.
- Give chat and other brand-defining panels one 4–6 px Ocean Teal identity rail. This creates recognition through geometry, not glow.
- Use 1 px Seafoam/Soft Aqua lines selectively at 30–50% opacity. Do not outline every nested element.
- Standard card radius: 6–8 px. Reserve the 20 px pill for interaction prompts or short status chips, preventing the interface from becoming uniformly rounded.
- Cyan means **live, focused, selected, or newly arrived**. Warm Cream carries content. Taupe carries disabled, track, and secondary information.

### Buttons and interaction states

- Minimum primary button height: 44–48 px.
- Normal: dark surface and subtle line. Hover/focus: Soft Aqua fill at 10–15% plus a clear focus outline. Pressed: Ocean Teal at 30–40%. Disabled: Taupe around 20% with reduced text contrast.
- Keep labels live and typeset; do not use downloaded raster buttons with baked text.
- Use one short transition (roughly 100–160 ms) for state changes. A high-priority alert may pulse once, but no persistent breathing glow.

### Icon rules

- Import only 8–12 curated glyphs, not entire packs or sprite sheets.
- Normalize optical bounds and baseline alignment during import; equal canvases do not guarantee equal perceived size.
- Do not mix solid and outline glyphs within the same panel. Outline assets require at least 20 px and small-size stroke testing.
- Exclude all Twitch, YouTube, Steam, and other platform marks. The interface should feel like its own broadcast ecosystem.
- Avoid icons when a short label is faster to read. `[E] INTERACT`, donation amounts, and stat abbreviations should remain text-led.

### Typography compatibility

The selected scalable surfaces are compatible with the Phase 1 recommendation:

- **Spiced Rum Supernova** remains the display/logo family for the opening identity and major headings; it should not be baked into kit textures.
- **Inter Variable** replaces the glass source project's Source Code Pro references and handles HUD, chat, numerals, buttons, and prompts.
- **Grandstander** may appear only on rare seasonal/chaos tags; it should not enter persistent stats or chat.

This is another reason to reject pre-rendered kit screens and buttons: they cannot adopt the three-family limit or respond cleanly to localization and scale.

## Elements to discard or use only as reference

- **Sci Fi full-screen layouts and dialogue frames:** visually polished in isolation, but the cyan techno brackets, orange highlights, hazard marks, and dense framing read as generic cyberpunk rather than a cozy late-night streamer loft.
- **Game UI Collection raster fragments:** some angular geometry is useful reference, but shadows and accents are baked, manual slice margins are fragile, and the local license grant is absent.
- **Sci Fi progress sheets:** enormous source sheets must be sliced and normalized; the result remains less responsive than native Godot bars.
- **Mobile dark-bevel kit:** readable but dated, inset-heavy, fixed-raster, and not locally license-documented.
- **Kenney rank badges:** technically excellent and cleared, but they imply military progression rather than moderator authority or social pressure.
- **Unlabeled 128 px sets:** mixed hand-painted, flat, reaction, and controller styles with generic folder/file naming; they would require identification, renaming, rights verification, and visual normalization before even reaching implementation.
- **Dmochas Trivia Template:** a complete Ren'Py runtime/application bundle, not a Godot UI component library. Importing it would add executable and engine debris without brand value.
- **Platform-branded icons:** reject regardless of pack quality to avoid resembling a real streaming service too closely.

## Technical readiness and risks

### Godot resources and Windows paths

The Audacious source is a Godot 4.4 GL Compatibility project; the game targets Godot 4.7 GL Compatibility. Its basic `StyleBoxFlat` concepts should translate, but the source project must not be copied wholesale. It contains 230 paths above the Windows 260-character legacy boundary plus cache/import material. Recreate the small selected subset under concise production paths and validate in the current engine.

The useful source values are simple and reproducible: approximately 1 px blended borders, white translucent fills, and 8 px or 20 px radii. Those values should be interpreted in Coastal Teal colors, not copied as generic white glass.

### Blur performance

The included blur shader performs nested Gaussian loops over the screen texture. At its default strength of 3.3, the rounded sampling radius is 10, yielding a 21 × 21 kernel—**441 texture samples per pixel** before surrounding UI cost. That is inappropriate for persistent gameplay HUD panels. If explored later, constrain it to a rare menu/modal surface, reduce strength, and profile on the target GPU.

### Nine-slice readiness

No explicit `.9.png`, nine-patch metadata, or `StyleBoxTexture` margin definitions were found in the raster kits. Their asymmetric corners, shadows, and decorative protrusions make inferred slice margins risky. Audacious `StyleBoxFlat` is the only serious candidate that is natively resolution-independent without manual slicing.

### Source-size and import risk

The asset pool contains extremely large editable/raster sources, including two 277.8-megapixel PNGs:

- `Sci Fi Game UI/HUD collection (Additioal content)/Aim/Aim -01.png`
- `Sci Fi Game UI/HUD collection (Additioal content)/Progress bars/Progress bars 1-01.png`

Other source sheets exceed 130 megapixels. These should never enter Godot's import scan. If a future use is approved, export a small, flattened, named runtime asset outside the live asset tree and retain the original as external source material.

### Duplicate-family noise

Several packs embed or re-export overlapping icon families. Hash comparison showed limited exact byte duplication rather than complete mirrors—for example, 401 byte-identical files between the canonical Minimal pack and the copy embedded under Sci Fi. This is still a strong reason to import only a curated canonical subset and avoid duplicate runtime resources.

## Deadline recommendation

### Worth changing before the deadline

1. Shared native surface/button tokens and focus states.
2. Opening menu buttons and identity hierarchy, paired with the Phase 1 logo/type work.
3. Chat container, donation row, and moderator-row variants.
4. Stats card and native progress bars.
5. Mod decision card.
6. Text-built interaction prompt.
7. Curated icon import only where a glyph measurably improves recognition.

The core pass is approximately **18–29 hours**, depending on existing scene structure and responsive QA. Donation/current-shot variants add roughly **4–6 hours** if their base panels are already open. Blur experiments, full kit adaptation, low-visibility settings work, and icon-family normalization beyond the curated subset should be deferred.

## Visual evidence

- [GUI system previews](contact_sheet_01_gui_system_previews.png)
- [Panels, buttons, and progress bars](contact_sheet_02_panels_buttons_bars.png)
- [Solid social/stream icon candidates](contact_sheet_03_social_stream_icons.png)
- [Outline icon candidates](contact_sheet_03b_outline_icons.png)
- [Input and reaction candidates](contact_sheet_04_input_and_reactions.png)
- [Glass source values and Coastal Teal reconstruction](contact_sheet_05_glass_stylebox_reference.png)
- [Functional variant comparison board](variant_comparison_board.png)

Each board is an audit artifact generated outside the production UI and includes source labels. The comparison board presents the same information through the strongest scalable approach and the two leading raster alternatives, so geometry and hierarchy—not marketing presentation—can be compared directly.

## Reproduction and validation

Run the additive audit generator from the project root with the bundled Python runtime:

```powershell
C:\Users\Admin\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe audit/gui_audit/build_gui_audit.py
```

The generated inventories were checked for row counts, score totals, source references, image dimensions, and contact-sheet rendering. All declared candidate totals match the requested weighted rubric. No files outside `audit/gui_audit/` were written or modified by this phase.

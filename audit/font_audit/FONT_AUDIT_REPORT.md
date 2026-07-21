# 24HR LIVE - Phase 1 font audit and typography recommendation

## Decision

Use **Spiced Rum Supernova** for the `24HR LIVE` hero wordmark, **Inter** as the complete gameplay/menu UI family, and **Grandstander at weight 650** only as an optional short-form chaos/social accent.

This is the strongest system because it separates the jobs cleanly:

- Spiced Rum Supernova gives the brand forward motion and a recognizable `2`, `4`, `R`, and `E` without being used for dense information.
- Inter carries chat, statistics, menu text, prompts, buttons, and numeric data with the least friction.
- Grandstander introduces human comedy for rare reaction/mood/event copy without turning the full HUD into a cartoon interface.

No production UI, scene, theme, script, or font resource was changed in this phase.

## Audit scope and results

The inventory searches the whole repository, not just the dedicated font folder. It distinguishes deployable project assets from generated Unity package-cache fonts.

- Total font files/faces indexed: **1,306**
- Deployable font files under `assets/`: **1,291**
- Dedicated `assets/third_party/fonts/` files: **1,273**
- Generated Unity PackageCache files: **15**, all rejected as non-deployable provenance
- Successfully parsed from real OpenType/TrueType tables: **1,306** (**0 parse failures**), including all 4 WOFF2 faces through Brotli-backed decoding
- Internal family names reported by the files: **1,255**
- Exact duplicate binaries beyond the first copy: **4**
- Formats: **1,045 OTF**, **253 TTF**, **4 WOFF**, **4 WOFF2**
- Variable fonts: **6**
- Faces missing at least one required specimen character: **51**
- OS/2 embedding flags: **806 installable**, **292 editable**, **208 preview-and-print**, **0 restricted-license bit**

The complete file/face-level evidence is in:

- `generated/inventory/font_inventory.csv`
- `generated/inventory/font_inventory.json`
- `generated/inventory/family_inventory.csv`
- `generated/inventory/rejected_fonts.csv`
- `generated/inventory/inventory_summary.md`

`font_inventory.csv` includes source path, SHA-256, file/container/outline format, real family and subfamily names, weight and width classes, italic/condensed flags, glyph count, Unicode coverage, required-text coverage, variable axes, OpenType features, embedding bits, embedded license strings, nearest supplied license evidence, provenance, and Godot-readiness notes.

## Important metadata findings

Filenames are not reliable style metadata:

- `Gnaw Hard Italic.otf` internally reports family **Gnaw Hard Italic**, subfamily **Regular**, no italic flag, and italic angle `0`. Its forward lean is drawn into the glyphs rather than represented as a real italic style.
- Spiced Rum Supernova and Venite Adoremus both report Regular, weight 400, width class 5, and no italic/condensed flag even though they look forward-leaning in the specimens.
- Montserrat and Grandstander variable files default to weight **100 / Thin**, not a normal UI weight. A `FontVariation` must explicitly request the intended weight.
- Source Code Pro defaults to weight 200. Roboto Flex and Inter default to 400.
- No shortlisted display face is a real multi-weight or condensed family. It must remain a logo/display face, not masquerade as the UI system.

## License findings

### Chequered Ink All Fonts Pack

Evidence: `assets/third_party/fonts/License Agreement - All Fonts Pack.pdf`, dated July 8, 2026.

The supplied agreement permits personal and commercial use in software, video games, broadcasts, graphics, and other visual media, subject to its conditions. Important conditions include:

- the applicable license payment must have been made;
- the licensee must have 20 or fewer employees and turnover of USD $2,000,000 or less;
- use is limited to 20 licensed units;
- proof of purchase or written permission should be retained;
- reasonable steps must discourage end users from extracting and using the font independently;
- the application must not operate as a font/glyph design service;
- the fonts may not be lent, rented, sublicensed, resold, disassembled, or reverse-engineered;
- the font or graphics containing it may not be used to train generative-AI or machine-learning models.

The user states that a commercial license was purchased. Licensing confidence is therefore high but conditional: retain the receipt, verify the employee/turnover eligibility at release, place a font no-reuse notice in third-party notices, and avoid exposing loose commercial font files in a user-facing content directory.

Spiced Rum Supernova, Venite Adoremus, and Barking at Stars have clear Chequered Ink copyright/designer metadata. Gnaw Hard Italic instead contains a NALGames 2013-2014 copyright string while being distributed inside the pack. Confirm that the purchased pack explicitly covers that face before shipping it; this reduces its licensing-confidence score.

### Juliett

Evidence: `assets/third_party/fonts/Juliett_Font_0_7/License.txt`.

Juliett is supplied under SIL Open Font License 1.1 with Reserved Font Name `Juliett`. The folder provides Regular, Bold, Italic, and Bold Italic in TTF, OTF, WOFF, and WOFF2. All four WOFF2 faces parsed successfully with Brotli-backed decoding and report the expected family/style metadata. Prefer the TTF files for Godot; the web containers are redundant for this project.

### GUI-kit Google Fonts

Inter, Montserrat, Roboto Flex, Grandstander, Source Code Pro, and Tilt Neon are actual binaries under the GUI kit's `Assets/Fonts/GoogleFonts/` directory. They are not editor or package-cache references. Each file contains an embedded copyright statement, SIL Open Font License 1.1 statement/URL, and installable-embedding flag. The surrounding kit also supplies `GlassmorphimAllFiles/LICENSE.md`, which allows personal/commercial project use but restricts reselling the asset kit itself.

For distribution, add an OFL 1.1 copy and the font copyright notices to the eventual third-party notices even though the font binaries contain machine-readable license metadata.

### Non-deployable package-cache fonts

The 15 fonts under `unity/My project/Library/PackageCache/` are generated editor/package dependencies, not intentionally sourced game assets. This includes cached Roboto styles, Cascadia Code, Lato, and another Inter copy. They are inventoried for completeness and rejected regardless of visual quality. Do not copy them into production without separately sourcing the font and its license.

## Godot 4.7 readiness

The active project declares Godot `4.7` compatibility in `godot/project.godot`. The current production Godot scenes contain no wired font resources, so Phase 1 did not displace an existing font theme.

Godot 4.7 officially supports TTF, OTF, WOFF, WOFF2, PFB, and PFM dynamic font loading. It also supports OpenType variable axes through `FontVariation.variation_opentype`: [Godot 4.7 font loading documentation](https://docs.godotengine.org/en/4.7/tutorials/io/runtime_file_loading_and_saving.html#fonts) and [FontVariation documentation](https://docs.godotengine.org/en/stable/classes/class_fontvariation.html).

Practical recommendation:

- Use the supplied TTF for Spiced Rum Supernova, Inter, and Grandstander.
- Use `FontVariation` resources for Inter and Grandstander rather than synthetic bold.
- Set Inter `wght` deliberately and set/clamp `opsz` between 14 and 32.
- Set Grandstander `wght` to about 650; its raw default is 100.
- Enable Inter `tnum` for changing viewer/hype/stamina values and optionally `zero` where a slashed zero improves clarity. Godot supports OpenType feature overrides in a `FontVariation`.
- Do not use simulated emboldening for MSDF/TextMesh logo construction unless it is visually tested; Godot warns that synthetic emboldening can produce self-intersections.

The supplied GUI kit already contains successful Godot `FontFile` `.import` metadata and `FontVariation` examples for the variable-font candidates, which raises technical confidence. Roboto Flex remains lower-effort efficiency because its 13 axes and very long filename/path create unnecessary QA overhead for this deadline.

An additive compatibility harness then loaded all eight shortlisted TTF/OTF binaries directly through the project's own Godot 4.7 runtime. Spiced Rum Supernova, Venite Adoremus, Gnaw Hard Italic, Inter Variable, Montserrat Variable, Roboto Flex, Grandstander Variable, and Juliett Bold Italic all returned `OK` with non-empty font data (8/8 passed). Evidence is in `godot/audit_typography_gui/font_compatibility.log`; the reproducible harness is `godot/audit_typography_gui/validate_font_compatibility.gd`. Neither file is wired into production UI.

## Top display/logo candidates

### 1. Spiced Rum Supernova - 86/100

Path: `assets/third_party/fonts/Sci-Fi (158)/SpicedRumSupernova.ttf`

- Internal metadata: Regular, weight 400, width class 5, not italic/condensed; TrueType outlines
- Coverage: 214 glyphs, 218 Unicode codepoints, 100% required text, 100% printable ASCII, 81.7% Latin-1, 100% audited UI punctuation
- Style: bold forward-drawn techno display, more streamer-broadcast than military sci-fi
- Best roles: primary `24HR LIVE` logo, opening-menu hero, major stream-state stinger
- Strengths: most ownable silhouette; readable `24HR LIVE`; strong horizontal momentum; works with cyan outline construction
- Weaknesses: one face only; too stylized for HUD copy; its solid source glyph must be converted/stroked thoughtfully to reach the hollow LIVE-sign treatment

Use it as a construction source for the in-world sign only if it remains faithful to the supplied LIVE-sign reference. The reference, not the font, remains the source of truth.

### 2. Venite Adoremus - 83/100

Path: `assets/third_party/fonts/Sci-Fi (158)/Venite Adoremus.otf`

- Internal metadata: Regular, weight 400, width class 5, not italic/condensed; OpenType CFF
- Coverage: 216 glyphs, 220 Unicode codepoints, 100% required text, 100% printable ASCII, 81.7% Latin-1, 100% audited UI punctuation
- Style: clean forward-slanted display sans, less aggressive than the leader
- Best roles: safer logo, menu hero, event headers
- Strengths: clearest conventional letterforms among the display finalists; technically clean and complete for the required English UI
- Weaknesses: less distinctive/ownable than Spiced Rum Supernova; still one face and unsuitable for body UI

### 3. Gnaw Hard Italic - 82/100

Path: `assets/third_party/fonts/Sci-Fi (158)/Gnaw Hard Italic.otf`

- Internal metadata: family name includes `Italic`, but subfamily is Regular, weight 400, italic angle 0, no italic flag; OpenType CFF
- Coverage: 97 glyphs, 101 Unicode codepoints, 100% required text, 94.7% printable ASCII, 42.0% Latin-1, 51.5% audited UI punctuation
- Style: rounded forward techno display with strong streamer energy
- Best roles: logo-only alternate after licensing confirmation
- Strengths: excellent large-scale silhouette and very strong `24HR LIVE` specimen
- Weaknesses: narrow character set; weak punctuation/extended language readiness; NALGames copyright metadata needs purchase-scope confirmation

Reserve: **Barking at Stars** (`assets/third_party/fonts/Square (207)/Barking at Stars.otf`, 81/100) is the safer blocky fallback, but it has less forward motion and reads closer to a generic game font.

## Top UI/readability candidates

### 1. Inter variable - 86/100

Path: `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Inter-VariableFont_opsz,wght.ttf`

- Internal metadata: Regular; `opsz 14-32`, `wght 100-900`
- Coverage: 2,926 glyphs, 2,849 Unicode codepoints, 100% required text and printable ASCII
- Numeric support: clear counters and differentiation; `tnum`, `pnum`, fractions, super/subscripts, and `zero` are present
- Best roles: all gameplay HUD, chat, stats, menu text, buttons, prompts, donation/mod alerts, subtitles
- Strengths: best small-size density; largest coverage; one family can establish the whole hierarchy; neutral enough to let the game logo own the brand
- Weaknesses: not distinctive by itself; identity must come from weight, layout, color, shapes, and the display wordmark

### 2. Montserrat variable - 82/100

Path: `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Montserrat-VariableFont_wght.ttf`

- Internal metadata: Thin default; `wght 100-900`
- Coverage: 2,677 glyphs, 1,312 Unicode codepoints, 100% required text and printable ASCII
- Best roles: headings, buttons, menu labels, large stats
- Strengths: strong geometric hierarchy; good numerics; `tnum` and oldstyle/lining numeral features
- Weaknesses: wider and less efficient for rapid chat than Inter; the raw file opens at Thin unless weight is explicitly set

### 3. Roboto Flex - 81/100

Path: `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/RobotoFlex-VariableFont_GRAD,XOPQ,XTRA,YOPQ,YTAS,YTDE,YTFI,YTLC,YTUC,opsz,slnt,wdth,wght.ttf`

- Internal metadata: Regular; 13 axes including optical size, weight, grade, width, and slant
- Coverage: 896 glyphs, 826 Unicode codepoints, 100% required text and printable ASCII
- Best roles: technically flexible full UI alternate
- Strengths: excellent readability and numeric clarity; width/grade control can help dense layouts
- Weaknesses: far more control than this deadline needs; longer path, more settings, and more QA opportunities without a meaningful visual win over Inter

Reserves:

- **JetBrains Mono**: excellent stats/debug numerics but too space-inefficient for live chat; only Regular and ExtraBold are supplied.
- **Varela Round**: friendly/readable but only a Regular face, so it cannot create hierarchy without synthetic styling.
- **Source Code Pro**: good optional code/data texture, but too terminal-like for the full streamer HUD.

## Top accent candidates

### 1. Grandstander variable - 82/100

Path: `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Grandstander-VariableFont_wght.ttf`

- Internal metadata: Thin default; `wght 100-900`; OFL; installable embedding
- Coverage: 839 glyphs, 659 Unicode codepoints, 100% required text and printable ASCII
- Best roles: `MOOD: FERAL`, rare chat escalation tags, audience-dare title, short reaction/callback text
- Strengths: gives a human and slightly unhinged social voice at weight 600-700; supports `tnum` and `zero`
- Weaknesses: becomes childish/noisy if used for chat messages, controls, or long alerts; must not be loaded at its raw Thin default

### 2. Juliett Bold Italic - 80/100

Preferred path: `assets/third_party/fonts/Juliett_Font_0_7/TrueType (.ttf)/Juliett-BoldItalic.ttf`

- Family: Regular, Bold, Italic, Bold Italic; static TTF/OTF plus redundant WOFF/WOFF2
- Coverage: 406 glyphs/codepoints, 100% required text, 97.9% printable ASCII, 79.0% Latin-1
- Best roles: personal note, viewer callback, handwritten-human aside, softer seasonal accent
- Strengths: coherent four-style family; restrained human energy; clear local OFL evidence
- Weaknesses: too narrow/light in Regular and too editorial in Italic for dense real-time UI; missing a small part of printable ASCII/common punctuation

Reserve: **Tilt Neon** is readable and palette-compatible but too literally reinforces “neon” as the identity; the brief specifically warns against making glow carry every element.

## Three proposed pairings

### Pairing A - recommended

- Logo: Spiced Rum Supernova
- UI: Inter variable
- Accent: Grandstander at weight 650

Best balance of identity, speed, numeric clarity, and social chaos. This is the deadline-safe choice.

Specimen: `generated/specimens/pairing_a_spiced_rum_inter_grandstander.png`

Outline construction comparison: `generated/specimens/pairing_a_outline_wordmark_variant.png`. This is an audit-only font stroke test, not a replacement for the supplied in-world LIVE-sign reference.

### Pairing B - sharper alternate

- Logo: Gnaw Hard Italic, only after purchase-scope confirmation
- UI: Roboto Flex
- Accent: Juliett Bold Italic

More aggressively futuristic and editorial. It is visually strong but carries more technical and licensing QA than Pairing A.

Specimen: `generated/specimens/pairing_b_gnaw_hard_roboto_flex_juliett.png`

### Pairing C - blockier safe alternate

- Logo: Barking at Stars
- UI: Montserrat at weight 500 for the specimen
- Accent: Tilt Neon

Very readable and cohesive, but less uniquely 24HR LIVE and more likely to drift toward generic game/tech branding.

Specimen: `generated/specimens/pairing_c_barking_stars_montserrat_tilt_neon.png`

## Recommended role map

- Primary game logo: Spiced Rum Supernova, custom outline/inline construction; do not use it as live text below hero sizes.
- In-world LIVE sign: retain the supplied reference as source of truth; Spiced Rum may be a proportion/construction reference only.
- Sign subtitle `FOCUS. CREATE. CONNECT.`: Inter 600, upright, modest tracking, no glow dependency.
- Main-menu headings: Inter 750-800; reserve Spiced Rum for the game title and one major state/stinger.
- Gameplay HUD labels: Inter 600-700 uppercase.
- Chat usernames: Inter 650; messages: Inter 400-450; moderator identity: Inter 700.
- Numeric statistics: Inter 700 with `tnum`; use `zero` only if tests show it helps at actual HUD size.
- Donation and alert emphasis: Inter 750-800, with hierarchy from color/shape; optional Grandstander 650 for a very short reaction line.
- Buttons and interaction prompts: Inter 650-750; keep `[E]` and action labels optically balanced.
- Seasonal/chaos accent: Grandstander 600-700, short lines only. Juliett Bold Italic is the softer human alternate.

This is three families maximum, and normal gameplay can operate with only Spiced Rum Supernova plus Inter.

## Rejected-font policy and detailed list

`generated/inventory/rejected_fonts.csv` contains **1,256 family/source dispositions**, including all shortlisted, reserve, rejected, duplicate-format, license-risk, and non-deployable package-cache groups.

The principal rejection reasons are:

- Blackletter, western, world, horror, stencil: strong genre cues that conflict with a modern coastal streamer loft.
- Brush, grunge, handwriting, pictorial: counters and texture break down during fast gameplay.
- Pixel: resolution-sensitive and retro in a way that fights the polished cinematic room.
- Cartoon: risks making social chaos childish rather than tense/funny.
- Most Sci-Fi/Square/Computer faces: single-style novelty displays, weaker than the final three at `24HR LIVE`, and unsuitable for UI hierarchy.
- Most Sans Heavy/Light faces: one-off display faces with no real weight family or insufficient differentiation from the better display shortlist.
- Incomplete-coverage fonts: rejected when any required specimen character was missing.
- Fonts with unclear local/embedded licenses: rejected until separately licensed.
- Duplicate Juliett web formats: reject for Godot use; prefer TTF.
- Unity PackageCache fonts: reject as non-deployable provenance even when the family is otherwise attractive.

Notable explicit rejection: Vermin Vibes Slant looked promising in a contact sheet, but the large specimen makes `LIVE` read ambiguously, it lacks `$`, `+`, `:`, `[` and `]`, covers only 76.8% of printable ASCII, and has a preview-and-print embedding flag. It should not be used.

## Visual evidence

- Three-way pairing comparison: `generated/specimens/pairings_comparison.png`
- All category contact sheets: `generated/contact_sheets/` (including the separate non-deployable PackageCache sheet)
- Recommended pairing: `generated/specimens/pairing_a_spiced_rum_inter_grandstander.png`
- Recommended hollow-outline comparison: `generated/specimens/pairing_a_outline_wordmark_variant.png`
- Pairing B: `generated/specimens/pairing_b_gnaw_hard_roboto_flex_juliett.png`
- Pairing C: `generated/specimens/pairing_c_barking_stars_montserrat_tilt_neon.png`
- Venite Adoremus display test: `generated/specimens/display_test_venite_inter_juliett.png`
- Rejected Vermin Vibes Slant test: `generated/specimens/display_test_vermin_slant_inter_grandstander.png`
- Rejected Sheeping Cats test: `generated/specimens/display_test_sheeping_cats_inter_juliett.png`

Every specimen contains the exact required strings:

- `24HR LIVE`
- `FOCUS. CREATE. CONNECT.`
- `LIVE CHAT`
- `MOOD: FERAL`
- `VIEWERS 3,609`
- `HYPE 100`
- `DONATION +$20`
- `Chat is getting weird`
- `[E] INTERACT`
- `Ocean Teal Hero Couch`

These are isolated audit images. They do not overwrite or modify current gameplay screenshots.

## Phase 2 typography compatibility note

GUI elements should be judged against **Inter as the default UI texture**: open counters, medium x-height, clean numerics, and weights 400-800. Panels that require condensed novelty type, terminal monospace, excessive all-caps, or glow to remain legible are not compatible with the selected system. Hero/menu shapes may accommodate Spiced Rum Supernova, but production panels should not force the display font into chat, stats, or buttons.

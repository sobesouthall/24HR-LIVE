# Coastal Teal Environment Polish Report

## Outcome

The existing apartment was iterated in place. Strong selected furniture,
gameplay scripts, interaction nodes, collisions, UI, chat, stats, and event
systems were preserved.

- Baseline score: **56 / 100**
- Final score: **84 / 100**
- Required score: **82 / 100**
- Lowest final category: **80% of available points**
- Result: **threshold met**

The direct comparison is:

- `godot/polish/contact_sheets/baseline_vs_final.png`
- `godot/polish/contact_sheets/all_passes.png`

## Evaluation contract

- Scene: `godot/main.tscn`
- Renderer: Godot 4.7 Compatibility
- Capture size: 1280 x 720
- Gameplay HUD: hidden for environment review
- Camera transforms: locked in `godot/polish/CAMERA_MANIFEST.md`
- Capture harness: `godot/tests/polish_capture.gd`
- Pass folders: `pass_00_baseline` through `pass_05_final`

## Rubric

| Category | Baseline | Final | Available | Final % | Screenshot-supported assessment |
|---|---:|---:|---:|---:|---|
| Readability and lighting balance | 9 | 17 | 20 | 85% | Final matched views show readable walls, kitchen faces, desk, couch, and floor at one exposure. Practical bulbs remain bright, but no longer erase the surrounding fixtures. |
| Material quality | 7 | 12 | 15 | 80% | The couch reads as rough teal upholstery, mapped wood replaces flat brown surfaces, and the kitchen separates matte faces, wood, metal, glass, and backsplash. Some intentionally simple procedural props remain low-poly. |
| Furniture scale and spatial logic | 11 | 13 | 15 | 87% | Existing hero furniture remains grounded and proportionate. The smaller ring/sign and clear center lane improve first-person scale without replacing strong pieces. |
| Environmental storytelling and prop density | 6 | 13 | 15 | 87% | Three prints, 16 books, workstation routine, kitchen preparation, coffee-table clutter, entry routine, awards, camera gear, and hobby objects are visible as authored clusters. |
| Composition and visual hierarchy | 6 | 8 | 10 | 80% | The couch/desk remain the heroes; LIVE is a smaller supporting landmark. Ceiling rhythm, warm foreground pools, and cool background edges create depth in the approved views. |
| Coastal Teal identity | 8 | 9 | 10 | 90% | Navy, ocean teal, warm walnut, cream textiles, foliage, and restrained cyan now balance as a coastal night loft instead of an all-cyan room. |
| Architectural finish | 2 | 4 | 5 | 80% | Ceiling battens, cove fascia, door trim, window treatment, sill, wall slats, base transitions, seams, and scuffs remove the most visible blockout zones. |
| Gameplay-camera quality | 3 | 4 | 5 | 80% | Five first-person-height views read clearly, and the movement test traverses 2.05 m without a blocked path. |
| Technical cleanliness | 4 | 4 | 5 | 80% | Main-scene smoke tests and all 149 rebuild resources pass. One pre-existing non-commercial microphone source remains a release licensing item. |
| **Total** | **56** | **84** | **100** | **84%** | Required total and per-category thresholds met. |

## Five most damaging baseline issues

1. Crushed midtones made the streamer corner, entry, kitchen edges, and wall
   details disappear.
2. The ring light, practical bulbs, LIVE sign, and cyan couch lighting approached
   flat white or fluorescent aqua.
3. Cabinet faces, counters, hardware, backsplash, and appliances did not
   separate clearly.
4. Sparse walls and thin prop clusters made the apartment feel staged rather
   than professionally lived in.
5. Ceiling, cove, window, and wall transitions still read as blockout
   architecture.

## Changes by pass

### `pass_00_baseline`

Captured the five locked views before polish:

- `godot/polish/screenshots/pass_00_baseline/streamer_corner.png`
- `godot/polish/screenshots/pass_00_baseline/lounge.png`
- `godot/polish/screenshots/pass_00_baseline/kitchen.png`
- `godot/polish/screenshots/pass_00_baseline/entryway.png`
- `godot/polish/screenshots/pass_00_baseline/apartment_wide.png`

Evidence: large black wall/floor areas, a clipped ring light, fluorescent couch
edge, bright raw island strip, weak kitchen separation, and sparse surfaces.

### `pass_01_lighting`

- Replaced saturated teal ambient exposure with neutral `#8B9C99` ambient at
  energy `0.52`.
- Added a broad warm indirect base and low-energy neutral fills for the
  streamer, kitchen, entry, and center room.
- Reduced bloom/glow to `0.34`.
- Reduced cyan cove, monitor, island, lounge, window, vanity, and entry bounce
  energy.
- Reduced practical and procedural emissive multipliers.
- Kept warm practicals as the base layer and cyan as an edge/accent layer.

Evidence: `godot/polish/screenshots/pass_01_lighting/`

### `pass_02_materials`

- Preserved the selected couch, chairs, desk, tables, shelves, rug, floor lamp,
  stools, storage, and plants.
- Lowered the ocean-teal velvet albedo and raised roughness to `0.78`, retaining
  its source roughness and normal maps.
- Applied the existing Coastal Teal walnut, driftwood, blackened-metal,
  brushed-steel, charcoal, navy, foliage, glass, and woven material families to
  procedural architecture.
- Replaced the flat floor response with mapped warm walnut.
- Separated the kitchen into navy carcasses, teal-charcoal faces, walnut
  counters, brushed pulls/appliance body, glass-black hob, and gloss-controlled
  backsplash.
- Reduced practical emission to `0.85` and cyan emission to `1.45`.

Evidence: `godot/polish/screenshots/pass_02_materials/`

### `pass_03_dressing`

- Imported three licensed prints and built aspect-correct reusable framed
  poster scenes.
- Imported five CC0 book models and authored a ten-book vertical row and
  five-book stack.
- Added 16 visible books across the creator shelf, coffee table, and desk.
- Replaced the primitive camera body with a documented CC0 Poly Haven camera,
  retaining the tripod and interaction proxy.
- Added eight workstation objects as one working-area composition.
- Added kitchen snack, preparation, towel, board, kettle, jar, and herb
  clusters.
- Added a coffee-table book/cup cluster, remote, and candle while keeping half
  the surface open.
- Added wall art to the streamer, lounge, and entry views.

Evidence: `godot/polish/screenshots/pass_03_dressing/`

### `pass_04_composition`

- Added low-profile walnut ceiling battens for foreground/background rhythm.
- Put ceiling and island LEDs behind fascia instead of exposing raw strips.
- Added a woven streamer-wall backing with spaced walnut slats.
- Added window frame/sill/treatment and walnut front-door trim.
- Added subtle floor seams, desk/kitchen wear variation, and an entry scuff.
- Reduced the ring-light outer radius from approximately `0.34 m` to `0.235 m`.
- Reduced the signature LIVE assembly to scale `0.84`.
- Enlarged the ocean and entry prints enough to read at the approved cameras.
- Kept couch, coffee table, streamer chair, floor lamp, surfboard, shelving,
  vanity, console, and stools after the fixed views showed no evidence-based
  need to replace them.

Evidence: `godot/polish/screenshots/pass_04_composition/`

### `pass_05_final`

Pass 04 exposed two new camera-visible problems: the cream window treatment read
as a blown-out rectangular placeholder, and one couch LED bar remained directly
visible.

- Replaced the window treatment with a narrower midnight-navy woven material.
- Removed the exposed couch LED geometry while retaining its low-energy
  indirect seafoam bounce.
- Darkened and reduced the streamer slat backing so it supports the workstation.
- Re-captured every locked camera after those corrections.

Evidence: `godot/polish/screenshots/pass_05_final/`

## Posters used

| Poster | Source | Scene use |
|---|---|---|
| Jeremy Bishop ocean-night photograph | Audacious/Unsplash source, embedded-use restrictions documented | Walnut-framed lounge hero at `(-2.85, 2.08, -4.84)`, scale `1.22`. |
| VNB-Leo Poster 1 | Low-Poly Home Set local license/readme | Black-metal workstation print at `(-5.84, 2.40, 4.02)`, Y `90 deg`, scale `1.05`. |
| Grimnir Pride 2026 Brutalist 02 | CC0 | Black-metal entry print at `(5.84, 1.90, -3.52)`, Y `-90 deg`, scale `1.20`. |

Full source accounting is in `DECOR_ASSET_USAGE_REPORT.md`.

## Books and decorative props used

- Books: 10-volume shelf row, 5-volume coffee-table stack, 1 desk book
- Streamer zone: dual monitors, keyboard, headset, webcam, microphone, book,
  cup, ring light, gameplay camera, managed cables, power strip, award, plant
- Kitchen: fruit bowl, snack packet, water bottle, mug, cutting board, dish
  towel, kettle, three jars, herb, stools
- Lounge: book stack, used cup, remote, candle, throw, cushions, gramophone,
  surfboard, award disc, ocean photograph, plants
- Entry/personal: framed Pride print, mail, key bowl, backpack, jacket, shoes,
  storage, surfboard, gramophone, camera, awards

## Material changes

| Surface | Final material response |
|---|---|
| Couch and accent chair | Non-emissive ocean/deep-teal upholstery with higher roughness and retained normal detail. |
| Floor, tables, shelves, trim | Warm mapped walnut/driftwood with visible tone and roughness variation. |
| Kitchen cabinet faces | Teal-charcoal matte, roughness `0.76`, distinct from navy carcasses. |
| Counters | Walnut, clearly warmer than the cabinet bodies. |
| Hardware/appliances | Brushed steel and blackened metal instead of shared dark flat color. |
| Backsplash | Controlled teal gloss/clearcoat, distinct from cabinets and counters. |
| Hob/window | Dark glass response. |
| Curtains/slat backing | New `midnight_navy_woven.tres` with woven albedo, roughness, and normal maps. |
| Cream textiles | Existing mapped warm-cream fabric on throws and soft props; no cyan emission. |

## Lighting changes

- Warm room base: energy `0.46`
- Neutral midtone fill: energy `0.32`
- Streamer neutral fill: energy `0.28`
- Kitchen warm fill: energy `0.34`
- Entry neutral fill: energy `0.27`
- Lounge practical key: energy `0.68`
- Kitchen practical: energy `0.80`
- Ring light: energy `2.05`, physically smaller and off until interacted with
- LIVE neon glow: energy `1.05`, scale `0.84`
- Cyan/seafoam fills: retained between `0.20` and `0.38` as secondary edge light
- Shadow-casting practicals use reduced shadow opacity (`0.48`) for softer
  midtones

The baseline/final sheet demonstrates the result: the final kitchen no longer
disappears, the couch is not fluorescent, and ring/LIVE elements retain their
identity without erasing nearby furniture.

## Scale and placement audit

| Item | Decision | Evidence |
|---|---|---|
| Floor lamp | Kept selected model and placement; reduced its light/emission contribution. | Final lounge shows shade silhouette and surrounding table rather than a detached white shape. |
| Surfboard | Kept at `(4.88, 1.08, -4.66)`. | Entry and wide views show a readable subtle coastal cue outside the center path. |
| Coffee table | Kept at `(0.05, 0, -0.05)`. | Lounge/wide views show a reachable foreground prop with clear circulation on both sides. |
| Streamer chair | Kept at `(-4.05, 0, 2.78)`. | Streamer view shows correct desk scale and floor contact. |
| Couch | Kept at `(0, 0, -1.55)`. | Lounge/wide views show grounded proportions and a clear route behind/in front. |
| Shelves | Kept normalized selected shelves; added grouped books/decor. | Streamer and lounge views show readable shelf layers without overfilling every bay. |
| Ring light | Outer radius reduced to `0.235 m`; collider reduced to `0.30 m`. | Final streamer view shows it supporting rather than hiding the workstation. |
| Vanity/console | Kept against perimeter walls; props grouped on top. | Entry/wide views keep the center lane open. |
| Kitchen stools/fixtures | Kept two stools aligned to island; cabinet pulls, sink, and appliance materials separated. | Kitchen view and smoke test show an unobstructed approach. |
| LIVE sign | Scaled to `0.84`; glow retained at controlled energy. | Final lounge/wide views show it as a landmark rather than the largest exposure mass. |

No floating or clipping item is visible in any approved final camera. The
first-person movement smoke test also confirms the center route remains open.

## Approved presentation views

### Streamer-corner hero

- Focal point: creator desk, camera/ring system, and dual monitors
- Foreground: tripod/ring and floor texture
- Midground: desk/chair/workstation props
- Background: dark woven slat panel, acoustic panels, music print, shelf layer
- Evidence: `godot/polish/screenshots/pass_05_final/streamer_corner.png`

### Lounge hero

- Focal point: ocean-teal couch and lived-in coffee table
- Foreground: coffee table cluster and rug
- Midground: couch, throw, chair, practical lamp
- Background: ocean print, mirror/window layers, LIVE landmark, greenery
- Evidence: `godot/polish/screenshots/pass_05_final/lounge.png`

### Apartment-wide

- Focal point: couch/coffee-table home base
- Foreground: warm/cool floor reflections and rug edge
- Midground: complete lounge ensemble
- Background: mirror/vanity, LIVE wall, entry console, surfboard, plants
- Evidence: `godot/polish/screenshots/pass_05_final/apartment_wide.png`

The kitchen and entry evaluation views are also retained:

- `godot/polish/screenshots/pass_05_final/kitchen.png`
- `godot/polish/screenshots/pass_05_final/entryway.png`

## Technical validation

| Check | Result |
|---|---|
| First-person movement smoke test | **PASS** - player moved `2.05 m`; vertical drift `0.064 m`. |
| Coastal Teal gameplay smoke test | **PASS** - main scene, expected interactions, collisions, selected heroes, and gameplay state loaded. |
| Full rebuild validator | **PASS** - 149 resources loaded; 56 scenes instantiated; pivots, orientation, collisions, and material overrides verified. |
| Fixed-camera final capture | **PASS** - five 1280 x 720 final images saved with no capture errors. |

## Remaining compromises

1. The Compatibility renderer uses authored dynamic/fill lighting rather than
   baked global illumination. It is appropriate for this prototype, but a
   production pass should bake static lighting after architecture is locked.
2. `poster_pride_brutalist.jpg` has a large source file. Godot imports a
   compressed runtime texture, but a shipping build should profile/downscale the
   source if package size becomes material.
3. The existing retro microphone traces to a CC BY-NC-SA 4.0 source with a
   non-commercial restriction. It is safe for the current internal prototype
   context, but it must be replaced or separately licensed before a commercial
   public release.
4. The ocean photograph may be embedded in the game, but must not be
   redistributed as a standalone asset or asset-pack component.
5. Some minor props remain intentionally modular/low-poly to protect mid-range
   performance; further unique high-poly dressing was not justified by the
   approved views.

## Build Week demo recommendation

**Recommended for the Build Week demo.** The final score is 84/100, all category
thresholds are met, the three presentation views are approved, traversal and
interactions pass, and no obvious blockout placeholder remains in those views.

For a public commercial build, first replace/relicense the retro microphone,
then perform a final export-size and mid-range GPU profile. Those are release
tasks, not blockers for the current playable demo.

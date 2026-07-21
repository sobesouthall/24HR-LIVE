# Coastal Teal Gameplay Cleanup Report

## Outcome

This was a targeted cleanup of the existing apartment, not a rebuild. The five
gameplay zones, selected hero furniture, first-person controller, UI, stats,
events, chat, and streaming interactions remain intact.

- Baseline score: **65 / 100**
- Final score: **90 / 100**
- Target score: **85 / 100**
- Hard-fail conditions remaining: **0**
- Recommendation: **Ready for the Build Week prototype demo**

The visual comparison uses the same six 1280 x 720 cameras in every pass. The
camera contract is recorded in
`godot/polish/gameplay_cleanup/CAMERA_MANIFEST.md`.

## Rubric

| Category | Baseline | Final | Available | Evidence |
|---|---:|---:|---:|---|
| Gameplay circulation and door clearance | 7 | 15 | 15 | Final entry and wide views show a clear door, swing/approach lane, and runner. The connected-floor test reaches all five zones. |
| Prop placement correctness | 7 | 14 | 15 | Automated AABB checks clear shelf, sideboard, door, surfboard, and ceiling conditions; final views show no visible overlaps. |
| Zone clarity | 11 | 14 | 15 | Streamer, lounge, kitchen, entry, and personal areas retain distinct silhouettes and routines. |
| Environmental storytelling | 8 | 8 | 10 | The `02:17` clue wall, evidence surface, gramophone, books, patterned surfboard, kitchen routine, and chat references support the simulation/escape-room premise. |
| Decor quality and curation | 7 | 8 | 10 | Weak filler was removed; retained clusters use varied height and deliberate negative space. |
| Material and lighting quality | 8 | 8 | 10 | Cyan remains an accent, the ring is a functional key, and only the floor-lamp bulb is emissive. The low-poly presentation remains intentionally stylized. |
| Architectural logic | 5 | 9 | 10 | Four uniquely named ceiling battens now span wall-to-wall; the rebuilt panel door and frame read structurally. |
| Interactable readability | 4 | 5 | 5 | All 13 interaction IDs have one physical layer-2 proxy and a readable prompt. |
| Semantic clarity of props | 3 | 5 | 5 | Placeholder blocks, fake clothes, box shoes, empty racks, and ambiguous vanity objects are gone. |
| Hero screenshot quality | 5 | 4 | 5 | Six final first-person-height views preserve foreground, midground, background, and focal hierarchy. |
| **Total** | **65** | **90** | **100** | **Target exceeded; every category is at or above 80% of its available points.** |

## Hard-fail resolution

- **Door blocked:** the media console moved from `x = 3.55` to `x = 2.25`.
  Its final AABB ends at `x = 3.15`; the new door assembly begins at
  `x = 3.625`, leaving **0.475 m** of visual separation. Surfboard, storage,
  shoes, mail, hooks, jacket, and backpack were removed from the approach.
- **Books through shelves:** the streamer shelf cluster moved to
  `(-5.65, 1.595, 0.38)`. Book bottoms now clear the middle-shelf top by about
  **3 mm** and remain inside its depth.
- **Broken clothes-rack wall:** the rail, posts, and fake hanging garments were
  removed. The personal zone now has one clear composition: vanity, mirror,
  ocean art, and a non-colliding wall-mounted surfboard.
- **Jumbled LIVE-to-door wall:** gallery shelf, award pieces, small weak art,
  and transition plant were removed. The wall now has one role: an interactive
  night-shift clue vignette with an evidence surface beneath it.
- **Ambiguous props:** block shoes, white entry boxes, fake clothing, entry
  bowl/mail blocks, vanity notebook, jewelry block, and weak desk filler were
  removed rather than disguised.
- **Unresolved ceiling beams:** all four battens are now `9.9 m` long, reaching
  `z = -4.95` to `z = 4.95` against the room boundaries.

## Removed, repositioned, replaced, simplified

### Removed

- Entry storage, fake key bowl, mail, backpack, hooks, jacket, and block shoes
- Clothes rail, rail posts, and placeholder hanging outfits
- Creator award, award frame/disc, north gallery shelf, transition monstera,
  weak desk cluster, vanity notebook, and jewelry block
- Old capsule surfboard and primitive door slab/inset/trim/handle

### Repositioned and grounded

- Media console: final origin `(2.25, 0, -4.48)`
- Gramophone: final origin `(1.68, 0.645, -4.34)`, with its base about `6 mm`
  above the console top
- Streamer shelf decor: final origin `(-5.65, 1.595, 0.38)`
- Coffee-table cluster, remote, candle, vanity bottles, kettle, pantry jars,
  and counter props were corrected to their supporting surfaces

### Replaced or rebuilt

- Panelled Coastal Teal front door: original procedural Godot reconstruction
  informed by the audited PolyKebap 1 m door kit
- Patterned surfboard: original low-poly board using Kenney `pattern_30` under
  CC0, mounted at `(-5.84, 1.22, -1.85)`, Y `90 deg`, with no collision
- Sideboard clue cluster: open journal, key tray, keys, and candle, centered at
  `(2.54, 0.645, -4.34)`
- Kitchen cutting board: grounded procedural warm-wood board at
  `(2.35, 0.985, 4.56)`

Finished reusable scenes are mirrored under both:

- `godot/coastal_teal_rebuild/gameplay_cleanup/`
- `assets/coastal_teal_rebuild/gameplay_cleanup/`

### Intentionally simplified

- No clothing rack was retained because the audited folders did not contain a
  garment solution strong enough to justify the blocked art and broken wardrobe
  logic.
- The entry contains a door, runner, one framed print, and one plant. No filler
  was added to the walk lane merely to increase prop count.
- The LIVE-to-door wall contains one clue composition rather than mixed decor,
  storage, awards, and transition objects.

## Gameplay and lighting changes

- Added the `clue` interaction with hype, quality, chaos, viewer effects, toast,
  and gender-neutral chat lore.
- The ring light now starts on as a practical stream key, remains toggleable,
  and uses lower `0.9` energy with a warmer, less dominant visible ring.
- Streamer neutral fill increased to `0.55` so the desk, chair, and shelf remain
  readable when cyan elements are treated as accents.
- The lounge lamp's accidental whole-object emission was fixed: only `bulb`
  surfaces can use the emissive material. Its internal practical is `0.32` and
  the authored room key is `0.48`.

## Screenshot evidence

All folders contain `apartment_wide`, `lounge`, `streamer_corner`, `kitchen`,
`entryway`, and `vanity_personal` PNGs.

| Pass | Folder | Purpose |
|---|---|---|
| Baseline | `godot/polish/gameplay_cleanup/screenshots/pass_00_baseline/` | Records every original hard fail. |
| Hard-fail cleanup | `godot/polish/gameplay_cleanup/screenshots/pass_01_hard_fails/` | Verifies clearance, rack removal, shelf grounding, and beam extension. |
| Zone polish | `godot/polish/gameplay_cleanup/screenshots/pass_02_zone_polish/` | Verifies rebuilt assets and clue-wall composition. |
| Final | `godot/polish/gameplay_cleanup/screenshots/pass_03_final/` | Recaptured after final ring/fill/lamp material corrections. |

### Key before/after comparisons

| Baseline | Final |
|---|---|
| ![Baseline apartment wide](godot/polish/gameplay_cleanup/screenshots/pass_00_baseline/apartment_wide.png) | ![Final apartment wide](godot/polish/gameplay_cleanup/screenshots/pass_03_final/apartment_wide.png) |
| ![Baseline entry](godot/polish/gameplay_cleanup/screenshots/pass_00_baseline/entryway.png) | ![Final entry](godot/polish/gameplay_cleanup/screenshots/pass_03_final/entryway.png) |
| ![Baseline personal zone](godot/polish/gameplay_cleanup/screenshots/pass_00_baseline/vanity_personal.png) | ![Final personal zone](godot/polish/gameplay_cleanup/screenshots/pass_03_final/vanity_personal.png) |

## Validation

- `godot/tests/gameplay_cleanup_acceptance.gd`: **PASS**
  - zero forbidden placeholder nodes
  - shelf placement, sideboard grounding/separation, door clearance, surfboard
    collision, and ceiling termination checks
- `godot/tests/coastal_teal_smoke_test.gd`: **PASS**
  - one instance of each cleanup scene
  - all 13 interaction IDs and proxies
  - five-zone connected floor network
  - light-toggle behavior and first-person movement
- `godot/tests/movement_smoke_test.gd`: **PASS**
  - `2.05 m` horizontal movement
  - `0.064 m` vertical settling
- Godot 4.7 project/script load: **PASS**, no runtime errors

## Remaining compromises

- The front door remains closed geometry; the existing door minigame is
  functional, but a physical swing animation was intentionally left out of this
  cleanup scope.
- The streamer corner stays darker than the lounge by design. Interactables and
  furniture remain readable, but it is still the lowest-key presentation view.
- Unity package candidates were rebuilt procedurally instead of copied into the
  runtime, preserving the purchaser/source boundary at the cost of exact
  one-to-one mesh fidelity.
- The pre-existing retro microphone remains suitable for this internal
  prototype but still needs replacement or relicensing before a commercial
  public release, as recorded in `DECOR_ASSET_USAGE_REPORT.md`.

## Build Week recommendation

**Ready.** The requested hard fails are absent in the final screenshots and
automated geometry checks, the room remains navigable, all gameplay systems
load, and the five zones now support distinct simulation, exploration, and clue
placement roles. Keep the current scope locked for the demo.

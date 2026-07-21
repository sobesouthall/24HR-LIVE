# Coastal Teal Lounge-Anchor Final Polish Report

## Outcome

Variant A is the selected winner and is now the apartment default. Variant B is
saved as a fully working alternate. Both candidates use the same automatic
furniture-layout logic, fixed camera set, outlined LIVE sign, and gameplay tests.

## Baseline

The prior couch measured `2.800 × 0.736 × 0.796 m`. The angled armchair's broad
visual footprint was approximately `1.996 m`, producing a weak couch-to-chair
width hierarchy of about `1.40:1`. The old LIVE treatment was also comparatively
small and read as ordinary filled lettering at distance.

## Candidate results

| Measurement | Variant A — enlarged P3D | Variant B — Roll-Pillow |
|---|---:|---:|
| Couch visual dimensions | `3.136 × 0.765 × 0.891 m` | `2.980 × 0.840 × 1.060 m` |
| Auto-scaled chair width | `1.439 m` | `1.367 m` |
| Couch/chair width hierarchy | `2.18:1` | `2.18:1` |
| Couch-to-coffee-table clearance | `0.803 m` | `0.803 m` |
| Auto-sized rug width | `3.856 m` | `3.776 m` |

### Variant A

- Saved scene: `res://coastal_teal_rebuild/lounge_anchor/variant_a/CoastalTeal_Lounge_Anchor_Variant_A.tscn`
- Uses the selected P3D couch as its instanced base at `1.12 × 1.04 × 1.12`.
- Preserves the existing cushions, piping, asymmetric styling, and long cream
  throw while giving the lounge a wider, deeper hero silhouette.
- Reads as a modern, low coastal-loft sofa and retains the strongest connection
  to the established apartment.

### Variant B

- Saved scene: `res://coastal_teal_rebuild/lounge_anchor/variant_b/CoastalTeal_Lounge_Variant_B_RollPillow.tscn`
- Uses `couch_roll_pillow_v3.glb` with a Coastal Teal velvet body.
- Retains only pillows 2, 4, and 6. All three use the same warm-cream fabric,
  consistent seafoam piping, and clean negative space.
- Has convincing depth and comfort, but its rolled arms and bright repeated
  cushions read more traditional and compete more with the wall composition.

## Automatic lounge rebalance

The active couch width now drives armchair scale and position, lamp position,
side-table position, coffee-table front clearance, and rug dimensions. The coffee
table remains on the couch centerline. Both candidates pass broad-bound overlap
checks and preserve the connected walking network across the lounge, streamer,
kitchen, entry, and personal zones.

## LIVE sign

- Reusable visual: `res://coastal_teal_rebuild/lounge_anchor/live_sign/CoastalTeal_LIVE_Outlined.tscn`
- In-room version: `res://coastal_teal_rebuild/lounge_anchor/live_sign/CoastalTeal_LIVE_InRoom.tscn`
- Day review: `res://coastal_teal_rebuild/lounge_anchor/live_sign/review/CoastalTeal_LIVE_DayReview.tscn`
- Night review: `res://coastal_teal_rebuild/lounge_anchor/live_sign/review/CoastalTeal_LIVE_NightReview.tscn`

The main word is native geometry, not filled text: four hand-authored closed,
forward-slanted glyph outlines rendered through three concentric tube layers.
Each layer contains 29 segments and 29 joined endpoints. The visible hierarchy is
a cyan optical halo, cyan outer jacket, and white-hot inner tube. The centered
upright subtitle is exactly `FOCUS. CREATE. CONNECT.` The in-room visual follows
the existing neon gameplay toggle.

## Candidate scores

Each category is scored out of 10.

| Category | Variant A | Variant B |
|---|---:|---:|
| Couch proportion | 10 | 9 |
| Lounge balance | 9 | 9 |
| Silhouette quality | 9 | 8 |
| Furniture hierarchy | 10 | 9 |
| LIVE sign readability | 9 | 9 |
| Overall room cohesion | 10 | 8 |
| Walkability / gameplay clarity | 10 | 10 |
| **Total** | **67 / 70 (95.7%)** | **62 / 70 (88.6%)** |

## Recommendation

**Variant A wins.** Its extra width establishes the couch as the lounge anchor
without adding bulky height. The low contemporary profile, varied cushions, and
retained throw produce a more distinctive silhouette and stronger lived-in story.
It balances the reduced armchair and preserves the apartment's existing Coastal
Teal language. Variant B is technically sound and walkable, but its roll arms and
three equally bright pillows pull attention away from the teal sofa mass and make
the lounge feel more conventional.

## Screenshot evidence

- A/B lounge contact sheet, A left and B right:
  `res://polish/lounge_anchor/screenshots/a_vs_b_lounge_contact_sheet.png`
- Baseline / A / B apartment-wide triptych:
  `res://polish/lounge_anchor/screenshots/baseline_a_b_apartment_wide.png`
- Reference / daytime / nighttime LIVE comparison:
  `res://polish/lounge_anchor/screenshots/live_sign/reference_day_night_comparison.png`
- Fixed Variant A camera set: `res://polish/lounge_anchor/screenshots/variant_a/`
- Fixed Variant B camera set: `res://polish/lounge_anchor/screenshots/variant_b/`
- Camera manifest: `res://polish/lounge_anchor/CAMERA_MANIFEST.md`

Each candidate set contains the same eight cameras: apartment wide, lounge,
streamer corner, kitchen, entryway, vanity/personal, lounge front, and lounge
profile.

## Validation

- Lounge-anchor acceptance — Variant A: `PASS`
- Lounge-anchor acceptance — Variant B: `PASS`
- Variant B source/mesh/proxy validator: `PASS`
- LIVE native geometry and day/night capture validator: `PASS`
- Full first-person gameplay, interactions, light toggles, and navigation smoke
  test with selected Variant A: `COASTAL_TEAL_SMOKE PASS`

## Remaining compromises

- The unlicensed third-party fabric candidate was not copied into the build;
  Variant B reuses the project's documented warm-cream textile instead.
- The subtitle uses an upright `Label3D` for distance legibility. Only the main
  LIVE word was required to avoid filled text, and it is fully native tube geometry.
- Variant B remains available for future art-direction review but is not the
  default presentation candidate.

## Demo readiness

Recommended for the Build Week demo with Variant A. The lounge hierarchy,
walkability, interactive lighting, fixed comparison evidence, and iconic sign all
pass their acceptance checks.

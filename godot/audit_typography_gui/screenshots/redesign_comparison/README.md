# Fixed-state UI redesign comparison captures

Resolution: 1280 x 720  
Baseline harness: `res://audit_typography_gui/capture_redesign_baseline.gd`  
After harness: `res://audit_typography_gui/capture_redesign_after.gd`  
Production baseline protected by: `res://backups/ui_redesign_pre_implementation_20260720/20260720_193920/`

The `before` set was rendered from the untouched production UI whose `scripts/main.gd` SHA-256 was `64450C44EDE11DE967698F51AA955FBDD14D24F881023860C79CA5F7915026F6`. Simulation was frozen after normal production startup so the camera, timing, metrics, and authored chat text remain deterministic.

## Capture matrix

| ID | Fixed state | Primary validation |
|---|---|---|
| 01 | Opening menu | First-frame identity and title treatment |
| 02 | Normal gameplay HUD | Default hierarchy, margins, room visibility |
| 03 | Nine-message busy chat | Social density, wrapping, newest-message visibility |
| 04 | Donation state | Donation differentiation and warm accent |
| 05 | Authored `MOD ALERT` | Consequence hierarchy |
| 06 | Authored two-choice chat demand | Choice distinction and input labels |
| 07 | `Ocean Teal Hero Couch` interaction | Compact prompt visibility |
| 08 | Stamina 7 | Low-stat scanability |
| 09 | Hype 96 | High-stat scanability and FERAL mood |
| 10 | Controversy 94 | Risk-stat scanability |
| 11 | Deliberately long moderator post | Word wrapping and panel containment |
| 12 | Hype 100, stamina 9, controversy 91, dense chat, donation, and mod choice | Multi-panel collision and stress composition |

The completed `after` set uses the same numbered filenames with `_after` in place of `_before`, the same 1280 x 720 viewport, the same camera, and the exact state payloads in the baseline harness. The production redesign passed all 12 captures.

`before/SHA256SUMS.txt` fingerprints the twelve approved baseline PNGs.

## Presentation boards

The source PNGs remain untouched. These generated boards scale matching captures identically and label each side for review:

- `comparison_01_identity.png`
- `comparison_02_social_feed.png`
- `comparison_03_decisions.png`
- `comparison_04_extremes_and_stress.png`

Rebuild them with `build_redesign_comparisons.py` from the `audit_typography_gui` directory. The full rubric, hard-failure checklist, remaining compromises, and rollback path are in `audit/ui_implementation/UI_IMPLEMENTATION_REPORT.md` at the workspace root.

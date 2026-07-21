# Lounge Anchor Camera Manifest

Both couch candidates use the same 1280 x 720, HUD-hidden capture contract.
The first six transforms exactly match the preceding gameplay cleanup pass.

| View | Position | Target | FOV |
|---|---|---|---:|
| Apartment wide | `(0.20, 1.72, 4.35)` | `(0.10, 1.18, -1.25)` | 60 |
| Lounge | `(2.55, 1.58, 1.10)` | `(-0.40, 1.05, -1.85)` | 56 |
| Streamer corner | `(0.10, 1.62, 1.15)` | `(-3.75, 1.28, 3.25)` | 55 |
| Kitchen | `(0.75, 1.60, -0.20)` | `(3.70, 1.28, 3.20)` | 56 |
| Entryway | `(0.75, 1.60, -0.15)` | `(4.10, 1.20, -3.50)` | 55 |
| Vanity / personal | `(-0.40, 1.62, -0.40)` | `(-3.70, 1.35, -4.10)` | 58 |
| Lounge front | `(0.0, 1.48, 2.30)` | `(0.0, 0.88, -1.52)` | 51 |
| Lounge profile | `(-4.35, 1.48, 0.35)` | `(-0.25, 0.88, -1.58)` | 57 |

Capture harness: `res://tests/lounge_anchor_capture.gd`.

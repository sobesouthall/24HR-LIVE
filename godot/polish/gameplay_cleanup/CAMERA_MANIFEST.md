# Gameplay Cleanup Camera Manifest

All comparison images are captured at 1280 x 720 with the gameplay HUD hidden.
The first five views retain the previous Coastal Teal polish transforms; the
sixth adds a dedicated vanity/personal evaluation angle.

| View | Position (x, y, z) | Target (x, y, z) | FOV |
|---|---:|---:|---:|
| Apartment wide | (0.20, 1.72, 4.35) | (0.10, 1.18, -1.25) | 60 deg |
| Lounge | (2.55, 1.58, 1.10) | (-0.40, 1.05, -1.85) | 56 deg |
| Streamer corner | (0.10, 1.62, 1.15) | (-3.75, 1.28, 3.25) | 55 deg |
| Kitchen | (0.75, 1.60, -0.20) | (3.70, 1.28, 3.20) | 56 deg |
| Entryway | (0.75, 1.60, -0.15) | (4.10, 1.20, -3.50) | 55 deg |
| Vanity / personal | (-0.40, 1.62, -0.40) | (-3.70, 1.35, -4.10) | 58 deg |

The capture contract lives in `res://tests/gameplay_cleanup_capture.gd`.

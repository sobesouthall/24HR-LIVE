# 3-minute trailer camera coverage

Seven reusable cinematic B-roll shots provide 41 seconds of authored camera movement for cutting into a three-minute gameplay trailer. Every path is stored in `res://cinematic_camera/trailer_camera_paths.tscn` and integrated into the main apartment as `TrailerCameraPaths`.

| Order | Shot node | Path duration | Editorial purpose |
|---|---|---:|---|
| 1 | `APARTMENT_WIDE_INTRO` | 8s | Establish couch, kitchen edge, LIVE wall, and nighttime mood |
| 2 | `STREAMER_CORNER_HERO` | 7s | Orbit chair, dual monitors, desk microphone, and ring light with a 56°→41° push-in |
| 3 | `LOUNGE_DETAIL_SHOT` | 5s | Shallow slide across couch, coffee-table books, used mug, and candle area |
| 4 | `KITCHEN_ZONE` | 6s | Pan across the island and center the midnight-snack interaction props |
| 5 | `ENTRYWAY_SHOT` | 5s | Keep the gameplay-critical front door clear and centered |
| 6 | `VANITY_PERSONAL_ZONE` | 6s | Side-pan across mirror bulbs, grooming items, phone, and personal art |
| 7 | `LIVE_SIGN_FOCUS` | 4s | 44°→29° push into the LIVE landmark with an 18% temporary glow lift |

The MPEG folder contains every shot separately plus `00_trailer_camera_coverage_reel.mpg` for quick review. MPEGs are 1280×720, 30 fps, MPEG-2 video, with no audio so they can be placed beneath the trailer mix.

For deterministic re-rendering, run Godot Movie Maker with `res://cinematic_camera/trailer_capture.gd` and pass `-- --shot=SHOT_NODE_NAME`; transcode the resulting AVI to MPEG-2 afterward.

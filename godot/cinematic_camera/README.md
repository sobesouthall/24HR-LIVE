# Cinematic camera rig

The rig is intentionally independent from player and gameplay scripts. `main.tscn` contains a validation setup named `ApartmentTrailerPath` and `CinematicCameraController`.

## Runtime controls

- `F8` — toggle between gameplay and cinematic cameras (with a smooth blend)
- `F9` — start or pause path playback
- `[` / `]` — decrease or increase the speed multiplier

The controller also exposes `start_path_playback()`, `stop_path_playback()`, `activate_cinematic_camera()`, `deactivate_cinematic_camera()`, `toggle_camera_mode()`, `set_speed_multiplier()`, and look-target setters for scripted recording tools.

## Authoring a path

1. Add a `Path3D` using `camera_path.gd`.
2. Add two or more `Marker3D` children using `camera_path_point.gd`.
3. Move and reorder the points in the 3D editor. The generated cubic curve uses their sibling order.
4. Assign the path to a `CinematicCameraController` through `camera_path_path`.
5. Set a fixed world-space `look_target_position`, or assign a `Node3D` and enable `use_target_node`.

Movement speed, speed multiplier, independent ease-in/ease-out, transition time, rotation damping, FOV, depth of field, and subtle sway are inspector properties. Depth of field activates only on renderers that support it; this project's GL Compatibility renderer leaves it disabled safely.

## Synchronized gameplay takes

`main.tscn` also contains `CinematicGameplaySequences`, a filming-only `CinematicGameplayDirector`. It stages camera motion, existing gameplay events, restrained sound cues, and an overlay animation pass without changing `main.gd` or `player.gd`.

```gdscript
@onready var takes := $CinematicGameplaySequences as CinematicGameplayDirector

func record_stream_start() -> void:
	await takes.play_sequence(CinematicGameplayDirector.STREAM_START_MOMENT)
	# Hold the last frame as long as needed, then restore gameplay exactly.
	takes.stop_sequence()
```

Callable take names are `STREAM_START_MOMENT`, `ROOM_REVEAL`, `INTERACTION_MOMENT`, `MOD_ALERT_MOMENT`, `CHAOS_ESCALATION`, and `CINEMATIC_UI_TEST`. `stop_sequence()` cancels pending timeline work and restores the gameplay camera, controls, player transform, simulation state, chat transcript/scroll, prompts, and HUD visibility. Playback intentionally refuses to start over an unresolved gameplay event, minigame, or ending screen.

The cinematic UI animator is off during ordinary gameplay. It is enabled only by the director and respects the existing reduced-motion setting.

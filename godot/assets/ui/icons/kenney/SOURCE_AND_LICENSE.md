# Kenney game-icon subset for 24HR LIVE

This directory contains an intentionally small subset of the downloaded Kenney Game Icons pack. The PNG files are byte-for-byte copies of the white 2x sources; they have not been recolored, resized, or otherwise modified.

## Source and license

- Pack: **Game icon pack** by Kenney Vleugels / Kenney
- Original local root: `assets/third_party/gui, icons, and buttons/kenney_game-icons/`
- Exact source directory: `assets/third_party/gui, icons, and buttons/kenney_game-icons/PNG/White/2x/`
- License: Creative Commons Zero 1.0 Universal (CC0 1.0)
- Commercial use: permitted
- Attribution: not required; credit to Kenney is appreciated
- Retained license text: `LICENSE_KENNEY_CC0.txt`

## Curated mapping

| Staged file | 24HR LIVE role | Small-size result | Intended treatment |
| --- | --- | --- | --- |
| `multiplayer.png` | Viewers | Clear at 20 px; acceptable at 16 px | Soft Aqua or Warm Cream |
| `star.png` | Hype | Clear at 16–20 px | Seafoam normally; cyan only for an active/high state |
| `power.png` | Stamina | Clear at 16–20 px | Warm Cream; warm warning tint only at low stamina |
| `warning.png` | Controversy | Clear at 16–20 px | Warm Cream normally; restrained warm warning tint at high controversy |
| `signal3.png` | Stream quality | Clear at 16–20 px | Soft Aqua; state color may follow quality |
| `plus.png` | Donation increase | Clear at 16–20 px | Warm donation accent, only beside an explicit `+$` amount |
| `video.png` | Current-shot panel | Clear at 20 px; still recognizable at 16 px | Soft Aqua or Warm Cream |
| `exclamation.png` | Moderator alert | Clear at 16–20 px | Warm Cream or alert amber; do not pulse continuously |
| `gear.png` | Settings | Clear at 16–20 px | Warm Cream, with cyan only on focus/hover |
| `exit.png` | Quit | Clear at 20 px; acceptable at 16 px | Warm Cream, with a restrained warning hover state |
| `information.png` | Optional system/context notice | Clear at 16–20 px | Soft Aqua; not intended for ordinary chat messages |

## Implementation guidance

- The sources are 100x100 RGBA PNGs with transparency and are suitable for Godot texture import.
- Draw stat and panel icons at **20 px** at the 1280x720 target resolution. Reserve **16 px** for compact inline status uses.
- Keep texture filtering enabled when downscaling. Use `modulate`/`self_modulate` for palette states rather than creating duplicate color files.
- Keep a consistent icon box and optical alignment; the source canvases are uniform, but the white shapes have different visual mass.
- Do not use the plus icon as a standalone money symbol. Its donation meaning depends on the adjacent text such as `+$20`.
- Do not reuse `power.png` for Quit. `exit.png` is staged specifically to prevent that ambiguity.
- No suitable native speech-bubble, currency, heart, or camera-body icon exists in this Kenney pack. Do not substitute carts, medals, or trophies for those meanings.

Visual verification: `audit/icon_selection/kenney_curated_icons_contact_sheet.png`.

## Runtime button derivatives

`20px/video.png`, `20px/gear.png`, and `20px/exit.png` are 20 x 20 RGBA
LANCZOS resizes of the corresponding CC0 source files. They prevent the
100 x 100 source canvas from inflating Godot button minimum sizes while keeping
the exact selected glyphs. The reproducible generator is
`audit/icon_selection/build_runtime_button_icons.py`.

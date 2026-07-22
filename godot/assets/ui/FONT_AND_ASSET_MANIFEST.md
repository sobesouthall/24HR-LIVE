# 24HR LIVE production UI asset manifest

This directory contains only the audited assets selected for the production UI pass. Paths are relative to the workspace root unless prefixed with `res://`.

## Fonts

| Production asset | Internal family / format | Source asset | SHA-256 | Production assignment | License evidence |
|---|---|---|---|---|---|
| `res://assets/ui/fonts/SpicedRumSupernova.ttf` | Spiced Rum Supernova / TrueType | `assets/third_party/fonts/Sci-Fi (158)/SpicedRumSupernova.ttf` | `FB366BA1A608664270DA8C59B142CD3B85DC0856A0A193AA8328BE84B3AC5040` | Opening `24HR LIVE` wordmark only | Chequered Ink All Fonts Pack commercial agreement at `assets/third_party/fonts/License Agreement - All Fonts Pack.pdf`; user reports the commercial license was purchased |
| `res://assets/ui/fonts/InterVariable.ttf` | Inter / variable TrueType | `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Inter-VariableFont_opsz,wght.ttf` | `0BE2399EA925F1F83FF974764761DA9860EC50742ED29A5D4C1FFD0C5C7AC3A8` | All menu and gameplay UI text; tabular numerics | Embedded SIL Open Font License 1.1 statement and installable-embedding flag |
| `res://assets/ui/fonts/GrandstanderVariable.ttf` | Grandstander / variable TrueType | `assets/third_party/gui, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Fonts/GoogleFonts/Normal/Grandstander-VariableFont_wght.ttf` | `898A7DC289436D39F428A3CB1917E08B7C101A1850C7829588DE16DF9988C5E0` | Rare `MOOD` social-chaos tag only | Embedded SIL Open Font License 1.1 statement and installable-embedding flag |

The production binaries are byte-identical to their audited sources. No filename was trusted in place of internal OpenType metadata. Godot 4.7 compatibility was verified before selection and again through production preloads in the UI acceptance harness.

### Explicit variation settings

- Inter: weights 430, 540, 660, 720, and 790 with optical size explicitly set; the numeric instance enables tabular figures.
- Grandstander: weight 650.
- Spiced Rum Supernova: the single Regular face, used only at hero size.

This is the permitted maximum of three font families. Persistent gameplay UI normally uses Inter; the display and accent faces are intentionally constrained.

## Icons

The runtime icon subset is in `res://assets/ui/icons/kenney/`.

- Source pack: Kenney Game Icons.
- Original directory: `assets/third_party/gui, icons, and buttons/kenney_game-icons/PNG/White/2x/`.
- License: CC0 1.0 Universal; commercial use permitted; attribution not required.
- Retained evidence: `res://assets/ui/icons/kenney/LICENSE_KENNEY_CC0.txt` and `res://assets/ui/icons/kenney/SOURCE_AND_LICENSE.md`.
- Curated contact sheet: `audit/icon_selection/kenney_curated_icons_contact_sheet.png`.

| Icon | UI role |
|---|---|
| `multiplayer.png` | Viewers |
| `star.png` | Hype |
| `power.png` | Stamina |
| `warning.png` | Controversy |
| `signal3.png` | Stream quality |
| `plus.png` | Donation increase beside explicit currency text |
| `video.png` | Current shot |
| `exclamation.png` | Moderator/event alert |
| `gear.png` | Settings |
| `exit.png` | Quit |
| `information.png` | Reserved system/context notice |

The files in `20px/` are LANCZOS-resized derivatives of the corresponding CC0 sources for Godot button layout. The reproducible generator is `audit/icon_selection/build_runtime_button_icons.py`.

## Release note

Retain the Chequered Ink purchase record, the original commercial agreement, the embedded/Open Font License notices for Inter and Grandstander, and the Kenney CC0 text with release records. This manifest records provenance and implementation decisions; it is not legal advice.

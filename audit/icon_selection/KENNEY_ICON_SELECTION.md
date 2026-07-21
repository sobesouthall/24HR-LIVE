# Kenney icon implementation shortlist

## Decision

Use the staged 100x100 white PNG subset for stat semantics, the current-shot panel, the moderator alert, and menu utilities. The files retain transparent backgrounds and can be recolored through Godot modulation. At the target 1280x720 resolution, 20 px is the preferred rendered size; all selected shapes remain readable at 16 px, though `multiplayer.png`, `video.png`, and `exit.png` have better presence at 20 px.

Visual test: [`kenney_curated_icons_contact_sheet.png`](kenney_curated_icons_contact_sheet.png)

Production-ready staging directory: `godot/assets/ui/icons/kenney/`

## Exact source mapping

All originals are under:

`assets/third_party/gui, icons, and buttons/kenney_game-icons/PNG/White/2x/`

| Function | Exact original file | Assessment at 16–20 px |
| --- | --- | --- |
| Viewers | `multiplayer.png` | Strong at 20 px; the two heads remain distinct at 16 px |
| Hype | `star.png` | Excellent at both sizes |
| Stamina | `power.png` | Excellent energy-state read at both sizes |
| Controversy | `warning.png` | Excellent risk read at both sizes |
| Stream quality | `signal3.png` | Four bars remain distinct at both sizes |
| Donations | `plus.png` | Excellent shape, but semantically valid only beside explicit `+$` text |
| Camera/current shot | `video.png` | Clapperboard is strong at 20 px and acceptable at 16 px |
| Warning/moderator | `exclamation.png` | Excellent at both sizes; keeps moderator alerts distinct from controversy |
| Settings | `gear.png` | Strong at both sizes |
| Quit | `exit.png` | Strong at 20 px and acceptable at 16 px |
| Optional system context | `information.png` | Strong at both sizes |

## Deliberately rejected substitutions

- `shoppingCart.png`, `shoppingBasket.png`, `cart.png`, and `basket.png`: imply purchases, not viewer donations.
- `trophy.png`, `medal1.png`, and `medal2.png`: imply achievement or rank, not donations or hype.
- `movie.png`: reads as a filmstrip and loses more detail than the `video.png` clapperboard at 16 px.
- `target.png`: reads as aiming rather than camera framing.
- `massiveMultiplayer.png`: has more crowd detail but is noisier than `multiplayer.png` at HUD size.
- `siganl1.png` and `signal2.png`: intentionally show weaker bars; a single neutral `signal3.png` source plus state color/progress is less visually ambiguous.
- `power.png` for Quit: rejected because the same symbol is assigned to stamina/energy. Use `exit.png` for Quit.
- No Kenney icon was selected for ordinary chat messages: this pack has no native speech-bubble glyph, and the panel title does not need a forced metaphor.

## License finding

The local `license.txt` identifies the pack as Kenney's Game icon pack under CC0 1.0 and explicitly permits personal and commercial use. The original license text is retained as `godot/assets/ui/icons/kenney/LICENSE_KENNEY_CC0.txt`, alongside a source manifest.

## Scope

Only additive staging and audit files were created. No production scene, theme, or script was edited as part of this selection task.

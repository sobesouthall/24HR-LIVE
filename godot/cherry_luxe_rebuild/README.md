# Cherry Luxe Rebuild

This is a Godot 4 room kit curated from the mixed assets in `assets/third_party`.
The original files remain untouched. Rebuilt scenes use the same broad folder
layout and keep recognisable source base names.

## Canonical art direction

- Geometry: clean, rounded, low-poly silhouettes with readable proportions.
- Scale: metres, Y-up, -Z forward, floor-contact pivot at local Y = 0.
- Texel density: 512 px/m target for hero furniture; 256 px/m for small clutter.
- Collision: simple static convex/box/capsule shapes, never render-mesh collision.
- Dominants: blush pink `#D986A3`, soft cream `#F5E7D5`.
- Support accents: cherry red `#9E2340`, lavender `#A88BD4`.
- Metallic: champagne gold `#C8A46A`.
- Neutral base: warm taupe `#8A786C`.
- Tech anchor: plum-black `#211923`.

The palette intentionally uses two dominant colours, two accents, one metallic,
one neutral, and one dark tech anchor. Saturation is concentrated in small hero
accents and emissive lighting rather than spread evenly over every object.

## Install

Copy the entire `cherry_luxe_rebuild` directory into a Godot 4 project so it is
available as `res://cherry_luxe_rebuild`. Open
`res://cherry_luxe_rebuild/cherry_luxe_showroom.tscn` to inspect the kit.

## Material response

| Family | Roughness | Metallic | Notes |
|---|---:|---:|---|
| painted wood / cream lacquer | 0.32 | 0.00 | subtle satin clearcoat |
| velvet upholstery | 0.78 | 0.00 | broad, soft response |
| glossy acrylic | 0.14 | 0.00 | restrained transparent-looking accent |
| champagne metal | 0.22 | 0.86 | single metal finish throughout |
| tech plastic | 0.40 | 0.00 | plum-black instead of neutral black |
| warm wall | 0.82 | 0.00 | low-contrast neutral base |
| LEDs / neon | 0.18 | 0.00 | pink and lavender only |

## Curated content

- Six rebuilt DS-family furniture scenes with normalized dimensions and collision.
- Four standalone workstation props with dependable pivots.
- Five authored clusters: streamer desk, cable-management, vanity shelf,
  coffee-table lived-in clutter, and bedside charging.
- Modular wall/floor shell and a signature cherry neon.
- Wear decals for wall rubs, dust, cup rings, and small surface scuffs.
- A night showroom with warm practical light, pink/lavender LEDs, and soft fill.

See `CURATION.md` for accepted/rejected source families and `KIT_MANIFEST.json`
for dimensions, pivots, collisions, material roles, and cluster membership.

## Hero benchmark

Open `hero/cherry_luxe_hero_corner.tscn` for the approved streamer/living
corner benchmark. Run the scene and press `1`–`4` to inspect the stream hero,
lounge, side, and room-tour views. See `HERO_CORNER_REVIEW.md` for the
pass-by-pass refinement record and supplemental asset decisions.

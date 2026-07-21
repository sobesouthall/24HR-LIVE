# Coastal Teal integration

## Production selection

The apartment uses the normalized Godot mirror at `res://coastal_teal_rebuild/`. Primary selections:

- Ocean Lounge couch
- Teal Circuit streamer chair
- Harbor Velvet accent chair
- Walnut + Black + Cyan streamer desk
- Dual selected gaming monitors, keyboard, headset, webcam, and retro microphone
- Walnut/glass coffee table, seafoam rug, floor lamp, side table, media console, shelving, stools, gramophone, and Monstera

The kitchen cabinetry, island, ring light, acoustic panels, concealed LED placement, cable management, mirror, clothing rail, entry clutter, surfboard, and `LIVE` sign are modular low-poly Godot geometry.

## Gameplay contract

- World collision uses physics layer 1.
- The 12 invisible interaction proxies use layer 2 only.
- Small desk props, rugs, wall shelving, and decorative plants have world collision disabled.
- Large furniture retains simplified kit collision.
- Player paths remain connected across stream, kitchen, lounge, mirror, and entry zones.

## Lighting hierarchy

- Warm floor practical: primary shadow-casting residential source
- Teal/cyan cove, monitor, couch, island, and entry bounce: indirect no-shadow sources
- Warm kitchen pendants: supporting practical layer
- Cyan `LIVE` sign: the single neon landmark and an interactive gameplay light

## Source and distribution notes

The source inventory is documented in:

- `assets/coastal_teal_rebuild/COASTAL_TEAL_MANIFEST.json`
- `assets/coastal_teal_rebuild/_review/FURNITURE_AUDIT.csv`
- `assets/coastal_teal_rebuild/_review/VARIANT_REVIEW.csv`

The mirrored `_source_geometry` and source textures contain converted third-party and purchased-asset derivatives required for local authoring. No public distributable was produced in this pass. Do not copy those raw authoring folders into a public download. A future export must package only Godot-imported resources referenced by the production scene and exclude `_review` files, raw audit data, and unselected source assets.

## Verification

`res://tests/coastal_teal_smoke_test.gd` verifies the four selected hero instances, all 12 interaction IDs, layer contracts, movement, floor stability, light toggles, and connected access to all five gameplay zones.

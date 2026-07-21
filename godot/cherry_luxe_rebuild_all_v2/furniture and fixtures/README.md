# Cherry Luxe furniture and fixtures — rebuild all v2

Portable Godot 4.7 kit rebuilt from the extracted assets under
`assets/third_party/furniture and fixtures` after inspecting the broader
`textures and lighting` library and prepared `FurnitureSet_Godot` materials.

## Install and review

Copy `cherry_luxe_rebuild_all_v2` into a Godot 4 project so the folder is
`res://cherry_luxe_rebuild_all_v2`. Each item is a standalone `.tscn`.
The `_review/scenes` folder contains comparison scenes for the three variants
of every requested hero furniture type.

## Normalization contract

- 1 Godot unit = 1 metre.
- +Y up, -Z forward.
- Root rotation and scale are identity.
- Pivot is footprint center at floor contact (Y = 0).
- Hero furniture targets 512 px/m; small/architectural items target 256 px/m.
- Collision is simplified box/cylinder composite, inset from visible bounds.
- No render-mesh concave collision is used.

## Palette

- Dominant: blush pink `#D986A3`, soft cream `#F5E7D5`
- Accents: cherry red `#9E2340`, lavender `#A88BD4`
- Metallic: champagne gold `#C8A46A`
- Neutral: warm taupe `#8A786C`
- Tech anchor: plum-black `#211923`

## Material response

The v2 materials reuse real local PBR maps for velvet, woven fabric, leather,
wood, carpet, plastic, and metal. Marble uses the most restrained reviewed
512 px procedural marble from the local library. Flat-color-only hero
upholstery is not used.

| Family | Roughness | Metallic | Source response |
|---|---:|---:|---|
| velvet | 0.70–0.76 | 0.00 | Fabric060 / Fabric_valvet_01 normal + roughness |
| cream woven | 0.80 | 0.00 | Fabric082A color + normal + roughness |
| leather | 0.46 | 0.00 | Leather_Base_01 normal + roughness |
| wood | 0.48–0.50 | 0.00 | FurnitureSet WoodTrim color + normal + roughness |
| lacquer/plastic | 0.26–0.39 | 0.00 | FurnitureSet PlasticTrim normal + roughness |
| champagne metal | 0.22 | 0.86 | FurnitureSet MetalTrim normal + roughness |
| rug | 0.84 | 0.00 | Carpet012 color + normal + roughness |
| acrylic | 0.10–0.12 | 0.04–0.08 | transparent clearcoat response |
| LEDs / neon | 0.16 | 0.00 | pink and lavender emission only |

See `_review/COUCH_MATERIAL_SCORE.csv`, `_review/VARIANT_REVIEW.csv`, and
`_review/SOURCE_COVERAGE.csv` for scored candidates, per-variant decisions,
and folder-by-folder curation coverage.

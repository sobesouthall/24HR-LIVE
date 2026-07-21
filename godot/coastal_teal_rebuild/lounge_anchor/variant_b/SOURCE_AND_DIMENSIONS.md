# Coastal Teal Lounge Variant B — source and dimensions

## Source basis

- Geometry: `res://coastal_teal_rebuild/_source_geometry/couch_roll_pillow_v3.glb`
- Source family: Leather Sofa pack LOD0, comprising one sofa mesh and seven independently addressable pillow meshes.
- Existing project audit: 8 mesh objects, 10,682 prepared polygons, meter-normalized, +Y up, -Z forward.
- Runtime source is not duplicated in this folder; the scene references the already curated project geometry.

## Texture/material decision

`assets/third_party/textures and lighting/Materials_Fabric_03/` was audited as the obvious new fabric candidate. It contains complete PBR fabric sets, but no local license/readme was found. Direct use was rejected for this pass because the requested deliverable needs a legally clear, reusable asset.

The pillows instead reuse the project's documented `warm_cream_fabric.tres` Coastal Teal textile. Every retained pillow receives that same linen material. A local seafoam back-face grow pass creates an approximately 4.5 mm silhouette piping/trim after the imported source's 0.009594 normalization scale, improving separation without mismatched pillow patterns or exposed neon.

The sofa body reuses `ocean_teal_velvet.tres`, keeping the rolled silhouette tactile and dark enough to support the lounge hierarchy.

## Pillow cleanup

- Retained: `pillow_2`, `pillow_4`, `pillow_6`.
- Hidden: `pillow_1`, `pillow_3`, `pillow_5`, `pillow_7`.
- Result: three readable cushions with approximately 0.25–0.30 m of negative space between neighboring silhouettes. No added loose pillows or fake throw geometry.

## Dimensions

| State | Width | Height | Depth |
|---|---:|---:|---:|
| Normalized source/candidate | 2.350 m | 0.7848 m | 0.9302 m |
| Variant B final visual target | 2.980 m | 0.840 m | 1.060 m |
| Simplified collision | 2.940 m | 0.760 m | 1.000 m |

The final scale increases visual presence by roughly 26.8% in width, 7.0% in height, and 14.0% in depth. At 2.98 m it is wider than the prior 2.80 m in-room couch, so Variant B can genuinely read as the lounge anchor rather than merely swapping silhouettes. Height stays restrained at 0.84 m to avoid a bulky, overstuffed read.

## Placement contract

- Origin: footprint center at floor contact.
- Forward: -Z.
- Recommended interaction proxy: local `(0.0, 0.92, -0.75)`, 1.40 m radius.
- Keep at least 0.85 m clear in front of the collision proxy for player circulation.
- Center the coffee table to this scene origin, not to the armchair.
- If the armchair still competes, reduce it before scaling this couch beyond the authored 2.98 m width.

## Validation

Run from the repository root:

```powershell
& '.tools/godot/Godot_v4.7-stable_win64_console.exe' --headless --path godot --script 'res://coastal_teal_rebuild/lounge_anchor/variant_b/validate_variant_b.gd'
```

Passing output ends with `VARIANT_B_PASS` and confirms scene load, instantiation, simplified collision, mesh availability, and interaction proxy presence.

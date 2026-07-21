# Material response and texel-density standard

Materials were selected after reviewing the local texture library and prepared
FurnitureSet_Godot names. Hue is controlled at the shared material level while
surface identity comes from real normal/roughness/albedo maps.

- Hero upholstery, desk, tables, chairs, storage: 512 px/m target.
- Small lamps, rugs, and modular shell pieces: 256 px/m target.
- Triplanar scale is shared by material family to prevent texture stretching
  across procedural rounded geometry.
- Velvet normal strength is 0.22–0.30 so the weave reads without noisy sparkle.
- Wood uses a single warm/dark source family; no unrelated orange stains.
- Champagne gold is the only metal finish.
- Emission is limited to warm lamps plus pink/lavender LEDs.
- Saturated cherry is concentrated in accents and one approved sofa alternate.

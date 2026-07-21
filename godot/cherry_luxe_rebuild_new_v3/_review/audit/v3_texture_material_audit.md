# Cherry Luxe v3 Texture and Material Audit

The material pass inspected the extracted furniture maps together with the shared `textures and lighting` library before selecting any hero upholstery. The final library copies its required maps under `_shared/textures`, so the v3 Godot scenes do not depend on fragile source paths.

## Selection findings

- `Fabric_valvet_01` is the strongest deep cherry velvet source. Its dense nap, roughness, and normal response were selected for the Velvet Cherry couch and dark-luxe seating variants.
- `Fabric_linen_01` is the most controllable cream textile source. It was selected for the cream boucle-inspired family because its light base remains neutral under warm and lavender lighting while retaining visible woven detail.
- `Fabric_wool_02` is a strong blush wool/boucle source, but its baked pink base cannot become a believable cream by tinting. It was tested and explicitly rejected for the cream role.
- `Fabric_wool_01` can support a warmer cream boucle treatment, but needs more color neutralization than the selected linen source.
- The extracted v2 `Fabric082A` maps remain the best fine cream woven accent for pillows and secondary panels.
- The source-UV `Chair_*` 2K/4K PBR sets should remain chair-specific; they are useful only when their intended chair UVs are preserved.
- P3D source weaves and HDRP materials were considered, but DirectX normals, packed mask maps, and long source paths made them weaker portable defaults than the rebuilt material families.

## Godot portability rules applied

- Required maps were copied into `_shared/textures`.
- Color/albedo maps use sRGB; roughness, metallic, AO, and height maps are treated as linear data.
- DirectX normals require green-channel inversion before Godot use; OpenGL normals were preferred when available.
- HDRP MaskMaps must be unpacked by channel rather than assigned as a single texture.
- Hero materials use controlled texel scale and UV triplanar fallback where source UV density is inconsistent.
- Four-kilopixel sources should be reduced to one or two kilopixels for apartment runtime use unless a close hero shot justifies the larger map.

## Final decision

The winning upholstery system combines blush velvet, deep cherry velvet, cream linen/boucle-inspired weave, lavender velvet accents, and fine cream woven pillows. This produced the strongest Cherry Luxe response under both neutral and night lighting without relying on flat-color placeholders.

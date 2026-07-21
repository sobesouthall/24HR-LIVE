# Curation record

## Accepted as canonical or supporting reference

| Source family | Decision | Use |
|---|---|---|
| `furniture and fixtures/DSFurniturePack01` | ACCEPT / CANONICAL | clean low-poly proportions; rebuilt Chair, CoffeeTable, TV, TVStand, Bookshelf, Lamp |
| `furniture and fixtures/Japanese One Room Apartment*` | ACCEPT / REFERENCE ONLY | apartment topology and mundane object coverage; combined meshes are replaced by modular pieces |
| `details/Phone` | ACCEPT | rebuilt phone silhouette and charging cluster |
| `home accents/Headphones low poly` | ACCEPT | rebuilt headset for the streamer workstation |
| `furniture and fixtures/GamingRoomFurniture` | ACCEPT / SELECTIVE | layout and workstation semantics only; voxel geometry is not mixed into the final family |
| `home accents/TeddyBear` | ACCEPT / SELECTIVE | soft decorative motif, restricted to small curated placements |
| `special events and holidays/VDayPack` | ACCEPT / SELECTIVE | heart/cherry motifs only, recoloured to the controlled palette |
| `Victorian Study` | ACCEPT / SELECTIVE | champagne-metal and soft-luxury cues; ornate full-room geometry excluded |

## Rejected as visibly incompatible

| Source family | Decision | Reason |
|---|---|---|
| horror/monster avatars and weapons | REJECT | narrative and silhouette conflict |
| PSX mega packs, PSX cars, PS1 horror bundle | REJECT | unstable texel density and intentionally crunchy rendering |
| raw voxel GamingRoomFurniture meshes | REJECT | block scale and faceting do not match the rounded canonical family |
| metro architecture, exterior cars/nature | REJECT | outside apartment-room scope |
| medieval/fantasy, occult, Halloween, Christmas, St. Patrick props | REJECT | theme conflict; not neutral everyday clutter |
| generic trash/debris scene | REJECT AS CLUSTER | random grime/trash undermines curated lived-in tone; only subtle dust/rings/scuffs are retained |
| combined MOTEL and full Japanese apartment FBX | REJECT AS PLACEABLE PROP | pivots and collision are unsuitable for individual placement; modular shell replaces them |
| highly photoreal living-room `.blend` set | REJECT | unavailable portable geometry and detail response conflicts with the low-poly family |

## Normalization contract

- One Godot unit equals one metre.
- Y is up; authored front faces -Z.
- Root origin is centered on the footprint at floor contact.
- Small tabletop props use the lower face as Y = 0.
- Furniture collision is simplified and inset 1–3 cm from visual bounds.
- No negative scale. All transforms use identity rotation at rest.
- Materials are shared resources; per-instance colour drift is not allowed.
- Wear is a separate decal/overlay layer and never baked into every asset.

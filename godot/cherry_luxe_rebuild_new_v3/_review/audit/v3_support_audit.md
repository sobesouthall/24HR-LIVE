# Cherry Luxe v3 — streamer-chair and supporting-furniture source audit

## Outcome

The extracted `.new 20260719` pool contains several materially stronger support pieces than the previous pass. The strongest finds in this audit are:

1. **Low-Poly Home Set gamer chair** — the only source that is unambiguously a full desk/gaming chair.
2. **3D Exports ribbed marble table** — a highly distinctive four-part Cherry Luxe hero-table basis.
3. **3D Exports records shelf** — a well-resolved, separable wood/metal storage piece.
4. **Artek A810 floor light** — the strongest practical lamp silhouette.
5. **Bedroom Set Bed-02 and ornate vanity** — strong real geometry with unusually complete PBR source maps.
6. **P3D geometric table and ribbed metal console** — efficient, stylish alternates with useful material-slot separation.

The streamer-chair pool is narrower than the overall download count suggests. A binary/name scan found only two explicit office/gaming-chair sources: the Home Set gamer chair and the duplicated `OfficeChair` mesh. The third ranked candidate is therefore an honest conditional choice: a high-quality lounge/recliner chair that works for console or long-session streaming but not a conventional desk.

The complete scorecard is in `v3_support_candidates.csv` and contains 42 decision-level candidates or candidate groups.

## Audit coverage

- Source root: `assets/third_party/furniture and fixtures/.new 20260719`
- Files after extraction: **3,615**
- Mesh-format files:
  - FBX: **808**
  - OBJ: **275**
  - GLB: **3**
  - Blend: **93**
  - Total mesh-format files: **1,179**
- PNG textures/images: **1,135**
- Candidate mesh sources batch-probed in Blender 5.2: **102**
  - Imported successfully: **101**
  - Skipped by the 150 MB audit guard: **1** (`Bed-03.fbx`, 425.77 MB)
- Blender evidence gathered per imported source:
  - mesh/object count
  - vertex and triangle count
  - UV coverage
  - material-slot and image-node evidence
  - raw world bounds
  - approximate pivot-to-floor-center distance
  - zero-area faces
  - loose vertices
  - boundary/non-manifold edge indicators
- Normalized clay previews rendered for 29 decision-relevant items under `.tmpcatalog/v3_audit_previews/`.

The 102 batch-probed files include some FBX/OBJ format duplicates and several combined source sets. The CSV scores unique designs or actionable groups so duplicates do not receive false weight.

## Weighted 100-point rubric

| Criterion | Weight | Audit interpretation |
|---|---:|---|
| Geometry quality / silhouette | 25 | Form quality, meaningful curvature, separability, and lack of prototype-like construction |
| Cushion softness / furniture realism | 20 | Upholstery believability for seating; construction realism for hard furniture |
| Cherry Luxe compatibility | 20 | Potential for blush, cherry, cream, lavender, champagne metal, acrylic, velvet, and soft-night styling |
| Material response potential | 10 | UVs, useful material boundaries, available source maps, and ease of building rich Godot materials |
| Camera readability | 10 | Legibility at apartment camera distance and strength of the three-quarter silhouette |
| Ease of conversion / cleanup | 5 | Portability, object separation, sensible raw setup, and lack of broken dependencies |
| Performance practicality | 5 | Triangle cost relative to intended prominence and expected instance count |
| Flexibility for variants | 5 | Ability to recolor or restyle distinct upholstery, hard-surface, trim, and emissive zones |

Scores compare the source candidates in their intended category. A high dining-chair score does not make that chair a suitable streamer chair.

## Required top 3 streamer-chair candidates

| Rank | Candidate | Score | Evidence | Verdict |
|---:|---|---:|---|---|
| 1 | `Home_Set_LeoVNB.fbx` — 11 objects named `Gamer Chair ...` | **89** | 1,589 vertices, 2,968 triangles, zero degenerate faces, 11 separable chair components, full UV coverage, clear high-back/casters/armrests silhouette | **Select.** Best actual streamer-chair geometry. Extract only the named objects from the 366-object source FBX. |
| 2 | `chair_extracted/chair/chair.fbx` | **84** | 7 separate meshes, 80,462 vertices, 160,896 triangles, watertight probe, plush pillow/seat/side shells/footrest | **Conditional select.** Strong streamer lounge or console chair, but too bulky and fixed for a standard desk. |
| 3 | `OfficeChair.fbx` | **73** | 3,534 vertices, 6,756 triangles, complete UVs and 2K/4K PBR maps, casters and pedestal | **Conditional select.** Efficient and material-ready, but the low back and round seat read more like a compact task/clinical stool than a premium gaming chair. |

### Streamer-chair source details

#### Top 1 — Home Set gamer chair

- Source object filter: every mesh whose name begins with `Gamer Chair`.
- Retained objects:
  - back
  - upholstery/accessory object
  - arms
  - arm base
  - seat/base
  - base bottom
  - five wheel/caster objects
- The isolated chair has no zero-area faces. It has 126 boundary edges, consistent with lightweight open-backed low-poly components rather than corruption.
- It uses one palette-atlas material. Geometry is the strength; the palette response is not.
- Recommended v3 treatment:
  - Variant A: blush leather/velvet, cream inserts, champagne frame
  - Variant B: cream woven, lavender inserts, champagne frame
  - Variant C: cherry outer shell, lavender inserts, dark satin frame, restrained LED piping
- Prep:
  - separate the 11 objects from the source set
  - join the five casters only after checking transforms
  - preserve seat/back/arm/trim material boundaries
  - use a chair-height target around 1.20–1.30 m
  - place the pivot at the floor center directly under the gas-lift column
  - use simple convex collisions for seat/back/base; casters need no individual collision

#### Top 2 — lounge/recliner chair

- The source has visually convincing upholstered shell pieces and a separately readable pillow and footrest.
- All seven meshes imported with UVs and no non-manifold or degenerate topology in the batch probe.
- The PNG files beside it are presentation/reference renders, not a usable PBR texture set.
- The 160,896-triangle cost is high for an apartment prop. It needs one optimized runtime LOD and a shadow/collision proxy.
- Recommended use: a premium console-streaming or reading-chair variant, not the primary desk chair.

#### Top 3 — OfficeChair

- `OfficeChair.fbx` and `OfficeChair_NoTexture.fbx` are the same geometry and dimensions; do not rebuild both.
- Available maps:
  - 2K base color, metallic, normal, roughness
  - 4K base color, metallic, normal, roughness, displacement
- Raw imported height is 2.92 m, so scale normalization is mandatory.
- Only one material slot exists. If the v3 chair needs distinct upholstery and champagne frame responses, split by material mask or by connected mesh regions after inspection.

### Rejected streamer-chair lookalikes

- Root `Chair.fbx`: two normal dining chairs in one file, 493,888 triangles, black wood/metal materials; wrong category and too dense.
- `Assets House/.../Chair.fbx`: stiff ladder-back chair, 269,288 triangles, no imported material slot; not competitive.
- `Chairs_extracted`: 22 useful dining/high-chair/stool models with good texture deliveries, but none has a desk-chair base, ergonomic back, or caster silhouette.
- `OfficeChair_NoTexture.fbx`: duplicate of the preferred `OfficeChair.fbx`.

## Strongest supporting candidates

| Category | Selected source | Score | Why it wins | Primary prep |
|---|---|---:|---|---|
| Desk | Artek `Table_97_Artek.fbx` | **83** | Correct 1.35 × 0.85 × 0.72 m proportions, separate top/frame, clean modern silhouette, real HDRP wood maps | Use as the desk base; add separate drawer/cable/LED modules instead of modifying the table into a thick box |
| Desk with storage alternate | Japanese apartment `desk` object | **70** | Integrated cabinet and rear rail read as a streamer footprint | Only 54 triangles; use as background or enrich with real computer/accessory meshes |
| Hero coffee table | 3D Exports `table.fbx` | **92** | Rounded ribbed body, separate marble top, legs, and decoration; topology-clean and immediately Cherry Luxe | Relink missing marble to the P3D/project marble library; optimize 105k triangles for runtime |
| Coffee table alternate | P3D Living Room `Table` | **91** | 2,180 triangles, geometric legs, separate `Marble` and `Metal_Parts` materials | Extract from combined FBX; use cream/pink marble and champagne frame |
| Round coffee/side alternate | Artek `Coffee_Table_907B_Artek.fbx` | **88** | Distinct nested top/tray silhouette and strong camera read | Test cream marble, lavender acrylic, and cherry lacquer variants |
| Side table | Artek `Coffee_Table_90D_Artek.fbx` | **84** | Correct small scale, separate top and curved legs, efficient | Pair with ribbed hero table; use lacquer/acrylic top and champagne legs |
| Shelf/media storage | 3D Exports `records_shelf.fbx` | **92** | Three separate wood/metal components, 31.5k triangles, topology-clean, strong record-cubby clutter zones | Rebuild missing images with warm wood/cream lacquer/champagne materials |
| Wall shelf | 3D Exports `wall_shelf.fbx` | **84** | Five separate shelves/rails and good apartment readability | Use lighter materials and per-shelf collisions only |
| TV stand | `TV_stand_with_decorations.obj` | **85** | Books/boxes/candle clutter already creates a lived-in silhouette; six material slots | Rebuild PBR response; clutter is fused, so remove only if it visibly hurts the final composition |
| Console/accent storage | P3D `Other_Decoration.fbx::Metal_Table` | **90** | Ribbed cage form feels custom and luxury; strong champagne-gold potential | Extract the 31k-triangle object; thin top collision; no cage-bar collision |
| Vanity | Bedroom Set `Bedroom_Table_01.fbx` | **91** | Ornate drawers, legs, and large oval mirror; complete PBR plus emissive maps | Correct source orientation/raw bounds; single fused mesh may require masks for mirror/wood/metal |
| Floor lamp | Artek `Floor_Light_A810_Artek.fbx` | **94** | 1.65 m authored scale, separate stand and dual shades, distinctive designer silhouette | Cream woven shades, champagne stand, warm emissive interiors |
| Table lamp | P3D `Bed_Room_Decoration.fbx::Bed_Lamp` | **87** | Classic fabric-shade form with three material zones and real detail | Extract from combined source; use P3D paper normal and optimize for multiple instances |
| Pendant/accent lamp | `PaperLantern.fbx` | **90** | Complete emission/normal/albedo/smoothness delivery and cozy shape | Rebuild flicker in Godot; lavender/blush tint without crushing paper detail |
| Bed | Bedroom Set `Bed-02.fbx` | **93** | Believable drape and headboard, 10.8k triangles, complete PBR set | Single mesh limits pillow control; add separate project pillows if three variants require it |
| Decor anchor | HDRP potted Monstera | **91** | Four separable meshes, only 788 triangles, complete leaf/wicker maps | Tune leaf alpha and double-sided response; reuse across room vignettes |
| Curated clutter | HDRP coffee-table books | **78** | Complete maps and very low cost | Make two cover-tint variants |
| Night lighting | Living-room string lights | **82** | Clean silhouette and strong theme fit | Build emission in Godot; no collision; limit instance count because the source is 26k triangles |

## Material and texture readiness

### Strong source-map deliveries

- **OfficeChair:** complete 2K and 4K PBR sets.
- **Bedroom Set:** base color, normal, roughness, metallic, height, AO, and sometimes emissive maps for Bed-02, the vanity, lamps, curtains, and related pieces.
- **HDRP Furniture Pack:** AO plus HDRP MaskMap/DetailMap deliveries for Artek tables, floor lamp, dining chair, rugs, decor, and plants.
- **Japanese paper lantern:** albedo/transparency, normal, metallic/smoothness, emission, and light cookie.
- **Extracted chair collection:** most individual dining chairs ship both specular and metallic workflows, including albedo/diffuse, normal, AO, gloss/roughness, and metalness.
- **P3D:** useful reusable fabric, leather, wood, paper, carpet, ceramic, wallpaper, curtain, and marble source images.

### Conversion cautions

- HDRP MaskMaps generally need channel unpacking for Godot:
  - metallic from red
  - AO from green
  - smoothness from alpha, converted to roughness by inversion
- Several P3D normal maps are explicitly labeled `DirectX`. Verify them in Godot and invert the green channel when needed.
- The 3D Exports FBX/OBJ files contain stale absolute Windows texture paths. The geometry and UVs are intact, but original images are often absent.
- Retro-living-room OBJ files reference stale absolute Mac paths.
- Living-room-game assets mostly provide baked color textures rather than full material-response maps.
- Long P3D paths caused standard PowerShell recursive enumeration errors even though `rg` could see the files. Copy only chosen textures into short v3 workspace paths before Godot import.

## Scale, pivot, orientation, and collision findings

- Several sources import at unusable world scale:
  - `OfficeChair.fbx`: 2.92 m raw height
  - lounge chair: approximately 3.31 m raw height
  - Home Set combined pool: 44.61 m wide
  - Assets House bookshelf: 20.29 m raw depth/axis
- Recommended target dimensions:
  - streamer chair: 1.20–1.30 m tall
  - desk top: about 0.72–0.76 m high
  - coffee table top: about 0.40–0.46 m high
  - side table top: about 0.45–0.55 m high
  - floor lamp: about 1.55–1.75 m tall
  - table lamp: about 0.45–0.70 m tall
- Use bottom-center pivots for movable furniture. Use wall-contact-center pivots for wall shelves and sconces.
- The Bedroom Set vanity imports with one axis only 0.55 m and the other two around 2.64 m; visual inspection confirms the design is good, but its orientation/axis interpretation must be corrected before scale normalization.
- Collision recommendations:
  - chairs: seat/back/base convex approximations
  - desks/tables: top box plus optional leg blockers
  - shelves/storage: overall box or per-shelf boxes when object placement needs shelf surfaces
  - lamps: base-only collision
  - beds: mattress/base box
  - decor and string lights: no collision unless directly selectable

## Rejections and post-extraction gaps

1. **No hidden third premium gaming chair was found.** A binary scan of mesh/blend files for gamer/gaming/office-chair names found only the Home Set gamer chair and the two duplicate OfficeChair files.
2. **`LivingRoom_extracted` is an Unreal shipping build.** It contains a `.pak`, executables, configs, and DLLs but no loose FBX/OBJ/GLB/Blend or image assets. It is not part of the portable pool without separate PAK extraction and a license review.
3. **`Bed-03.fbx` is 425.77 MB.** It was not batch-imported. Its maps look promising, but it should not enter Godot without a targeted Blender inspection and optimized export.
4. **`FPHands_extracted` has no standard portable furniture mesh.** It is also outside the furniture goal.
5. **`ClaireArt63_extracted` contains 63 PNG images and no mesh.** It is useful as framed-wall-art source material, not furniture.
6. **PSX pack:** 12 meshes, 580 total vertices, and 890 triangles. It is appropriate only for distant stylized background dressing and fails the v3 hero-quality target.
7. **Assets House chair/bookshelf/console:** either extremely dense, scale-ambiguous, or prototype-like; weaker than the selected sources.
8. **Original archives remain beside `_extracted` directories by design.** The extraction summary reports successful status for top-level archives and all nested `Chairs.rar` contents; the retained archives are not additional unreviewed sources.

## Recommended build order for the parent v3 pass

1. Extract and rebuild the Home Set gamer chair first, with three Cherry Luxe material variants.
2. Build the Artek Table 97 desk and pair it with the gamer chair plus real computer/headset/camera props.
3. Build the ribbed marble table and P3D geometric table as the two main table contenders.
4. Build records shelf plus decorated TV stand/P3D console as the storage family.
5. Build Artek floor light, P3D table lamp, and paper lantern as the practical/accent lighting set.
6. Build Bed-02, the ornate vanity, Monstera, books, and string lights as the strongest supporting set.
7. Use the lounge/recliner as an optional console-streaming hero chair after decimation, not as the main desk chair.

## Audit artifacts

- Decision scorecard: `.agents/v3_support_candidates.csv`
- Blender batch probe helper: `.agents/v3_mesh_probe.py`
- Combined-FBX subset probe helper: `.agents/v3_subset_probe.py`
- Clay-preview helper: `.agents/v3_render_probe.py`
- Temporary metrics: `.tmpcatalog/v3_mesh_probe.json`
- Temporary previews: `.tmpcatalog/v3_audit_previews/`

No shared production assets or v3 rebuild files were edited by this audit.

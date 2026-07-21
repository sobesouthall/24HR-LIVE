# Cherry Luxe v3 seating audit — couches and armchairs

## Scope and method

- Audited loose source assets and completed `*_extracted` folders under `assets/third_party/furniture and fixtures/.new 20260719`.
- Inspected 20 representative mesh/scene imports in Blender 5.2, including the strongest couch, loveseat, armchair, bucket-chair, and lounge-chair candidates. Duplicate FBX/OBJ/GLB exports were treated as one candidate when they represented the same geometry.
- Counted mesh objects, vertices, rendered triangles, material slots, UV layers, disconnected components, boundary/nonmanifold edges, and imported dimensions. Neutral renders were used to judge silhouettes and cushion softness.
- Checked sibling material/texture files and broken image references. Imported dimensions are Blender units after importer transforms; they are useful for normalization planning, not a guarantee that every source authored one unit as one meter.
- Scores use the requested 100-point weighted rubric: geometry/silhouette 25, cushion/furniture realism 20, Cherry Luxe compatibility 20, material-response potential 10, camera readability 10, conversion/cleanup 5, performance 5, and variant flexibility 5.
- Full row-level scores and paths are in `v3_seating_candidates.csv`. No production assets were edited.

## Executive selection

The new pool is materially stronger than the previous procedural furniture basis. The standout couch is the high-detail curated scallop sofa from `3D Exports (1)_extracted`; the strongest clean production alternative is the HDRP Allemuir sofa. For accent seating, the plush recliner and bucket swivel chair are both hero-capable, with the woven GLB club chair offering the best ready-to-import textile response.

### Top 3 couches

| Rank | Candidate | Score | Key measured evidence | Selection reason |
|---:|---|---:|---|---|
| 1 | 3D Exports Curated Scallop Sofa | 94 | 9 objects; 131,838 verts / 263,648 tris; 9 UV layers; 0 nonmanifold | Best silhouette, softness, and curated-clutter story. Sofa, cushions, five pillows, and blanket are separate, so Cherry Luxe styling can be deliberate rather than a single tint. |
| 2 | HDRP Allemuir Stirling Sofa | 92 | 3 objects; 1,677 verts / 3,047 tris; real-scale 2.578 × 0.927 × 0.874 | Best efficient modern production mesh. Clean proportions, supplied fabric/wood detail maps, excellent camera readability, and negligible performance risk. |
| 3 | Extracted Modular Cushion Couch | 89 | 7 objects; 11,868 verts / 23,708 tris; 0 boundary/nonmanifold; frame + 6 cushions | Best styling flexibility among the restrained modern bases. Rounded cushions are already individually addressable and the source is near real scale. |

Near misses:

- **Living Room Game Assets Modern Loveseat — 88:** excellent plush contemporary silhouette and 40k tris, but the cushions and two pillows are fused into one mesh object. It is still a strong secondary loveseat.
- **Leather Sofa Three Variations — 87:** richest complete source PBR set and seven separate pillows per LOD, but the rolled-arm silhouette reads more traditional hotel/parlor than modern streamer apartment.

### Top 3 armchairs / accent chairs

| Rank | Candidate | Score | Key measured evidence | Selection reason |
|---:|---|---:|---|---|
| 1 | Plush Recliner Lounge Chair | 92 | 7 objects; 80,462 verts / 160,896 tris; pillow, seat, shell, and footrest are separate; clean topology | Strongest soft-luxury silhouette and most believable loose pillow. It can become a premium blush lounge/reading hero after scale normalization and decimation. |
| 2 | Bucket Swivel Accent Chair | 92 | 3 objects; 2,698 verts / 5,384 tris; 0 boundary/nonmanifold; separate pedestal | Best performance-to-style ratio. Petal/bucket shell is modern and feminine without becoming childish; the base is ideal for champagne gold. |
| 3 | Woven Modern Club Chair | 89 | 6 objects; 1,246 verts / 1,080 tris; packed Fabric066 and Plastic006 maps | Best ready textile response and excellent camera read. It wins the tie-break over the leather wingback because its square modern silhouette is more compatible with the target room. |

Near misses:

- **Leather Armchair Three Variations — 89:** numerically tied for third, with excellent source maps and LODs, but the tall traditional wingback is better as a “Cherry Club” reading-corner alternate.
- **HDRP Artek 406 Reading Chair — 82:** efficient, elegant, and fully textured; it is a supporting mid-century reading chair rather than a plush hero.

## Couch findings

### 1. 3D Exports Curated Scallop Sofa

- **Geometry:** scalloped upholstered back, curved exposed frame, one large lower cushion, one upper cushion, five varied pillows, and a draped blanket. All nine pieces are separate closed meshes. No boundary or nonmanifold edges were found.
- **Material control:** six named MTL materials and UVs exist, but the MTL contains only constant color/specular values; there are no bitmap maps. This is not a reason to reject the geometry. It is the best target for the project’s velvet, boucle, woven, and warm-wood library.
- **Scale/pivot:** imported dimensions are 4.684 × 1.724 × 2.374, with the base at Z ≈ 0.003. It is centered acceptably but clearly oversized; a starting uniform scale near 0.50 should produce a plausible 2.3–2.4 m sofa.
- **Performance:** 263,648 rendered triangles, with most cost concentrated in the blanket and pillows. Preserve the silhouette and seams; decimate the blanket/pillows independently and keep a high-quality hero LOD.
- **Cherry Luxe direction:** blush or cherry velvet back/cushions, champagne/dark warm-wood frame, cream/lavender pillows, and a cream satin/knit throw. This candidate already satisfies the “polished but lived in” requirement geometrically.

### 2. HDRP Allemuir Stirling Sofa

- **Geometry:** modern three-seat product silhouette with seat/back/arms in one object and feet in two objects. The main seat object contains ten disconnected islands, so cushion separation is possible in Blender if later required, though not necessary for a first Godot rebuild.
- **Materials:** provided sofa AO, dark-grey fabric detail/mask, feet AO, and natural-wood detail/mask maps. The FBX imports with a generic `lambert1`; rebuild at least fabric and leg materials in Godot and explicitly assign the provided maps.
- **Scale/pivot:** near-real dimensions and grounded at Z = 0. It needs little more than forward-axis confirmation and pivot-at-floor validation.
- **Cherry Luxe direction:** ideal for Blush Luxe, Cream Woven Lavender, and Velvet Cherry variants without changing geometry.

### 3. Extracted Modular Cushion Couch

- **Geometry:** one clean frame plus three back and three seat cushions. All seven meshes are watertight, UV-mapped, and independently material-addressable.
- **Materials:** no bitmap textures were found; seven material slots are present. The source is a `.blend`, so export a cleaned GLB after naming the misspelled `coushion` objects consistently.
- **Scale/pivot:** 2.0 × 1.0 × 1.035, centered close to origin and near usable apartment scale.
- **Cherry Luxe direction:** strongest base for controlled alternating cushion palettes, such as blush frame + cream/lavender cushions or cream frame + cherry feature cushions.

### Strong alternates

- **Living Room Game Assets loveseat:** 20,054 verts / 40,000 tris, three material slots, one albedo texture, and a very soft silhouette. Width is along imported Y, so normalize orientation. Thirteen disconnected components are joined into one object; separate only if pillow placement/recoloring justifies the work.
- **Leather Sofa pack:** the FBX contains LOD0, LOD1, and LOD2 simultaneously—24 objects total. Each LOD has a sofa plus seven separate pillows. Isolate one LOD group; do not accidentally instantiate all three. Three albedo/normal/metallic sets plus shared occlusion make this the best source-material reference for leather response.

## Armchair findings

### 1. Plush Recliner Lounge Chair

- **Geometry:** curved shell/arms, thick seat, loose oversized pillow, and footrest are separate. The source reads materially richer than a procedural armchair even before texturing.
- **Scale/performance:** 2.599 × 3.314 × 3.307 and 160,896 tris. Start near 0.30 uniform scale; generate a 25–50k-triangle gameplay LOD while preserving pillow creases and the arm silhouette.
- **Materials:** UVs exist but no usable source texture maps were found. The bundled chair PNGs are reference renders. Use project velvet/boucle maps rather than flat color.
- **Cherry Luxe direction:** blush velvet shell, cream pillow, cherry piping/footrest accent, and optionally a small LED/reflected-light response in the vignette rather than emissive upholstery.

### 2. Bucket Swivel Accent Chair

- **Geometry:** clean 5,384-triangle upholstered shell, post, and disc base with no topology defects.
- **Scale/pivot:** 2.223 × 2.094 × 2.770 with the base at Z ≈ 0.004. Start near 0.36 scale and keep the pivot centered on the disc base.
- **Materials:** no bitmap maps, but upholstery and base are independently assignable. This is a straightforward target for velvet/boucle plus champagne metal.
- **Cherry Luxe direction:** Blush Petal Gold, Cream Boucle Gold, and Lavender Night variants are all strongly justified.

### 3. Woven Modern Club Chair

- **Geometry/materials:** very low-cost geometry but visually convincing because the GLB embeds a fabric color map and plastic color/normal/roughness maps. Six objects are present, although their generic names need cleanup.
- **Pivot/topology:** bounds begin around X = 0.928, so the geometry is offset from origin and needs a grounded center pivot. It reports many boundary edges because the source uses open/disconnected panels; no nonmanifold edges were found.
- **Cherry Luxe direction:** retain the weave normal/detail, tint to cream/blush/lavender, and convert the support/leg pieces to champagne gold or satin dark metal.

### Strong alternates

- **Leather Armchair:** LOD0/1/2 all import together; choose one. Dimensions 0.949 × 0.844 × 1.187 are near real scale. Use as a Cherry Club/reading chair with cherry velvet or tinted leather response.
- **Artek 406:** frame and linen webbing are separate and efficient. Supplied linen color/normal and wood detail/mask/AO maps make it useful as a cream-linen supporting chair.

## Rejections and triage

- **Low-poly olive and brown atlas couches:** only 204 and 176 triangles, respectively. Their atlases disguise very coarse geometry, and one-material construction prevents premium cushion/material differentiation.
- **Couch 1 LOD0 sectional scene:** two couch bodies overlap in the source scene and the geometry is boxy; ten nonmanifold edges add cleanup with little payoff.
- **Retro sofa and sofa chair:** usable distant props, but faceted silhouettes and a broken absolute texture path cannot meet hero quality.
- **Assets House sofa/chair pair:** already separated into two objects, but only 1,056 rendered triangles total, no materials, and 56 nonmanifold edges.
- **Misnamed `couch (1).obj`:** it is a low-poly wingback chair, not a couch. It has six nonmanifold edges, one loose edge, extreme centimeter-like dimensions, and a pivot far from the asset.
- **Top-level `Chair.fbx`:** contains two hard dining-chair variants at almost 494k triangles, plus 256 nonmanifold edges. Its black wood/metal maps resolve, but it is out of scope and far too costly without retopology.
- **Assets House ladder-back chair:** 269k triangles for a simple hard dining chair, no material slots, and not an accent-chair silhouette.
- **`Chairs_extracted`:** 22 FBX models were categorized as high chairs, metal dining chairs, metal/fabric dining chairs, metal/wood dining chairs, stools, or wooden dining chairs. They belong in a dining/bar audit, not the hero armchair shortlist. The representative metal-fabric chair has usable local PBR maps, but its FBX references a missing `H:` drive and needs relinking.
- **HDRP dining chair, beach deck chair, and stylized coffee-shop chair:** classified as dining/outdoor/background seating rather than armchair/accent seating.

## Archive and portability gaps

- `LivingRoom_extracted` contains a packaged Unreal build and a roughly 937 MB `Architectures-WindowsNoEditor.pak`, not loose FBX/OBJ/GLB furniture. Its couch/chair contents cannot be scored from the current extracted state without an Unreal PAK extraction/export step.
- `ClaireArt63_extracted` contains 63 PNG files and no mesh format, so it supplied no seating candidate.
- `couch_extracted` provides only a `.blend` source. It is fully inspectable and strong enough for Top 3, but it still needs a clean GLB/FBX export before Godot use.
- The full and free Living Room Game Assets sofa OBJ files are byte-for-byte identical (same SHA-256); use the full-pack path as canonical and avoid a duplicate rebuild.
- Retro and Chairs-pack FBX/MTL files contain broken absolute author-machine texture paths. The relevant textures are locally present and can be manually reassigned.

## Recommended production order

1. Rebuild the **3D Exports Curated Scallop Sofa** first as the v3 hero couch. Preserve the frame, scalloped back, independent pillows, and blanket; create a reduced gameplay LOD.
2. Build the **HDRP Allemuir** in parallel as the clean modern baseline and likely room-kit default.
3. Export and rebuild the **Modular Cushion Couch** as the highly flexible third comparison variant.
4. Build the **Plush Recliner**, **Bucket Swivel**, and **Woven Club Chair** as the three accent-chair comparison candidates.
5. Keep the **Living Room loveseat** and both **Leather packs** as high-quality alternates rather than discarding them.

Each selected hero should be tested with at least three materially distinct variants. For the sofa trio, use Blush Luxe, Velvet Cherry, and Cream Cherry Accents. For the armchair trio, use a blush/cream/cherry family while preserving actual textile normals/detail maps wherever available.

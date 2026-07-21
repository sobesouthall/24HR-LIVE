# Cherry Luxe Hero Corner Review

## Deliverable

- Hero scene: `hero/cherry_luxe_hero_corner.tscn`
- Review controls: run the scene and press `1`–`4` for the stream hero,
  lounge, side, and room-tour cameras.
- Scope: one benchmark streamer/living corner only. The remainder of the
  apartment has not been expanded.

## Refinement history

### Pass 1 — assembly

- Kept the gameplay blockout footprint and established a clear route between
  the workstation, lounge, and open side of the room.
- Placed the streamer desk, task chair, sofa, coffee table, rug, practical
  lamp, wall shelves, curtain/slat backdrop, and signature cherry neon.
- Authored workstation, coffee-table, shelf, cable, and domestic utility
  clusters instead of scattering unrelated single props.
- Established a three-level night-lighting hierarchy: warm practical lamp,
  pink/lavender LEDs and neon, then restrained reflected fill.

Self-review found an over-wide hero composition, a lounge camera outside the
shell, a glossy/dark floor response, an underdeveloped right side, isolated
utility clutter, and flat rectangular acoustic treatment.

### Pass 2 — composition and material balance

- Reframed the stream and lounge cameras; the lounge view now reads as a
  deliberate screenshot rather than an inspection camera.
- Reduced the harsh orange cast and balanced warm light against pink and
  lavender emission.
- Rebuilt the floor with a controlled wood PBR response and reduced mirror-like
  reflections.
- Consolidated small domestic items into a rolling utility cart and
  basket/slipper story cluster.
- Added wall shelving, small decor, books, a camera, a plant, soft forms, and
  coffee-table traces to close dead zones without obstructing navigation.

Self-review found the room substantially cohesive, but the sofa base and
monitors remained too dark, acoustic panels still read as blockout rectangles,
and surface storytelling needed a quieter lived-in layer.

### Pass 3 — final polish

- Changed the sofa base to cherry lacquer, added champagne-gold feet, and
  unified the upholstery as blush/lavender velvet.
- Added a soft emissive monitor treatment and clear acrylic neon backplate.
- Rebuilt the acoustic treatment as three rounded vertical pill forms in
  lavender, cherry, and cream.
- Added compatibility-safe wall marks, floor scuffs, dust variation, and a cup
  ring as subtle overlay planes.
- Replaced broad collision volumes with simple composite collisions around the
  desk and lounge footprints.
- Rechecked all four benchmark views in the running Godot scene with collision
  debug disabled.

## Final visual review

### What works

- The stream desk and adjacent lounge read as one authored Cherry Luxe space.
- Major silhouettes share a rounded, stylized low-poly language.
- Blush/cream dominate; cherry and lavender remain accents; champagne gold is
  the only metallic finish.
- The neon, LED desk glow, warm floor lamp, and soft fill create depth without
  relying on a harsh white overhead light.
- Clutter communicates daily streaming: dual displays, PC, keyboard, phone,
  headset, microphone/cable elements, drink, books, candle, camera, plant, and
  charging/utility items.
- Three close/medium views are presentation-ready, while the room-tour camera
  proves the overall layout and navigation clearance.
- The open floor on the right is purposeful circulation space, not an
  unfinished prop zone.

### Known benchmark constraints

- This is a deliberately stylized low-poly benchmark; it should not be mixed
  with photoreal or voxel major furniture.
- The room-tour camera is an evaluation view rather than a beauty shot.
- The capsule-like acoustic panels are a strong graphic choice and should be
  repeated sparingly elsewhere.

No missing textures, broken scale, invalid pivots, oversized collision volumes,
or visibly unassigned materials were observed in the final running scene.

## Supplemental asset record

### Approved and used

| Source | Category filled | Treatment / reason |
|---|---|---|
| `living room/textures/Fabric060` normal and roughness | upholstery response | Reused only as surface information; recoloured through the controlled velvet materials. |
| `living room/textures/WoodFloor064` color, normal, roughness | floor finish | Rebalanced into a dark warm wood so the LEDs read at night without introducing another furniture family. |
| Japanese one-room apartment family | domestic utility and modular-room reference | Used as category/layout reference; placeable shell and utility objects were rebuilt with normalized pivots and collision. |
| Gaming room furniture family | workstation semantics | Used as reference for equipment coverage; voxel geometry was replaced with rounded kit-native forms. |
| TeddyBear and VDay packs | soft decor and signature motif reference | Motifs were simplified/rebuilt and palette-locked rather than directly mixed. |
| Victorian Study | soft-luxury finish reference | Champagne-metal cues only; ornate geometry was excluded. |

### Rejected for visible incompatibility

- Raw voxel gaming-room furniture: faceting and block scale conflict.
- Combined Japanese apartment and MOTEL meshes: unsuitable pivots, collision,
  and individual placement.
- Photoreal living-room `.blend` set: incompatible detail and material response.
- PSX/PS1 mega, vehicle, horror, and holiday packs: texel-density, silhouette,
  theme, or rendering-style conflict.
- Ornate Victorian major furniture: too historically specific for the rounded
  modern family.
- Generic trash/debris clusters: random grime undermines curated clutter;
  restrained dust, rings, marks, and scuffs were authored instead.

## Verdict

**APPROVED as the benchmark hero corner for the rest of the apartment.**

Future rooms should inherit this palette, rounded silhouette family, material
response, lighting hierarchy, cluster-based clutter density, and navigation
discipline. Full-apartment expansion should begin only by matching this
benchmark rather than introducing a new major furniture family.

## Corrective shape-language refinement

### Mini pass 1 — furniture realism

- Rejected the capsule-heavy benchmark and rebuilt the sofa from a structural
  base, back frame, separate seat/back cushions, arms, feet, and naturally
  angled throw pillows.
- Replaced the pill chair with a seat shell, upholstered pad, framed back,
  armrests, post, spokes, and casters.
- Rebuilt the desk as a thin rectilinear premium workstation with a cherry edge,
  four slim legs, dual monitors, monitor riser, mousepad, mouse, phone stand,
  microphone arm, cable tray, mounted power strip, and controlled cable drops.
- Changed the coffee table to a layered rectangular table and replaced the
  stacked capsule acoustic forms with individually framed fabric panels.
- Converted folded textiles, slippers, plant leaves, and other inappropriate
  capsule primitives into readable structured forms.

### Mini pass 2 — styling and dressing

- Added sofa piping/seams, coaster, mug, remote, book stack, candle, throw, and
  a lower coffee-table shelf.
- Rebuilt floating shelves as thin planes with visible champagne brackets, then
  added books, skincare, camera, plant, framed print, and recognizable cherry
  decor with stems.
- Layered the window wall with a recessed lavender field, alternating soft
  pleats, side drapes, tiebacks, valance, gold cap, and LED channel.
- Integrated the oval mirror with a slim vanity ledge, brackets, bottles, stool,
  and adjacent plant.
- Added baseboards and refined the framed acoustic triptych to make the walls
  feel designed.
- Separated the warm practical, pink rim, lavender desk fill, ambient fill, and
  candle glow; reduced the final orange wash while retaining night warmth.

### Corrective rubric verdict

- Remaining capsule/sphere geometry is limited to objects whose real form calls
  for it: microphone grille, mouse, bulb, candle flame, and cherry fruit.
- Major furniture reads as constructed modern furniture rather than pills or
  glued blobs.
- The room is more lived in through specific daily-use clusters and surface
  objects, while navigation remains clear.
- Cherry Luxe is preserved through the controlled blush, cream, cherry,
  lavender, champagne, velvet, lacquer, and neon language.
- Layered walls, furniture seams, hardware, cable management, shelf brackets,
  framed acoustic treatment, and vanity details create a more premium result.

**Corrective pass approved:** clearly more believable and materially less
toy-like than the rejected capsule-heavy version.

## Reference-led refinement — 2026-07-19

The pre-change comparison is recorded separately in
`REFERENCE_GAP_LIST.md`. The July 19 Cherry Luxe render was treated as a design
target for proportion, density, and lighting hierarchy rather than copied as a
new layout.

### Pass 1 — furniture quality

- Replaced the visible box faces of the sofa cushions, sofa arms, throw
  pillows, chair upholstery, desk top, drawer, and coffee-table top with
  restrained-radius authored meshes. Corners are softened while broad planes
  and believable construction remain dominant.
- Lowered and softened the two sofa back cushions, kept separate seat cushions,
  retained the structural plinth and feet, and added a lumbar cushion plus a
  hanging throw section.
- Refined the task chair with a woven seat/back, separate shell, headrest,
  lumbar cushion, arm structure, post, spokes, and casters.
- Refinished the desk in warm dark wood while retaining slim champagne legs and
  a cherry edge. The lower floor roughness reduces the previous mirror-like
  glare.

### Pass 2 — streamer setup and room dressing

- Added a practical ring light and local glow, three visible RGB tower fans,
  dual-monitor composition, webcam, boom microphone, stream deck, desk pad,
  phone stand, notebook, headphones, speakers, mouse, under-desk cable tray,
  mounted power strip, cable clips, and controlled drops.
- Added a coffee-table beauty tray and skincare mini alongside the mug,
  coaster, book stack, candle, and remote.
- Rebalanced shelf styling with more book heights, leaning books, a mini frame,
  camera, skincare, cherry object, plant, and trailing foliage.
- Added warm shelf-integrated light, retained the cherry neon focal point, and
  upgraded one curtain panel to a woven fabric response.

### Pass 3 — materials, lighting, and composition

- Added restrained PBR upholstery, woven fabric, rug, and dark-wood materials
  from the wider downloaded library. Normal strength was kept low enough to
  avoid noisy texture scale.
- Corrected inverted procedural upholstery normals found during screenshot
  validation; this materially changed the sofa and chair from dark block faces
  to readable soft forms.
- Split the room into a warmer lounge pool, lavender workstation fill, pink
  window/desk accents, neon glow, shelf practicals, and a softer front fill.
- Reduced the hot practical-light wall wash, softened shadow response, reduced
  ambient flatness, and tightened the primary hero camera. The room-tour camera
  remains the navigation/evaluation view.

### Broader-library decisions

Approved:

- `Materials_Fabric/Fabric_valvet_01`: sofa roughness and restrained weave.
- `bedroom/textures/Fabric082A`: chair, pillow, throw, and curtain fabric
  response.
- `bedroom/textures/Carpet012`: rug normal/roughness response, recolored to the
  controlled cherry palette.
- `FurnitureSet/Textures/WoodTrim`: desk and shelf finish, retinted warm dark
  wood.
- `FurnitureSet/Textures/MetalTrim`: evaluated as the compatible source family
  for champagne hardware response.

Rejected:

- FurnitureSet Couch/Chair meshes: readable construction but visibly too
  low-poly for major hero furniture.
- Armchair FBX: incompatible separated-transform import and unusable normalized
  bounds.
- GamingRoomFurniture OBJ sofa/chair: voxel/block silhouette conflicts with the
  reference target.
- TilesMarble and high-contrast Marble_04: grout/noise scale was unsuitable for
  the coffee table.
- Leather trim atlas and cloth trim atlas: atlas density and baked layout did
  not map cleanly to the authored hero geometry.

### Final rubric

- No major furniture is still an untouched placeholder primitive.
- The sofa has separate, softly beveled seat/back cushions, structured arms,
  pillows, textile variation, and a draped throw; it reads substantially more
  plush than the previous pass.
- The desk communicates a real daily streaming workflow through equipment,
  camera/mic placement, accessories, RGB tower detail, and cable logic.
- Walls are authored through the layered window treatment, neon, asymmetrical
  shelf story, framed art, vanity/mirror cluster, baseboards, and practical
  lighting.
- Daily-life detail is present without obstructing the central circulation
  path.
- Lighting has distinct warm, pink, and lavender zones instead of a single flat
  wash.
- The primary, lounge, side, and room-tour views were all inspected in the
  running Godot scene after the final normal and lighting corrections.

**Verdict: approved as the stylized Cherry Luxe hero-corner benchmark.** It is
clearly closer to the reference in furniture softness, workstation specificity,
prop density, and lighting depth. It intentionally remains a stylized
game-ready interpretation rather than a photoreal reproduction.

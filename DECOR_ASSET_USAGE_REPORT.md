# Coastal Teal Decor Asset Usage Report

> Round-two gameplay cleanup additions are recorded below. The original audit
> remains as the historical first-pass inventory.

## Round-two Unity Asset Store audit and rebuild decisions

The new `assets/third_party/unity_asset_store/` packages were audited for door,
entry, sideboard, personal-zone, and kitchen candidates. Raw Unity source files
remain in `third_party`; no purchased FBX or PNG was copied into the portable
Godot rebuild.

| Audited source candidate | Decision | Finished Godot result / reason |
|---|---|---|
| `FREE Doors with Keys Ready to open/PolyKebap/Doors/Meshes/Door_1m_Right.fbx`, frame, handle, lock, hinges | Accepted as proportion/component reference | Original panelled `gameplay_cleanup/door/CoastalTeal_FrontDoor_1m_Right.tscn`; raw kit rejected for redistribution. |
| Coffee Shop `Tray_Small.fbx` and PolyKebap `KeyRing.fbx` | Accepted as semantic/proportion references | Original `KeyTray.tscn` inside `SideboardClueCluster.tscn`. |
| QA Books `BookOpen_01.fbx` | Accepted as semantic/proportion reference | Original `OpenClueBook.tscn`; avoided the source package's oversized texture atlas. |
| UpDraft kitchen `UD_SFK_Cutting_Board.fbx` | Accepted as proportion reference | Original modern `CoastalCuttingBoard.tscn`; medieval source styling rejected. |
| Beach Resort `Longboard.fbx` and Arrow texture | Rejected for runtime use | Source entitlement/redistribution boundary and literal resort styling. An original board uses CC0 Kenney `pattern_30` instead. |
| Basic Bedroom mirror | Rejected | Existing authored vanity mirror is correctly scaled, interactive, and stronger in the fixed camera; replacement lacked evidence. |
| Beach Resort towel | Rejected | Existing couch throw already communicates soft coastal routine; a second towel weakened curation. |
| Unity gramophone | Rejected | Approximately 97k faces and redundant with the existing selected gramophone. |
| Survival/tactical props, heavy furniture, masks, axes, literal beach clutter | Rejected | Wrong semantic/art direction, excessive complexity, or no gameplay/readability benefit. |

### Round-two finished scenes and placements

| Scene | Exact placement | Role |
|---|---:|---|
| `gameplay_cleanup/door/CoastalTeal_FrontDoor_1m_Right.tscn` | `(4.25, 0, -4.82)` | Entry landmark with readable panels/hardware and collision. |
| `gameplay_cleanup/surfboard/CoastalTeal_Patterned_Surfboard.tscn` | `(-5.84, 1.22, -1.85)`, Y `90 deg` | Non-colliding personal-history/coastal cue outside all paths. |
| `gameplay_cleanup/props/SideboardClueCluster.tscn` | `(2.54, 0.645, -4.34)` | Open clue journal, key tray, keys, and candle below the interactive clue board. |
| `gameplay_cleanup/props/CoastalCuttingBoard.tscn` | `(2.35, 0.985, 4.56)` | Clear kitchen-preparation prop on the back counter. |

The complete per-folder source notes are:

- `godot/coastal_teal_rebuild/gameplay_cleanup/door/SOURCE_AND_USAGE.md`
- `godot/coastal_teal_rebuild/gameplay_cleanup/surfboard/SOURCE_LICENSE.md`
- `godot/coastal_teal_rebuild/gameplay_cleanup/props/SOURCE_AUDIT.md`

The same finished scenes and notes are mirrored under
`assets/coastal_teal_rebuild/gameplay_cleanup/`.

## Audit scope

The audit searched all 34,513 files under `assets/third_party`, including hidden
folders such as `.new 20260719`, with the requested filename families:

`poster`, `posters`, `print`, `prints`, `art`, `wall_art`, `frame`, `framed`,
`book`, `books`, `bookshelf`, `magazine`, `journal`, `comic`, `decor`,
`decoration`, `prop`, `clutter`, `collectible`, `plant`, `vase`, `candle`,
`photo`, `picture`, `figurine`, `controller`, `headphones`, `mug`, `bottle`,
`snack`, `keyboard`, and `speaker`.

The extension-filtered basename pass produced 433 direct candidate hits.
Unclear filenames were checked through previews, package structure, geometry
bounds, texture dependencies, and local license/readme files. The table below
summarizes the candidate families instead of listing hundreds of duplicate
Unity metadata and texture files.

## Found and selected assets

| Category | Exact third-party source | License evidence | Selection |
|---|---|---|---|
| Ocean poster | `assets/third_party/fonts, icons, and buttons/audacious-assets-glassmorphism-project-files/GlassmorphimAllFiles/Assets/Images/Backgrounds/Unsplash/jeremy-bishop-G9i_plbfDgk-unsplash.jpg` | Enclosing Audacious license permits commercial use and modification but prohibits standalone redistribution; photographer credit retained as Jeremy Bishop. | Used as the lounge hero's 4:3 ocean-night print. |
| Music poster | `assets/third_party/furniture and fixtures/.new 20260719/Low-Poly Home Set 340 Models VNB/VNB - Home Set/Textures/Poster 1.png` | Local `ReadMe.txt` permits commercial/non-commercial project use and requires that models not be resold as a pack; credit retained as VNB-Leo. | Used as a square workstation print. |
| Entry poster | `assets/third_party/home accents/Pride 2026/Pride 2026/Posters/Brutalist 02.jpg` | Local `Licence.txt`: CC0, by Grimnir. | Used as the vertical entry print. |
| Books | Five low-detail GLBs and `Models/Texture/Collection.jpg` from `assets/third_party/home accents/Occult Esoteric Book Cover Asset Pack/Occult Esoteric Book Cover Asset Pack/` | Local `Licence.txt`: CC0, by Grimnir. | Used to author a ten-book vertical row, a five-book stack, and one desk book. |
| Fruit bowl | `assets/third_party/home accents/KloWorks_Healthy&Junk_Food_Pack/KloWorks_Healthy&Junk_Food_Kit/Gltf/Healthy_Food/Fruits_Salad.glb` | Local `License.txt`: CC0, by Wahid Dawod / KloWorks. | Used on the kitchen island. |
| Water bottle | `assets/third_party/home accents/KloWorks_Healthy&Junk_Food_Pack/KloWorks_Healthy&Junk_Food_Kit/Gltf/Healthy_Food/Bottle_Water_b.glb` | Local `License.txt`: CC0. | Used in the back-counter preparation cluster. |
| Snack packet | `assets/third_party/home accents/KloWorks_Healthy&Junk_Food_Pack/KloWorks_Healthy&Junk_Food_Kit/Gltf/Junk_Food/Potato_Chips_Pack.glb` | Local `License.txt`: CC0. | Used on the kitchen island. |
| Camera | `assets/third_party/details/camera_01_free_cc0_glb_v1/camera_01_cc0_clip_ready_v1.glb` | Local `README_CC0_SOURCE.md`: Poly Haven Camera 01, Rajil Jose Macatangay, CC0. | Replaced the primitive gameplay-camera body while preserving the interaction node and tripod. |
| Coffee cup | `assets/third_party/furniture and fixtures/.new 20260719/living_room_game_assets_extracted/3d_objects/cup_of_coffee.obj` and `.mtl` | Enclosing `licence.txt`: CC0. | Reused on the streamer desk, kitchen counter, and coffee table. |

### Exact selected book sources

- `_L__Reinhold_Bischoffs_-_Art_of_Cartomancy.glb`
- `_L__Agathe_Leblanc_-_Art_of_Modern_Conjuring.glb`
- `_L__Lysiane_Favreau_-_Esotericism_and_the_Academy.glb`
- `_L__Cerise_Deniaud_-_Art_of_Fortune_Telling.glb`
- `_L__Brooke_Langford_-_Occult_Knowledge_Systems_in_Early_Modern.glb`

All five are from the Occult / Esoteric pack's `Models/Size 01` or
`Models/Size 02` folders and use its shared CC0 collection atlas.

## Imported and rebuilt assets

Only selected, documented assets were copied into the rebuild. Runtime-ready
copies live under `godot/coastal_teal_rebuild/Decor/` and are mirrored under
`assets/coastal_teal_rebuild/Decor/`. Raw purchased Unity packages were not
copied into this decor folder.

### Textures

- `Decor/Textures/poster_ocean_night.jpg`
- `Decor/Textures/poster_music_vnb.png`
- `Decor/Textures/poster_pride_brutalist.jpg`
- `Decor/Texture/Collection.jpg`

### Source models

- `Decor/SourceModels/book_cartomancy.glb`
- `Decor/SourceModels/book_conjuring.glb`
- `Decor/SourceModels/book_esotericism.glb`
- `Decor/SourceModels/book_fortune_telling.glb`
- `Decor/SourceModels/book_occult_knowledge.glb`
- `Decor/SourceModels/fruits_salad.glb`
- `Decor/SourceModels/bottle_water_b.glb`
- `Decor/SourceModels/potato_chips_pack.glb`
- `Decor/SourceModels/camera_cc0.glb`
- `Decor/SourceModels/cup_of_coffee.obj`
- `Decor/SourceModels/cup_of_coffee.mtl`

### Reusable Godot scenes

- `Decor/Scenes/FramedPoster_OceanNight.tscn`
- `Decor/Scenes/FramedPoster_Music.tscn`
- `Decor/Scenes/FramedPoster_Pride.tscn`
- `Decor/Scenes/UnframedPoster_Music.tscn`
- `Decor/Scenes/BookStack_5.tscn`
- `Decor/Scenes/VerticalBookRow_10.tscn`
- `Decor/Scenes/SmallDeskDecor.tscn`
- `Decor/Scenes/ShelfDecorCluster.tscn`
- `Decor/Scenes/KitchenIslandSnackCluster.tscn`
- `Decor/Scenes/KitchenPrepCluster.tscn`
- `Decor/Scenes/CoffeeTableClutterCluster.tscn`

Poster geometry preserves each source aspect ratio:

| Poster | Visible print size | Frame | Surface separation |
|---|---:|---|---:|
| Ocean night | `1.08 x 0.81 m` (4:3) | Walnut, `1.18 x 0.91 m` | Print is `0.006 m` forward of the frame surface. |
| Music | `0.32 x 0.32 m` (1:1) | Blackened metal, `0.38 x 0.38 m` | Print is `0.004 m` forward. |
| Pride Brutalist 02 | `0.48 x 0.611 m` (0.7857:1) | Blackened metal, `0.56 x 0.691 m` | Print is `0.005 m` forward. |

These offsets prevent z-fighting without visibly floating the image.

## Exact scene placement

Coordinates are global positions in `godot/main.tscn` as authored by
`godot/scripts/main.gd`.

| Asset or cluster | Position | Rotation / scale | Placement rationale |
|---|---:|---:|---|
| Workstation music poster | `(-5.84, 2.40, 4.02)` | Y `90 deg`, scale `1.05` | Personalizes the west-wall streamer angle without competing with the monitors. |
| Ocean-night hero poster | `(-2.85, 2.08, -4.84)` | Y `0 deg`, scale `1.22` | Adds coastal depth beside, not behind, the signature LIVE landmark. |
| Pride entry poster | `(5.84, 1.90, -3.52)` | Y `-90 deg`, scale `1.20` | Gives the door/entry angle a personal history focal point. |
| Ten-book shelf row and plant | `(-5.43, 1.34, 0.38)` | Y `-90 deg` | A dense shelf cluster with varied covers and one higher organic form. |
| Desk book and used cup | `(-4.82, 0.79, 3.42)` | Y `0 deg` | Routine clutter grouped at the desk edge, clear of the keyboard work area. |
| CC0 creator camera | `(-2.18, 1.43, 2.62)` | Y `180 deg` | Mounted on the existing tripod and still targeted by `CAMERA FRAMING`. |
| Fruit bowl and snack packet | `(2.72, 0.98, 2.38)` | Cluster origin | Uses the island as foreground storytelling while leaving its right half open. |
| Bottle and mug prep cluster | `(2.82, 0.99, 4.27)` | Cluster origin | Groups hydration and coffee beside the sink/cutting area. |
| Cutting board | `(2.18, 1.18, 4.58)` | Vertical lean | Procedurally rebuilt in driftwood taupe to avoid importing an unrelated medieval prop. |
| Dish towel | `(3.05, 0.53, 3.95)` | Cabinet-front hang | Adds mundane connective clutter without consuming counter space. |
| Five-book stack and used cup | `(0.05, 0.40, -0.05)` | Cluster origin | Grounds the coffee table's left side while keeping roughly half the top clear. |

## Visible object accounting

- Framed or mounted posters: **3**
- Visible books: **16** (10 shelf, 5 coffee table, 1 desk)
- Streamer workstation props: **8** (dual monitors, keyboard, headset, webcam,
  microphone, book, and cup), plus the off-desk camera and ring light
- Kitchen hero props: **6** (fruit bowl, snack packet, water bottle, mug,
  cutting board, dish towel), supported by a kettle, three pantry jars, and a herb
- Lounge prop types: **4** (five-book stack, used cup, remote, candle), or
  **8 physical objects** when individual books are counted
- Personal/hobby objects: camera, surfboard, gramophone, creator award,
  ocean photograph, music print, Pride print, and framed award disc

Objects are grouped by routine and zone. No prop was placed in the central
walking lane.

## Rejected assets

| Rejected family | Representative source | Reason not used |
|---|---|---|
| Vintage Posters | `assets/third_party/home accents/Vintage Posters/Vintage Posters/*.png`, including `Wave.png`, `Music Everywhere.png`, and `Close Your Eyes.png` | Strong graphic candidates, but no trustworthy local reuse license was found. They remain source references only. |
| Fenixapple Retro American Posters vol2 | `assets/third_party/home accents/Fenixapple Retro American Posters vol2/.../poster 1.png` and related files | Licensing was not clear enough for a distributable rebuild, and the retro-Americana palette weakened the dark coastal hierarchy. |
| Hashy wall art archive | `assets/third_party/home accents/Hashy_M_M_Wall_Art.zip` | Archive contents/rights were not clear enough, and branded/trademark-like wall art was unnecessary after three safer prints were selected. |
| Japanese One Room Apartment posters | `assets/third_party/furniture and fixtures/Japanese One Room Apartment - FBX/textures/poster1.png` through `poster3.png` | Tied to a full apartment package and weaker at the intended camera size; did not improve on the selected licensed prints. |
| Modular Underground Metro posters and magazines | `assets/third_party/details/ModularUndergroundMetro/Objects/Decals/Posters_*.fbx` and `Magazine_*.fbx` | Transit/grunge art direction and FBX dependency overhead were inappropriate for the aspirational home. |
| DS Furniture Pack books/frames | `assets/third_party/furniture and fixtures/DSFurniturePack01/DS Furniture Pack 01/...` | Redundant Unity-prefab family with no better visual result than the lighter CC0 book and custom-frame solution. |
| HDRP coffee-table books | `assets/third_party/furniture and fixtures/.new 20260719/HDRP Furniture Pack/HDRPFurniturePack/Coffee_Table_Books/` | Purchased/source-package geometry was intentionally kept out of the decor runtime; CC0 books met the need with lower overhead. |
| Kitchen Foods cereal boxes | `assets/third_party/details/Kitchen-Foods-ANIO-PeachyTea/Kitchen-Foods-ANIO-PeachyTea/Cereal_*.fbx` | License confidence and conversion overhead were weaker than the verified CC0 fruit/snack set. |
| Beach resort towel | `assets/third_party/furniture and fixtures/.new 20260719/Beach - resort/Beach - resort/Models/Towel.fbx` | Redundant with the existing strong couch throw and too literal a beach cue. |
| Medieval cutting board | `assets/third_party/furniture and fixtures/.new 20260719/Free Medieval Kitchen Props - Starter Kit/UpDraftArt/Kitchen Props Sampler/Models/UD_SFK_Cutting_Board.fbx` | Period styling conflicted with the modern loft; a lightweight driftwood board was rebuilt instead. |
| PSX plants | `assets/third_party/home accents/psx-plants_v1.0/.../*.glb` | Pixel/PSX foliage language conflicted with the selected Coastal Teal greenery, and extra plants did not improve the approved compositions. |
| Low-poly headphones | `assets/third_party/home accents/Headphones low poly/Headphones low poly.glb` | Redundant with the already normalized teal/black workstation headset; no evidence supported replacing the stronger selected prop. |
| Controller/headphone icon collections | Multiple PNG/SVG/PSD icon families under `assets/third_party/fonts, icons, and buttons/` | These are UI graphics, not credible physical apartment props. |

## Distribution note

The newly imported decor is documented in
`godot/coastal_teal_rebuild/Decor/SOURCE_MANIFEST.md`. The existing selected
retro microphone is outside this decor import but traces to
`assets/third_party/details/3D Throwables - brynleabuilds/info.txt`, which is
CC BY-NC-SA 4.0 with a non-commercial restriction. It is acceptable for the
current internal prototype/demo context, but it must be relicensed or replaced
before a commercial public build.

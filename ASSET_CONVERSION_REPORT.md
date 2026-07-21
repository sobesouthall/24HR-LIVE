# Asset Conversion Report

Date: 2026-07-18

Status: **Partially converted and imported; not declared complete.** Godot successfully scanned and imported the selected FBX, texture, and native StandardMaterial3D files, but the bundled Godot 4.7 executable crashes with signal 11 when running both the new test scene and the project's pre-existing `main.tscn` in headless mode. The test scene therefore has not yet been visually confirmed in a running viewport.

## Safety and source preservation

- No original Unity package, Unity scene, prefab, material, shader, script, controller, model, texture, readme, or license file was modified or deleted.
- Every `.unitypackage` has a sibling backup named `*.source_copy.unitypackage`.
- Portable files extracted from each Unity package are in a sibling `* - Godot Portable` directory.
- The already-extracted DS Furniture and Victorian Study packs have `Godot Portable` directories containing copies of their FBX/model and texture folders.
- Unity lightmaps and shadowmask/directional bake files were intentionally not extracted as portable assets because they belong to Unity lighting setups.

## Inventory summary

The broad scan found 769 FBX, 195 GLB, 25 GLTF, 114 OBJ, 24,078 PNG, 1,883 JPG/JPEG, 2,027 WAV, and 524 OGG files already present under `assets/third_party`. These formats are portable to Godot. It also found 72 Blender files, 7 Unity packages, 14 extracted prefabs, 2 extracted Unity scenes, 42 extracted Unity materials, and 135 Unity `.meta` files. Blender sources were not converted when a portable export was unavailable because Blender is not installed in this workspace.

## Converted/extracted Unity packs

### Trash and Debris

- Source: `assets/third_party/details/Trash and Debris/Trash and Debris/TrashDebrisUnityPackage.unitypackage`
- Portable output: adjacent `TrashDebrisUnityPackage - Godot Portable` directory (1 FBX and 18 PNG textures).
- Godot import: copied into `godot/assets/converted/trash_debris`.
- Ready scene: `godot/props/trash_debris.tscn` with simple box collision.
- Ignored: 91 Unity prefabs and 17 Unity materials.
- Manual work: the FBX references a missing `Flat Cans.psd`; the PNG texture is present, but that material slot may need reassignment. Texture directory case was corrected only in the portable/Godot copies.
- License/readme: no license or readme was embedded in the Unity package; verify the original store/download license before shipping.

### Tunic dappled lighting project

- Source: `assets/third_party/textures and lighting/Tunic dappled lighting project - for Unity 2021.3.unitypackage`
- Portable output: adjacent `Tunic dappled lighting project - for Unity 2021.3 - Godot Portable` directory (1 grass FBX, 5 JPG textures, and `Textures/Links.txt`).
- Ignored: 13 Unity materials, 4 Unity scenes, 2 C# scripts, and 1 Unity shader. These implement the Unity-only lighting effect and cannot be reused directly.
- Manual work: recreate the dappled-light effect with a Godot shader/projector/decal if desired.
- Attribution/reference: portable `Textures/Links.txt`.

### Custom SmartPhone

- Source: `assets/third_party/details/Phone/CustomSmartPhone.unitypackage`
- Portable output: adjacent `CustomSmartPhone - Godot Portable` directory (1 FBX and 4 PNG textures: diffuse, normal, AO, smoothness).
- Godot import: copied into `godot/assets/converted/smartphone`.
- Ready scene: `godot/props/smartphone.tscn` with simple box collision.
- Ignored: Unity prefab, scene, and material.
- Manual work: confirm the smoothness map channel/inversion when rebuilding a Godot StandardMaterial3D.
- License/readme: none embedded; verify the original download license.

### Modular Underground Metro

- Source: `assets/third_party/details/ModularUndergroundMetro/UndergroundMetro.unitypackage`
- Portable output: adjacent `UndergroundMetro - Godot Portable` directory (113 FBX and 18 PNG textures).
- Ignored: 5 Unity materials and 1 Unity shader.
- Apartment suitability: individual props such as chairs, cameras, lights, signs, magazines, tape, and handrails may be useful; the metro architecture is not currently staged as apartment content.
- Manual work: rebuild materials and assemble modules in Godot. No prop scenes were generated in this pass because the package contains many modular parts requiring intentional selection and scale review.
- License/readme: none embedded; verify the original download license.

### Free PSX Jewel Case

- Source: `assets/third_party/home accents/Free_PSX_Case_Template/Unity Package/Free_PSX_Jewel_Case.unitypackage`
- Portable output: adjacent `Free_PSX_Jewel_Case - Godot Portable` directory (2 OBJ and 9 PNG textures).
- Ignored: 2 Unity prefabs and 9 Unity materials.
- Apartment suitability: game/CD jewel cases are suitable desk and shelf props.
- License/readme: `assets/third_party/home accents/Free_PSX_Case_Template/Readme.txt` was preserved in its original location.
- Manual work: import the desired PAL/NTSC case into Godot and rebuild transparent plastic/disc materials.

### MOTEL

- Source: `assets/third_party/furniture and fixtures/MOTEL.unitypackage`
- Portable output: adjacent `MOTEL - Godot Portable` directory (1 FBX plus 85 non-lightmap PNG/JPG textures).
- Ignored: 91 Unity materials, the prefab, Unity scene, and all baked Unity lightmaps/shadowmasks.
- Manual work: the single combined FBX needs mesh/material inspection and likely separation before useful apartment prop scenes can be made.
- License/readme: none embedded; verify the original download license.

### Japanese One Room Apartment v1.1

- Source: `assets/third_party/furniture and fixtures/Japanese One Room Apartment v1.1.unitypackage`
- Portable output: adjacent `Japanese One Room Apartment v1.1 - Godot Portable` directory (19 FBX, 47 PNG/JPG textures, and readme).
- Ignored: 18 Unity prefabs, 61 Unity materials, and 4 Unity scenes.
- Apartment suitability: seating, electronics, cabinets, fridge, dishes, media, lights, curtains, posters, appliances, and kitchen/bath products.
- License/readme: portable `Japanese One Room Apartment/readme.txt`; related exported copies/readmes also exist in `Japanese One Room Apartment - FBX` and `Japanese Apartment Props and Furniture - FBX`.
- Manual work: inspect whether the existing FBX-specific version already provides cleaner exports before duplicating these models in the Godot project; rebuild atlas materials.

### DS Furniture Pack 01

- Source: `assets/third_party/furniture and fixtures/DSFurniturePack01/DS Furniture Pack 01`.
- Portable output: sibling `Godot Portable` copy containing 10 FBX models and their PNG textures.
- Godot import: selected pack copied into `godot/assets/converted/ds_furniture`.
- Ready scenes: `chair.tscn`, `coffee_table.tscn`, `tv.tscn`, and `bookshelf.tscn`, each with simple box collision.
- Ignored: 14 prefabs, sample Unity scene, 25 Unity materials, and Unity `.meta` files.
- Manual work: verify imported material assignments and physical scale in the interactive editor. The Unity prefabs were not used to reconstruct stacked books or composite objects.
- License/readme: none found in the pack directory; verify the original download/store license.

### Victorian Study

- Source: `assets/third_party/furniture and fixtures/Victorian Study/Victorian Study`.
- Portable output: sibling `Godot Portable` copy containing 17 FBX models and 86 texture files.
- Ignored: Unity sample scene and 17 Unity materials.
- License/readme: original `READ ME.txt` preserved. It requests credit to **FoxDev** on commercial projects.
- Apartment suitability: soft chair, table, mirror, vase, books, ladder, chandelier, viola, and fireplace pieces.
- Manual work: create individual Godot scenes after scale/material review; several texture sets contain albedo, normal, metallic, AO, and height maps that need StandardMaterial3D setup.

## Godot deliverables

- Reusable scenes: `godot/props/chair.tscn`, `coffee_table.tscn`, `tv.tscn`, `bookshelf.tscn`, `smartphone.tscn`, and `trash_debris.tscn`.
- Test scene: `godot/asset_conversion_test.tscn` with floor, environment, camera, light, and all six prop scenes.
- Godot imported all selected FBX and PNG files successfully through the editor import pass.
- Native material library: `godot/materials/converted`, containing StandardMaterial3D resources for every model/texture material copied into the Godot conversion subset.
- FBX material slots are mapped to external `.tres` resources through Godot import settings; Unity `.mat` files are not used.
- The smartphone uses diffuse, AO, normal, and roughness maps. Its source smoothness map was preserved, then inverted pixel-for-pixel into `roughness.png`. Its normal texture is explicitly imported as a normal map with mipmaps.
- DS Furniture includes texture-backed wood/upholstery/book/frame materials plus physically tuned chrome, plastic, bulb, and screen materials.
- Trash/Debris includes separate materials for all 18 supplied texture sets, including transparent glass, bags, and litter/decal surfaces.

## Not converted

- Unity prefabs, scenes, materials, shaders, C# scripts, animation controllers, metadata, and baked lighting were preserved but ignored.
- `.blend` files without an existing FBX/GLB/GLTF/OBJ export were left untouched for manual Blender export.
- Existing GLB/GLTF/FBX/OBJ and media elsewhere in `third_party` were not duplicated merely because they are already Godot-portable.
- No Roblox `.rbxm` or `.rbxmx`, Unreal `.uasset` or `.umap`, Unity animation-controller, or Unity animation files were found by the targeted scan.

## Recommended next steps

1. Open `godot/asset_conversion_test.tscn` in the interactive Godot editor and visually check scale, orientation, materials, and collision.
2. Investigate the bundled Godot 4.7 runtime crash. It also occurs with the pre-existing `main.tscn`, so it is not sufficient evidence of a converted-asset failure.
3. Visually tune the rebuilt StandardMaterial3D roughness, metallic, emission, transparency, and UV appearance in the interactive editor.
4. Fix or replace the missing Trash and Debris `Flat Cans.psd` FBX reference. A native material using the supplied `Flat Cans.png` has been created and assigned, but the FBX importer still reports the missing embedded source path while parsing.
5. Confirm licenses for every pack that shipped without an embedded license/readme before using it in a distributable build.
6. Only after the interactive test scene opens and the assets are visibly correct should this conversion be marked complete.

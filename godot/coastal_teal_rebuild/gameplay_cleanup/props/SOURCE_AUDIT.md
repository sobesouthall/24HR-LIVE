# Gameplay Cleanup Prop Source Audit

These assets are original, low-poly Godot rebuilds. The audited Unity package files informed only broad silhouette, real-world proportion, and semantic-purpose decisions. No Unity FBX, material, texture, or extracted mesh data is copied into this folder.

## Accepted as design references

| Audited candidate | Decision | Rebuilt scene | Reason |
|---|---|---|---|
| `Stylized Low Poly Coffee Shop Props Pack Free/.../Tray_Small.fbx` | Rebuilt procedurally | `KeyTray.tscn` | Clear entry/drop-zone silhouette; restrained size works on the sideboard. |
| `FREE Doors with Keys Ready to open/.../KeyRing.fbx` | Rebuilt procedurally | `KeyTray.tscn` | Keys provide a legible entry ritual and can support clue gameplay. |
| `QA Books/.../BookOpen_01.fbx` | Rebuilt procedurally | `OpenClueBook.tscn` | Open pages, a bookmark, and a seafoam note communicate an active investigation better than a closed decorative book. |
| `Free Medieval Kitchen Props - Starter Kit/.../UD_SFK_Cutting_Board.fbx` | Rebuilt procedurally | `CoastalCuttingBoard.tscn` | The simple preparation-board silhouette supports kitchen realism without medieval styling. |

## Rejected for direct import

- All four raw FBX files: rejected for runtime distribution because license provenance and purchaser entitlement should remain attached to the private `third_party` source package.
- Unity materials and textures associated with the candidates: rejected because they do not match the Coastal Teal palette consistently and would expose source-package data.
- `Survival Props Pack 10/.../keyring.fbx`: rejected because its survival/utility styling reads too tactical for the apartment entry cluster.
- `GanzSe .../FCP_WoodcuttingAxe_Type1_Color1.fbx`: rejected as a false-positive filename match; it is an axe, not kitchen or sideboard decor.

## Finished Godot assets

- `KeyTray.tscn` — 0.34 W × 0.07 H × 0.22 D m; ocean-teal tray, midnight inset, two readable keys and ring.
- `OpenClueBook.tscn` — 0.42 W × 0.05 H × 0.32 D m; warm-cream pages, midnight cover, red bookmark, seafoam clue note.
- `CoastalCuttingBoard.tscn` — 0.48 W × 0.035 H × 0.26 D m; warm wood with visible grain, preparation marks, handle, and hanging hole.
- `SideboardClueCluster.tscn` — 1.02 W × 0.10 H × 0.42 D m; authored book/key/candle grouping with negative space preserved.

All roots sit at the supporting surface (`y = 0`) and use center-friendly pivots. The scenes contain no collisions so they cannot obstruct navigation when used as static surface dressing.

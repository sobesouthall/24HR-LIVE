# Coastal Teal Front Door Kit

## Deliverable

- Reusable Godot scene: `CoastalTeal_FrontDoor_1m_Right.tscn`
- Root origin: floor level at the horizontal center of the closed door.
- Overall frame bounds: **1.25 m wide × 2.52 m high × 0.18 m deep**.
- Overall closed assembly including the interior handle: approximately **1.25 m wide × 2.52 m high × 0.237 m deep**.
- Door leaf: **1.05 m wide × 2.40 m high × 0.055 m deep**.
- Interior-facing detail is on local **+Z**.
- Left-side hinge pivot is preserved as `DoorLeafPivot`; leave its Y rotation at `0` for the closed state.
- `InteractionAnchor` sits near the handle for a gameplay proxy.

## Source audit and licensing boundary

The proportions and component breakdown were informed by the locally audited PolyKebap **FREE Doors with Keys Ready to open** Unity Asset Store package, especially `Door_1m_Right.fbx`, `Frame_1m.fbx`, `Door_Handle.fbx`, `Door_Lock_Long.fbx`, and `Hinge.fbx`.

The portable source manifest does not provide a standalone open-content license. Those purchased/downloaded source files remain in `assets/third_party/unity_asset_store/` under the user's Unity Asset Store entitlement.

To keep this reusable Godot deliverable distribution-safe, the scene is an **original procedural reconstruction using Godot primitive meshes and newly authored materials**. It embeds **none** of the Unity FBX geometry or PNG textures.

## Placement guidance

- Place the root at the finished-floor level and center of the doorway.
- Keep at least **1.05 m** of readable approach space in front of the closed leaf.
- If door animation is added later, validate the swing against furniture and the player capsule before enabling it. The leaf collision is parented to the hinge pivot.
- The palette deliberately avoids emission: midnight/ocean teal carries the door identity, while warm metal makes the handle readable under moody apartment lighting.

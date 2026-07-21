# Coastal Teal Lounge Anchor — Variant A

## Intent

Variant A preserves the selected P3D-based Coastal Teal couch exactly as styled,
including its individual cushions and draped throw. The source couch is instanced,
not duplicated, and receives a restrained wrapper transform to make it read as the
hero lounge anchor.

## Source

- Styled base scene: `res://coastal_teal_rebuild/Couch/Variants/CoastalTeal_Couch_B_Ocean_Lounge.tscn`
- Geometry already referenced by that scene: `res://coastal_teal_rebuild/_source_geometry/couch_p3d_modular_v3.glb`
- No source geometry or raw texture was duplicated for this variant.
- Basis: the current selected P3D modular sofa with its existing Ocean Teal,
  Warm Cream, Soft Aqua, and blackened-metal material routing.

## Measured dimensions

All values are in meters and were measured from the instantiated Godot scene,
including every visible mesh.

| Measurement | Width X | Height Y | Depth Z |
|---|---:|---:|---:|
| Base visual AABB | 2.800076 | 0.735543 | 0.795500 |
| Base collision AABB | 2.800100 | 0.735500 | 0.795500 |
| Wrapper scale | 1.120000 | 1.040000 | 1.120000 |
| Variant A visual AABB | 3.136085 | 0.764965 | 0.890960 |
| Variant A collision AABB | 3.136112 | 0.764920 | 0.890960 |

Variant A local visual bounds are approximately:

- minimum: `(-1.568000, 0.000009, -0.445500)`
- maximum: `(1.568085, 0.764974, 0.445460)`
- footprint: `3.1361 × 0.8910 m`

The root pivot remains at footprint center and floor contact. The sofa front faces
local `+Z`; local `-Z` is the wall/back side.

## Recommended apartment placement

- Root origin: `Vector3(0.0, 0.0, -1.62)`
- Root rotation: `Vector3.ZERO`
- Maintain at least `0.90 m` unobstructed clearance from the front edge before
  the coffee-table collision begins.
- Keep the coffee table on the couch centerline. The included
  `CoffeeTableCenterline` marker is `1.50 m` in front of the couch root and is a
  composition guide, not a hard placement requirement.
- Recommended armchair scale: `0.90` uniform. Move it slightly left/back to
  approximately `Vector3(-2.62, 0.0, -2.52)` so its tall silhouette complements
  the sofa instead of competing with it.
- Recommended side-table origin: approximately
  `Vector3(-2.60, 0.0, -1.22)`.
- Recommended floor-lamp origin: approximately
  `Vector3(-3.02, 0.0, -1.62)`.
- The current rug, already scaled to roughly `3.776 × 2.174 m`, remains adequate;
  align its X center with the sofa rather than enlarging it.

These recommendations preserve the existing east-side circulation and leave the
main approach around the coffee table readable.

## Interaction proxy

- Proxy size: `Vector3(3.1361, 0.7649, 0.8910)`
- Proxy center relative to the couch root: `Vector3(0.0, 0.38246, 0.0)`
- Suggested ray aim point: `Vector3(0.0, 0.48, 0.54)`; this marker is included in
  the scene just in front of the upholstery.

The scaled child includes the base couch's matching static collision. A gameplay
interaction `Area3D` should use the proxy dimensions above rather than adding a
second physics-blocking body.

## Design rationale

- `+12%` width establishes the couch as the widest and most important lounge
  silhouette.
- `+12%` depth gives the seat more believable comfort and visual weight.
- `+4%` height preserves the selected low lounge profile and avoids making the
  back cushions feel inflated.
- Scaling the complete styled hierarchy keeps cushion spacing, throw placement,
  piping, and material assignments coherent.

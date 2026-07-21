# Coastal Teal outlined LIVE sign

## Result

The primary `LIVE` word is generated from native Godot geometry. It does not use a font, filled `Label3D`, SVG, or raster image. Four hand-authored condensed italic glyph contours are closed tube paths. Shared `MultiMesh` cylinder segments and spherical joins make the outline continuous while keeping the sign to six geometry draw layers (three segment/joint pairs).

The tube stack is:

1. 74 mm translucent cyan optical halo;
2. 47 mm saturated cyan outer jacket;
3. 22 mm warm-white inner core.

This preserves the requested hollow silhouette and a consistent stroke at medium and far gameplay distances. Every upright source contour receives the same `tan(12°)` affine shear, so L, I, V, and E each measure exactly 12 degrees. The subtitle uses an upright, horizontally condensed `Label3D` because the subtitle was requested as clean narrow type rather than outlined tube geometry. Its text is exactly `FOCUS. CREATE. CONNECT.`, and both subtitle layers now use a soft warm-white treatment rather than cyan.

## Files

- `CoastalTeal_LIVE_Outlined.tscn`: visual-only reusable sign.
- `CoastalTeal_LIVE_InRoom.tscn`: clean wall-mounted sign and interaction volume. The visible cross-letter rail was removed during the precision composition pass.
- `review/CoastalTeal_LIVE_DayReview.tscn`: front-facing emission-disabled silhouette test.
- `review/CoastalTeal_LIVE_NightReview.tscn`: front-facing illuminated and wall-bounce test.

Rendered review outputs are in `res://polish/lounge_anchor/screenshots/live_sign/`. The comparison sheet is ordered left-to-right as supplied reference, daytime/unlit geometry, and nighttime/illuminated geometry.

## Dimensions and placement

- Unscaled visual envelope: approximately `3.00 m W × 1.46 m H × 0.18 m D`.
- The apartment computes X from the inner-edge midpoint of `OceanNightHeroPoster` and the `ClueBoardFrame*` assembly. The measured midpoint is `-0.30510 m`.
- The apartment computes Y from the lower edge of `CoveFasciaNorth`, preserving `0.13008 m` of measured beam clearance. The nominal root position is `Vector3(-0.3051, 1.81, -4.70)` at `Vector3(0.82, 0.82, 0.82)` scale.
- Measured LIVE-to-frame spacing is equal: `1.00510 m` on both sides of the main tube geometry.
- Review camera: position `Vector3(0, 0.18, 4.35)`, rotation `Vector3.ZERO`, FOV `40°`.

The installed width stops before the clue-board frame and leaves the entry-door silhouette untouched. If the parent scene already supplies its own interaction proxy, use the visual-only scene to avoid duplicate collision bodies.

## Source note

The supplied front-facing reference was used only as visual direction for outline weight, forward slant, white/cyan hierarchy, and centered subtitle placement. No pixels, font outlines, or proprietary geometry were copied into this asset.

# LIVE Sign Precision Pass

## Result

The existing outlined LIVE sign was refined and repositioned without rebuilding
the lounge. The apartment now derives the sign placement from the actual wall
anchors and beam instead of centering it by wall width.

## Measured alignment

- Left anchor: `OceanNightHeroPoster`, inner edge `X = -2.13020 m`
- Right anchor: `ClueBoardFrame*`, inner edge `X = 1.52000 m`
- Computed midpoint: `X = -0.30510 m`
- Measured main-tube center: `X = -0.30510 m`
- LIVE-to-left-frame gap: `1.00510 m`
- LIVE-to-right-frame gap: `1.00510 m`
- Beam lower edge: `Y = 2.76000 m`
- Main-tube upper edge: `Y = 2.62992 m`
- Beam clearance: `0.13008 m`

## Typography

- L slant: `12.000°`
- I slant: `12.000°`
- V slant: `12.000°`
- E slant: `12.000°`
- Subtitle: one upright line, `FOCUS. CREATE. CONNECT.`
- Subtitle font size: `58`, increased from `52`
- Subtitle glow: soft warm white; no cyan subtitle layer remains

## Couch naming

The final runtime object, interaction prompt, raycast tooltip, and interaction
definition now use exactly `Ocean Teal Hero Couch`. Candidate metadata and saved
A/B asset paths remain internal implementation details.

## Wall cleanup

The ocean picture and clue board remain as the two intentional composition
anchors. The visible horizontal mounting rail that crossed behind the hollow
letters was removed. The structural beam remains fully visible.

## Evidence

- Front alignment: `res://polish/lounge_anchor/screenshots/live_sign_precision/front_alignment.png`
- In-room wide: `res://polish/lounge_anchor/screenshots/live_sign_precision/in_room_wide.png`
- Lounge view: `res://polish/lounge_anchor/screenshots/live_sign_precision/lounge_view.png`
- Real first-person camera: `res://polish/lounge_anchor/screenshots/live_sign_precision/gameplay_camera.png`
- Four-view contact sheet: `res://polish/lounge_anchor/screenshots/live_sign_precision/precision_contact_sheet.png`
- Reference/day/night typography sheet: `res://polish/lounge_anchor/screenshots/live_sign/reference_day_night_comparison.png`

## Validation

- `LIVE_SIGN_PRECISION_ACCEPTANCE PASS`
- `LIVE_SIGN_VALIDATE PASS`
- Both precision geometry and couch naming are asserted by
  `res://tests/live_sign_precision_acceptance.gd`.

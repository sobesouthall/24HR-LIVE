# 24HR LIVE — Vertical Slice Design

## Pitch

A five-to-ten-minute first-person streamer survival run. Walk around a cherry-luxe studio, turn the room into content, answer volatile chat decisions, and keep six competing stream metrics alive until the challenge clock reaches dawn.

## Player verbs

- Move, look, sprint, and inspect the apartment.
- Interact with ten room hotspots; every hotspot changes the broadcast state.
- Accept or reject timed event-card choices.
- Complete two short skill interactions: cooking timing and door-chaos response.
- Build a clip combo by chaining varied content actions.

## System loop

The simulation ticks continuously. Stamina and stream quality decay, controversy cools slowly, and hype pulls viewer growth up or down. Repeating an object has diminishing returns, while switching zones and maintaining good lighting/framing grants a room-quality multiplier. Random chat and event cards react to current stats and the last action.

One prototype minute represents roughly one in-world hour. A run lasts six minutes. Reach dawn with a healthy audience to win. Hype collapse, controversy overload, stamina collapse, or severe connection loss ends the broadcast early.

## Apartment zones

1. Stream corner — computer, camera/ring light, gaming chair.
2. Kitchen — stove, snack plate, sink.
3. Lounge — couch, cherry neon, karaoke mic.
4. Vanity — mirror and phone.
5. Entry — front door and neighbor/landlord pressure.

The room is mechanically relevant: good lights and camera setup slow viewer churn, mess lowers the room score, and relocating between zones refreshes audience interest.

## Art direction

Dark plum architecture with cream wall panels, pink/lavender practical lights, cherry-red highlights, soft-gold trim, glassy broadcast UI, and grown-up editorial typography. Rendered entirely with canvas, CSS, and geometric shapes for a cohesive asset-light prototype.

## Vertical-slice boundaries

One compact apartment, one escalating six-minute run, ten hotspots, eight event types, two minigames, and four endings. No inventory, dialogue trees, persistent progression, or online services.

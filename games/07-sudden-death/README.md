# 07 — Sudden Death

Beyond the backlog: matches can't drag on forever anymore, and the
arsenal gets a showpiece.

## Concept
Everything from Full Arsenal (procedural terrain, teams, movement,
camera, CPU opponent) plus two anti-stalemate additions: a **rising
flood** that triggers sudden death, and a **cluster bomb** that
saturates an area with bomblets.

## Controls
Same as game 06. New weapon is in the SHOOT-mode weapon cycle
(Left/Right): **bazooka → grenade → cluster**.

## What's new vs 06
- **Rising water / sudden death**: after `sdturn` (10) turns the sea
  starts climbing ~5px each turn (capped near mid-screen). Any worm
  whose body is below the surface at the start of its team's action
  takes 25 drowning damage. A "flood incoming!" warning shows two
  turns before it starts, then "sudden death!" blinks while it rises.
- **Cluster bomb**: flies like the bazooka but on impact fires a
  central blast plus four bomblets that each seek the ground at a
  random horizontal offset, carving a wide field of craters — great
  for flushing dug-in worms or carving a path for the flood.
- **Multi-explosion engine**: explosions are now a list (`booms`)
  with `do_blast` as the reusable crater+damage+visual primitive, so
  one weapon can trigger several blasts in a turn.

## Implementation notes
- Water is drawn as an opaque flood with a wavy bright surface line,
  on top of worms (so submerged worms visually disappear).
- `detonate` dispatches impact behavior by projectile type, keeping
  the flight code shared between bazooka and cluster.

## Known limitations
- The CPU doesn't account for water when aiming and still only uses
  the bazooka.
- Worms perched above the water cap (~y72) can in principle survive
  indefinitely.

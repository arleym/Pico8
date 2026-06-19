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
  starts climbing ~5px each turn (capped near mid-screen). A blob
  **drowns the instant the water covers ~80% of its body** (checked
  every frame, not just on its turn) — the flood is **lavender** so it
  never reads as a dark-blue blob. "flood incoming!" warns two turns
  before, then "sudden death!" blinks while it rises.
- **Cluster bomb**: flies like the bazooka but on impact fires a
  central blast plus **three** ground-seeking bomblets at random
  offsets. It's deliberately **weaker than a direct shot now** (smaller
  craters, ~32/20 damage vs the bazooka's 50) — it scatters a field of
  hits rather than deleting whoever's nearby.
- **Multi-explosion engine**: explosions are a list (`booms`) with
  `do_blast(x,y,r,dmg)` as the reusable crater+damage+visual primitive.

## Tuning in this build
- **Wind only affects the bazooka.** Grenade and cluster fly straight
  (their own throw arc, no wind drift) — the aim preview matches.
- **Team-alternating turns.** Turn order strictly ping-pongs between
  teams (`curteam`), so a team with more survivors can no longer take
  several actions in a row.
- **Movement** budget is ~60% of before (`maxbudget=48`); **turning to
  face costs nothing** (so you can always pivot to shoot), and **up
  (+ a held direction) hops** you out of shallow holes.
- Knockback decays faster in the air, so a blob is less likely to keep
  sliding off the edge of the world several seconds after a hit.

## Implementation notes
- Water is drawn as a lavender flood (13) with a wavy bright surface
  line, on top of worms (so submerged worms visually disappear).
- `detonate` dispatches impact behavior by projectile type, keeping
  the flight code shared between bazooka and cluster.
- Terrain is generated thicker (surface clamped to y≤102) so blasts
  scoop **round craters** instead of punching see-through gaps.

## Known limitations
- The CPU doesn't account for water when aiming and still only uses
  the bazooka.
- Blobs perched above the water cap (~y72) can in principle survive
  indefinitely.

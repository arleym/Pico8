# 01 — Artillery Duel

The MVP: two blobs, one bazooka, hot-seat 2-player on a hilly,
fully destructible battlefield with wind.

## Concept
Hot-seat turn-based artillery. Aim, judge the wind, charge your
shot, and blow chunks out of the terrain (and your opponent) until
one blob is left standing.

## Controls
- **Up / Down** — raise / lower your aim
- **X (hold)** — charge power; **release** to fire
- **Z** — replay after a win

## How it works
- Terrain is stored in the spritesheet (color 12 = sky, everything
  else is solid). It's blitted to screen each frame with `memcpy`,
  so craters carved with `sset` persist.
- Projectile = velocity + gravity + per-turn wind, stepped one pixel
  at a time and collided against the terrain via `sget`.
- Impact carves a crater, then damages blobs by distance falloff
  (48 dmg point-blank, ~0 at radius 17) and applies knockback.
- Blobs fall under gravity when the ground is carved out from under
  them; a blob knocked off the bottom dies.

## What's new
First cart — establishes the engine everything else builds on.

## Known limitations
- Only one weapon (bazooka), one blob per side.
- No sound data shipped yet (sfx calls are silent no-ops).
- Aim is elevation-only; firing direction is fixed toward the
  opponent.

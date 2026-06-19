# 04 — Procedural Blobs

Every match is a different battlefield, and you can now see where
your shot is headed.

## Concept
Same 3v3 scrolling-camera duel as Teams, but the terrain is
generated procedurally with **midpoint displacement**, so no two
matches share a landscape. A live **aiming-arc preview** traces the
predicted flight path as you aim and charge.

## Controls
- **Left / Right** — switch weapon
- **Up / Down** — raise / lower aim
- **X (hold)** — charge power; **release** to fire
- **Z** — replay after a win

## What's new vs 03
- **Procedural terrain**: a 1-D heightmap built by recursive midpoint
  displacement (`mpd`), then lightly smoothed, gives rolling hills,
  valleys and overhang-free ridges that differ every match.
- **Aiming-arc preview**: `draw_arc` integrates the *actual*
  projectile physics — launch angle, current charge power, wind and
  gravity — and plots dotted points along the path. It's capped at 30
  frames so it guides your aim without fully solving the shot, and it
  updates live as you charge.

## Implementation notes
- The preview uses the same per-frame integration as the real
  projectile, so for the bazooka the dots land exactly where the
  rocket will travel. For the grenade it shows the pre-bounce throw
  arc (using the grenade's reduced wind factor).

## Known limitations
- Grenade preview ignores bounces (shows only the initial arc).
- Heightmap terrain has no caves/overhangs (single surface per
  column).

# 02 — Arsenal

Adds a second weapon and a clean weapon-select UI to the Artillery
Duel engine.

## Concept
Same hot-seat duel, now with a choice of ordnance. The bazooka is a
direct-impact rocket; the grenade is a bouncing lob with a fuse —
great for arcing over hills and flushing a blob out of a crater.

## Controls
- **Left / Right** — switch weapon (bazooka ↔ grenade)
- **Up / Down** — raise / lower aim
- **X (hold)** — charge power; **release** to fire
- **Z** — replay after a win

## What's new vs 01
- **Grenade**: launches like the rocket but bounces off terrain
  (axis-separated reflection with damping + ground friction) and
  only explodes when its ~1.8s fuse runs out. Bigger blast radius
  (14 vs 11) and it blinks red as the fuse gets short.
- **Weapon select**: cycle weapons during the aim phase; the current
  weapon is shown bottom-left and the projectile/explosion differ
  per weapon.
- `explode(x,y,r)` is now radius-parameterized so weapons can have
  distinct blast sizes.

## Known limitations
- Grenade ignores blobs while in flight (collides with terrain only),
  matching classic Worms behavior — it kills via the fuse blast.
- Still one blob per side; no sound data shipped.

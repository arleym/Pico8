# 03 — Teams

Scales the duel up to 3-vs-3 on a battlefield twice as wide as the
screen, with a camera that follows the action.

## Concept
Two teams of three worms fight across a 256-pixel-wide world. Turns
rotate worm-by-worm, alternating teams, and the camera pans to keep
the active worm (or the projectile in flight) centered.

## Controls
- **Left / Right** — switch weapon
- **Up / Down** — raise / lower aim
- **X (hold)** — charge power; **release** to fire
- **Z** — replay after a win

## What's new vs 02
- **Wide world + camera**: terrain is now a 256×128 packed-4bpp
  buffer in extended RAM (`0x8000`). The visible 128-px window is
  blitted to the screen each frame, one row at a time, and an
  even-snapped camera follows the active worm / projectile.
- **3v3 teams**: six worms in alternating turn order; the camera
  pans to whoever is up.
- **Turn rotation** that skips dead worms and keeps teams alternating.
- **Team HP pips** at the top corners (one bar per worm), and the
  active-worm marker is tinted to the active team's color.

## Implementation notes
- 4bpp helpers `tpix`/`tset` read/write the correct nibble (even x =
  low nibble), matching PICO-8's screen byte layout so the blit is a
  plain `memcpy`. The camera x is snapped to even pixels to preserve
  that nibble alignment.

## Known limitations
- World is a fixed 256 wide (one screen of scroll each way).
- Turn order can repeat a team if the alternating opponent slot is
  already dead.
- No sound data shipped.

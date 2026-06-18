# 08 — Jetpack

A mobility tool that turns the move phase into real flight — and a
direct counter to the rising flood from game 07.

## Concept
Same game as Sudden Death, but the fixed jump is replaced by a
**fuel-limited jetpack**. Hold Up to thrust skyward and steer in the
air with Left/Right to reach high ledges, cross gaps, or climb above
the rising water before it drowns you.

## Controls
MOVE mode:
- **Up (hold)** — jetpack thrust (burns jet fuel)
- **Left / Right** — walk on the ground (burns walk budget) or steer
  while airborne
- **Z** — switch to SHOOT

SHOOT mode and the rest are unchanged from game 07.

## What's new vs 07
- **Jetpack** replaces the jump: holding Up applies upward thrust
  (0.34/frame, capped at -2.2 vertical speed) and drains a separate
  **jet-fuel** gauge. The shared settle physics already distinguishes
  rising/falling, so thrust lifts off cleanly and you fall under
  gravity when you let go.
- **Air control**: once airborne you steer horizontally (±0.12/frame
  up to 1.6) with light air friction, so flying feels deliberate.
- **Two move gauges** in the HUD — "walk" (budget) and "jet" (fuel) —
  plus a flickering thruster flame under the active worm while it
  burns.

## Synergy
Because game 07's flood drowns any worm below the surface at the
start of its turn, the jetpack is the natural escape: spend fuel to
perch on a peak above the water cap.

## Known limitations
- The CPU doesn't use the jetpack (it fires from where it stands).
- Air control plus terrain collision can feel slightly floaty near
  walls.

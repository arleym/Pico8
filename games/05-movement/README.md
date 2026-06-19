# 05 — Movement

Blobs can finally move. Walk along the terrain, climb slopes, hop
over gaps, then line up your shot — all on a per-turn move budget.

## Concept
Each turn now has two phases you can toggle between freely:
**MOVE** (reposition) and **SHOOT** (aim and fire). Spend your move
budget walking and jumping to find a better angle, then switch to
shoot mode and let fly.

## Controls
- **Z** — toggle MOVE ⇄ SHOOT
- MOVE mode:
  - **Left / Right** — walk (climbs slopes up to 3px, drops off
    ledges)
  - **Up** — jump in your facing direction (costs 10 budget)
- SHOOT mode:
  - **Up / Down** — aim
  - **Left / Right** — switch weapon
  - **X (hold)** — charge; **release** to fire
- **Z** — replay after a win

## What's new vs 04
- **Walking with slope collision**: `try_walk` scans for a foothold
  within ±3px of the current foot height, so blobs smoothly follow
  rolling terrain, step up gentle rises, and are blocked by walls
  taller than 3px.
- **Jumping**: a real ballistic hop integrated by the shared physics
  (the settle loop now distinguishes rising / falling / resting so
  upward velocity actually lifts off the ground), with light air
  friction so jumps carry horizontally.
- **Per-turn move budget** with an on-screen bar; walking spends 1
  per pixel, jumping spends 10.
- **Facing** now drives the firing direction and the aim/arc preview,
  so where you walk and turn matters.

## Known limitations
- No fall damage.
- Terrain has no overhangs, so the ceiling check during a jump rarely
  triggers.
- Move budget and jump cost are fixed constants.

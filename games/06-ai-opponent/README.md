# 06 — Full Arsenal (CPU Opponent)

The capstone: everything from the series plus a single-player AI
opponent and a front-end menu.

## Concept
All the mechanics built so far — destructible procedural terrain,
two weapons, 3v3 teams, scrolling camera, movement and jumping —
now wrapped with a **title screen** and a **computer opponent** so
you can play solo or hot-seat.

## Controls
**Title:** Left/Right pick **1 player (vs CPU)** or **2 player
(hotseat)**, **Z** starts.

**In game (your blobs):**
- **Z** — toggle MOVE ⇄ SHOOT
- MOVE: Left/Right walk, Up jump
- SHOOT: Up/Down aim, Left/Right weapon, hold **X** to fire
- **Z** — return to menu after a win

## What's new vs 05
- **CPU opponent** (team 2 in 1-player mode): on its turn it picks
  the nearest enemy, then **brute-force searches angle × power**,
  scoring each candidate by simulating the *actual* rocket flight
  (the same wind/gravity integration the game uses) and keeping the
  one whose path passes closest to the target. A dash of random
  aiming error keeps it beatable. It then visibly swings its barrel
  to the chosen angle and charges before firing.
- **Title screen / mode select** (1P vs CPU or 2P hotseat).
- CPU-aware HUD ("cpu turn / aiming...") and win banner
  ("you win!" / "cpu wins!").

## How the AI scores a shot
`sim_shot` runs the projectile integration for up to 140 frames,
tracking the minimum distance the rocket ever gets to the target and
stopping early on terrain/edge impact. `compute_ai` evaluates a
14×8 grid of (angle, power) and takes the minimum — a lightweight
"aimbot" that naturally respects wind, gravity and intervening hills.

## Known limitations
- The CPU stays put (no tactical movement) and only uses the bazooka,
  so it can be foiled by hiding behind a tall hill — though it will
  keep chipping the terrain down.
- Fixed difficulty (one error magnitude).

# 14 — Alien Whack

Whack-a-mole with aliens, on the [Explosion FX Lab](../11-fx-explosion/)
engine. Little green aliens pop out of a grid of holes — **bonk as many
as you can in 30 seconds.**

## How to play
- **Arrows** — move the selector between the 4×3 grid of holes.
- **🅾️ (Z) / ❎ (X)** — bonk the selected hole. If an alien is up there it
  bursts (and you score); if not, you whiff.
- When the 30s timer hits zero it's game over (🅾️ to restart). Score =
  aliens bonked; best is saved to `cartdata`.

Aliens pop faster as the round goes on, and each only stays up for about
half a second to a second — keep the selector moving.

## How it works
Reuses the shared explosion engine. A grid of `holes` each toggle `up`
with a short life; a pop timer (`popt`) that shortens over the round
raises a random empty hole. The selector is grid-based (the d-pad steps
between holes), and `whack` fires a `boom` at the selected hole if it's
occupied. `solid` is `false` everywhere, so bonk debris flies free.

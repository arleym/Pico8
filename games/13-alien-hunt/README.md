# 13 — Alien Hunt

A *Duck Hunt*-style toy on the [Explosion FX Lab](../11-fx-explosion/)
engine: **UFOs drift across the night sky — blast them before five slip
past.**

## How to play
- **Arrows** — move the crosshair.
- **🅾️ (Z) / ❎ (X)** — fire a blast at the crosshair. Any saucer inside
  the blast radius pops in a shower of its own colours.
- Each saucer that flies off the far edge is an **escape**. Five escapes
  and it's game over (🅾️ to restart). Score = saucers downed; best is
  saved to `cartdata`.

The saucers get faster and spawn more often as your score climbs.

## How it works
Reuses the shared explosion engine. Ships are a small list with a slow
sine bob, drawn as `ovalfill` saucers with a blinking light row.
`detonate` calls `boom` at the crosshair and destroys any ship within
range. There's no real terrain — `solid` is just a ground line at y=118
so debris settles on the horizon strip.

# 23 — Backrooms Bloom 2×

A fork of [Backrooms Bloom](../10-backrooms/) with a **2× zoom** and new
character art. **Mechanically identical** — same generation, FOV, turn
loop, prey AI, bloom/ascend/escape flow, sound, and `cartdata` best
time. Only the renderer changed.

## What's different
- **Zoomed in 2×.** Tiles are **16px** instead of 8px (`ts=16`), so the
  camera shows an 8×8-tile window instead of 16×16 — rooms fill far more
  of the screen and the maze feels larger and closer.
- **You are a grey "ET" alien.** The player (the mould colony in cart
  10) is now drawn as a classic grey alien: a bulbous grey head with
  black almond eyes and a spindly body + limbs. The roar ring and nest
  speckles scale with the bigger tiles.
- **Prey are stick-figure humans.** Each hazmat crew is a little stick
  person drawn in its type colour (straggler white, crew blue, medic
  green, warden red, overseer pink) with a dark silhouette + ground
  shadow so it still reads on any floor palette.
- Exit marker and item glyphs (`^ * @ %`) are drawn at 2× so they stay
  legible in the larger cells.

Everything else — how to play, sight/memory, time, HUD, resources,
prey behaviour — is exactly as in [cart 10](../10-backrooms/). See that
README for the full rules.

## Implementation
Only the draw layer was rewritten (`_draw` camera + tile loop,
`draw_mould`, `draw_glyph`, plus new `draw_alien`/`draw_npc`/`stickman`
helpers). All sprites are drawn with PICO-8 primitives (lines/ovals/
psets) in the 16px cell — no spritesheet. Uses its own cartdata id
(`rle_brzoom_v1`) so its best time is tracked separately from cart 10.

## Validation
Run headless on the device's PICO-8 build; framebuffer captures confirm
the 2× tiles render and both the alien and stick-human sprites read
clearly on the yellow/blue/grey floors.

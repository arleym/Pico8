# 12 — Clear It!

A toy built on the [Explosion FX Lab](../11-fx-explosion/) engine. The
screen starts as a solid, textured field — **blast every last pixel of
it away.** When the field is empty you get a "cleared!" prompt; the
score is how **few blasts** it took.

## How to play
- **Arrows** — move the crosshair.
- **🅾️ (Z)** — blast a crater (radius 14) at the crosshair, with a
  random one of the five Lab debris styles in the field's own colours.
- Clear the whole field, then **🅾️/❎** to play again.

Your best (fewest) blast count is saved to `cartdata` and shown on the
clear screen. The HUD shows **% cleared** and your running blast count.

## How it works
Reuses the shared explosion engine (`boom`/`spawn`/`upd_fx`/`draw_fx`).
The field is a 4bpp buffer at `0x8000` filled with coloured bands +
speckle; `carve_buf` punches circular holes (sky = colour 0) and
`count_solid` coarse-scans (every 2px) after each blast to detect when
it's empty. Debris colours are sampled from the terrain being blown out.

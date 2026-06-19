# 15 — City Smash!

A sibling of [Clear It!](../12-clear-it/) on the explosion engine, but
the field is a **night-city skyline** — flatten every building (and the
street) in as few blasts as you can.

## How to play
- **Arrows** — move the crosshair.
- **🅾️ (Z)** — blast a crater (radius 15) of rubble in the building's own
  colours.
- Level the whole city, then **🅾️/❎** to play again.

Score = fewest blasts (saved to `cartdata`); HUD shows % razed.

## How it works
Same buffer/`carve_buf`/`count_solid` approach as Clear It, but
`bake_city` draws procedural buildings (random widths/heights, lit and
dark windows) on a street, over a starry black sky (sky = colour 0, so
only the city counts toward "cleared"). Debris is sampled from the
masonry being blown apart.

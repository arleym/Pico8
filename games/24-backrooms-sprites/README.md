# 24 — Backrooms Bloom 2× (sprites)

The **sprite-drawing** version of [Backrooms Bloom 2×](../23-backrooms-zoom/).
Identical game, but the alien (you) and the hazmat crews are drawn from
the **sprite sheet** and **animated**, instead of being drawn in code —
so you can redraw the characters in the PICO-8 sprite editor without
touching any Lua.

There are now two versions on purpose:
- **[Cart 23](../23-backrooms-zoom/)** — creatures drawn in **code**
  (`draw_alien`/`draw_npc` with lines/ovals). Change the look by editing
  the code.
- **Cart 24 (this one)** — creatures drawn from **sprites**. Change the
  look by painting in the editor. ← start here if you want to draw.

## Sprite layout
Each creature is a **16×16** image = a **2×2 block** of PICO-8 sprites
(the cart uses 16px tiles). The pre-wired code reads:

| Sprite block | Top-left sprite # | What |
|---|---|---|
| Alien frame A | **0** | drawn via `spr(0,…,2,2)` |
| Alien frame B | **2** | swaps every ~15 frames |
| Human frame A | **4** | `spr(4,…,2,2)` |
| Human frame B | **6** | swaps every ~15 frames |

The cart ships with simple **placeholder art** in those blocks — just
paint over them.

**Hazmat colours:** the human sprite's body is painted in **white
(colour 7)**, and `draw_npc` recolours it per prey type at draw time
with `pal(7, m.c)`. So paint the body white and any outline/detail in
other colours; the five prey types (white/blue/green/red/pink) come for
free.

## Animation
A shared helper `aframe()` returns `flr(frames/15)%2` (a 0/1 walk
cycle off the run timer). Both `draw_alien` and `draw_npc` use it. To
change speed, edit the `15`; to add frames, paint more blocks and widen
the cycle.

## Note on `pal`
Cart 23 used a global named `pal` for its palette table, which shadows
PICO-8's built-in `pal()`. In this cart that table was renamed to
**`plt`** so `pal()` is free for the colour-swap above. (Only relevant
if you compare the two carts' code.)

## Everything else
Generation, FOV, turn loop, prey AI, bloom/ascend/escape, sound, HUD —
all unchanged from cart 23 (and cart 10). Uses its own `cartdata` id
(`rle_brspr_v1`). Full editor walkthrough: **`PICO8_EDITING_GUIDE.md`**
in the repo root.

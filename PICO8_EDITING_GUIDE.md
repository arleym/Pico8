# Editing guide — sprites, visuals & building (Backrooms Bloom 2×)

A beginner walkthrough for opening the PICO-8 editor for the first time
and replacing **cart 23**'s code-drawn creatures with your own
hand-drawn, animated sprites — then rebuilding the handheld carts.

Everything here targets **`games/23-backrooms-zoom/backrooms_zoom.p8`**.

> **Safety net first:** this repo is git. Before you start, make a
> commit so you can always get back:
> ```
> git add -A && git commit -m "before sprite work"
> ```
> If anything goes wrong, `git checkout -- games/23-backrooms-zoom/`
> restores the cart.

---

## 0. How cart 23 draws creatures *today*

Right now the alien (you) and the hazmat crews are drawn with **code**
— lines, ovals and pixels — not from the sprite sheet. The two
functions are near the bottom of the file:

- `draw_alien(sx,sy)` — the grey alien, in a 16×16 area at screen
  position `sx,sy`.
- `draw_npc(m)` / `stickman(sx,sy,c)` — the stick-figure humans.

To use sprites you draw in the editor, you'll **replace the insides of
those two functions** with `spr(...)` calls (Section 6–9). Nothing else
about the game needs to change.

Two facts that make this easy:
- The cart uses **16×16 tiles** (`ts=16`), so each creature fills a
  16×16 cell = a **2×2 block of PICO-8 sprites** (each sprite is 8×8).
- The cart uses **no map data**, so **all 256 sprite slots are free**.

---

## 1. Where to open the editor

The PICO-8 editor needs a **screen, keyboard and mouse**, so open it on
a computer with a display (your Mac with the PICO-8 app is ideal). The
headless Linux VM in this repo is for **building** only — it has no
display, so the GUI editor won't open there.

Workflow:
1. Edit + draw in the PICO-8 app on a machine with a screen.
2. Save the `.p8` file.
3. Run the build (Section 11) to regenerate the handheld `.p8.png`
   files.

If your repo lives on the VM, make sure the machine running PICO-8 can
reach the same `backrooms_zoom.p8` file (shared folder, scp, git, etc.).
Ask me if you want help wiring your exact Mac↔VM workflow.

---

## 2. Open the cart

In the PICO-8 app you get a command prompt (the `>` console). Type:

```
cd games/23-backrooms-zoom
load backrooms_zoom.p8
```

(or `load("backrooms_zoom.p8")` — both work). You can run it any time
with **Ctrl/Cmd-R**, and press **Esc** to flip between the **running
game** and the **editor**.

---

## 3. The editor at a glance

Top-right of the editor are the **mode tabs**. Left to right:

1. **Code** — the Lua you've been seeing.
2. **Sprites** — the pixel canvas (what you want).
3. **Map** — tile maps (cart 23 doesn't use this).
4. **SFX** — sound effects.
5. **Music** — patterns.

Click the **2nd tab (Sprites)** to get the sprite editor.

- **Save** at any time with **Ctrl/Cmd-S** — it writes back to
  `backrooms_zoom.p8`.
- **Undo / Redo:** Ctrl/Cmd-Z / Ctrl/Cmd-Y.

---

## 4. Sprite editor basics

What you see:

- **The canvas** (big square, top-left) — where you draw, zoomed in.
- **The 16-colour palette** — click a colour to select it. Left-click
  on the canvas paints with it.
- **The sprite sheet** (bottom) — the full 128×128 sheet, a 16×16 grid
  of 8×8 sprites. **Click a sprite to edit it.** The selected sprite's
  **number (0–255)** is shown near the canvas — remember it, your code
  refers to sprites by that number.
- **Tools** (little icons): pencil (draw), fill/bucket, line/rectangle/
  circle shapes, selection/stamp, and a pan tool.
- **Canvas size buttons** — look for **`1×1 / 2×2 / 4×4`** toggles.
  **Set this to `2×2`** so the canvas edits a full **16×16** area (four
  sprites) at once — exactly one creature.

**Colour 0 (black) is transparent** when a sprite is drawn with
`spr()`. So paint your creature on a black background and the floor
shows through around it. (If you ever *want* solid black, see the
`palt()` tip in Section 12.)

---

## 5. Plan your sprite sheet

A simple, tidy layout (you can change it — just keep the numbers
matching your code):

| Sprite block (2×2) | Top-left sprite # | What |
|---|---|---|
| Alien — frame A | **0** | standing / step 1 |
| Alien — frame B | **2** | step 2 |
| Human — frame A | **4** | standing / step 1 |
| Human — frame B | **6** | step 2 |

Why those numbers? A 2×2 block starting at sprite `n` uses `n`, `n+1`
(top row) and `n+16`, `n+17` (the row below, because the sheet is 16
sprites wide). So:
- Alien A = sprites 0,1,16,17 → drawn with `spr(0, x, y, 2, 2)`
- Alien B = sprites 2,3,18,19 → `spr(2, x, y, 2, 2)`
- Human A = sprites 4,5,20,21 → `spr(4, x, y, 2, 2)`
- Human B = sprites 6,7,22,23 → `spr(6, x, y, 2, 2)`

Those blocks don't overlap, so you're safe.

---

## 6. Draw the alien

1. Sprites tab → set the canvas toggle to **2×2** → click **sprite 0**
   in the sheet.
2. Draw your 16×16 alien on the black (transparent) background. Tips:
   - Keep a 1px gap from the edges so it doesn't touch neighbours.
   - For the classic grey, colours **6** (light grey) and **5** (dark
     grey) work well; **0** for eyes/shadow lines.
3. **Ctrl/Cmd-S** to save.

Don't wire any code yet — let's make it appear first (next section).

---

## 7. Show your sprite in the game

Switch to the **Code** tab and find `draw_alien`. Replace its whole body
with a single `spr` call:

```lua
function draw_alien(sx,sy)
 -- draws sprites 0,1,16,17 as one 16x16 image
 spr(0,sx,sy,2,2)
end
```

Run it (**Ctrl/Cmd-R**). Your alien should appear where the player is.
If you see a black box around it, you painted on a non-black background
— erase those pixels back to colour 0.

Do the same quick test for the humans — find `draw_npc` and temporarily
swap the two `stickman(...)` lines for one `spr`:

```lua
function draw_npc(m)
 if not vis[m.x+m.y*w] then return end
 local sx,sy=m.x*ts-camx,m.y*ts-camy
 spr(4,sx,sy,2,2)
end
```

(We'll make the humans keep their per-type colours in Section 10.)

---

## 8. Character animation

Animation = swapping between sprite frames over time. The cart already
counts frames in the global **`frames`** (it ticks up every update), so
use it as a clock.

**Alien — a 2-frame cycle** (swaps ~4×/second at 60fps):

```lua
function draw_alien(sx,sy)
 local f=flr(frames/15)%2   -- 0,1,0,1... every 15 frames
 spr(f*2,sx,sy,2,2)         -- sprite 0 or 2
end
```

That's a constant idle animation. If you'd rather only animate **while
moving**, note the player just moved (the move code lives in
`try_player`): set a global like `walkt=8` there, and in `draw_alien`
do `if walkt>0 then walkt-=1 f=... end`. Ask me and I'll wire it.

**More frames:** add frame C at sprite 4… wait, that's the human block —
just pick free blocks (e.g. 8, 10, 12) and widen the cycle:
`local f=flr(frames/10)%3` then `spr(f*2,...)` if your frames are at 0,2,4.

**Facing left/right:** `spr` takes flip flags —
`spr(n, x, y, 2, 2, flip_x, flip_y)`. If you track which way the player
last moved in a variable (say `pface` = true when facing left), do:

```lua
spr(f*2,sx,sy,2,2,pface)
```

The player doesn't track facing yet; I can add a one-liner in
`try_player` if you want flipping.

---

## 9. Animate the humans the same way

```lua
function draw_npc(m)
 if not vis[m.x+m.y*w] then return end
 local sx,sy=m.x*ts-camx,m.y*ts-camy
 local f=flr(frames/15)%2
 spr(4+f*2,sx,sy,2,2)   -- human frame A/B at sprites 4 / 6
end
```

---

## 10. Keep the 5 hazmat colours (one sprite, recoloured)

The prey come in 5 types, each with its own colour (`m.c`: white, blue,
green, red, pink). Instead of drawing 5 separate sprites, draw **one**
human sprite using **white (colour 7)** for the body, then recolour it
per type at draw time with `pal()`:

```lua
function draw_npc(m)
 if not vis[m.x+m.y*w] then return end
 local sx,sy=m.x*ts-camx,m.y*ts-camy
 local f=flr(frames/15)%2
 pal(7,m.c)             -- remap white -> this prey's colour
 spr(4+f*2,sx,sy,2,2)
 pal()                  -- reset the palette (important!)
end
```

So: paint the human's body in **colour 7** on the sheet, and any
*outline/detail* in other colours (those stay as drawn). Always call
`pal()` with no arguments afterwards to reset, or everything drawn next
gets recoloured too.

---

## 11. Editing other visuals (no sprite editor needed)

These are quick code tweaks in `backrooms_zoom.p8`:

- **Floor / wall colours per level** — the `pals` table near the top.
  Each row is `{fl=,fd=,wl=,wd=,dot=,nst=,nd=,name=}` (floor lit/dim,
  wall lit/dim, floor speck dot, nest colours). Change the numbers
  (0–15 = PICO-8 palette) to restyle the backrooms.
- **Floor speckle dots** — in `_draw`, the `pset(sx+...,sy+...,pal.dot)`
  lines. Add/move/remove dots.
- **Nest / mould look** — `draw_mould(sx,sy,v)` (the `pset` speckles).
- **Exit marker, items** — in `_draw` (the stairs rect + the
  `draw_glyph` calls for `* @ %`).
- **HUD / messages / win screen** — `draw_ui`, `draw_win`.

PICO-8's 16 colours are numbered 0–15; there's a colour chart in the
sprite editor palette. (You can also unlock extra "secret" colours, but
ignore that for now.)

---

## 12. Handy tips & gotchas

- **Transparency:** colour 0 is see-through in `spr()`. To make black
  solid for one draw, call `palt(0,false)` before `spr` and `palt()`
  after to reset.
- **Always reset state:** after `pal(...)` or `palt(...)`, call the
  reset (`pal()` / `palt()`) or later draws inherit it.
- **Sprite 0 quirk:** it's fine to use sprite 0, but some people leave
  it blank out of habit — your call.
- **Map sharing (FYI):** sprites **128–255** share memory with the map.
  Cart 23 uses no map, so it doesn't matter here, but keep your
  creatures in the low sprites (0–63) and you'll never trip on it.
- **Token limit:** PICO-8 caps a cart at ~8192 code tokens. Swapping
  draw code for `spr` calls *reduces* tokens, so you're fine.
- **Commit often:** `git add -A && git commit -m "sprite progress"`
  after each good step.

---

## 13. Save & run the build

1. In PICO-8: **Ctrl/Cmd-S** (saves `backrooms_zoom.p8`, sprites
   included — the pixels live in the `__gfx__` section of that file).
2. On the **aarch64 build VM**, regenerate the handheld carts:

   ```bash
   cd /home/arleym/dev/pico8claude
   bash scripts/build_p8png.sh
   ```

   This re-exports every cart in `dist/pico8/` (including cart 23 with
   your new sprites) plus previews and `gamelist.xml`.

> **If the build errors with `libSDL2... cannot open`:** the VM's SDL
> libs in `/tmp` were wiped on reboot. Re-stage them (no sudo needed),
> then build again:
> ```bash
> cd /tmp && rm -rf sdl && mkdir -p sdl/deb sdl/ext && cd sdl/deb
> apt-get download libsdl2-classic libxss1 libxcursor1 libxi6 \
>   libxrandr2 libxrender1 libxfixes3 libxext6 libxinerama1
> for d in *.deb; do dpkg-deb -x "$d" /tmp/sdl/ext; done
> ```

3. Commit the result:
   ```bash
   git add -A && git commit -m "cart 23: my own creature sprites"
   ```

---

## 14. Keyboard cheat-sheet

| Key | Action |
|---|---|
| Ctrl/Cmd-R | Run the cart |
| Esc | Toggle game ↔ editor |
| Ctrl/Cmd-S | Save the `.p8` |
| Ctrl/Cmd-Z / -Y | Undo / Redo |
| Click top-right tabs | Switch Code / Sprite / Map / SFX / Music |
| (Sprite tab) 1×1 / 2×2 | Canvas spans 1 or 4 sprites — use **2×2** for 16×16 |

---

### Want me to pre-wire it?

If you'd rather draw and have the code "just work", say the word and
I'll switch cart 23's `draw_alien` / `draw_npc` to the animated `spr`
versions above (with optional facing-flip), so all you do is open the
sprite editor and paint blocks 0, 2, 4, 6. You'd then only ever touch
the Sprites tab.

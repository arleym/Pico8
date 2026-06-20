# Editing guide — sprites, visuals & building (Backrooms Bloom 2×)

A beginner walkthrough for opening the PICO-8 editor for the first time
and drawing your **own** animated characters for Backrooms Bloom 2×,
then rebuilding the handheld carts.

## Two versions — pick one

| Cart | File | Creatures drawn by | Use it to… |
|---|---|---|---|
| **24** | `games/24-backrooms-sprites/backrooms_sprites.p8` | **sprite sheet** (pre-wired + animated) | **just draw** — no code needed |
| 23 | `games/23-backrooms-zoom/backrooms_zoom.p8` | **code** (lines/ovals) | tweak the look in Lua |

**For drawing your own sprites, use cart 24.** It's already wired to
read the alien and the hazmat crews from the sprite sheet and animate
them — so your whole job is painting in the editor. Cart 23 is kept as
the code-drawn version if you ever want to compare or edit by code.

> **Safety net first** — this repo is git. Before you start:
> ```
> git add -A && git commit -m "before sprite work"
> ```
> To undo everything later: `git checkout -- games/24-backrooms-sprites/`

---

## 1. Where to open the editor

The PICO-8 editor needs a **screen, keyboard and mouse**, so open it on
a computer with a display (your Mac with the PICO-8 app is ideal). The
headless Linux VM in this repo is for **building** only — no display,
so the GUI editor won't open there.

Workflow: **draw in PICO-8 → save the `.p8` → run the build (Section 7)**
on the VM. If your repo lives on the VM, make sure the machine running
PICO-8 can reach the same file (shared folder / scp / git). Ask me if
you want help wiring your Mac↔VM setup.

---

## 2. Open cart 24

At the PICO-8 console (`>` prompt):

```
cd games/24-backrooms-sprites
load backrooms_sprites.p8
```

- **Run** it any time: **Ctrl/Cmd-R**.
- **Esc** flips between the running game and the editor.
- **Save**: **Ctrl/Cmd-S** (writes the `.p8`, sprites included).

Run it now — you'll see the game already works, with simple
**placeholder** sprites for the alien and crews. You're going to paint
over those.

---

## 3. The editor at a glance

Top-right of the editor are the **mode tabs**:

1. **Code** — the Lua.
2. **Sprites** — the pixel canvas ← you'll live here.
3. **Map** — unused by this cart.
4. **SFX** / 5. **Music** — sound.

Click the **2nd tab (Sprites)**.

---

## 4. Sprite editor basics

- **Canvas** (big square) — where you draw, zoomed in.
- **16-colour palette** — click a colour to select; left-click paints.
- **Sprite sheet** (bottom) — the 128×128 sheet, a 16×16 grid of 8×8
  sprites. **Click a sprite to edit it**; its **number (0–255)** shows
  near the canvas. Your code refers to sprites by that number.
- **Canvas-size buttons** — look for **`1×1 / 2×2 / 4×4`**. **Set it to
  `2×2`** so the canvas edits a full **16×16** area (one whole
  creature) at once.
- **Colour 0 (black) = transparent** when drawn — paint creatures on
  black and the floor shows through around them.

---

## 5. What to paint (the layout cart 24 expects)

Each creature is **16×16** = a **2×2 block** of sprites. The code is
already wired to these blocks — just paint them:

| Click sprite # (with 2×2 canvas) | What to draw |
|---|---|
| **0** | Alien — frame A |
| **2** | Alien — frame B (a slight variation for the walk) |
| **4** | Human — frame A |
| **6** | Human — frame B |

(A 2×2 block at sprite `n` also uses `n+1`, `n+16`, `n+17` — that's why
the blocks are spaced by 2. They don't overlap.)

**Two rules that make it work:**

1. **Humans: paint the body in white (colour 7).** The game recolours
   white to each prey type's colour at draw time (white / blue / green /
   red / pink). Paint outlines/details in other colours; they stay as
   drawn.
2. **Animation is automatic.** The cart swaps each creature between its
   A and B blocks ~4×/second. Just make frame B a little different from
   A (a step, a bob) and it'll animate.

Paint a block → **Ctrl/Cmd-S** → **Ctrl/Cmd-R** to see it live. That's
the whole loop.

---

## 6. Going further (optional)

All of this is already wired; these are tweaks if you want them.

- **Animation speed / more frames.** In the code (`draw_alien` /
  `draw_npc` / the `aframe()` helper) the cycle is
  `flr(frames/15)%2`. Lower `15` = faster. To add a 3rd frame, paint a
  new block (e.g. sprite 8) and change it to `flr(frames/10)%3` with
  `spr(aframe()*2,…)` pointing at 0/2/4… your call — ask me and I'll
  wire it.
- **Facing left/right.** `spr` takes flip flags:
  `spr(n,x,y,2,2,flip_x,flip_y)`. The player doesn't track facing yet;
  I can add a one-liner so it flips with movement.
- **Solid black detail.** Since colour 0 is transparent, use a dark
  colour (1, 5) for "black" outlines, or call `palt(0,false)` before a
  `spr` (and `palt()` after) to make black opaque for that draw.
- **Always reset after `pal()`/`palt()`** — call them with no args to
  reset, or later draws inherit the change.

---

## 7. Editing other visuals (code, no sprite editor)

In `backrooms_sprites.p8`:

- **Floor/wall colours per level** — the `pals` table near the top
  (`{fl=,fd=,wl=,wd=,dot=,nst=,nd=,name=}`; numbers are PICO-8 colours
  0–15). Note: the *current* palette is held in a global called **`plt`**
  in this cart (it was renamed from `pal` so the built-in `pal()` is
  free for the colour-swap above).
- **Floor speckle dots / nest** — the `pset(…,plt.dot)` lines in
  `_draw`, and `draw_mould`.
- **Exit marker & items** (`^ * @ %`) — in `_draw`.
- **HUD / messages / win screen** — `draw_ui`, `draw_win`.

---

## 8. Save & run the build

1. **Ctrl/Cmd-S** in PICO-8 (sprites are saved into the `.p8` file's
   `__gfx__` section automatically).
2. On the **aarch64 build VM**:

   ```bash
   cd /home/arleym/dev/pico8claude
   bash scripts/build_p8png.sh
   ```

   This re-exports every cart in `dist/pico8/` (cart 24 with your
   sprites) plus previews and `gamelist.xml`.

> **If the build errors with `libSDL2… cannot open`:** the VM's SDL
> libs in `/tmp` were wiped on reboot. Re-stage them (no sudo), then
> build again:
> ```bash
> cd /tmp && rm -rf sdl && mkdir -p sdl/deb sdl/ext && cd sdl/deb
> apt-get download libsdl2-classic libxss1 libxcursor1 libxi6 \
>   libxrandr2 libxrender1 libxfixes3 libxext6 libxinerama1
> for d in *.deb; do dpkg-deb -x "$d" /tmp/sdl/ext; done
> ```

3. Commit:
   ```bash
   git add -A && git commit -m "cart 24: my own creature sprites"
   ```

---

## 9. Keyboard cheat-sheet

| Key | Action |
|---|---|
| Ctrl/Cmd-R | Run the cart |
| Esc | Toggle game ↔ editor |
| Ctrl/Cmd-S | Save the `.p8` |
| Ctrl/Cmd-Z / -Y | Undo / Redo |
| Click top-right tabs | Switch Code / Sprite / Map / SFX / Music |
| (Sprite tab) 1×1 / **2×2** | Canvas spans 1 or **4** sprites — use 2×2 |

---

## 10. Gotchas

- **The sprite sheet lives in the `.p8` file** (`__gfx__` section), so
  saving the cart saves your art. The build reads that file directly.
- **Sprites 128–255 share memory with the map.** This cart uses no map,
  but keep your art in the low sprites (0–63) and it never matters.
- **Token limit (~8192):** drawing with sprites uses *less* code than
  the code-drawn version, so you're well under.
- **Commit often:** `git add -A && git commit -m "sprite progress"`.

---

### Want to learn the code path too?

Cart 23 draws the same creatures with Lua (`draw_alien`/`draw_npc` using
`line`/`oval`/`pset`). It's a good place to see how primitive drawing
works if you're curious — but for making your own art, cart 24 is the
one to paint.

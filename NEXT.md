# NEXT — where to resume

## Status
All 6 backlog games are done and playable, plus 2 invented "beyond"
carts. Each lives in `games/NN-name/` with its own README; `INDEX.md`
is the catalog. The repo is git-initialized and every cart is
committed separately.

| # | Cart | State |
|---|------|-------|
| 01 | Artillery Duel | done |
| 02 | Arsenal | done |
| 03 | Teams | done |
| 04 | Procedural Worms | done |
| 05 | Movement | done |
| 06 | Full Arsenal (CPU) | done |
| 07 | Sudden Death | done (beyond backlog) |
| 08 | Jetpack | done (beyond backlog) |

## Verification status (done)
All 8 carts have been run with the bundled Raspberry Pi build
(`pico-8/pico8_64`, aarch64) and pass:
- Load with no syntax errors; `_init` + first frame run cleanly.
- Play a full simulated match to a winner with no runtime errors
  (all weapons, explosions, terrain carving, settling, turn
  rotation, AI, rising water, win detection).
- Synthetic-input checks: jetpack rises and burns fuel; walking
  moves and spends budget.

### Repro recipe (headless)
PICO-8 links SDL2; the env had none, so a local copy was staged
without root:
```sh
cd /tmp/sdl
apt-get download libsdl2-2.0-0 libsdl2-classic libxss1 \
  libx11-6 libxext6 libxcb1 libxau6 libxdmcp6
for d in *.deb; do dpkg-deb -x "$d" ext; done

cd /home/arleym/dev/pico8claude
export LD_LIBRARY_PATH=/tmp/sdl/ext/usr/lib/aarch64-linux-gnu:\
/tmp/sdl/ext/usr/lib/aarch64-linux-gnu/sdl2-classic:\
/tmp/sdl/ext/lib/aarch64-linux-gnu
export SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy
chmod +x pico-8/pico8_64
# errors print to stdout; game carts loop, so use a timeout
timeout 6 ./pico-8/pico8_64 -x games/01-artillery-duel/artillery_duel.p8
```
To drive a whole match, write a harness cart at the repo root that
`#include`s a game (relative path), captures `gi=_init` /
`gupd=_update60` / `gdr=_draw`, then in its own `_init` loops calling
`gupd()/gdr()` while forcing `fire()` on human turns and finally
`exit(0)`. Override globals `btn`/`btnp` to inject input for
movement/jetpack tests. `printh(...)` writes to stdout.

### Still worth a human eyeball (visuals, not logic)
- 4bpp terrain blit alignment (camera snaps to even x on purpose —
  see `_draw`/`update_cam`).
- Water overlay look, explosion/flame timing, HUD layout on a real
  screen.

## Engine recap (shared across carts 03-08)
- Terrain: 256×128 packed **4bpp buffer at `0x8000`**. `tpix`/`tset`
  read/write the correct nibble (even x = low nibble). Visible 128px
  window blitted to screen row-by-row each frame with `memcpy`.
- Projectiles step pixel-by-pixel, collide via `solid()` (reads the
  buffer), explode through `do_blast` (crater + falloff damage +
  knockback + a visual in the `booms` list).
- Turn loop: `begin_turn` → aim/move → fire → `step_*` → detonate →
  `boom` delay → `next_turn`.

## Good next steps (pick up here)
1. **Run + polish pass** on all 8 carts (see above). Add real
   `__sfx__` data — every cart calls `sfx(0/1)` but ships no sound
   (silent no-ops today). A few explosion/launch/jump blips would add
   a lot of feel.
2. **Sprite art**: worms are circles; give them a 1-tile sprite with
   a facing flip, and tiny weapon sprites.
3. **Smarter AI** (cart 06/07/08): let the CPU walk/jetpack toward a
   better firing position, choose grenade/cluster to clear hills, and
   expose a difficulty (error magnitude) on the title screen.
4. **More weapons** (the unused backlog stretch options): dynamite
   (drop + delayed big blast), airstrike (cursor-targeted line of
   bombs from the sky), homing missile.
5. **Ninja rope** — the one mobility tool not built. Needs a rope
   anchor + swing physics (length-constrained velocity). This is the
   most involved; budget a whole cart for it.
6. **Match settings**: worm count, terrain seed display/re-roll,
   sudden-death timer on the menu.

## Token budget note
Carts 06-08 sit around ~4.3k of PICO-8's 8192 tokens (rough
estimate from source size), so there's headroom to extend any of
them, but watch it if adding sprites + sfx + new weapons to one cart.
Per the brief, if a cart starts bloating, fork a fresh variant
instead.

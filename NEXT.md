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

## How to verify a cart
Open the `.p8` in PICO-8 (`load games/08-jetpack/jetpack.p8`,
`run`). I could not run PICO-8 in this environment, so carts were
validated by re-reading and reasoning through the logic, not by
execution. **First thing to do on resume: actually run each cart in
PICO-8 and fix anything that misbehaves.** Likely spots to watch:
- 4bpp terrain blit alignment (camera is snapped to even x on
  purpose — see `draw`/`update_cam`).
- Worm settle/landing snap on steep terrain.
- AI shot search timing (one-shot brute force at turn start).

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

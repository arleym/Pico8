# NEXT — where to resume

## Status
All 6 backlog games are done and playable, plus 2 invented "beyond"
carts, a roguelike genre-change, and two requested follow-ons (a
Backrooms fork + an explosion-fx sandbox). Each lives in
`games/NN-name/` with its own README; `INDEX.md` is the catalog. The
repo is git-initialized and every cart is committed separately.

| # | Cart | State |
|---|------|-------|
| 01 | Artillery Duel | done |
| 02 | Arsenal | done |
| 03 | Teams | done |
| 04 | Procedural Blobs | done |
| 05 | Movement | done |
| 06 | Full Arsenal (CPU) | done |
| 07 | Sudden Death | done (beyond backlog) |
| 08 | Jetpack | done (beyond backlog) |
| 09 | Deep Delver | done (genre change) |
| 10 | Backrooms Bloom | done (Delver fork) |
| 11 | Explosion FX Lab | done (fx sandbox) |

## Recent changes (newest session, pt 8)
- **Cart 20 2048 (8x8)** and **Cart 21 Letter Merge**: an 8x8
  slide-merge puzzle (shared logic: `slideline`/`move`/`canmove`,
  spawn-on-move, cartdata best). Numbers use overflow-safe labels
  (plain / `k` / `m` / `2^n`, since PICO-8 caps ~32767 so never compute
  2^level directly); the letter variant climbs A->Z so a tile is always
  one char. Score = sum of merged levels (overflow-safe). All funcs in
  one tab (no `-->8`) for `#include` capture.
- dist rebuilt (21 carts); knulli-gamelist.xml = 49 games.

## Recent changes (newest session, pt 7)
- **Cart 18 Skill Bowling** (fork of 16): sweeping aim you lock by
  timing 🅾️, then hold to charge power with a sweet spot — too much bores
  straight through (fewer), too little stalls (verified: 0.1→11,
  0.55→21 peak, 1.0→~19 of 42). Pins use momentum transfer + friction
  (physics cascade, not instant pops); top rack is a complete 105-pin
  triangle.
- **Cart 19 Drum Pads**: 4×2 grid of synth drum voices (kick/snare/hat/
  o-hat/tom/clap/bell/crash via `mksfx`), selector + hit. Prototype for
  a future looper. (NB: a `-->8` tab in an `#include`d cart broke the
  label capture — keep helper funcs in the main tab.)
- dist rebuilt (19 carts); knulli-gamelist.xml = 47 games.

## Recent changes (newest session, pt 6)
- **Backrooms roar:** ❎ (X) plays a cycling creature screech (sfx 7/8/9,
  noise/phaser with pitch slides) + an expanding ring pulse; free
  action, no turn cost (`roar()`).
- **Alien Hunt settings:** added a title screen toggling **infinite** vs
  **limit: 5 escapes** (left/right) before starting; over → menu. State
  machine title/play/over.
- **Cart 17 Backrooms Character Lab:** a viewer for the cast with
  bigger, more humanoid hazmat renders (helmet/visor/suit/tank + per-
  type details) vs the in-game glyph. Pure design exploration; the main
  game is unchanged. (If we like it, next step is scaling the game tile
  size up and swapping glyphs for these figures.)
- dist rebuilt (17 carts); knulli-gamelist.xml = 45 games.

## Recent changes (newest session, pt 5)
- **Backrooms** door now locks: the exit (`unlocked()`) only opens when
  the floor is fully nested (`levmould>=floorcount`) OR all crews are
  gone (`#mons==0`); locked exit draws red `x`, open draws green `^`.
  Item HUD count now includes people (`#items+#mons`).
- **Cart 15 City Smash** — Clear-It variant; `bake_city` draws a
  destructible skyline (cartdata "rle_citysmash").
- **Cart 16 Ridiculous Bowling** — top-down, pins grow 10→100 per round
  with chain-reaction collisions (cartdata "rle_bowling").
- Both in build script + dist (16 carts) + knulli gamelist (44 games);
  READMEs added.

## Recent changes (newest session, pt 4)
Three new arcade toys on the Game 11 explosion engine (shared
`/tmp`-style block: `boom`/`spawn`/`upd_fx`/`draw_fx`/`mksfx`, each
cart supplies its own `solid`+`init_sfx`):
- **Cart 12 Clear It** — demolish a full 4bpp field (`carve_buf`),
  `count_solid` coarse-scan detects clear; score = fewest blasts
  (cartdata "rle_clearit").
- **Cart 13 Alien Hunt** — Duck-Hunt UFOs over a starfield; 5 escapes =
  game over; best score in cartdata "rle_alienhunt".
- **Cart 14 Alien Whack** — whack-a-mole on a 4×3 hole grid, d-pad
  selector + bonk, 30s timer; best in cartdata "rle_alienwhack".
- All three are in `scripts/build_p8png.sh`, the dist (now 14 carts),
  and `dist/knulli-gamelist.xml` (42 games). Each has a README.

## Recent changes (newest session, pt 3)
Sudden Death (cart 07) balance/feel pass:
- Wind now affects **only the bazooka** (grenade + cluster fly straight;
  aim preview matches).
- **Cluster nerfed**: `do_blast` took a `dmg` arg; central 7r/32dmg + 3
  bomblets 5r/20dmg (was 9r + 4×7r, all 50dmg) — much less terrain and
  blob damage, and knockback scales with dmg.
- **Team-alternating turns** (`curteam` flips each `next_turn`) — no
  more back-to-back turns for the bigger team.
- **Drowning** now: instant death when water covers ~80% of the blob
  (`w.y-water_y>=4.8`, checked per-frame in `settle_blobs`); the old
  25/turn `drown_check` is gone. Water recoloured to **lavender (13)**.
- **Movement**: `maxbudget` 80→48; facing is free (turn with no
  budget); `up`+dir hop is stronger (vy −2.6, vx ±1.5) to clear shallow
  holes.
- Airborne knockback friction 0.985→0.92 (less drifting off the edge).
- Terrain generated thicker (surface clamp 120→102) so craters are
  round, not see-through vertical gaps.

## Recent changes (newest session, pt 2)
Backrooms (cart 10):
- **12 floors** now (`nlev=12`).
- **Exit hidden** unless in the current sight radius (`vis`) — no more
  spotting `^` through the dark; items/crews were already view-only, so
  now only the remembered terrain persists.
- **Crews slow on the nest:** a hazmat crew on a mould tile skips ~half
  its turns (`enemy_turn`), so spreading mould also slows the prey.
- **Run timer + best:** counts `_update60` frames; the escape screen
  shows `time M:SS` and a `best` persisted via `cartdata`
  ("rle_backrooms_v1", slot 0). `tstr()` formats m:ss.

## Recent changes (newest session, pt 1)
Blobs carts 01-08, plus a merged Knulli gamelist:
- **Team colours** → **orange (9) vs dark blue (1)** (`and 9 or 1`).
- **Eye follows facing:** the blob's eye pixel uses `w.face` (the last
  walked direction; falls back to team dir for the non-walking carts)
  and is now white for contrast on the dark-blue blob.
- **Explosion is "more like the Lab":** the persistent filled orange
  boom circle is replaced by a brief expanding flash ring (`draw_boom`/
  the booms loop now draw `circ`+hot-fill and stop once `r>=mr`); the
  flying debris does the rest.
- **Wind gauge** redone as text: `<`/`>` arrows around the word `WIND`
  (1-3 by strength, on the side it blows). `draw_wind(wx,wy)`.
- **dist/knulli-gamelist.xml**: the device gamelist merged so the 11
  `RLE NN.` carts sit alongside the user's existing library + history
  (39 games). `dist/pico8/gamelist.xml` stays the standalone 11-only.
- dist rebuilt.

## Recent changes (latest session)
Blobs carts 01-08:
- **Team colours** red/yellow → **green (11) vs cyan (12)** (`and 8 or
  10` → `and 11 or 12` everywhere).
- **Fall-off death:** the settle x-clamp is gone, so knockback can
  carry a blob off the side; the death check now fires on `w.x<0`/
  `>world` as well as the bottom (verified: a blob shoved to x=258 /
  x=-4 dies).
- **Wind gauge** is now a grey track (`draw_wind`) with an animated
  lighter-grey flow whose length+scroll-speed show strength and whose
  direction shows which way it blows (wind is ±0.12).
- **Game 11 debris ported in:** every in-game blast now spawns a
  **random one of the 5 Lab variations** (a shared `parts[]` system:
  `fx_blast`/`fx_spawn`/`fx_upd`/`fx_draw`, debris colour sampled from
  the terrain via per-cart `tcol` = `sget` for 01-02, `tpix` for
  03-08; capped at 200 particles). The Lab itself (cart 11) is
  unchanged.
- dist rebuilt for all of the above.

## Recent changes (later session)
- **Sound, finally.** All carts that call `sfx()` now ship sound,
  built at runtime by poking the SFX RAM at `0x3200` (`mksfx`/
  `init_sfx`) instead of hand-authoring `__sfx__` hex — the note
  bit-packing (`pitch + wave*64 + vol*512 + fx*4096`) was verified by
  round-trip. Blobs carts 01-08 get launch + explosion; Backrooms gets
  a full set (bite/devour/pickup/bloom/climb/escape); the FX Lab gets a
  boom on detonate.
- **"Worms" → "Blobs"** rename, now complete for community release:
  player-facing text, all internal identifiers (`blobs`/`add_blob`/
  `draw_blob`/`settle_blobs`), and the `rle_*` cartdata ids (formerly
  `claude_*`). Genuine references to the *Worms* games (the FX Lab's
  inspiration, "classic Worms behavior", the "Worms-like" genre) are
  kept as accurate attribution.
- **Backrooms reworked:** now a finite **climb to escape** — start on
  floor 8 (deepest), ascend toward the entrance (floor 1) where hazmat
  crews are densest (`prox()` difficulty), and climbing past floor 1
  **escapes into reality = win** (with a win screen + restart). HUD
  gained an **item count** (`itm`) and floor progress (`f N/8`). Hazmat
  NPCs now draw on a **dark chip** for contrast on the yellow floor.
- **dist rebuilt** for all the above (`scripts/build_p8png.sh`).

## Recent changes (earlier session)
- **Camera hold on explosion (carts 03-08).** `update_cam` now parks
  the follow-camera at the blast (tracked in `fx`) during the `boom`
  state instead of snapping to the current blob, and the boom hold was
  lengthened (explosions 28→90 frames ≈1.5s, cluster 36→120, duds
  16→45) so you can actually see the result before the next turn.
- **Cart 10 (Backrooms Bloom):** forked from Deep Delver. You're the
  mould; hazmat NPCs flee and never damage you (player-damage removed);
  per-level yellow/blue/grey palettes; a `mould[]` nest layer + `bloom`
  action (🅾️); score = nest size.
- **Cart 11 (Explosion FX Lab):** standalone rig, 5 "flying pixels"
  variations (🅾️ detonate, ❎ cycle). Debris colour is sampled from the
  terrain that was blown out. Crater carving is incremental
  (`carve_buf`) so repeated blasts stay fast.
- **Handheld export (`dist/pico8/`):** all 11 carts as `.p8.png` with
  baked-in gameplay labels + `RLE NN. …` names, a `gamelist.xml`, and
  preview thumbnails, for Knulli / RG Cube XX (`/roms/pico8/`). Built
  by `scripts/build_p8png.sh` (capture framebuffer → cart `__label__`,
  set the title on the first two `--` lines, `pico8 -export`). `dist/`
  has its own README; `.gitignore` keeps the global `*.p8.png` ignore
  but un-ignores `dist/pico8/*.p8.png`.

## Verification status (done)
Carts 10-11 were validated headless this session (same recipe below):
both load clean; an input-driving harness exercised Backrooms
move/consume/bloom/descend across a palette roll, the FX lab ran all 5
variations to completion, and carts 03-05 were driven through the
`boom` state to confirm the camera parks on `fx` (06-08 share the
byte-identical `update_cam` but sit behind a title menu the auto-fire
harness doesn't navigate). All 8 original carts have been run with the
bundled Raspberry Pi build (`pico-8/pico8_64`, aarch64) and pass:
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
2. **Sprite art**: blobs are circles; give them a 1-tile sprite with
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
6. **Match settings**: blob count, terrain seed display/re-roll,
   sudden-death timer on the menu.

## Token budget note
Carts 06-08 sit around ~4.3k of PICO-8's 8192 tokens (rough
estimate from source size), so there's headroom to extend any of
them, but watch it if adding sprites + sfx + new weapons to one cart.
Per the brief, if a cart starts bloating, fork a fresh variant
instead.

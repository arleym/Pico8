# PICO-8 games

Carts 01-08 are a series of standalone turn-based artillery games
(Worms-likes) with destructible terrain, built incrementally. Cart 09
branches into a different genre — a procedural roguelike — reusing the
same generation/grid/combat toolkit. Cart 10 forks that roguelike into
a Backrooms variant where you play the monster; cart 11 is a non-game
sandbox for prototyping explosion effects; carts 12-14 are little
arcade toys built on that same explosion engine. Each folder is a
complete, playable `.p8` cart with its own README.

| # | Game | Pitch |
|---|------|-------|
| 01 | [Artillery Duel](games/01-artillery-duel/) | Two blobs, one bazooka, wind, destructible hills — the hot-seat MVP. |
| 02 | [Arsenal](games/02-arsenal/) | Adds a bouncing fuse grenade and a weapon-select UI. |
| 03 | [Teams](games/03-teams/) | 3v3 across a 256-wide world with a scrolling follow-camera. |
| 04 | [Procedural Blobs](games/04-procedural/) | Midpoint-displacement terrain (new every match) + live aiming-arc preview. |
| 05 | [Movement](games/05-movement/) | Walk slopes and jump on a per-turn move budget before firing. |
| 06 | [Full Arsenal (CPU)](games/06-ai-opponent/) | Single-player AI that simulates shots to aim, plus a 1P/2P menu. |
| 07 | [Sudden Death](games/07-sudden-death/) | Rising-water sudden death + a cluster bomb that rains bomblets. |
| 08 | [Jetpack](games/08-jetpack/) | A fuel-limited jetpack with air control — fly above the flood. |
| 09 | [Deep Delver](games/09-roguelike/) | A genre change: procedural turn-based roguelike with FOV and bump combat. |
| 10 | [Backrooms Bloom](games/10-backrooms/) | A Delver fork — *you're* the monster: a mould that hunts fleeing hazmat crews and spreads its nest through the yellow halls. |
| 11 | [Explosion FX Lab](games/11-fx-explosion/) | Non-game sandbox: five variations of the Worms-style "flying pixels" terrain-debris blast. |
| 12 | [Clear It!](games/12-clear-it/) | Demolish a full screen of textured terrain in as few blasts as you can. |
| 13 | [Alien Hunt](games/13-alien-hunt/) | Duck-Hunt with UFOs — blast the saucers before five drift past. |
| 14 | [Alien Whack](games/14-alien-whack/) | Whack-a-mole with aliens popping from a hole grid; score against a 30s clock. |
| 15 | [City Smash!](games/15-city-smash/) | Clear-It with a destructible night-city skyline — flatten every building. |
| 16 | [Ridiculous Bowling](games/16-bowling/) | Top-down bowling; each round adds more pins (up to 100) for chain-reaction strikes. |
| 17 | [Backrooms Character Lab](games/17-backrooms-lab/) | A viewer exploring bigger, more humanoid hazmat-crew designs vs the in-game glyphs. |
| 18 | [Skill Bowling](games/18-skill-bowling/) | Bowling fork: timed sweeping aim + a power sweet-spot, momentum pin physics, 105-pin triangle. |
| 19 | [Drum Pads](games/19-drum-pads/) | A grid of synth-drum pads — looper prototype step 1, to audition the kit. |
| 20 | [2048](games/20-2048/) | The slide-and-merge puzzle; pick a classic 4×4 or a big 8×8 board at the start (overflow-safe number labels). |
| 21 | [Letter Merge](games/21-letter-merge/) | 2048 up the alphabet (A+A=B…) so every tile fits one cell. |
| 22 | [Never Nuke](games/22-never-nuke/) | One job: never press the giant 3D nuke button. Press it and the cart locks itself *forever* via `cartdata` — one play per install. |
| 23 | [Backrooms Bloom 2×](games/23-backrooms-zoom/) | Backrooms Bloom zoomed in 2× (16px tiles); you're a grey ET alien hunting stick-figure hazmat humans. Same game, new look (creatures drawn in code). |
| 24 | [Backrooms Bloom 2× (sprites)](games/24-backrooms-sprites/) | Cart 23 with the alien & crews drawn from the (animated) sprite sheet — pre-wired so you can redraw them in the PICO-8 editor. See `PICO8_EDITING_GUIDE.md`. |

The series escalates: 01-02 use a single-screen spritesheet terrain;
03 onward switch to a wider 256px world in a packed-4bpp buffer.
See `NEXT.md` for status and where to resume.

New to the PICO-8 editor? See **`PICO8_EDITING_GUIDE.md`** — a
step-by-step for drawing/animating your own sprites (built around cart
23, Backrooms Bloom 2×), editing other visuals, and running the build.

## Camera (carts 03-08)
The scrolling follow-camera now **holds on the explosion** for ~1.5s
after a shot lands (and ~2s for the cluster bomb) before cutting to the
next blob — previously it snapped straight back to the firer, so you
couldn't read the result. `update_cam` records the projectile's x into
`fx` each in-flight frame and, during the `boom` state, parks the
camera there instead of on the current blob.

## Shared engine notes
- **Carts 01-02**: terrain = spritesheet pixels (color 12 sky, else
  solid), blitted with `memcpy(0x6000,0x0000,0x2000)` each frame and
  carved with `sset`.
- **Carts 03-08**: terrain = a 256×128 packed-4bpp buffer at `0x8000`
  (`tpix`/`tset` helpers, even x = low nibble); the visible 128px
  window is blitted row-by-row, and an even-snapped camera follows
  the action.
- Projectiles step pixel-by-pixel, collide against the terrain, and
  explode into craters with distance-falloff damage + knockback. The
  blast is a brief Lab-style flash ring plus **terrain-coloured
  debris** — a random one of the five Game 11 explosion variations
  (shared `parts[]`/`fx_*` system); the old filled "boom" circle is
  gone.
- Teams are **orange vs dark blue**; a blob knocked off the side or
  bottom of the world dies; its eye follows the way it last walked
  (`w.face`). The wind gauge prints `<`/`>` arrows around the word
  WIND — count = strength, side = direction (`draw_wind`).
- Blobs fall under gravity when terrain is removed beneath them; from
  cart 05 they can also walk slopes and jump/fly.

## Handheld export (Knulli / RG Cube XX)
`dist/pico8/` holds all 11 carts exported as **`.p8.png`** with a
gameplay frame baked into each cart's label and a namespaced display
name (`RLE 01. Blob Artillery Duel` … `RLE 11. Explosion FX Lab`; the
8 artillery games are the "Blob" set). It ships with a `gamelist.xml`
(names + descriptions + thumbnails) and clean previews under
`dist/pico8/images/`. Copy the folder's contents to `/roms/pico8/` on
the device — see `dist/README.md`. Regenerate with
`bash scripts/build_p8png.sh`.

## Screenshots
Captured from the actual PICO-8 framebuffer (rendered headless, then
encoded to PNG). See `screenshots/`:

| | |
|---|---|
| ![Artillery Duel](screenshots/01-artillery-duel.png) | ![Procedural + aim arc](screenshots/04-procedural.png) |
| 01 — Artillery Duel | 04 — Procedural terrain + aim-arc preview |
| ![Title](screenshots/06-title.png) | ![Sudden Death](screenshots/07-sudden-death.png) |
| 06 — Title / mode select | 07 — Cluster bomb + rising water |
| ![Jetpack](screenshots/08-jetpack.png) | ![Deep Delver](screenshots/09-roguelike.png) |
| 08 — Jetpack flight | 09 — Deep Delver (roguelike) |

## Validation
All 8 carts have been run in PICO-8 (the Raspberry Pi `pico8_64`
build, headless via `-x` with the SDL dummy video/audio drivers).
Every cart loads without syntax errors and plays a full simulated
match to a winner with no runtime errors. Synthetic-input tests
confirm walking (x + budget) and the jetpack (rise + fuel burn)
behave correctly, and the framebuffer screenshots above confirm the
visuals render as intended. See `NEXT.md` for the exact repro recipe.

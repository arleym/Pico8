# PICO-8 games

Carts 01-08 are a series of standalone turn-based artillery games
(Worms-likes) with destructible terrain, built incrementally. Cart 09
branches into a different genre — a procedural roguelike — reusing the
same generation/grid/combat toolkit. Each folder is a complete,
playable `.p8` cart with its own README.

| # | Game | Pitch |
|---|------|-------|
| 01 | [Artillery Duel](games/01-artillery-duel/) | Two worms, one bazooka, wind, destructible hills — the hot-seat MVP. |
| 02 | [Arsenal](games/02-arsenal/) | Adds a bouncing fuse grenade and a weapon-select UI. |
| 03 | [Teams](games/03-teams/) | 3v3 across a 256-wide world with a scrolling follow-camera. |
| 04 | [Procedural Worms](games/04-procedural/) | Midpoint-displacement terrain (new every match) + live aiming-arc preview. |
| 05 | [Movement](games/05-movement/) | Walk slopes and jump on a per-turn move budget before firing. |
| 06 | [Full Arsenal (CPU)](games/06-ai-opponent/) | Single-player AI that simulates shots to aim, plus a 1P/2P menu. |
| 07 | [Sudden Death](games/07-sudden-death/) | Rising-water sudden death + a cluster bomb that rains bomblets. |
| 08 | [Jetpack](games/08-jetpack/) | A fuel-limited jetpack with air control — fly above the flood. |
| 09 | [Deep Delver](games/09-roguelike/) | A genre change: procedural turn-based roguelike with FOV and bump combat. |

The series escalates: 01-02 use a single-screen spritesheet terrain;
03 onward switch to a wider 256px world in a packed-4bpp buffer.
See `NEXT.md` for status and where to resume.

## Shared engine notes
- **Carts 01-02**: terrain = spritesheet pixels (color 12 sky, else
  solid), blitted with `memcpy(0x6000,0x0000,0x2000)` each frame and
  carved with `sset`.
- **Carts 03-08**: terrain = a 256×128 packed-4bpp buffer at `0x8000`
  (`tpix`/`tset` helpers, even x = low nibble); the visible 128px
  window is blitted row-by-row, and an even-snapped camera follows
  the action.
- Projectiles step pixel-by-pixel, collide against the terrain, and
  explode into craters with distance-falloff damage + knockback.
- Worms fall under gravity when terrain is removed beneath them; from
  cart 05 they can also walk slopes and jump/fly.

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

# PICO-8 Worms-likes

A series of standalone turn-based artillery games with destructible
terrain, built incrementally. Each folder is a complete, playable
`.p8` cart with its own README.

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

## Shared engine notes
- Terrain = spritesheet pixels (color 12 sky, else solid); blitted
  with `memcpy(0x6000,0x0000,0x2000)` each frame, carved with `sset`.
- Projectiles step pixel-by-pixel, collide via `sget`, explode into
  craters with distance-falloff damage + knockback.
- Worms fall under gravity when terrain is removed beneath them.

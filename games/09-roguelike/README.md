# 09 — Deep Delver (roguelike prototype)

A turn-based, procedurally-generated dungeon crawler. A change of
genre from the Worms series, but it reuses the same toolkit:
procedural generation, grid logic, and distance/combat math.

## Concept
Descend an endless dungeon. Every floor is freshly generated. Bump
into monsters to fight them, grab potions / gold / sharper blades,
find the stairs `>` and dive deeper. Death is permanent — your score
is how deep you got.

## Controls
- **Arrow keys** — move (move into a monster to attack it)
- Step onto an item to pick it up; step onto `>` to descend
- **Z** — restart after death

## Legend
- `@` you · `r/w/g/o/t` monsters (rat, bat, goblin, orc, troll)
- `!` potion (+8 hp) · `$` gold (score) · `/` sharper blade (+1 atk)
- `>` stairs down

## What's new vs the Blobs carts (different genre)
- **Rooms + corridors generator**: random non-overlapping rooms
  carved into a wall-filled grid, then connected in a chain with
  L-shaped corridors (guarantees every floor is fully traversable —
  verified: 0 unreachable stairs across a deep automated playthrough).
- **Turn-based engine**: the world only advances when you act. After
  each player move/attack, every monster takes a turn (chase via
  greedy step-toward, attack when adjacent, wander when you're far).
- **Field of view**: a radius-5 light with per-tile line-of-sight, so
  walls block your view. Explored tiles are remembered (drawn dim);
  currently-visible tiles are lit.
- **Bump combat** with light damage variance, an HP bar, an attack
  stat that grows with blades, and monster types/HP that scale with
  depth.
- **Camera** follows the player across a 32×24-tile map.

## Reused from the Blobs engine
- Procedural generation mindset (cheap, systemic, fresh every run).
- Grid collision and the camera-follow pattern.
- Compact entity/turn loop and HUD/message conventions.

## Validation
Run headless in PICO-8 (see top-level `NEXT.md` for the recipe). An
automated BFS-pathing bot descended through many floors with **zero
unreachable levels** and **no runtime errors**; framebuffer
screenshots confirm the FOV, tiles, entities and HUD render correctly.

## Known limitations / next steps
- No sound yet (no `__sfx__` data).
- Combat is simple (no ranged attacks, status effects, or inventory).
- Monsters use greedy chasing — they can bunch up at corners.
- Good extensions: a real inventory + scrolls, ranged/AOE attacks
  (port the bazooka!), boss floors, and a proper win condition (an
  amulet on depth N).

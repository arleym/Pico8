# 10 — Backrooms Bloom

A fork of [Deep Delver](../09-roguelike/) that flips the roguelike on
its head: **you are the monster.** A creeping mould-colony loose in the
yellow halls of the Backrooms, deep below. You climb floor by floor
toward the **entrance** the hazmat crews pour in from, devouring them
for biomass and spreading your nest — and if you reach the top you
**escape into reality.**

## The twist (vs. Deep Delver)
- **You're the predator.** The "monsters" are hazmat-suit NPCs — they
  *flee* from you and **can never hurt you.** The enemy-damages-player
  mechanic is gone entirely; there is no death-by-combat.
- **Climb to escape.** You start on the deepest floor (8) and ascend
  toward floor 1, the entrance. Reaching the surface from floor 1 wins
  the run. The closer to the entrance, the **more (and tougher) hazmat
  crews** — they're coming *from* there.
- **Backrooms palette.** Levels are mostly mono-yellow (lit floor 10 /
  dim 9, brown walls), with the occasional **blue** or **grey** floor
  rolled per level (~70% yellow, ~15% blue, ~15% grey).
- **Spread the nest.** Every tile you cross becomes mould; consuming a
  crew blooms mould where they fell. Your **score is nest size.**

## How to play
- **Arrows** — move one tile per turn (bump a hazmat NPC to tear into
  it; weak ones die in one bite, wardens/overseers take several).
- **🅾️ (Z)** — *bloom*: spend biomass to push the nest into every open
  neighbouring tile at once. The active way to grow score fast.
- Step onto the **stairs up** (the dark tile marked `^`; it turns
  **bright green at the entrance, floor 1**) to climb a floor. Climbing
  past floor 1 escapes into reality — the win.

## HUD
`bio` biomass · `nst` nest size (your score) · `itm` items left on this
floor · `f N/8` current floor / total. Messages and the `🅾️ bloom`
hint sit along the bottom.

## Resources
- **material** `*` (+4 biomass) and **nutrient** `@` (+9) feed your
  bloom budget.
- **enzyme** `%` raises **virulence** — how much resilience you strip
  per bite, so big crews fall faster.

## Prey (hazmat crews)
straggler · hazmat crew · medic · warden · overseer — tougher (and
worth more biomass) the nearer the surface you climb. Each is drawn as
a bright glyph on a **dark chip** so they read clearly on the yellow
(or blue/grey) floor. They scatter when they sense the mould and wander
otherwise; none of them fight back.

## Sound
Built at runtime by poking the SFX RAM at `0x3200` (`mksfx`/
`init_sfx`) — no `__sfx__` data needed: bite, devour, pickup, bloom,
climb, and a triumphant escape sting.

## Engine notes
Reuses Deep Delver's generation (rooms + corridors), turn loop, raycast
FOV (`los`/`compute_fov`) and tile renderer. New bits: a per-tile
`mould[]` layer with `spread()`, a `pals[]` palette table chosen by
`pick_palette()` each level, prey `flee()` AI (the inverse of Delver's
`step_toward`), the `bloom()` action, the `prox()` surface-proximity
difficulty curve, and the `ascend()`/escape win flow. Combat is
one-directional — `enemy_turn()` only moves NPCs, it never touches the
player.

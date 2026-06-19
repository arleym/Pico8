# 11 — Explosion FX Lab

A standalone sandbox for prototyping the **"flying pixels"** terrain-
debris explosion from *Worms United / Worms Armageddon* — the look
where a blast sprays a fountain of dirt-coloured pixels that arc up,
fall under gravity, and (for the chunky ones) bounce before settling.

It is **not a game** — it's a tuning rig. Detonate repeatedly, flip
between variations, and compare. The winning effect can then be ported
into `do_blast`/`booms` of carts 03–08.

## Controls
- **Arrows** — move the crosshair.
- **🅾️ (Z)** — detonate at the crosshair.
- **❎ (X)** — cycle to the next variation.

## The five variations
1. **dirt burst** — a dense fan of single-pixel dirt ejected in an
   upper arc, gravity-pulled, absorbed when it lands. The cheapest,
   closest to the base Worms spray.
2. **clods + bounce** — fewer but chunkier 2×2 clods that bounce off
   the terrain with damping and come to rest. Reads as heavier debris.
3. **fireball** — hot sparks thrown radially with a colour ramp
   (white→yellow→orange→red→dark) + rising smoke. More "boom" than
   "dirt".
4. **shockwave** — a full 360° radial spray plus the expanding flash
   ring, for a punchier omnidirectional blast.
5. **classic worms-style** *(default)* — the combo: an arc of bouncing dirt
   clods + a burst of sparks + a smoke puff + the flash ring. The
   closest match to the reference.

## How it works (for porting)
- **Terrain** is a heightmap (`hgt[x]`) minus a list of circular
  `craters`. It's rasterised once into a buffer at `0x8000` by `bake()`
  and `memcpy`'d back to screen each frame, so particles/UI draw on top
  cheaply (the same buffer trick as the blobs carts).
- **Authentic dirt colour:** on detonation, `detonate()` samples
  `terr_color()` at random points inside the blast radius, so the
  flying pixels are literally the colour of the ground that was blown
  out — the key to the Worms look.
- **Particles** (`parts[]`) come in four kinds — `dirt` (fly, then get
  absorbed on contact), `chunk` (2×2, gravity + bounce + settle),
  `spark` (light, colour-ramped, short-lived), `smoke` (rises, fades
  through a grey ramp). Each variation in `spawn()` is just a recipe
  mixing those kinds + counts + speeds.
- **Flash** is the expanding `rings[]` (white outline + hot fill).

Tuning knobs worth sweeping: particle counts, the speed range
(`0.6+rnd(3)`), gravity `g`, the arc width (`rnd(0.5)` = upper
hemisphere vs `rnd()` = full radial), and the colour ramps
(`sparkr`/`smoker`).

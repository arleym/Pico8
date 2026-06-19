# 16 — Ridiculous Bowling

Top-down bowling where every round packs in **more pins — up to 100**
(à la Wii Bowling's mega-rack). Roll into the pack and let the chain
reactions do the rest.

## How to play
- **Arrows** — slide your launch position along the foul line.
- **🅾️ (Z) / ❎ (X)** — roll the ball straight up the lane.
- Knocked pins fly off and **bash into other pins**, so a good line can
  cascade through the whole rack. After the pins settle, 🅾️ starts the
  next (bigger) round.

Round 1 has 10 pins; each round adds 8 up to a 100-pin wall. Score is
the running total of pins downed; best is saved to `cartdata`.

## How it works
Reuses the shared explosion engine for the spark bursts. Pins are a
triangle (apex toward the bowler) of little structs with a `down`/`mv`
state; the ball plows straight up knocking any pin it touches, and every
moving pin checks the standing pins each frame to chain the collisions.
`solid` is `false` (no terrain) so debris flies free.

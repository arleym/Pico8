# 18 — Skill Bowling

A fork of [Ridiculous Bowling](../16-bowling/) that trades pure chaos
for **skill**: time a sweeping aim, then charge your power to a sweet
spot.

## How to play
- The launch marker **sweeps back and forth** along the foul line —
  press 🅾️ at the right moment to lock your line.
- Keep **holding 🅾️ to charge power**, release to roll. There's a sweet
  spot: **too hard and the ball bores straight through** a narrow lane
  of pins; **too soft and it stalls** in the front rows. Medium power
  lets it slow, wander, and plough a wide swath.
- Each round adds pins; the final rack is a **complete 105-pin triangle
  (14 rows)**. Down them all for a "perfect strike!".

## Physics, not fireworks
Pins are knocked with momentum proportional to the impactor's speed,
fly with friction, and **transfer momentum** into the pins they hit
(short, dissipating chains) — so it reads like a real cascade rather
than everything exploding at once. Best score saved to `cartdata`.

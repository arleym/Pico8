# 21 — Letter Merge (8×8)

A 2048 variant that climbs the **alphabet** instead of doubling
numbers: A+A=B, B+B=C, … so a tile is always a single character and
never outgrows its cell — the fix for big numbers on the 8×8 board.

## How to play
- **Arrows** — slide; matching letters merge up one letter.
- Board jams with no merges → **game over** (🅾️ to retry). Score/best
  saved to `cartdata`.

Mechanically identical to [2048 (8×8)](../20-2048/) — same slide/merge/
spawn/`canmove` logic — just a one-letter label per tile (clamped at Z).

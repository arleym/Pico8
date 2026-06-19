# 20 — 2048 (8×8)

The classic sliding-merge puzzle on a roomy **8×8 board**. Slide all
tiles one way; equal tiles merge and double.

## How to play
- **Arrows** — slide every tile that direction; equal tiles touching in
  the slide merge into one of the next value. A new tile (mostly the
  smallest, sometimes one step up) appears after each move.
- Fill the board with no merges left and it's **game over** (🅾️ to
  retry). Score and best (via `cartdata`) track your merges.

## Notes
PICO-8 numbers cap near 32767, so tile labels are shown overflow-safe:
plain up to 512, then `1k / 16k / …` and `1m / …` and finally `2^n` for
truly silly tiles — handy because an 8×8 board can climb *very* high.
If the big numbers still feel cramped, try the
[Letter Merge](../21-letter-merge/) variant, where every tile is a
single character.

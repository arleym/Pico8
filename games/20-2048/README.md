# 20 — 2048 (8×8)

The classic sliding-merge puzzle on a roomy **8×8 board**. Slide all
tiles one way; equal tiles merge and double.

## How to play
- **Arrows** — slide every tile that direction; equal tiles touching in
  the slide merge into one of the next value. A new tile (mostly the
  smallest, sometimes one step up) appears after each move.
- **🅾️** — open the **menu** (sound options + cheats). In the menu:
  up/down to select, ❎ to pick, 🅾️ to close.
- Fill the board with no merges left and it's **game over** (🅾️ to
  retry). Score and best (via `cartdata`) track your merges.

## Menu
**SFX mode** (left/right or ❎ to cycle):
- **off** — silent.
- **bloops** *(default)* — the original: a blip only on a 1024+ merge,
  plus the game-over sting.
- **drum 1** — a random drum hit (kick/snare/hat) on every move.
- **drum 2** — *axis* drums: left/right moves = **kick**, up/down =
  **snare**.
- **drum 3** — **alternating kick/hat** on each move.

**Cheats** (press ❎ to apply):
- **max to corner** — slides the biggest tile into the top-left corner.
- **radiate corner** — re-sorts the whole board descending, laid out
  radiating from the top-left corner (biggest at the corner, smallest /
  empty furthest away).

Activating either cheat **hides the high score** (shown as `cheat!`) for
the rest of that game, and a cheated run can never set a new best.

## Notes
PICO-8 numbers cap near 32767, so tile labels are shown overflow-safe:
plain up to 512, then `1k / 16k / …` and `1m / …` and finally `2^n` for
truly silly tiles — handy because an 8×8 board can climb *very* high.
If the big numbers still feel cramped, try the
[Letter Merge](../21-letter-merge/) variant, where every tile is a
single character.

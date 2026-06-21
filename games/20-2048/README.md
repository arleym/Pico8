# 20 — 2048

The classic sliding-merge puzzle. At the start, **choose your board**:
a classic **4×4** or a roomy **8×8**. Slide all tiles one way; equal
tiles merge and double.

## How to play
- **Select screen** — ⬅️➡️ or ⬆️⬇️ to switch between **4×4** and **8×8**,
  then ❎ / 🅾️ to start. The version number sits in the top-right.
- **Arrows** — slide every tile that direction; equal tiles touching in
  the slide merge into one of the next value. A new tile (mostly the
  smallest, sometimes one step up) appears after each move.
- **🅾️** — open the **menu** (settings + cheat). In the menu: up/down to
  select, ❎ to pick, 🅾️ to close.
- Fill the board with no merges left and it's **game over**: ❎ to retry
  the same board, ⬆️/⬇️ to go back to the board select. Score and best
  (via `cartdata`, kept per board size) track your merges.

## Menu (settings shared by both boards)
**SFX mode** (left/right or ❎ to cycle):
- **off** — silent.
- **bloops** *(default)* — the original blip, now on **every merge**,
  plus the game-over sting.
- **drum 1** — a random drum hit (kick/snare/hat) on every move.
- **drum 2** — *axis* drums: left/right moves = **kick**, up/down =
  **snare**.
- **drum 3** — **alternating kick/hat** on each move.

**Shift mode** (left/right or ❎ to toggle):
- **hold** *(default)* — hold an arrow for **constant shifting** (the
  key auto-repeats).
- **manual** — **one move per press**; holding does nothing until you
  release and press again.

**Cheat** (press ❎ to apply):
- **radiate corner** — re-sorts the whole board descending, laid out
  radiating from the top-left corner (biggest at the corner, smallest /
  empty furthest away).

Using the cheat **hides the score** (the header shows `cheat! xN`, a
count of how many times you've cheated this game) for the rest of that
game, and a cheated run can never set a new best.

## Notes
PICO-8 numbers cap near 32767 — go past it and an integer **wraps to a
negative** (that mysterious −32000 score). The score is now **clamped at
32767** so it can't go negative, and tile labels are shown overflow-safe:
plain up to 512, then `1k / 16k / …` and `1m / …` and finally `2^n` for
truly silly tiles — handy because an 8×8 board can climb *very* high.
If the big numbers still feel cramped, try the
[Letter Merge](../21-letter-merge/) variant, where every tile is a
single character.

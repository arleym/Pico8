# 19 — Drum Pads

**Looper prototype, step 1.** Just a grid of pads that play synthesised
drum sounds, so we can audition the kit before deciding whether to
build a step-sequencer / looper around it.

## How to play
- **Arrows** — move the selector around the 4×2 pad grid.
- **🅾️ / ❎** — hit the selected pad (it flashes).
- Eight voices: **kick, snare, hat, open-hat, tom, clap, bell, crash**,
  all built at runtime by poking the SFX RAM (`mksfx`) — kick/tom are
  pitch-dropped tones, the rest are shaped noise bursts.

## Next (if we like the sounds)
Turn it into a looper: a step grid (e.g. 8–16 steps) per voice, a
tempo, and a playhead that retriggers `sfx()` on each beat. This cart
is deliberately minimal so we can tune the drum voices first.

# 22 — Never Nuke

You are the officer in charge of the button that launches **all** of
the nukes. Your one job: **never press it.** There is no win screen —
only the not-pressing.

## How to play
1. **Briefing screen** — explains the rules. A 3D red **START** button
   (dark-red lettering). Press ❎/🅾️ to take your post.
2. **The covenant** — a legalese consent screen: pressing **I AGREE**
   binds you to a solemn covenant never to press the nuke button "no
   matter how curious I am, or how pressable it looks." Press ❎/🅾️.
3. **The button** — a 3D red/dark-red dome with a dark-red nuclear
   trefoil engraved on it, **DO NOT PRESS** flashing above and a
   reminder below that *either button launches all the nukes*. Just…
   don't press it. That's the whole game.
4. If you **hold ❎/🅾️**, the button sinks, then: **klaxons**, a
   strobing warning lamp, *"LAUNCH DETECTED"*, and **game over**.

## One press, forever — the "spent launcher"
> *Is it possible to make the cart unplayable after one play?*

**Yes.** This cart uses PICO-8's `cartdata()`, which persists to disk
(`~/.lexaloffle/pico-8/cdata/rle_biosbackup.p8d.txt`, or the
device's equivalent) and survives quitting and reloading the cart.

> The cartdata id is deliberately **`rle_biosbackup`**, not anything
> with "nuke" in it — so the save looks like an innocuous system file
> and a snooping player is less likely to spot and delete the lock.

- The instant the button is pressed, `dset(0,1)` writes a permanent
  **launched** flag — *before* the klaxon even finishes, so quitting
  mid-detonation doesn't save you.
- On every future boot, `_init` reads that flag and drops straight to
  the dead **"this launcher is spent"** screen. No menu, no retry.

So a given install is genuinely **one-shot**. The only way to play
again is to delete that one save file (or reinstall the cart) — which
the player can't do from inside the game or, on a locked-down
handheld, at all. That's the intended cruelty.

> To re-arm it for testing on desktop, delete the `.p8d.txt` file above.

## Implementation notes
- **Colors**: PICO-8 has no true dark red, so this uses the standard
  convention — `red = 8`, `dred = 2` (dark-purple, reads as maroon).
- **3D buttons**: a drop shadow + dark-red rim/base + a raised red
  domed face + a pink gloss highlight; the dome sinks a few pixels
  while held.
- **Trefoil** drawn per-pixel: a center hub plus three 60°-wide blades
  (60° gaps) via `atan2`/radius tests, in dark-red.
- **Klaxon** is a two-tone sawtooth wail written straight to sfx RAM
  (`mksfx`, shared idiom with the other carts), retriggered through the
  detonation strobe.

## Validation
Authored on x86; this repo's PICO-8 binaries are the ARM
(Raspberry Pi / handheld) builds, so this cart must be run on the
device to validate (no SDL2 / qemu on the dev host). Reviewed by hand:
state machine, the arm→launch release guard (so the START press can't
roll over into an instant launch), and the persistent lock path.

# dist — handheld-ready carts (Knulli / RG Cube XX)

`pico8/` holds all 11 carts exported as **`.p8.png`** (the cartridge-
image format: a playable cart with a gameplay picture baked in), named
with the `RLE NN. …` namespace so they group and sort together in your
list. Numbers are zero-padded (`01`…`11`) so `10`/`11` sort after `09`
instead of after `1`.

```
pico8/
  RLE 01. Blob Artillery Duel.p8.png   ← cart (image embedded)
  …
  RLE 11. Explosion FX Lab.p8.png
  gamelist.xml                          ← names + descriptions + art
  images/
    RLE 01. Blob Artillery Duel.png    ← clean 128×128 thumbnail
    …
```

## How the image + name work
- **Name in the list:** comes from the filename (and is also set in
  `gamelist.xml` as `<name>`). The two lines printed on the cart art
  itself are the first two `--` comment lines in the cart code (the
  RLE title + "by claude").
- **Image:** two layers of safety —
  1. each `.p8.png` *is* a picture (the cart, with a real gameplay
     frame as its label), and
  2. `gamelist.xml` points each game's `<image>` at the matching clean
     screenshot in `images/`, which is what EmulationStation actually
     shows as the thumbnail. (Without a gamelist, ES usually shows the
     name but no art until you scrape — the gamelist removes that step.)

## Installing on Knulli
1. Copy the **contents of `pico8/`** (the 11 `.p8.png` files, the
   `gamelist.xml`, and the `images/` folder) into your PICO-8 roms
   folder on the SD card — on Knulli/Batocera that's:
   `/roms/pico8/`  (the system folder is `pico8`).
2. Refresh the game list (Start ▸ *Quit* ▸ *Restart EmulationStation*,
   or *Update gamelists*).
3. The 11 carts appear as `RLE 01 …` → `RLE 11 …` with thumbnails.

> If your PICO-8 setup expects raw `.p8` files instead of `.p8.png`,
> the originals live in `../games/NN-name/`. The `.p8.png` files here
> are the recommended form — they carry the art and still run.

## Regenerating
These are produced from the source carts in `../games/` by the export
pipeline described in `../NEXT.md` (capture a gameplay frame into the
cart's `__label__`, set the RLE title on the first two `--` lines, then
`pico8 cart.p8 -export name.p8.png`). Re-run it after changing a game
to refresh that cart's image.

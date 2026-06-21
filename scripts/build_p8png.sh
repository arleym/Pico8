#!/usr/bin/env bash
# Build handheld-ready .p8.png carts (+ previews + gamelist.xml) for
# Knulli / RG Cube XX, from the source carts in games/.
#
# For each cart it: captures a gameplay frame into the cart's __label__,
# rewrites the first two `--` comment lines to the "RLE NN. ..." title,
# then `pico8 cart.p8 -export name.p8.png`. Output lands in dist/pico8/.
#
# Needs the PICO-8 binary at pico-8/pico8_64 and (on this headless box)
# the staged SDL libs described in NEXT.md. Run from the repo root:
#   bash scripts/build_p8png.sh
set -euo pipefail
cd "$(dirname "$0")/.."

PICO=./pico-8/pico8_64
SDL=/tmp/sdl/ext
export LD_LIBRARY_PATH="$SDL/usr/lib/aarch64-linux-gnu:$SDL/usr/lib/aarch64-linux-gnu/sdl2-classic:$SDL/lib/aarch64-linux-gnu"
export SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy
chmod +x "$PICO"
LAB="$HOME/.lexaloffle/pico-8/carts/lab.p8l"

rm -rf dist/pico8; mkdir -p dist/pico8/images
# never-nuke locks itself via cartdata after one press; clear its save
# so the capture shows the live button, not the "spent" dead screen.
rm -f "$HOME/.lexaloffle/pico-8/cdata/rle_biosbackup.p8d.txt"
GL=dist/pico8/gamelist.xml
printf '<?xml version="1.0"?>\n<gameList>\n' > "$GL"

build_cart() { # cart nice capframe isfx desc
  local cart="$1" nice="$2" cap="$3" isfx="$4" desc="$5" drive=""
  [ "$isfx" = "1" ] && drive='btnp=function(b) return f==5 and b==4 end'
  # isfx=2: press twice (advance two menu screens) e.g. never-nuke
  [ "$isfx" = "2" ] && drive='btnp=function(b) return (f==5 or f==12) and b==4 end'
  cat > _cap.p8 <<EOF
pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
#include $cart
gi=_init gdr=_draw gupd=_update60
local f=0
-- #include pulls code only, not __gfx__; load the
-- real cart's sprite sheet so spr()-based carts
-- (e.g. 24) capture their sprites in the label.
function _init() reload(0,0,0x2000,"$cart") gi() end
function _update60()
 f+=1
 $drive
 gupd() gdr()
 if f==$cap then
  local hx="0123456789abcdef"
  for y=0,127 do
   local s=""
   for x=0,63 do
    local v=peek(0x6000+y*64+x)
    s=s..sub(hx,(v%16)+1,(v%16)+1)..sub(hx,flr(v/16)+1,flr(v/16)+1)
   end
   printh(s,"lab",y==0)
  end
  printh("CAPDONE") exit(0)
 end
end
EOF
  rm -f "$LAB"
  timeout 12 "$PICO" -x _cap.p8 >/dev/null 2>&1 || true
  [ "$(wc -l < "$LAB" 2>/dev/null || echo 0)" = "128" ] || { echo "!! capture failed: $nice"; return 1; }
  cp "$cart" _dist_tmp.p8
  NAME="$nice" perl -i -pe 'BEGIN{$c=0} if(/^--/ && $c<2){ $_ = $c==0 ? "-- $ENV{NAME}\n" : "-- by claude\n"; $c++ }' _dist_tmp.p8
  { printf '__label__\n'; cat "$LAB"; printf '\n'; } >> _dist_tmp.p8
  rm -f _out.p8.png _prev.png
  timeout 12 "$PICO" _dist_tmp.p8 -export _out.p8.png >/dev/null 2>&1 || true
  timeout 12 "$PICO" _dist_tmp.p8 -export "-l _prev.png" >/dev/null 2>&1 || true
  mv -f _out.p8.png "dist/pico8/$nice.p8.png"
  mv -f _prev.png "dist/pico8/images/$nice.png"
  printf '  <game>\n    <path>./%s.p8.png</path>\n    <name>%s</name>\n    <desc>%s</desc>\n    <image>./images/%s.png</image>\n    <developer>Claude</developer>\n  </game>\n' \
    "$nice" "$nice" "$desc" "$nice" >> "$GL"
  echo "ok: $nice"
}

build_cart games/01-artillery-duel/artillery_duel.p8 "RLE 01. Blob Artillery Duel" 24 0 "Two blobs, one bazooka, wind, destructible hills. The hot-seat 2-player MVP."
build_cart games/02-arsenal/arsenal.p8               "RLE 02. Blob Arsenal"         24 0 "Adds a bouncing fuse grenade and a weapon-select UI."
build_cart games/03-teams/teams.p8                   "RLE 03. Blob Teams"           24 0 "3v3 across a 256-wide world with a scrolling follow-camera."
build_cart games/04-procedural/procedural.p8         "RLE 04. Blob Procedural"      24 0 "Midpoint-displacement terrain, new every match, plus a live aiming-arc preview."
build_cart games/05-movement/movement.p8             "RLE 05. Blob Movement"        24 0 "Walk slopes and jump on a per-turn move budget before firing."
build_cart games/06-ai-opponent/ai_opponent.p8       "RLE 06. Blob Full Arsenal"    24 0 "Single-player AI that simulates shots to aim, plus a 1P/2P menu."
build_cart games/07-sudden-death/sudden_death.p8     "RLE 07. Blob Sudden Death"    24 0 "Rising-water sudden death plus a cluster bomb that rains bomblets."
build_cart games/08-jetpack/jetpack.p8               "RLE 08. Blob Jetpack"         24 0 "A fuel-limited jetpack with air control. Fly above the flood."
build_cart games/09-roguelike/delver.p8              "RLE 09. Deep Delver"          24 0 "Procedural turn-based roguelike with field-of-view and bump combat."
build_cart games/10-backrooms/backrooms.p8           "RLE 10. Backrooms Bloom"      24 0 "You are the monster: a mould deep in the Backrooms. Hunt the fleeing hazmat crews, spread your nest, and climb floor by floor to escape into reality."
build_cart games/11-fx-explosion/fx_explosion.p8     "RLE 11. Explosion FX Lab"     20 1 "A sandbox of five flying-pixels terrain-debris explosion variations."
build_cart games/12-clear-it/clear_it.p8             "RLE 12. Clear It"             12 0 "Blast the whole textured field away in as few hits as you can."
build_cart games/13-alien-hunt/alien_hunt.p8         "RLE 13. Alien Hunt"           70 0 "Duck-Hunt with UFOs: blast the saucers before five drift past."
build_cart games/14-alien-whack/alien_whack.p8       "RLE 14. Alien Whack"          70 0 "Whack-a-mole with aliens popping from holes; score in 30 seconds."
build_cart games/15-city-smash/city_smash.p8         "RLE 15. City Smash"           12 0 "Level a whole night-city skyline in as few blasts as you can."
build_cart games/16-bowling/bowling.p8               "RLE 16. Ridiculous Bowling"   12 0 "Top-down bowling where every round adds more pins, up to 100."
build_cart games/17-backrooms-lab/backrooms_lab.p8   "RLE 17. Backrooms Lab"        12 0 "A viewer for the Backrooms cast: bigger, more humanoid hazmat designs."
build_cart games/18-skill-bowling/skill_bowling.p8   "RLE 18. Skill Bowling"        12 0 "Bowling with a timed sweeping aim and a power sweet-spot; chain-react the rack."
build_cart games/19-drum-pads/drum_pads.p8           "RLE 19. Drum Pads"            12 0 "A grid of pads that play synth drum sounds: kit audition for a future looper."
build_cart games/20-2048/g2048.p8                    "RLE 20. 2048"                 12 0 "2048 with a 4x4 or 8x8 board: slide to merge equal tiles and double them."
build_cart games/21-letter-merge/letter_merge.p8     "RLE 21. Letter Merge"         12 0 "2048 up the alphabet (a+a=b...) so a tile always fits one cell."
build_cart games/22-never-nuke/never_nuke.p8         "RLE 22. Never Nuke"           24 2 "You run the button that launches every nuke. Your one job: never press it. Press it and the cart locks itself forever."
build_cart games/23-backrooms-zoom/backrooms_zoom.p8 "RLE 23. Backrooms Bloom 2x"   24 0 "Backrooms Bloom zoomed in 2x: you are a grey alien hunting stick-figure hazmat crews through the yellow halls. Same game, new look."
build_cart games/24-backrooms-sprites/backrooms_sprites.p8 "RLE 24. Backrooms Bloom 2x (sprites)" 24 0 "Backrooms Bloom 2x with sprite-sheet creatures (animated) instead of code-drawn -- a base for drawing your own. Same game."

printf '</gameList>\n' >> "$GL"
rm -f _cap.p8 _dist_tmp.p8
echo "done -> dist/pico8/"

pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- backrooms character lab
-- by claude
--
-- a viewer for the backrooms
-- cast: bigger, more humanoid
-- hazmat designs vs the tiny
-- in-game glyphs. left/right.

cast={
 {n="the mould",k="mould",
  desc="that's you."},
 {n="straggler",k="haz",suit=6,vis=1,
  g="h",gc=7,hp=2,yld=2,sight=5},
 {n="hazmat crew",k="haz",suit=10,vis=1,
  acc=9,g="h",gc=12,hp=3,yld=3,sight=6},
 {n="medic",k="med",suit=7,vis=12,
  g="+",gc=11,hp=4,yld=5,sight=6},
 {n="warden",k="war",suit=5,vis=12,
  g="w",gc=9,hp=6,yld=8,sight=7},
 {n="overseer",k="ovr",suit=14,vis=11,
  g="o",gc=14,hp=9,yld=12,sight=8},
}

function _init() sel=1 end

function _update60()
 if btnp(0) then sel=(sel-2)%#cast+1 end
 if btnp(1) then sel=sel%#cast+1 end
end

function draw_haz(cx,cy,c)
 local s=c.suit
 local tw=c.k=="war" and 9 or 7
 -- legs + boots
 rectfill(cx-6,cy+8,cx-2,cy+20,s)
 rectfill(cx+2,cy+8,cx+6,cy+20,s)
 rectfill(cx-6,cy+18,cx-2,cy+20,1)
 rectfill(cx+2,cy+18,cx+6,cy+20,1)
 -- torso
 rectfill(cx-tw,cy-4,cx+tw,cy+10,s)
 -- arms + gloves
 rectfill(cx-tw-3,cy-2,cx-tw,cy+8,s)
 rectfill(cx+tw,cy-2,cx+tw+3,cy+8,s)
 rectfill(cx-tw-3,cy+6,cx-tw,cy+8,1)
 rectfill(cx+tw,cy+6,cx+tw+3,cy+8,1)
 -- air tank
 rectfill(cx+tw+1,cy-2,cx+tw+3,cy+4,6)
 -- helmet + visor
 circfill(cx,cy-10,7,s)
 ovalfill(cx-4,cy-13,cx+4,cy-8,c.vis)
 pset(cx-2,cy-12,7)
 -- type details
 if c.k=="med" then
  rectfill(cx-1,cy-2,cx+1,cy+8,8)
  rectfill(cx-4,cy+1,cx+4,cy+3,8)
 elseif c.acc then
  rectfill(cx-tw,cy+4,cx+tw,cy+6,c.acc)
 elseif c.k=="war" then
  line(cx+tw+2,cy+2,cx+tw+5,cy-3,4)
 elseif c.k=="ovr" then
  line(cx,cy-17,cx,cy-21,s)
  pset(cx,cy-22,11)
  circ(cx,cy-10,7,11)
 end
end

function draw_mould_big(cx,cy)
 circfill(cx,cy+4,12,3)
 circfill(cx-7,cy+2,5,3)
 circfill(cx+7,cy+2,5,3)
 circfill(cx,cy,10,11)
 circfill(cx-5,cy-2,4,11)
 circfill(cx+6,cy-1,4,11)
 for i=1,8 do
  pset(cx-8+(i*5)%17,cy-5+(i*3)%11,3)
 end
 circfill(cx-4,cy-1,2,7)
 circfill(cx+4,cy-1,2,7)
 pset(cx-4,cy-1,0)
 pset(cx+4,cy-1,0)
 line(cx-3,cy+5,cx+3,cy+5,2)
 pset(cx-1,cy+6,2) pset(cx+1,cy+6,2)
 for i=-1,1 do
  local tx=cx+i*7
  line(tx,cy+14,tx+sin(time()+i)*2,cy+20,3)
 end
end

function _draw()
 cls(10)
 rectfill(0,0,127,8,4)
 rectfill(0,118,127,127,4)
 rect(0,0,127,127,4)
 local c=cast[sel]
 print("character lab",30,2,10)
 if c.k=="mould" then draw_mould_big(60,58)
 else draw_haz(60,54,c) end
 print(c.n,64-#c.n*2,88,7)
 if c.hp then
  print("hp"..c.hp.." yld"..c.yld.." sight"..c.sight,
   24,98,6)
 else
  print(c.desc,64-#c.desc*2,98,6)
 end
 -- the tiny in-game version
 print("in-game",96,14,5)
 if c.k=="mould" then
  circfill(108,28,3,3)
  circfill(108,27,2,11)
 else
  circfill(108,27,3,0)
  circ(108,27,3,5)
  print(c.g,107,25,c.gc)
 end
 print(sel.."/"..#cast,3,120,6)
 print("\139\145 browse cast",62,120,6)
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

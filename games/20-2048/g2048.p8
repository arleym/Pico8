pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- 2048
-- by claude
--
-- slide with the arrows; equal
-- tiles merge + double. choose a
-- 4x4 or 8x8 board at the start.

ver="v2.0"
tcols={6,7,10,9,8,14,12,11,3,15,4,13}
-- sfx modes (cycled in the menu)
sfxnames={"off","bloops","drum 1","drum 2","drum 3"}

function _init()
 cartdata("rle_2048_8")
 init_sfx()
 sfxmode=1    -- bloops by default
 shifthold=true -- hold-to-shift vs one-per-press
 bigboard=true  -- 8x8 (false=4x4)
 scene="select"
 menu=false msel=0 drumt=0
 pa=0
end

-- begin a game on the chosen board.
function start()
 n=bigboard and 8 or 4
 cs=bigboard and 14 or 28
 ox=8
 oy=bigboard and 16 or 24
 best=dget(bigboard and 1 or 0)
 grid={}
 for i=0,n*n-1 do grid[i]=0 end
 score=0 over=false cheated=false cheats=0
 addtile() addtile()
end

function init_sfx()
 mksfx(0,3,{{20,4,3,0}})
 mksfx(1,3,{{28,4,4,0},{35,4,4,0}})       -- merge bloop
 mksfx(2,10,{{20,2,4,0},{14,2,4,0},{8,2,3,0}}) -- game over
 -- drum kit (noise) for the drum modes
 mksfx(3,2,{{8,6,7,0},{2,6,5,0}})         -- kick
 mksfx(4,2,{{26,6,6,0},{18,6,4,0}})       -- snare
 mksfx(5,1,{{45,6,4,0}})                  -- hat
end

-- play the right sound for a move,
-- per the selected sfx mode.
-- merged>0 means at least one merge.
function move_sfx(dir,merged)
 if sfxmode==0 then return
 elseif sfxmode==1 then
  if merged>0 then sfx(1) end          -- bloops: every merge
 elseif sfxmode==2 then
  sfx(3+flr(rnd(3)))                    -- drum 1: random hit
 elseif sfxmode==3 then
  sfx(dir<2 and 3 or 4)                 -- drum 2: x=kick y=snare
 elseif sfxmode==4 then
  sfx(drumt%2==0 and 3 or 5) drumt+=1   -- drum 3: alt kick/hat
 end
end

function addtile()
 local e={}
 for i=0,n*n-1 do
  if grid[i]==0 then add(e,i) end
 end
 if #e==0 then return end
 grid[e[1+flr(rnd(#e))]]=rnd()<0.9 and 1 or 2
end

-- slide one line of values toward
-- index 1; merge equals once.
-- returns line, gain, did-a-merge.
function slideline(l)
 local c={}
 for v in all(l) do
  if v!=0 then add(c,v) end
 end
 local r={} local i=1 local gain=0 local merged=0
 while i<=#c do
  if i<#c and c[i]==c[i+1] then
   local nv=c[i]+1
   add(r,nv) gain+=nv merged+=1
   i+=2
  else add(r,c[i]) i+=1 end
 end
 while #r<n do add(r,0) end
 return r,gain,merged
end

function move(dir)
 local mv=false local tg=0 local merged=0
 for k=0,n-1 do
  local idx={}
  for j=0,n-1 do
   local x,y
   if dir==0 then x=j y=k
   elseif dir==1 then x=n-1-j y=k
   elseif dir==2 then x=k y=j
   else x=k y=n-1-j end
   add(idx,x+y*n)
  end
  local vals={}
  for ix in all(idx) do add(vals,grid[ix]) end
  local r,gain,gm=slideline(vals)
  tg+=gain merged+=gm
  for j=1,n do
   if grid[idx[j]]!=r[j] then mv=true end
   grid[idx[j]]=r[j]
  end
 end
 if mv then
  -- clamp the score: pico-8 ints max
  -- at 32767, then wrap to negative.
  score=min(score+tg,32767)
  -- cheated runs never set the best.
  if best<score and not cheated then
   best=score dset(bigboard and 1 or 0,best)
  end
  move_sfx(dir,merged)
  addtile()
  if not canmove() then
   over=true
   if sfxmode==1 then sfx(2) end
  end
 end
end

function canmove()
 for i=0,n*n-1 do
  if grid[i]==0 then return true end
 end
 for y=0,n-1 do
  for x=0,n-1 do
   local v=grid[x+y*n]
   if x<n-1 and grid[x+1+y*n]==v then return true end
   if y<n-1 and grid[x+(y+1)*n]==v then return true end
  end
 end
 return false
end

-->8
-- cheats (hide the score)

-- re-sort every tile descending and
-- lay them out radiating from the
-- top-left corner (biggest at corner,
-- smallest/zeros furthest away).
function cheat_resort()
 cheated=true cheats+=1
 local vals={}
 for i=0,n*n-1 do add(vals,grid[i]) end
 sortdesc(vals)
 -- cells ordered by manhattan distance
 -- from the corner (the radiation)
 local cells={}
 for d=0,2*(n-1) do
  for y=0,n-1 do
   local x=d-y
   if x>=0 and x<n then add(cells,x+y*n) end
  end
 end
 for k=1,#cells do grid[cells[k]]=vals[k] end
end

function sortdesc(a)
 for i=2,#a do
  local v=a[i] local j=i-1
  while j>=1 and a[j]<v do
   a[j+1]=a[j] j-=1
  end
  a[j+1]=v
 end
end

-- overflow-safe label (pico-8
-- maxes near 32767, so never
-- compute 2^level directly past
-- ~14).
function tiletext(v)
 if v<10 then return ""..(2^v)
 elseif v<20 then return (2^(v-10)).."k"
 elseif v<30 then return (2^(v-20)).."m"
 else return "2^"..v end
end

-->8
-- update

function _update60()
 if scene=="select" then
  update_select()
 else
  update_play()
 end
 -- remember arrow state for the
 -- one-per-press (manual) shift mode.
 pa=0
 for d=0,3 do if btn(d) then pa+=2^d end end
end

function update_select()
 -- up/down or left/right toggles
 if btnp(0) or btnp(1) or btnp(2) or btnp(3) then
  bigboard=not bigboard sfx(0)
 end
 if btnp(4) or btnp(5) then
  start() scene="play"
 end
end

-- true if direction d should move now.
-- hold mode uses btnp's auto-repeat;
-- manual mode fires only on a fresh
-- press (rising edge).
function pressed(d)
 if shifthold then return btnp(d) end
 return btn(d) and band(pa,2^d)==0
end

function update_play()
 if over then
  if btnp(4) or btnp(5) then start() end
  if btnp(2) or btnp(3) then scene="select" end
  return
 end
 if menu then update_menu() return end
 -- \151 (z) opens the menu
 if btnp(4) then menu=true msel=0 return end
 for d=0,3 do
  if pressed(d) then move(d) break end
 end
end

-- menu: up/down select a row,
-- left/right (or \142) change a value
-- / fire a cheat, \151 back out.
function update_menu()
 if btnp(4) then menu=false return end
 if btnp(2) then msel=(msel+3)%4 end
 if btnp(3) then msel=(msel+1)%4 end
 if msel==0 then
  if btnp(1) or btnp(5) then sfxmode=(sfxmode+1)%5 end
  if btnp(0) then sfxmode=(sfxmode+4)%5 end
 elseif msel==1 then
  if btnp(0) or btnp(1) or btnp(5) then
   shifthold=not shifthold
  end
 elseif btnp(5) then
  if msel==2 then cheat_resort() menu=false
  else menu=false end
 end
end

-->8
-- draw

function _draw()
 if scene=="select" then
  draw_select() return
 end
 cls(1)
 print("2048  "..n.."x"..n,2,2,7)
 print("\151menu",102,2,5)
 if cheated then
  print("cheat! x"..cheats,2,9,8)
 else
  print("score "..score,2,9,6)
  print("best "..best,88,9,6)
 end
 for i=0,n*n-1 do
  local x=i%n local y=flr(i/n)
  local px=ox+x*cs local py=oy+y*cs
  local v=grid[i]
  rectfill(px,py,px+cs-3,py+cs-3,
   v==0 and 5 or tcols[(v-1)%#tcols+1])
  if v>0 then
   local t=tiletext(v)
   print(t,px+(cs-2)/2-#t*2,py+(cs-2)/2-2,0)
  end
 end
 if over then
  rectfill(20,52,108,80,0)
  rect(20,52,108,80,8)
  print("game over",46,58,8)
  print("\142 retry",30,68,6)
  print("\139\145 menu",70,68,6)
 end
 if menu then draw_menu() end
end

function draw_select()
 cls(1)
 print("2048",50,30,7)
 print(ver,108,2,5)
 print("choose board",36,52,6)
 local r4=not bigboard
 local r8=bigboard
 print("4x4",40,68,r4 and 10 or 5)
 print("8x8",76,68,r8 and 10 or 5)
 if r4 then rect(37,66,55,76,10)
 else rect(73,66,91,76,10) end
 print("\139\145 or \148\131 to switch",18,92,6)
 print("\142 / \151 to start",30,102,6)
end

function draw_menu()
 rectfill(10,22,118,104,0)
 rect(10,22,118,104,7)
 print("menu",14,26,7)
 local rows={
  "sfx:<"..sfxnames[sfxmode+1]..">",
  "shift:<"..(shifthold and "hold" or "manual")..">",
  "cheat: radiate corner",
  "close",
 }
 for i=0,3 do
  local y=40+i*12
  local sel=i==msel
  if sel then print(">",14,y,10) end
  print(rows[i+1],22,y,sel and 10 or 6)
 end
 print("\142 pick  \151 close",14,96,5)
end

function mksfx(i,s,ns)
 local b=0x3200+i*68
 memset(b,0,68) poke(b+65,s)
 for j=1,#ns do local n=ns[j]
  local v=n[1]+n[2]*64+n[3]*512+n[4]*4096
  poke(b+(j-1)*2,v%256)
  poke(b+(j-1)*2+1,flr(v/256)) end
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

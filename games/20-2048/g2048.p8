pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- 2048 (8x8)
-- by claude
--
-- slide with the arrows; equal
-- tiles merge + double. a big
-- 8x8 board. arrows to move.

n=8
tcols={6,7,10,9,8,14,12,11,3,15,4,13}

function _init()
 cartdata("claude_2048_8")
 best=dget(0)
 init_sfx()
 start()
end

function start()
 grid={}
 for i=0,n*n-1 do grid[i]=0 end
 score=0 over=false
 addtile() addtile()
end

function init_sfx()
 mksfx(0,3,{{20,4,3,0}})
 mksfx(1,3,{{28,4,4,0},{35,4,4,0}})
 mksfx(2,10,{{20,2,4,0},{14,2,4,0},{8,2,3,0}})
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
function slideline(l)
 local c={}
 for v in all(l) do
  if v!=0 then add(c,v) end
 end
 local r={} local i=1 local gain=0 local mx=0
 while i<=#c do
  if i<#c and c[i]==c[i+1] then
   local nv=c[i]+1
   add(r,nv) gain+=nv
   if nv>mx then mx=nv end
   i+=2
  else add(r,c[i]) i+=1 end
 end
 while #r<n do add(r,0) end
 return r,gain,mx
end

function move(dir)
 local mv=false local tg=0 local mmax=0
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
  local r,gain,gmx=slideline(vals)
  tg+=gain
  if gmx>mmax then mmax=gmx end
  for j=1,n do
   if grid[idx[j]]!=r[j] then mv=true end
   grid[idx[j]]=r[j]
  end
 end
 if mv then
  score+=tg
  if best<score then best=score dset(0,best) end
  -- stay silent until a merge makes a
  -- 1024+ tile (exponent>=10).
  if mmax>=10 then sfx(1) end
  addtile()
  if not canmove() then over=true sfx(2) end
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

function _update60()
 if over then
  if btnp(4) or btnp(5) then start() end
  return
 end
 if btnp(0) then move(0)
 elseif btnp(1) then move(1)
 elseif btnp(2) then move(2)
 elseif btnp(3) then move(3) end
end

function _draw()
 cls(1)
 print("2048  8x8",2,2,7)
 print("score "..score,2,9,6)
 print("best "..best,88,9,6)
 local ox,oy=8,16
 for i=0,n*n-1 do
  local x=i%n local y=flr(i/n)
  local px=ox+x*14 local py=oy+y*14
  local v=grid[i]
  rectfill(px,py,px+11,py+11,
   v==0 and 5 or tcols[(v-1)%#tcols+1])
  if v>0 then
   local t=tiletext(v)
   print(t,px+6-#t*2,py+4,0)
  end
 end
 if over then
  rectfill(20,54,108,78,0)
  rect(20,54,108,78,8)
  print("game over",46,60,8)
  print("\142 retry",48,70,6)
 end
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

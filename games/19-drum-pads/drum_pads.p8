pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- drum pads
-- a looper prototype (step 1)
-- by claude
--
-- a grid of pads that make drum
-- sounds. arrows pick a pad,
-- z/x hits it. just here to
-- audition the kit before we
-- build a looper around it.

names={"kick","snare","hat","o-hat",
 "tom","clap","bell","crash"}
pcols={2,8,12,13,4,14,9,10}

function _init()
 init_sfx()
 sel=0
 flash={}
 for i=0,7 do flash[i]=0 end
end

function init_sfx()
 mksfx(0,2,{{16,1,6,3},{4,1,5,3}})       -- kick
 mksfx(1,3,{{28,6,6,0},{18,6,4,5}})      -- snare
 mksfx(2,1,{{43,6,3,5}})                 -- hat
 mksfx(3,2,{{43,6,4,5},{41,6,3,5},{38,6,2,5}}) -- open hat
 mksfx(4,3,{{22,0,6,3},{13,0,5,3}})      -- tom
 mksfx(5,2,{{30,6,5,5},{27,6,5,5}})      -- clap
 mksfx(6,3,{{32,3,5,0},{37,3,5,0}})      -- bell
 mksfx(7,4,{{45,6,5,5},{40,6,4,5},{33,6,3,5},{26,6,2,5}}) -- crash
end

function hit(i)
 sfx(i)
 flash[i]=8
end

function _update60()
 local c=sel%4 local r=flr(sel/4)
 if btnp(0) and c>0 then sel-=1 end
 if btnp(1) and c<3 then sel+=1 end
 if btnp(2) and r>0 then sel-=4 end
 if btnp(3) and r<1 then sel+=4 end
 if btnp(4) or btnp(5) then hit(sel) end
 for i=0,7 do
  if flash[i]>0 then flash[i]-=1 end
 end
end

function _draw()
 cls(1)
 print("drum pads",40,4,7)
 print("audition the kit",28,12,5)
 for i=0,7 do
  local c=i%4 local r=flr(i/4)
  local x=5+c*30
  local y=26+r*44
  local f=flash[i]>0
  local nm=names[i+1]
  local bg=f and 7 or pcols[i+1]
  rectfill(x,y,x+26,y+38,bg)
  rect(x,y,x+26,y+38,f and 10 or 0)
  if i==sel then
   rect(x-2,y-2,x+28,y+40,7)
  end
  print(nm,x+13-#nm*2,y+16,f and 0 or 7)
 end
 print("\139\145\148\131 pick   \142 hit",24,118,6)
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

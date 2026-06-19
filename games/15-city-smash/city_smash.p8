pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- city smash!
-- a game 11 fx toy
-- by claude
--
-- level the whole skyline.
-- flatten every building in as
-- few blasts as you can.
-- arrows aim, z blast.

bcols={6,13,5,4}

function _init()
 cartdata("claude_citysmash")
 best=dget(0)
 init_sfx()
 start()
end

function start()
 bake_city()
 total=count_solid()
 remaining=total
 blasts=0 cleared=false
 cx=64 cy=64
 parts={} rings={}
end

function init_sfx()
 mksfx(0,6,{{38,6,6,3},{26,6,6,0},{16,6,5,0},{8,6,4,5}})
 mksfx(1,9,{{31,4,5,0},{38,4,5,0},{45,4,6,0},{52,4,6,0}})
end

function tpix(x,y)
 local b=peek(0x8000+y*128+flr(x/2))
 if x%2==0 then return b%16 end
 return flr(b/16)
end

function bake_city()
 cls(0)
 -- a few stars in the night sky
 for i=1,30 do pset(rnd(128),rnd(90),5) end
 rectfill(0,116,127,127,5) -- street
 local x=2
 while x<126 do
  local bw=8+flr(rnd(13))
  local bh=22+flr(rnd(70))
  local bx2=min(125,x+bw)
  local top=mid(8,116-bh,108)
  local bc=bcols[flr(rnd(4))+1]
  rectfill(x,top,bx2,115,bc)
  -- windows
  for wy=top+3,113,5 do
   for wx=x+2,bx2-2,4 do
    pset(wx,wy,rnd()<0.55 and
     (rnd()<0.5 and 10 or 9) or 1)
   end
  end
  x=bx2+1+flr(rnd(4))
 end
 memcpy(0x8000,0x6000,0x2000)
end

function carve_buf(x,y,r)
 memcpy(0x6000,0x8000,0x2000)
 for yy=max(0,y-r),min(127,y+r) do
  for xx=max(0,x-r),min(127,x+r) do
   if (xx-x)^2+(yy-y)^2<=r*r then
    pset(xx,yy,0)
   end
  end
 end
 memcpy(0x8000,0x6000,0x2000)
end

function solid(x,y)
 x=flr(x) y=flr(y)
 if x<0 or x>127 or y<0 or y>127 then
  return false
 end
 return tpix(x,y)!=0
end

function count_solid()
 local n=0
 for y=0,127,2 do
  for x=0,127,2 do
   if tpix(x,y)!=0 then n+=1 end
  end
 end
 return n
end

function detonate()
 local x,y=flr(cx),flr(cy)
 local cols={}
 for i=1,10 do
  local sx,sy=x+rnd(20)-10,y+rnd(20)-10
  if solid(sx,sy) then
   add(cols,tpix(flr(sx),flr(sy)))
  end
 end
 if #cols==0 then cols={6,5,13} end
 carve_buf(x,y,15)
 boom(x,y,15,cols)
 blasts+=1
 remaining=count_solid()
 if remaining<=0 and not cleared then
  cleared=true
  if best==0 or blasts<best then
   best=blasts dset(0,best)
  end
  sfx(1)
 end
end

function _update60()
 upd_fx()
 if cleared then
  if btnp(4) or btnp(5) then start() end
  return
 end
 if btn(0) then cx=max(2,cx-2) end
 if btn(1) then cx=min(125,cx+2) end
 if btn(2) then cy=max(2,cy-2) end
 if btn(3) then cy=min(125,cy+2) end
 if btnp(4) then detonate() end
end

function _draw()
 memcpy(0x6000,0x8000,0x2000)
 draw_fx()
 if not cleared then
  line(cx-3,cy,cx+3,cy,8)
  line(cx,cy-3,cx,cy+3,8)
  circ(cx,cy,4,8)
 end
 rectfill(0,0,127,6,0)
 local pct=flr(100*(1-remaining/total))
 print("city smash",2,1,8)
 print(pct.."%",64,1,7)
 print("hits"..blasts,92,1,6)
 if cleared then
  rectfill(18,44,110,82,0)
  rect(18,44,110,82,11)
  print("city leveled!",36,50,11)
  print(blasts.." blasts",43,60,7)
  print("best "..(best>0 and best.."" or "--"),
   40,68,6)
  print("\142 play again",36,76,5)
 end
end
-->8
-- shared explosion engine
-- (lifted from the game 11 lab)
g=0.12
parts={} rings={}
sparkr={5,5,2,4,8,9,10,7}
smoker={1,1,5,5,6,6,13,7,7}
function emit(x,y,vx,vy,c,life,k)
 if #parts>240 then return end
 add(parts,{x=x,y=y,vx=vx,vy=vy,
  c=c,life=life,ml=life,k=k})
end
function pick(t) return t[1+flr(rnd(#t))] end
-- one explosion: flash ring +
-- a random one of 5 debris styles
function boom(x,y,r,cols)
 cols=cols or {8,9,10,2}
 add(rings,{x=x,y=y,r=2,mr=r+8,t=1})
 spawn(1+flr(rnd(5)),x,y,r,cols)
 sfx(0)
end
function spawn(m,x,y,r,cols)
 if m==1 then
  for i=1,40 do local a=rnd(0.5) local s=0.6+rnd(3)
   emit(x,y,cos(a)*s,sin(a)*s,pick(cols),26+rnd(24),"d") end
 elseif m==2 then
  for i=1,20 do local a=rnd(0.5) local s=0.8+rnd(2.6)
   emit(x,y,cos(a)*s,sin(a)*s,pick(cols),50+rnd(30),"c") end
  smoke(x,y,4)
 elseif m==3 then
  for i=1,28 do local a=rnd() local s=0.4+rnd(2.4)
   emit(x,y,cos(a)*s,sin(a)*s,pick({7,10,9,8}),14+rnd(14),"s") end
  smoke(x,y,5)
 elseif m==4 then
  for i=1,36 do local a=rnd() local s=1.4+rnd(1.6)
   emit(x,y,cos(a)*s,sin(a)*s,pick(cols),22+rnd(18),"d") end
  smoke(x,y,4)
 else
  for i=1,30 do local a=rnd(0.5) local s=0.5+rnd(3)
   emit(x,y,cos(a)*s,sin(a)*s,pick(cols),36+rnd(34),"c") end
  for i=1,12 do local a=rnd() local s=0.3+rnd(1.8)
   emit(x,y,cos(a)*s,sin(a)*s,pick({7,10,9}),10+rnd(10),"s") end
  smoke(x,y,5)
 end
end
function smoke(x,y,n)
 for i=1,n do emit(x+rnd(8)-4,y-rnd(4),
  rnd(0.6)-0.3,-0.3-rnd(0.5),7,36+rnd(26),"m") end
end
function upd_fx()
 for p in all(parts) do
  p.life-=1
  if p.k=="m" then p.x+=p.vx p.y+=p.vy p.vx*=0.96
  elseif p.k=="s" then p.vy+=g*0.4 p.x+=p.vx p.y+=p.vy
  elseif p.k=="c" then
   p.vy+=g
   if solid(p.x+p.vx,p.y) then p.vx=-p.vx*0.4 end
   p.x+=p.vx
   if solid(p.x,p.y+p.vy) then
    p.vy=-p.vy*0.35 p.vx*=0.7
    if abs(p.vy)<0.4 then p.vy=0 end
   else p.y+=p.vy end
  else p.vy+=g p.x+=p.vx p.y+=p.vy
   if solid(p.x,p.y) then p.life=0 end end
  if p.life<=0 or p.y>134 then del(parts,p) end
 end
 for rg in all(rings) do
  rg.r+=2 rg.t+=1
  if rg.r>=rg.mr then del(rings,rg) end
 end
end
function pcol(p)
 if p.k=="s" then return rampcol(sparkr,p.life,p.ml)
 elseif p.k=="m" then return rampcol(smoker,p.life,p.ml)
 elseif p.k=="d" and p.life<6 then return 5 end
 return p.c
end
function rampcol(t,life,ml)
 local i=1+flr((1-life/ml)*(#t-1))
 return t[mid(i,1,#t)]
end
function draw_fx()
 for rg in all(rings) do
  circ(rg.x,rg.y,rg.r,7)
  if rg.r<rg.mr*0.6 then
   circfill(rg.x,rg.y,rg.r-2,rg.t%2==0 and 10 or 9)
  end
 end
 for p in all(parts) do
  local c=pcol(p)
  if p.k=="c" then rectfill(p.x,p.y,p.x+1,p.y+1,c)
  else pset(p.x,p.y,c) end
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

pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- explosion fx lab
-- by claude
--
-- prototyping the "flying
-- pixels" terrain-debris look
-- from worms united.
-- x: cycle variation
-- z: detonate at cursor
-- arrows: move cursor

modes={
 "dirt burst",
 "clods + bounce",
 "fireball",
 "shockwave",
 "classic blobs",
}
mode=5
g=0.12

function _init()
 hgt={}
 for x=0,127 do
  hgt[x]=78+sin(x*0.012)*8+sin(x*0.05)*4
  hgt[x]=flr(hgt[x])
 end
 craters={}
 parts={}
 rings={}
 cx=64 cy=40
 init_sfx()
 bake()
end

-- terrain --------------------

-- color of solid terrain at a
-- depth below the surface
function terr_color(x,y)
 local d=y-hgt[x]
 if d<0 then return 12 end -- sky
 if d<1 then return 11 end -- grass hi
 if d<3 then return 3 end  -- grass
 if d<8 then return 4 end  -- dirt
 if (x*7+y*13)%17==0 then return 9 end
 return 2 -- deep dirt + flecks
end

function solid(x,y)
 x=flr(x) y=flr(y)
 if x<0 or x>127 or y<0 or y>127 then
  return false
 end
 if y<hgt[x] then return false end
 for c in all(craters) do
  if (x-c.x)^2+(y-c.y)^2<=c.r*c.r then
   return false
  end
 end
 return true
end

-- rasterise the whole terrain
-- into a buffer at 0x8000 once,
-- so each frame can restore it
-- cheaply with a single memcpy.
function bake()
 cls(12)
 for x=0,127 do
  for y=hgt[x],127 do
   pset(x,y,terr_color(x,y))
  end
 end
 memcpy(0x8000,0x6000,0x2000)
end

-- carve one crater into the
-- baked buffer incrementally
-- (o(r^2), not o(screen)).
function carve_buf(x,y,r)
 memcpy(0x6000,0x8000,0x2000)
 for yy=max(0,y-r),min(127,y+r) do
  for xx=max(0,x-r),min(127,x+r) do
   if (xx-x)^2+(yy-y)^2<=r*r then
    pset(xx,yy,12)
   end
  end
 end
 memcpy(0x8000,0x6000,0x2000)
end

-->8
-- explosion + particles

function detonate(x,y,r)
 -- sample the dirt that will fly
 local cols={}
 for i=1,12 do
  local a,d=rnd(),rnd(r)
  local sx=x+cos(a)*d
  local sy=y+sin(a)*d
  if solid(sx,sy) then
   add(cols,terr_color(flr(sx),flr(sy)))
  end
 end
 if #cols==0 then cols={4,2,9} end
 add(craters,{x=x,y=y,r=r})
 -- only recent craters matter for
 -- collision; cap the list so
 -- solid() stays cheap.
 if #craters>24 then del(craters,craters[1]) end
 carve_buf(x,y,r)
 add(rings,{x=x,y=y,r=2,mr=r+8,t=1})
 spawn(mode,x,y,r,cols)
 sfx(0)
end

function pick(t) return t[1+flr(rnd(#t))] end

-- emit a particle
function emit(x,y,vx,vy,c,life,k)
 add(parts,{x=x,y=y,vx=vx,vy=vy,
  c=c,life=life,ml=life,k=k})
end

function spawn(m,x,y,r,cols)
 if m==1 then -- dirt burst
  for i=1,46 do
   local a=rnd(0.5)        -- upper arc
   local s=0.6+rnd(3)
   emit(x,y,cos(a)*s,sin(a)*s,
    pick(cols),28+rnd(26),"dirt")
  end
 elseif m==2 then -- clods+bounce
  for i=1,22 do
   local a=rnd(0.5)
   local s=0.8+rnd(2.6)
   emit(x,y,cos(a)*s,sin(a)*s,
    pick(cols),60+rnd(40),"chunk")
  end
  smoke(x,y,4)
 elseif m==3 then -- fireball
  for i=1,30 do
   local a=rnd()
   local s=0.4+rnd(2.4)
   emit(x,y,cos(a)*s,sin(a)*s,
    pick({7,10,9,8}),16+rnd(16),"spark")
  end
  smoke(x,y,6)
 elseif m==4 then -- shockwave
  for i=1,40 do
   local a=rnd()           -- full radial
   local s=1.4+rnd(1.6)
   emit(x,y,cos(a)*s,sin(a)*s,
    pick(cols),24+rnd(20),"dirt")
  end
  smoke(x,y,5)
 else -- classic worms-style
  for i=1,36 do
   local a=rnd(0.5)
   local s=0.5+rnd(3.2)
   emit(x,y,cos(a)*s,sin(a)*s,
    pick(cols),40+rnd(50),"chunk")
  end
  for i=1,14 do
   local a=rnd()
   local s=0.3+rnd(1.8)
   emit(x,y,cos(a)*s,sin(a)*s,
    pick({7,10,9}),10+rnd(12),"spark")
  end
  smoke(x,y,6)
 end
end

function smoke(x,y,n)
 for i=1,n do
  emit(x+rnd(8)-4,y-rnd(4),
   rnd(0.6)-0.3,-0.3-rnd(0.5),
   7,40+rnd(30),"smoke")
 end
end

function update_parts()
 for p in all(parts) do
  p.life-=1
  if p.k=="smoke" then
   p.x+=p.vx p.y+=p.vy
   p.vx*=0.96
  elseif p.k=="spark" then
   p.vy+=g*0.4
   p.x+=p.vx p.y+=p.vy
  elseif p.k=="chunk" then
   p.vy+=g
   if solid(p.x+p.vx,p.y) then
    p.vx=-p.vx*0.4
   end
   p.x+=p.vx
   if solid(p.x,p.y+p.vy) then
    p.vy=-p.vy*0.35
    p.vx*=0.7
    if abs(p.vy)<0.4 then p.vy=0 end
   else
    p.y+=p.vy
   end
  else -- dirt: fly then get absorbed
   p.vy+=g
   p.x+=p.vx p.y+=p.vy
   if solid(p.x,p.y) then p.life=0 end
  end
  if p.life<=0 or p.y>128
  or p.x<-2 or p.x>129 then
   del(parts,p)
  end
 end
 for rg in all(rings) do
  rg.r+=2 rg.t+=1
  if rg.r>=rg.mr then del(rings,rg) end
 end
end

-->8
-- loop + draw

function _update60()
 if btn(0) then cx=max(2,cx-1.5) end
 if btn(1) then cx=min(125,cx+1.5) end
 if btn(2) then cy=max(8,cy-1.5) end
 if btn(3) then cy=min(120,cy+1.5) end
 if btnp(5) then mode=mode%#modes+1 end
 if btnp(4) then detonate(flr(cx),flr(cy),10) end
 update_parts()
end

-- fade a particle's colour as
-- it ages (cheap ramp tables)
sparkr={5,5,2,4,8,9,10,7}
smoker={1,1,5,5,6,6,13,7,7}

function pcol(p)
 if p.k=="spark" then
  return rampcol(sparkr,p.life,p.ml)
 elseif p.k=="smoke" then
  return rampcol(smoker,p.life,p.ml)
 elseif p.k=="dirt" and p.life<6 then
  return 5
 end
 return p.c
end

function rampcol(r,life,ml)
 local i=1+flr((1-life/ml)*(#r-1))
 return r[mid(1,i,#r)]
end

function _draw()
 -- restore baked terrain
 memcpy(0x6000,0x8000,0x2000)
 -- explosion flash rings
 for rg in all(rings) do
  circ(rg.x,rg.y,rg.r,7)
  if rg.r<rg.mr*0.6 then
   circfill(rg.x,rg.y,rg.r-2,
    rg.t%2==0 and 10 or 9)
  end
 end
 -- particles
 for p in all(parts) do
  local c=pcol(p)
  if p.k=="chunk" then
   rectfill(p.x,p.y,p.x+1,p.y+1,c)
  else
   pset(p.x,p.y,c)
  end
 end
 -- cursor
 line(cx-3,cy,cx+3,cy,8)
 line(cx,cy-3,cx,cy+3,8)
 circ(cx,cy,4,8)
 -- hud
 rectfill(0,0,127,6,0)
 print(mode..": "..modes[mode],2,1,7)
 rectfill(0,121,127,127,0)
 print("\151mode \142boom \139\145\148\131move",
  2,122,6)
 print("p:"..#parts,108,122,5)
end
function mksfx(i,s,ns)
 local b=0x3200+i*68
 memset(b,0,68) poke(b+65,s)
 for j=1,#ns do
  local n=ns[j]
  local v=n[1]+n[2]*64+n[3]*512+n[4]*4096
  poke(b+(j-1)*2,v%256)
  poke(b+(j-1)*2+1,flr(v/256))
 end
end
function init_sfx()
 -- boom: noise, high->low, fading
 mksfx(0,6,{{38,6,6,3},{26,6,6,0},{16,6,5,0},{8,6,4,5}})
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- alien hunt
-- a game 11 fx toy
-- by claude
--
-- blast the ufos out of the sky
-- before 5 of them slip past.
-- arrows aim, z blast.

shipcols={6,13,14,3,12}

function _init()
 cartdata("rle_alienhunt")
 best=dget(0)
 init_sfx()
 state="title" infinite=false
end

function start()
 ships={} parts={} rings={}
 score=0 misses=0
 cx=64 cy=64 spawnt=40
 state="play"
 stars={}
 for i=1,40 do
  add(stars,{x=rnd(128),y=rnd(112),
   c=pick({5,6,7})})
 end
end

function init_sfx()
 mksfx(0,6,{{38,6,6,3},{26,6,6,0},{16,6,5,0},{8,6,4,5}})
 mksfx(1,7,{{36,4,5,0},{43,4,6,0},{50,4,6,0}})
 mksfx(2,8,{{18,2,3,0}})
 mksfx(3,12,{{24,2,5,0},{18,2,4,0},{10,2,4,0}})
end

-- debris settles on the ground
function solid(x,y) return y>=118 end

function dist(ax,ay,bx,by)
 return sqrt((ax-bx)^2+(ay-by)^2)
end

function spawn_ship()
 local lr=rnd()<0.5
 local sp=0.7+rnd(0.6)+score*0.02
 add(ships,{
  x=lr and -10 or 138,
  y=12+rnd(56),
  vx=lr and sp or -sp,
  c=pick(shipcols),
  t=rnd(100)
 })
end

function detonate()
 boom(cx,cy,12)
 for s in all(ships) do
  if dist(s.x,s.y,cx,cy)<14 then
   boom(s.x,s.y,9,{s.c,7,10})
   del(ships,s)
   score+=1
   sfx(1)
  end
 end
end

function _update60()
 upd_fx()
 if state=="title" then
  if btnp(0) or btnp(1) or btnp(2) or btnp(3) then infinite=not infinite end
  if btnp(4) or btnp(5) then start() end
  return
 end
 if state=="over" then
  if btnp(4) or btnp(5) then state="title" end
  return
 end
 if btn(0) then cx=max(2,cx-3) end
 if btn(1) then cx=min(125,cx+3) end
 if btn(2) then cy=max(8,cy-3) end
 if btn(3) then cy=min(116,cy+3) end
 if btnp(4) or btnp(5) then detonate() end
 spawnt-=1
 if spawnt<=0 then
  spawn_ship()
  spawnt=max(24,50-score)
 end
 for s in all(ships) do
  s.x+=s.vx s.t+=1
  if s.x<-14 or s.x>142 then
   del(ships,s) misses+=1 sfx(2)
   if misses>=5 and not infinite then
    state="over" sfx(3)
    if score>best then best=score dset(0,best) end
   end
  end
 end
end

function _draw()
 if state=="title" then draw_title() return end
 cls(1)
 for st in all(stars) do pset(st.x,st.y,st.c) end
 rectfill(0,118,127,127,3)
 rectfill(0,118,127,119,11)
 for s in all(ships) do draw_ship(s) end
 draw_fx()
 line(cx-4,cy,cx-1,cy,8)
 line(cx+1,cy,cx+4,cy,8)
 line(cx,cy-4,cx,cy-1,8)
 line(cx,cy+1,cx,cy+4,8)
 circ(cx,cy,4,8)
 print("score "..score,2,2,7)
 print("best "..best,86,2,6)
 print(infinite and "escaped "..misses
  or "escaped "..misses.."/5",2,121,8)
 if state=="over" then
  rectfill(20,46,108,82,0)
  rect(20,46,108,82,8)
  print("game over",46,52,8)
  print("score "..score,44,62,7)
  print("\142 menu",48,72,6)
 end
end

function draw_title()
 cls(1)
 for i=1,30 do pset((i*53)%128,(i*29)%112,5) end
 print("alien hunt",40,22,12)
 print("blast the ufos!",30,34,7)
 print((infinite and ">" or " ").."infinite",
  30,56,infinite and 11 or 5)
 print((infinite and " " or ">").."limit: 5 escapes",
  30,66,infinite and 5 or 11)
 print("\139\145 mode   \142 start",18,92,6)
end

function draw_ship(s)
 local x=s.x
 local y=s.y+sin(s.t/60)*2
 ovalfill(x-6,y,x+6,y+3,s.c)
 ovalfill(x-3,y-3,x+3,y+1,12)
 local l=s.t%20<10 and 10 or 8
 pset(x-4,y+2,l)
 pset(x+4,y+2,l)
 pset(x,y+3,l)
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

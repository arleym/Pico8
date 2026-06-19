pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- alien whack
-- a game 11 fx toy
-- by claude
--
-- aliens pop from the holes.
-- line up with the arrows + z
-- to bonk them. 30 seconds!

cols=4 rows=3

function _init()
 cartdata("claude_alienwhack")
 best=dget(0)
 init_sfx()
 start()
end

function start()
 holes={} parts={} rings={}
 for r=0,rows-1 do
  for c=0,cols-1 do
   add(holes,{x=20+c*29,y=46+r*26,
    up=false,life=0})
  end
 end
 sel=1 score=0
 time=1800 over=false
 popt=40
end

function init_sfx()
 mksfx(0,6,{{38,6,6,3},{26,6,6,0},{16,6,5,0},{8,6,4,5}})
 mksfx(1,7,{{34,4,5,0},{41,4,6,0},{48,4,6,0}})
 mksfx(2,9,{{30,5,4,0},{36,5,4,0}})
 mksfx(3,12,{{24,2,5,0},{18,2,4,0},{10,2,4,0}})
end

function solid(x,y) return false end

function whack()
 local h=holes[sel]
 if h.up then
  boom(h.x,h.y-4,10,{11,3,7,10})
  h.up=false
  score+=1
  sfx(1)
 end
end

function _update60()
 upd_fx()
 if over then
  if btnp(4) or btnp(5) then start() end
  return
 end
 time-=1
 if time<=0 then
  over=true sfx(3)
  if score>best then best=score dset(0,best) end
  return
 end
 if btnp(0) and sel%cols!=1 then sel-=1 end
 if btnp(1) and sel%cols!=0 then sel+=1 end
 if btnp(2) and sel>cols then sel-=cols end
 if btnp(3) and sel<=#holes-cols then sel+=cols end
 if btnp(4) or btnp(5) then whack() end
 popt-=1
 if popt<=0 then
  local empt={}
  for h in all(holes) do
   if not h.up then add(empt,h) end
  end
  if #empt>0 then
   local h=empt[1+flr(rnd(#empt))]
   h.up=true h.life=30+rnd(40)
   sfx(2)
  end
  popt=max(16,40-flr((1800-time)/40))
 end
 for h in all(holes) do
  if h.up then
   h.life-=1
   if h.life<=0 then h.up=false end
  end
 end
end

function _draw()
 cls(3)
 for i=1,#holes do
  local h=holes[i]
  ovalfill(h.x-7,h.y-2,h.x+7,h.y+3,0)
  ovalfill(h.x-7,h.y-2,h.x+7,h.y,5)
  if h.up then draw_alien(h) end
  if i==sel then
   rect(h.x-9,h.y-14,h.x+9,h.y+5,7)
  end
 end
 draw_fx()
 rectfill(0,0,127,6,0)
 print("whack!",2,1,11)
 print("score "..score,46,1,7)
 print(flr(time/60).."s",106,1,8)
 if over then
  rectfill(20,46,108,82,0)
  rect(20,46,108,82,11)
  print("time!",52,52,11)
  print("score "..score,44,62,7)
  print("best "..best,44,70,6)
  print("\142 play again",36,78,5)
 end
end

function draw_alien(h)
 local x,y=h.x,h.y-4
 ovalfill(x-5,y-6,x+5,y+1,11)
 pset(x-2,y-3,0)
 pset(x+2,y-3,0)
 line(x-3,y-7,x-4,y-10,11)
 line(x+3,y-7,x+4,y-10,11)
 pset(x-4,y-10,8)
 pset(x+4,y-10,8)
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

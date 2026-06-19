pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- ridiculous bowling
-- a game 11 fx toy
-- by claude
--
-- top-down bowling. every round
-- packs in more pins, up to 100.
-- chain-react the whole rack!
-- arrows aim, z roll.

function _init()
 cartdata("claude_bowling")
 best=dget(0)
 init_sfx()
 start()
end

function start()
 round=1 score=0
 parts={} rings={}
 newround()
end

function newround()
 npins=min(100,2+round*8)
 setpins(npins)
 ball=nil launchx=64
 state="aim" downthis=0
end

function init_sfx()
 mksfx(0,6,{{38,6,6,3},{26,6,6,0},{16,6,5,0},{8,6,4,5}})
 mksfx(1,5,{{40,3,4,0},{34,3,3,0}})
 mksfx(2,4,{{20,4,4,0},{28,4,5,0}})
end

function setpins(n)
 pins={}
 local r=0 local placed=0
 while placed<n do
  for i=0,r do
   if placed>=n then break end
   add(pins,{x=64+(i-r/2)*7,
    y=100-r*7,down=false,
    vx=0,vy=0,mv=false})
   placed+=1
  end
  r+=1
 end
end

-- no terrain; debris flies free
function solid(x,y) return false end

function pinpop(x,y)
 for i=1,5 do
  local a=rnd() local s=0.5+rnd(1.5)
  emit(x,y,cos(a)*s,sin(a)*s,
   pick({7,6,10}),10+rnd(8),"s")
 end
end

function knock(p,fx,fy)
 p.down=true p.mv=true
 score+=1 downthis+=1
 local dx,dy=p.x-fx,p.y-fy
 local d=max(0.1,sqrt(dx*dx+dy*dy))
 local sp=1.5+rnd(1.5)
 p.vx=dx/d*sp p.vy=dy/d*sp
 pinpop(p.x,p.y)
 sfx(1)
end

function _update60()
 upd_fx()
 if state=="aim" then
  if btn(0) then launchx=max(20,launchx-2) end
  if btn(1) then launchx=min(108,launchx+2) end
  if btnp(4) or btnp(5) then
   ball={x=launchx,y=118,vx=0,vy=-3}
   state="roll" sfx(2)
  end
 elseif state=="roll" then
  step_roll()
 else
  if btnp(4) or btnp(5) then
   round+=1 newround()
  end
 end
end

function step_roll()
 if ball then
  ball.x+=ball.vx ball.y+=ball.vy
  if ball.y<-6 then ball=nil end
  if ball then
   for p in all(pins) do
    if not p.down
    and abs(p.x-ball.x)<5
    and abs(p.y-ball.y)<5 then
     knock(p,ball.x,ball.y)
    end
   end
  end
 end
 local moving=false
 for p in all(pins) do
  if p.mv then
   moving=true
   p.x+=p.vx p.y+=p.vy
   p.vx*=0.92 p.vy*=0.92
   if abs(p.vx)+abs(p.vy)<0.4 then
    p.mv=false
   end
   for q in all(pins) do
    if not q.down
    and abs(q.x-p.x)<5
    and abs(q.y-p.y)<5 then
     knock(q,p.x,p.y)
    end
   end
  end
 end
 if not ball and not moving then
  state="tally"
  if score>best then best=score dset(0,best) end
 end
end

function _draw()
 cls(4)
 rectfill(0,0,12,127,2)
 rectfill(115,0,127,127,2)
 for p in all(pins) do
  if not p.down then
   circfill(p.x,p.y,2,7)
   pset(p.x,p.y-1,8)
  elseif p.mv then
   circfill(p.x,p.y,1,6)
  end
 end
 if ball then
  circfill(ball.x,ball.y,3,5)
  pset(ball.x-1,ball.y-1,6)
 end
 draw_fx()
 if state=="aim" then
  line(launchx,120,launchx,110,11)
  pset(launchx-1,111,11)
  pset(launchx+1,111,11)
 end
 rectfill(0,0,127,6,0)
 print("rnd "..round,2,1,11)
 print("pins "..npins,40,1,7)
 print("scr "..score,86,1,10)
 if state=="tally" then
  rectfill(18,46,110,84,0)
  rect(18,46,110,84,11)
  print("strike zone!",36,52,11)
  print(downthis.."/"..npins.." down",34,62,7)
  print("best "..best,46,70,6)
  print("\142 next round",34,78,5)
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

pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- arsenal
-- blobs-like #2
-- bazooka + bouncing grenade
-- with weapon select
-- by claude

sky=12
g=0.15
weapons={"bazooka","grenade"}

function _init()
 init_sfx()
 gen_terrain()
 blobs={
  {x=24,team=0,hp=100,dead=false,vx=0,vy=0},
  {x=104,team=1,hp=100,dead=false,vx=0,vy=0}
 }
 for w in all(blobs) do
  w.y=ground_y(w.x)-1
 end
 turn=1
 state="aim"
 a=0.12
 power=0
 charging=false
 wsel=1
 proj=nil
 boom=nil
 winner=-1
 btime=0
 new_wind()
end

function new_wind()
 wind=rnd(0.24)-0.12
end

function gen_terrain()
 cls(sky)
 local b1,b2=rnd(1),rnd(1)
 for x=0,127 do
  local h=80+16*sin(x/127*1.5+b1)
        +9*sin(x/127*3.3+b2)
  h=flr(h)
  for y=h,127 do
   local c=3
   if y<h+2 then c=11
   elseif y<h+9 then c=4
   else c=5 end
   pset(x,y,c)
  end
 end
 memcpy(0x0000,0x6000,0x2000)
end

function ground_y(x)
 for y=0,127 do
  if sget(x,y)!=sky then return y end
 end
 return 128
end

function solid(x,y)
 if x<0 or x>127 then return false end
 if y<0 then return false end
 if y>127 then return false end
 return sget(x,y)!=sky
end

function dist(ax,ay,bx,by)
 return sqrt((ax-bx)^2+(ay-by)^2)
end

-->8
-- update

function _update60()
 if winner>=0 then
  if btnp(4) then _init() end
  return
 end
 settle_blobs()
 fx_upd()
 if state=="aim" then
  aim_update()
 elseif state=="fly" then
  if proj.type=="nade" then
   step_nade()
  else
   step_rocket()
  end
 elseif state=="boom" then
  btime-=1
  if btime<=0 then next_turn() end
 end
end

function aim_update()
 if btn(2) then a=min(a+0.004,0.245) end
 if btn(3) then a=max(a-0.004,0.005) end
 if btnp(0) then
  wsel=(wsel-2)%#weapons+1
 end
 if btnp(1) then
  wsel=wsel%#weapons+1
 end
 if btn(5) then
  charging=true
  power=min(power+0.015,1)
 elseif charging then
  fire()
 end
end

function fire()
 local w=blobs[turn]
 local dir=w.team==0 and 1 or -1
 local spd=1+power*5
 proj={
  x=w.x+dir*5,
  y=w.y-5,
  vx=cos(a)*spd*dir,
  vy=sin(a)*spd,
  type="rocket"
 }
 if weapons[wsel]=="grenade" then
  proj.type="nade"
  proj.fuse=110
 end
 charging=false
 power=0
 state="fly"
 sfx(0)
end

function step_rocket()
 local n=max(ceil(max(
  abs(proj.vx),abs(proj.vy))),1)
 local dx,dy=proj.vx/n,proj.vy/n
 for i=1,n do
  proj.x+=dx
  proj.y+=dy
  if proj.y>129
  or proj.x<-4 or proj.x>132 then
   dud() return
  end
  if solid(proj.x,proj.y) then
   explode(proj.x,proj.y,11) return
  end
  for w in all(blobs) do
   if not w.dead
   and abs(w.x-proj.x)<4
   and proj.y>w.y-7
   and proj.y<w.y+1 then
    explode(proj.x,proj.y,11) return
   end
  end
 end
 proj.vy+=g
 proj.vx+=wind
end

function step_nade()
 local n=max(ceil(max(
  abs(proj.vx),abs(proj.vy))),1)
 local dx,dy=proj.vx/n,proj.vy/n
 for i=1,n do
  if solid(proj.x+dx,proj.y) then
   proj.vx=-proj.vx*0.5
   dx=-dx*0.5
  else
   proj.x+=dx
  end
  if solid(proj.x,proj.y+dy) then
   proj.vy=-proj.vy*0.5
   dy=-dy*0.5
   proj.vx*=0.85
  else
   proj.y+=dy
  end
  if proj.y>129
  or proj.x<-4 or proj.x>132 then
   dud() return
  end
 end
 proj.vy+=g
 proj.vx+=wind*0.6
 proj.fuse-=1
 if proj.fuse<=0 then
  explode(proj.x,proj.y,14)
 end
end

function dud()
 proj=nil
 boom=nil
 state="boom"
 btime=16
end

function explode(x,y,r)
 fx_blast(x,y,r)
 carve(x,y,r)
 local dr=r+6
 for w in all(blobs) do
  if not w.dead then
   local d=dist(w.x,w.y-3,x,y)
   if d<dr then
    local f=(dr-d)/dr
    w.hp-=flr(f*50)
    local k=f*4
    w.vx=(w.x>=x and 1 or -1)*k
    w.vy=-k*0.8-0.5
    if w.hp<=0 then
     w.hp=0 w.dead=true
    end
   end
  end
 end
 proj=nil
 boom={x=x,y=y,r=1,mr=r+1}
 state="boom"
 btime=28
 sfx(1)
end

function carve(cx,cy,r)
 local r2=r*r
 for y=max(0,cy-r),min(127,cy+r) do
  for x=max(0,cx-r),min(127,cx+r) do
   if (x-cx)^2+(y-cy)^2<=r2 then
    sset(x,y,sky)
   end
  end
 end
end

function settle_blobs()
 for w in all(blobs) do
  if not w.dead then
   if w.vx!=0 then
    local nx=w.x+w.vx
    if not solid(nx,w.y-3) then
     w.x=nx
    else
     w.vx=0
    end
    w.vx*=0.8
    if abs(w.vx)<0.1 then w.vx=0 end
   end
   if not solid(w.x,w.y+1) then
    w.vy+=g
    w.y+=w.vy
   else
    w.vy=0
    while solid(w.x,w.y) and w.y>0 do
     w.y-=1
    end
   end
   if w.y>132 or w.x<0 or w.x>127 then
    w.hp=0 w.dead=true
   end
  end
 end
end

function next_turn()
 local t0,t1=0,0
 for w in all(blobs) do
  if not w.dead then
   if w.team==0 then t0+=1
   else t1+=1 end
  end
 end
 if t0==0 or t1==0 then
  winner=t0>0 and 0 or 1
  return
 end
 turn=turn%#blobs+1
 if blobs[turn].dead then
  turn=turn%#blobs+1
 end
 state="aim"
 a=0.12
 power=0
 charging=false
 proj=nil
 boom=nil
 new_wind()
end

-->8
-- draw

function _draw()
 memcpy(0x6000,0x0000,0x2000)
 for w in all(blobs) do
  if not w.dead then draw_blob(w) end
 end
 draw_proj()
 draw_boom()
 if state=="aim" then draw_aim() end
 fx_draw()
 draw_ui()
end

function draw_proj()
 if state!="fly" or not proj then
  return
 end
 if proj.type=="nade" then
  circfill(proj.x,proj.y,2,3)
  pset(proj.x,proj.y-2,9)
  if proj.fuse<40
  and proj.fuse%8<4 then
   circ(proj.x,proj.y,3,8)
  end
 else
  circfill(proj.x,proj.y,1,0)
  pset(proj.x,proj.y,8)
 end
end

function draw_boom()
 if state=="boom" and boom and boom.r<boom.mr then
  circ(boom.x,boom.y,boom.r,7)
  circfill(boom.x,boom.y,boom.r-2,boom.r%2<1 and 10 or 9)
  boom.r+=2
 end
end

function draw_blob(w)
 local c=w.team==0 and 9 or 1
 circfill(w.x,w.y-3,3,c)
 circfill(w.x,w.y-4,2,c)
 local d=w.team==0 and 1 or -1
 pset(w.x+(w.face or d),w.y-4,7)
 rectfill(w.x-5,w.y-13,w.x+5,w.y-11,1)
 rectfill(w.x-5,w.y-13,
  w.x-5+w.hp/10,w.y-11,11)
 if blobs[turn]==w
 and state=="aim" then
  local ay=w.y-18+sin(time()/2)*1.5
  for i=0,2 do
   line(w.x-2+i,ay+i,w.x+2-i,ay+i,9)
  end
 end
end

function draw_aim()
 local w=blobs[turn]
 local d=w.team==0 and 1 or -1
 local ex=w.x+cos(a)*d*17
 local ey=w.y-3+sin(a)*17
 line(w.x,w.y-3,ex,ey,7)
 circfill(ex,ey,1,10)
end

function draw_ui()
 draw_wind(20,2)
 -- turn label
 local w=blobs[turn]
 local tc=w.team==0 and 9 or 1
 print("p"..(w.team+1).." turn",90,2,tc)
 -- bottom: weapon + power
 local wc2=wsel==2 and 11 or 9
 print("<"..weapons[wsel]..">",2,122,wc2)
 if charging then
  rect(64,121,124,125,7)
  rectfill(65,122,65+power*58,124,
   power>0.8 and 8 or 11)
 else
  print("l/r:wpn",94,122,5)
 end
 -- win banner
 if winner>=0 then
  rectfill(24,52,104,76,0)
  rect(24,52,104,76,7)
  local wc=winner==0 and 9 or 1
  print("player "..(winner+1).." wins!",
   34,58,wc)
  print("press z to replay",26,68,6)
 end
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
 mksfx(0,4,{{22,4,5,0},{30,4,5,0},{37,4,4,0}})
 mksfx(1,5,{{34,6,6,3},{22,6,5,0},{12,6,4,0},{5,6,3,5}})
end
-- wind gauge: "<"/">" arrows
-- around the word; count=strength,
-- side=which way it blows.
function draw_wind(wx,wy)
 print("wind",wx,wy,6)
 local a=abs(wind)
 local n=a<0.01 and 0 or (a<0.045 and 1 or (a<0.085 and 2 or 3))
 if n>0 then
  local s=""
  if wind<0 then
   for i=1,n do s=s.."<" end
   print(s,wx-4-n*4,wy,7)
  else
   for i=1,n do s=s..">" end
   print(s,wx+20,wy,7)
  end
 end
end

function tcol(x,y) return sget(x,y) end
-- ported game 11 debris fx:
-- each blast spawns a random
-- one of the 5 variations.
parts={}
sparkr={5,5,2,4,8,9,10,7}
smoker={1,1,5,5,6,6,13,7,7}
function fx_emit(x,y,vx,vy,c,life,k)
 if #parts>200 then return end
 add(parts,{x=x,y=y,vx=vx,vy=vy,
  c=c,life=life,ml=life,k=k})
end
function fx_pick(t) return t[1+flr(rnd(#t))] end
function fx_blast(x,y,r)
 local cols={}
 for i=1,12 do
  local a,d=rnd(),rnd(r)
  local sx,sy=x+cos(a)*d,y+sin(a)*d
  if solid(sx,sy) then add(cols,tcol(sx,sy)) end
 end
 if #cols==0 then cols={4,2,9} end
 fx_spawn(1+flr(rnd(5)),x,y,r,cols)
end
function fx_spawn(m,x,y,r,cols)
 if m==1 then
  for i=1,40 do
   local a=rnd(0.5) local s=0.6+rnd(3)
   fx_emit(x,y,cos(a)*s,sin(a)*s,fx_pick(cols),26+rnd(24),"d")
  end
 elseif m==2 then
  for i=1,20 do
   local a=rnd(0.5) local s=0.8+rnd(2.6)
   fx_emit(x,y,cos(a)*s,sin(a)*s,fx_pick(cols),50+rnd(30),"c")
  end
  fx_smoke(x,y,4)
 elseif m==3 then
  for i=1,28 do
   local a=rnd() local s=0.4+rnd(2.4)
   fx_emit(x,y,cos(a)*s,sin(a)*s,fx_pick({7,10,9,8}),14+rnd(14),"s")
  end
  fx_smoke(x,y,5)
 elseif m==4 then
  for i=1,36 do
   local a=rnd() local s=1.4+rnd(1.6)
   fx_emit(x,y,cos(a)*s,sin(a)*s,fx_pick(cols),22+rnd(18),"d")
  end
  fx_smoke(x,y,4)
 else
  for i=1,30 do
   local a=rnd(0.5) local s=0.5+rnd(3)
   fx_emit(x,y,cos(a)*s,sin(a)*s,fx_pick(cols),36+rnd(34),"c")
  end
  for i=1,12 do
   local a=rnd() local s=0.3+rnd(1.8)
   fx_emit(x,y,cos(a)*s,sin(a)*s,fx_pick({7,10,9}),10+rnd(10),"s")
  end
  fx_smoke(x,y,5)
 end
end
function fx_smoke(x,y,n)
 for i=1,n do
  fx_emit(x+rnd(8)-4,y-rnd(4),rnd(0.6)-0.3,-0.3-rnd(0.5),7,36+rnd(26),"m")
 end
end
function fx_upd()
 for p in all(parts) do
  p.life-=1
  if p.k=="m" then
   p.x+=p.vx p.y+=p.vy p.vx*=0.96
  elseif p.k=="s" then
   p.vy+=g*0.4 p.x+=p.vx p.y+=p.vy
  elseif p.k=="c" then
   p.vy+=g
   if solid(p.x+p.vx,p.y) then p.vx=-p.vx*0.4 end
   p.x+=p.vx
   if solid(p.x,p.y+p.vy) then
    p.vy=-p.vy*0.35 p.vx*=0.7
    if abs(p.vy)<0.4 then p.vy=0 end
   else p.y+=p.vy end
  else
   p.vy+=g p.x+=p.vx p.y+=p.vy
   if solid(p.x,p.y) then p.life=0 end
  end
  if p.life<=0 or p.y>134 then del(parts,p) end
 end
end
function fx_colr(p)
 if p.k=="s" then return fx_ramp(sparkr,p.life,p.ml)
 elseif p.k=="m" then return fx_ramp(smoker,p.life,p.ml)
 elseif p.k=="d" and p.life<6 then return 5 end
 return p.c
end
function fx_ramp(t,life,ml)
 local i=1+flr((1-life/ml)*(#t-1))
 return t[mid(i,1,#t)]
end
function fx_draw()
 local cx=camx or 0
 for p in all(parts) do
  local c=fx_colr(p)
  if p.k=="c" then rectfill(p.x-cx,p.y,p.x-cx+1,p.y+1,c)
  else pset(p.x-cx,p.y,c) end
 end
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

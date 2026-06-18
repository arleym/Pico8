pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- artillery duel
-- a worms-like mvp
-- by claude

-- terrain lives in the
-- spritesheet (0x0000).
-- sky color = 12, anything
-- else is solid ground.

sky=12
g=0.15

function _init()
 init_sfx()
 gen_terrain()
 worms={
  {x=24,team=0,hp=100,dead=false,vx=0,vy=0},
  {x=104,team=1,hp=100,dead=false,vx=0,vy=0}
 }
 for w in all(worms) do
  w.y=ground_y(w.x)-1
 end
 turn=1
 state="aim"
 a=0.12
 power=0
 charging=false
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
 -- screen -> spritesheet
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
 settle_worms()
 if state=="aim" then
  aim_update()
 elseif state=="fly" then
  step_proj()
 elseif state=="boom" then
  btime-=1
  if btime<=0 then next_turn() end
 end
end

function aim_update()
 if btn(2) then a=min(a+0.004,0.245) end
 if btn(3) then a=max(a-0.004,0.005) end
 if btn(5) then
  charging=true
  power=min(power+0.015,1)
 elseif charging then
  fire()
 end
end

function fire()
 local w=worms[turn]
 local dir=w.team==0 and 1 or -1
 local spd=1+power*5
 proj={
  x=w.x+dir*5,
  y=w.y-5,
  vx=cos(a)*spd*dir,
  vy=sin(a)*spd
 }
 charging=false
 power=0
 state="fly"
 sfx(0)
end

function step_proj()
 local n=max(ceil(max(
  abs(proj.vx),abs(proj.vy))),1)
 local dx,dy=proj.vx/n,proj.vy/n
 for i=1,n do
  proj.x+=dx
  proj.y+=dy
  if proj.y>129 then
   dud() return
  end
  if proj.x<-4 or proj.x>132 then
   dud() return
  end
  if solid(proj.x,proj.y) then
   explode(proj.x,proj.y) return
  end
  for w in all(worms) do
   if not w.dead
   and abs(w.x-proj.x)<4
   and proj.y>w.y-7
   and proj.y<w.y+1 then
    explode(proj.x,proj.y) return
   end
  end
 end
 proj.vy+=g
 proj.vx+=wind
end

function dud()
 proj=nil
 boom=nil
 state="boom"
 btime=16
end

function explode(x,y)
 carve(x,y,11)
 for w in all(worms) do
  if not w.dead then
   local d=dist(w.x,w.y-3,x,y)
   if d<17 then
    local f=(17-d)/17
    w.hp-=flr(f*48)
    local k=f*3.5
    w.vx=(w.x>=x and 1 or -1)*k
    w.vy=-k*0.8-0.5
    if w.hp<=0 then
     w.hp=0 w.dead=true
    end
   end
  end
 end
 proj=nil
 boom={x=x,y=y,r=1,mr=12}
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

function settle_worms()
 for w in all(worms) do
  if not w.dead then
   -- horizontal knockback
   if w.vx!=0 then
    local nx=w.x+w.vx
    if not solid(nx,w.y-3) then
     w.x=mid(2,nx,125)
    else
     w.vx=0
    end
    w.vx*=0.8
    if abs(w.vx)<0.1 then w.vx=0 end
   end
   -- vertical / gravity
   if not solid(w.x,w.y+1) then
    w.vy+=g
    w.y+=w.vy
   else
    w.vy=0
    while solid(w.x,w.y) and w.y>0 do
     w.y-=1
    end
   end
   if w.y>132 then
    w.hp=0 w.dead=true
   end
  end
 end
end

function next_turn()
 local t0,t1=0,0
 for w in all(worms) do
  if not w.dead then
   if w.team==0 then t0+=1
   else t1+=1 end
  end
 end
 if t0==0 or t1==0 then
  winner=t0>0 and 0 or 1
  return
 end
 turn=turn%#worms+1
 if worms[turn].dead then
  turn=turn%#worms+1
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
 for w in all(worms) do
  if not w.dead then draw_worm(w) end
 end
 if state=="fly" and proj then
  circfill(proj.x,proj.y,1,0)
  pset(proj.x,proj.y,8)
 end
 if state=="boom" and boom then
  circfill(boom.x,boom.y,boom.r,7)
  circfill(boom.x,boom.y,boom.r-2,9)
  circ(boom.x,boom.y,boom.r,8)
  boom.r=min(boom.r+1,boom.mr)
 end
 if state=="aim" then draw_aim() end
 draw_ui()
end

function draw_worm(w)
 local c=w.team==0 and 8 or 10
 circfill(w.x,w.y-3,3,c)
 circfill(w.x,w.y-4,2,c)
 local d=w.team==0 and 1 or -1
 pset(w.x+d,w.y-4,0)
 -- hp bar
 rectfill(w.x-5,w.y-13,w.x+5,w.y-11,1)
 rectfill(w.x-5,w.y-13,
  w.x-5+w.hp/10,w.y-11,11)
 -- active marker (bobbing arrow)
 if worms[turn]==w
 and state=="aim" then
  local ay=w.y-18+sin(time()/2)*1.5
  for i=0,2 do
   line(w.x-2+i,ay+i,w.x+2-i,ay+i,9)
  end
 end
end

function draw_aim()
 local w=worms[turn]
 local d=w.team==0 and 1 or -1
 local ex=w.x+cos(a)*d*17
 local ey=w.y-3+sin(a)*17
 line(w.x,w.y-3,ex,ey,7)
 circfill(ex,ey,1,10)
end

function draw_ui()
 -- power meter
 if charging then
  rect(33,121,95,125,7)
  rectfill(34,122,34+power*60,124,
   power>0.8 and 8 or 11)
 end
 -- wind gauge
 print("wind",2,2,6)
 line(22,4,22,4,7)
 local wl=wind*130
 line(24,4,24+wl,4,12)
 if wind>0.01 then
  line(24+wl,4,21+wl,3,12)
  line(24+wl,4,21+wl,5,12)
 elseif wind<-0.01 then
  line(24+wl,4,27+wl,3,12)
  line(24+wl,4,27+wl,5,12)
 end
 -- turn label
 local w=worms[turn]
 local tc=w.team==0 and 8 or 10
 print("p"..(w.team+1).." turn",
  90,2,tc)
 if not charging then
  print("up/dn aim  x hold=fire",
   8,121,6)
 end
 -- win banner
 if winner>=0 then
  rectfill(24,52,104,76,0)
  rect(24,52,104,76,7)
  local wc=winner==0 and 8 or 10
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
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

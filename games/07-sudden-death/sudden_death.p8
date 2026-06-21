pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- sudden death
-- blobs-like #7 (beyond)
-- rising water ends
-- stalemates; a cluster bomb
-- airbursts into ground-
-- seeking bomblets.
-- by claude

-- terrain = 256x128 packed
-- 4bpp buffer at 0x8000.

sky=12
g=0.15
weapons={"bazooka","grenade","cluster"}
maxbudget=48
sdturn=10

function _init()
 init_sfx()
 vs_ai=true
 state="title"
end

function start_game()
 gen_terrain()
 blobs={}
 add_blob(24,0)
 add_blob(232,1)
 add_blob(56,0)
 add_blob(200,1)
 add_blob(88,0)
 add_blob(168,1)
 turn=1
 curteam=0
 wsel=1
 winner=-1
 btime=0
 camx=0
 booms={}
 water_y=132
 turncount=0
 begin_turn()
 update_cam()
end

function begin_turn()
 state="aim"
 mode="move"
 budget=maxbudget
 a=0.12
 power=0
 charging=false
 proj=nil
 booms={}
 ai_phase=nil
 new_wind()
 -- sudden death: rising water
 turncount+=1
 if turncount>sdturn then
  water_y=max(water_y-5,72)
 end
 if vs_ai and blobs[turn].team==1 then
  compute_ai()
 end
end

function add_blob(x,team)
 add(blobs,{
  x=x,team=team,hp=100,
  dead=false,vx=0,vy=0,
  face=team==0 and 1 or -1,
  y=ground_y(x)-1
 })
end

function new_wind()
 wind=rnd(0.24)-0.12
end

-- terrain buffer helpers
function tpix(x,y)
 x=flr(x) y=flr(y)
 local b=peek(0x8000+y*128+flr(x/2))
 if x%2==0 then return b%16 end
 return flr(b/16)
end

function tset(x,y,c)
 x=flr(x) y=flr(y)
 local ad=0x8000+y*128+flr(x/2)
 local b=peek(ad)
 if x%2==0 then
  poke(ad,c+flr(b/16)*16)
 else
  poke(ad,b%16+c*16)
 end
end

function mpd(h,l,r,d)
 if r-l<2 then return end
 local m=(l+r)\2
 h[m]=(h[l]+h[r])/2+(rnd(2)-1)*d
 mpd(h,l,m,d*0.55)
 mpd(h,m,r,d*0.55)
end

function gen_terrain()
 -- fill whole buffer with sky
 memset(0x8000,sky+sky*16,16384)
 -- 1d heightmap via midpoint
 -- displacement, then smoothed
 local h={}
 h[0]=58+rnd(34)
 h[256]=58+rnd(34)
 mpd(h,0,256,40)
 for pass=1,2 do
  for x=1,255 do
   h[x]=(h[x-1]+h[x]*2+h[x+1])/4
  end
 end
 for x=0,255 do
  local hy=flr(mid(20,h[x],102))
  for y=hy,127 do
   local c=3
   if y<hy+2 then c=11
   elseif y<hy+10 then c=4
   else c=5 end
   tset(x,y,c)
  end
 end
end

function ground_y(x)
 for y=0,127 do
  if tpix(x,y)!=sky then return y end
 end
 return 128
end

function solid(x,y)
 x=flr(x) y=flr(y)
 if x<0 or x>255 then return false end
 if y<0 or y>127 then return false end
 return tpix(x,y)!=sky
end

function dist(ax,ay,bx,by)
 return sqrt((ax-bx)^2+(ay-by)^2)
end

function update_cam()
 local tx
 if state=="fly" and proj then
  tx=proj.x fx=proj.x
 elseif state=="boom" then
  tx=fx or blobs[turn].x
 else
  tx=blobs[turn].x
 end
 camx=mid(0,tx-64,128)
 camx=flr(camx/2)*2
end

-->8
-- update

function _update60()
 if state=="title" then
  if btnp(0) or btnp(1) or btnp(2) or btnp(3) then
   vs_ai=not vs_ai
  end
  if btnp(4) or btnp(5) then
   start_game()
  end
  return
 end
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
 update_cam()
end

function aim_update()
 local w=blobs[turn]
 if vs_ai and w.team==1 then
  ai_update()
  return
 end
 if btnp(4) and not charging then
  mode=mode=="move" and "shoot" or "move"
 end
 if mode=="move" then
  move_update(w)
 else
  shoot_update(w)
 end
end

-- cpu opponent ---------------

function compute_ai()
 local w=blobs[turn]
 -- target nearest alive player blob
 local tg,bd=nil,9999
 for e in all(blobs) do
  if not e.dead and e.team==0 then
   local d=abs(e.x-w.x)
   if d<bd then bd=d tg=e end
  end
 end
 if not tg then ai_phase=nil return end
 w.face=tg.x>=w.x and 1 or -1
 wsel=1
 -- brute-force the best shot
 local bestsc=9999
 ai_a=0.12 ai_pow=0.7
 for ai=0,13 do
  local ta=0.03+ai*0.015
  for pi=0,7 do
   local tp=0.35+pi*0.09
   local sc=sim_shot(w,ta,tp,tg)
   if sc<bestsc then
    bestsc=sc ai_a=ta ai_pow=tp
   end
  end
 end
 -- human-like aiming error
 ai_a=mid(0.02,ai_a+rnd(0.03)-0.015,0.245)
 ai_pow=mid(0.2,ai_pow+rnd(0.1)-0.05,1)
 a=0.12 power=0 charging=false
 ai_phase="aim"
 ai_wait=18
end

function sim_shot(w,ta,tp,tg)
 local dir=w.face
 local spd=1+tp*5
 local px=w.x+dir*5
 local py=w.y-5
 local vx=cos(ta)*spd*dir
 local vy=sin(ta)*spd
 local md=9999
 for i=1,140 do
  px+=vx py+=vy
  vy+=g vx+=wind
  local d=dist(px,py,tg.x,tg.y-3)
  if d<md then md=d end
  if py>128 or px<0 or px>255
  or solid(px,py) then break end
 end
 return md
end

function ai_update()
 if ai_phase=="aim" then
  ai_wait-=1
  if a<ai_a then a=min(a+0.004,ai_a)
  elseif a>ai_a then a=max(a-0.004,ai_a) end
  if abs(a-ai_a)<0.006 and ai_wait<=0 then
   ai_phase="charge"
  end
 elseif ai_phase=="charge" then
  charging=true
  power=min(power+0.012,ai_pow)
  if power>=ai_pow-0.005 then
   fire()
  end
 end
end

function move_update(w)
 local grounded=solid(w.x,w.y+1)
 -- turning to face costs no budget
 if btn(0) and not btn(1) then w.face=-1
 elseif btn(1) then w.face=1 end
 if grounded and budget>0 then
  if btn(0) and not btn(1) then
   if try_walk(w,-1) then budget-=1 end
  elseif btn(1) then
   if try_walk(w,1) then budget-=1 end
  end
  -- up (+ held dir) hops out of
  -- shallow holes
  if btnp(2) and budget>=10 then
   w.vy=-2.6
   w.vx=w.face*1.5
   budget-=10
  end
 end
end

function try_walk(w,dir)
 local nx=w.x+dir
 if nx<2 or nx>253 then return false end
 -- find a foothold within climb range
 for dy=-3,3 do
  local ny=w.y+dy
  if not solid(nx,ny)
  and solid(nx,ny+1) then
   w.x=nx w.y=ny
   return true
  end
 end
 -- walk off a ledge (gravity takes over)
 if not solid(nx,w.y)
 and not solid(nx,w.y-3) then
  w.x=nx
  return true
 end
 return false
end

function shoot_update(w)
 if btn(2) then a=min(a+0.004,0.245) end
 if btn(3) then a=max(a-0.004,0.005) end
 if btnp(0) then wsel=(wsel-2)%#weapons+1 end
 if btnp(1) then wsel=wsel%#weapons+1 end
 if btn(5) then
  charging=true
  power=min(power+0.015,1)
 elseif charging then
  fire()
 end
end

function fire()
 local w=blobs[turn]
 local dir=w.face
 local spd=1+power*5
 proj={
  x=w.x+dir*5,
  y=w.y-5,
  vx=cos(a)*spd*dir,
  vy=sin(a)*spd,
  type="rocket"
 }
 local wp=weapons[wsel]
 if wp=="grenade" then
  proj.type="nade"
  proj.fuse=110
 elseif wp=="cluster" then
  proj.type="cluster"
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
  or proj.x<-2 or proj.x>257 then
   dud() return
  end
  if solid(proj.x,proj.y) then
   detonate(proj.x,proj.y) return
  end
  for w in all(blobs) do
   if not w.dead
   and abs(w.x-proj.x)<4
   and proj.y>w.y-7
   and proj.y<w.y+1 then
    detonate(proj.x,proj.y) return
   end
  end
 end
 proj.vy+=g
 -- only the bazooka rides the wind
 if proj.type=="rocket" then proj.vx+=wind end
end

function step_nade()
 local n=max(ceil(max(
  abs(proj.vx),abs(proj.vy))),1)
 local dx,dy=proj.vx/n,proj.vy/n
 for i=1,n do
  -- heavier grenade: low restitution
  -- so it thuds and settles instead
  -- of skittering all over.
  if solid(proj.x+dx,proj.y) then
   proj.vx=-proj.vx*0.3
   dx=-dx*0.3
  else
   proj.x+=dx
  end
  if solid(proj.x,proj.y+dy) then
   proj.vy=-proj.vy*0.3
   dy=-dy*0.3
   proj.vx*=0.7
  else
   proj.y+=dy
  end
  if proj.y>129
  or proj.x<-2 or proj.x>257 then
   dud() return
  end
 end
 proj.vy+=g
 proj.fuse-=1
 if proj.fuse<=0 then
  explode(proj.x,proj.y,14)
 end
end

function dud()
 proj=nil
 booms={}
 state="boom"
 btime=45
end

-- one explosion: crater +
-- falloff damage + knockback +
-- a boom visual in the list.
function do_blast(x,y,r,dmg)
 dmg=dmg or 50
 fx_blast(x,y,r)
 carve(x,y,r)
 local dr=r+6
 for w in all(blobs) do
  if not w.dead then
   local d=dist(w.x,w.y-3,x,y)
   if d<dr then
    local f=(dr-d)/dr
    w.hp-=flr(f*dmg)
    local k=f*4*dmg/50
    w.vx=(w.x>=x and 1 or -1)*k
    w.vy=-k*0.8-0.5
    if w.hp<=0 then
     w.hp=0 w.dead=true
    end
   end
  end
 end
 add(booms,{x=x,y=y,r=1,mr=r+1})
end

function detonate(x,y)
 if proj.type=="cluster" then
  cluster_blast(x,y)
 else
  explode(x,y,11)
 end
end

function explode(x,y,r)
 proj=nil
 booms={}
 do_blast(x,y,r)
 state="boom"
 btime=90
 sfx(1)
end

-- cluster: a central blast plus
-- four bomblets that seek the
-- ground at random offsets.
function cluster_blast(x,y)
 proj=nil
 booms={}
 do_blast(x,y,7,32)
 for i=1,3 do
  local ox=mid(2,x+rnd(48)-24,253)
  local gy=ground_y(ox)
  if gy>120 then gy=120 end
  do_blast(ox,gy,5,20)
 end
 state="boom"
 btime=120
 sfx(1)
end

function carve(cx,cy,r)
 local r2=r*r
 for y=max(0,cy-r),min(127,cy+r) do
  for x=max(0,cx-r),min(255,cx+r) do
   if (x-cx)^2+(y-cy)^2<=r2 then
    tset(x,y,sky)
   end
  end
 end
end

function settle_blobs()
 for w in all(blobs) do
  if not w.dead then
   local grounded=solid(w.x,w.y+1)
   if w.vx!=0 then
    local nx=w.x+w.vx
    if not solid(nx,w.y-3) then
     w.x=nx
    else
     w.vx=0
    end
    w.vx*=grounded and 0.8 or 0.92
    if abs(w.vx)<0.1 then w.vx=0 end
   end
   -- vertical: rise if jumping,
   -- else fall, else rest on ground
   if w.vy<0 or not grounded then
    w.vy+=g
    w.y+=w.vy
    if w.vy<0 and solid(w.x,w.y-6) then
     w.vy=0
    end
   else
    w.vy=0
    while solid(w.x,w.y) and w.y>0 do
     w.y-=1
    end
   end
   -- only the bottom is lethal (a pit).
   -- the left/right edges are solid
   -- walls now: a blob knocked toward
   -- them stops instead of silently
   -- dying off-screen.
   if w.y>132 then
    w.hp=0 w.dead=true
   elseif w.x<2 then w.x=2 w.vx=0
   elseif w.x>253 then w.x=253 w.vx=0
   end
   -- drown once water covers ~80%
   -- of the blob (it's ~6px tall)
   if water_y<128 and w.y-water_y>=4.8 then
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
 -- alternate teams, then pick that
 -- team's next alive blob (so one
 -- team can't take back-to-back
 -- turns when the other has losses)
 curteam=1-curteam
 for i=1,#blobs do
  turn=turn%#blobs+1
  if not blobs[turn].dead
  and blobs[turn].team==curteam then
   break
  end
 end
 begin_turn()
end

-->8
-- draw

function _draw()
 if state=="title" then
  draw_title()
  return
 end
 -- blit visible terrain window
 local sx0=camx\2
 for y=0,127 do
  memcpy(0x6000+y*64,
   0x8000+y*128+sx0,64)
 end
 for w in all(blobs) do
  if not w.dead then draw_blob(w) end
 end
 draw_proj()
 draw_boom()
 draw_water()
 local aiturn=vs_ai
  and blobs[turn].team==1
 if state=="aim"
 and (mode=="shoot" or aiturn) then
  draw_arc()
  draw_aim()
 end
 fx_draw()
 draw_ui()
end

-- the rising flood
function draw_water()
 if water_y>=128 then return end
 local top=flr(water_y)
 rectfill(0,top+1,127,127,13)
 -- bright, wavy surface
 for x=0,127 do
  local yy=top+sin(x/16+time())
  pset(x,yy,12)
  pset(x,yy+1,12)
 end
end

function draw_title()
 cls(1)
 rectfill(0,12,127,30,3)
 print("blobs: full arsenal",16,18,11)
 print("turn-based artillery",18,38,7)
 local o1=vs_ai
 print((o1 and ">" or " ").." 1 player  (vs cpu)",
  24,58,o1 and 11 or 5)
 print((o1 and " " or ">").." 2 player  (hotseat)",
  24,68,o1 and 5 or 11)
 print("left/right: choose side",10,92,6)
 print("press z to start",30,102,6)
end

-- dotted trajectory preview.
-- integrates the real shot
-- physics (angle/power/wind/
-- gravity) for a capped range
-- so it guides without fully
-- solving the shot.
function draw_arc()
 local w=blobs[turn]
 local dir=w.face
 local spd=1+power*5
 local px=w.x+dir*5
 local py=w.y-5
 local vx=cos(a)*spd*dir
 local vy=sin(a)*spd
 local wnd=weapons[wsel]=="bazooka"
  and wind or 0
 for i=1,30 do
  px+=vx py+=vy
  vy+=g vx+=wnd
  if py>128 or px<0 or px>255
  or solid(px,py) then break end
  if i%2==0 then
   pset(px-camx,py,6)
  end
 end
end

function draw_blob(w)
 local x=w.x-camx
 if x<-6 or x>134 then return end
 local y=w.y
 local c=w.team==0 and 9 or 1
 circfill(x,y-3,3,c)
 circfill(x,y-4,2,c)
 local d=w.team==0 and 1 or -1
 pset(x+(w.face or d),y-4,7)
 rectfill(x-5,y-13,x+5,y-11,1)
 rectfill(x-5,y-13,x-5+w.hp/10,y-11,11)
 if blobs[turn]==w and state=="aim" then
  local ay=y-18+sin(time()/2)*1.5
  for i=0,2 do
   line(x-2+i,ay+i,x+2-i,ay+i,c)
  end
 end
end

function draw_proj()
 if state!="fly" or not proj then
  return
 end
 local x,y=proj.x-camx,proj.y
 if proj.type=="nade" then
  circfill(x,y,2,3)
  pset(x,y-2,9)
  if proj.fuse<40
  and proj.fuse%8<4 then
   circ(x,y,3,8)
  end
 elseif proj.type=="cluster" then
  circfill(x,y,2,14)
  pset(x,y,7)
 else
  circfill(x,y,1,0)
  pset(x,y,8)
 end
end

function draw_boom()
 if state!="boom" then return end
 for b in all(booms) do
  if b.r<b.mr then
   local x=b.x-camx
   circ(x,b.y,b.r,7)
   circfill(x,b.y,b.r-2,b.r%2<1 and 10 or 9)
   b.r+=2
  end
 end
end

function draw_aim()
 local w=blobs[turn]
 local x=w.x-camx
 local d=w.face
 local ex=x+cos(a)*d*17
 local ey=w.y-3+sin(a)*17
 line(x,w.y-3,ex,ey,7)
 circfill(ex,ey,1,10)
end

function draw_ui()
 -- team hp pips top-left
 draw_teamhp(0,2)
 draw_teamhp(1,108)
 draw_wind(50,2)
 -- bottom hud
 if vs_ai and blobs[turn].team==1 then
  print("cpu turn",2,122,10)
  if charging then
   rect(64,121,124,125,7)
   rectfill(65,122,65+power*58,124,8)
  else
   print("aiming...",80,122,5)
  end
 elseif mode=="move" then
  print("move",2,122,11)
  rect(28,121,90,125,7)
  local bw=(budget/maxbudget)*60
  rectfill(29,122,29+bw,124,3)
  print("z:aim",96,122,6)
 else
  local wcol={9,11,14}
  print("<"..weapons[wsel]..">",2,122,
   wcol[wsel])
  if charging then
   rect(64,121,124,125,7)
   rectfill(65,122,65+power*58,124,
    power>0.8 and 8 or 11)
  else
   print("z:move",96,122,6)
  end
 end
 -- sudden death warning
 if water_y<128 then
  print("sudden death!",
   38,114,8+(t()*4%2<1 and 0 or 1))
 elseif turncount>=sdturn-2 then
  print("flood incoming!",34,114,9)
 end
 -- win banner
 if winner>=0 then
  rectfill(24,52,104,76,0)
  rect(24,52,104,76,7)
  local wc=winner==0 and 9 or 1
  local msg="team "..(winner+1).." wins!"
  if vs_ai then
   msg=winner==0 and "you win!" or "cpu wins!"
  end
  print(msg,64-#msg*2,58,wc)
  print("press z for menu",28,68,6)
 end
end

function draw_teamhp(team,x0)
 local i=0
 for w in all(blobs) do
  if w.team==team then
   local c=5
   if not w.dead then
    c=w.team==0 and 9 or 1
   end
   rectfill(x0+i*6,10,
    x0+i*6+4,10+w.hp\10,c)
   i+=1
  end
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

function tcol(x,y) return tpix(x,y) end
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

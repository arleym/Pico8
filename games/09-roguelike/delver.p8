pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- deep delver
-- a small roguelike
-- by claude
--
-- procedural rooms+corridors,
-- turn-based bump combat,
-- field-of-view, endless
-- descent. score = depth.

w=32 h=24 ts=8

montypes={
 {n="rat",g="r",c=4,hp=3,atk=1,gd=1},
 {n="bat",g="w",c=13,hp=3,atk=1,gd=1},
 {n="goblin",g="g",c=11,hp=6,atk=2,gd=2},
 {n="orc",g="o",c=3,hp=10,atk=3,gd=4},
 {n="troll",g="t",c=8,hp=16,atk=4,gd=8},
}

function _init()
 start_game()
end

function start_game()
 pmax=20 php=20 patk=3
 gold=0 depth=1 dead=false
 msg="enter the depths..."
 gen_level()
end

-->8
-- generation

function gen_level()
 map={} seen={}
 for i=0,w*h-1 do
  map[i]=0 seen[i]=false
 end
 rooms={}
 for try=1,40 do
  local rw=4+flr(rnd(5))
  local rh=3+flr(rnd(4))
  local rx=1+flr(rnd(w-rw-2))
  local ry=1+flr(rnd(h-rh-2))
  local ok=true
  for o in all(rooms) do
   if rx<o.x+o.w+1 and rx+rw+1>o.x
   and ry<o.y+o.h+1 and ry+rh+1>o.y then
    ok=false break
   end
  end
  if ok then
   for y=ry,ry+rh-1 do
    for x=rx,rx+rw-1 do
     map[x+y*w]=1
    end
   end
   add(rooms,{x=rx,y=ry,w=rw,h=rh,
    cx=rx+flr(rw/2),cy=ry+flr(rh/2)})
  end
 end
 for i=2,#rooms do
  carve(rooms[i-1],rooms[i])
 end
 local s=rooms[1]
 px=s.cx py=s.cy
 local e=rooms[#rooms]
 stx=e.cx sty=e.cy
 mons={} items={}
 for i=2,#rooms do populate(rooms[i]) end
 compute_fov()
end

function carve(a,b)
 for x=min(a.cx,b.cx),max(a.cx,b.cx) do
  map[x+a.cy*w]=1
 end
 for y=min(a.cy,b.cy),max(a.cy,b.cy) do
  map[b.cx+y*w]=1
 end
end

function populate(rm)
 local n=min(3,flr(rnd(1.5+depth*0.5)))
 for i=1,n do
  local x=rm.x+flr(rnd(rm.w))
  local y=rm.y+flr(rnd(rm.h))
  if free(x,y) then add_mon(x,y) end
 end
 if rnd()<0.6 then
  local x=rm.x+flr(rnd(rm.w))
  local y=rm.y+flr(rnd(rm.h))
  if free(x,y) then add_item(x,y) end
 end
end

function add_mon(x,y)
 local maxt=min(#montypes,1+flr((depth+1)/2))
 local t=montypes[1+flr(rnd(maxt))]
 local hp=t.hp+flr(depth/3)
 add(mons,{x=x,y=y,n=t.n,g=t.g,
  c=t.c,hp=hp,mhp=hp,atk=t.atk,
  gd=t.gd,sight=6})
end

function add_item(x,y)
 local r=rnd()
 local k="potion"
 if r>=0.5 and r<0.85 then k="gold"
 elseif r>=0.85 then k="sword" end
 add(items,{x=x,y=y,k=k})
end

function iswall(x,y)
 if x<0 or x>=w or y<0 or y>=h then
  return true
 end
 return map[x+y*w]==0
end

function free(x,y)
 if iswall(x,y) then return false end
 if x==px and y==py then return false end
 if x==stx and y==sty then return false end
 if mon_at(x,y) then return false end
 for it in all(items) do
  if it.x==x and it.y==y then return false end
 end
 return true
end

function mon_at(x,y)
 for m in all(mons) do
  if m.x==x and m.y==y then return m end
 end
end

function item_at(x,y)
 for it in all(items) do
  if it.x==x and it.y==y then return it end
 end
end

-->8
-- turns & combat

function _update60()
 if dead then
  if btnp(4) or btnp(5) then start_game() end
  return
 end
 local dx,dy=0,0
 if btnp(0) then dx=-1
 elseif btnp(1) then dx=1
 elseif btnp(2) then dy=-1
 elseif btnp(3) then dy=1 end
 if dx!=0 or dy!=0 then
  if try_player(dx,dy) then
   enemy_turn()
   compute_fov()
  end
 end
end

function try_player(dx,dy)
 local nx,ny=px+dx,py+dy
 if iswall(nx,ny) then return false end
 local m=mon_at(nx,ny)
 if m then hit_mon(m) return true end
 px=nx py=ny
 local it=item_at(nx,ny)
 if it then pickup(it) end
 if px==stx and py==sty then descend() end
 return true
end

function hit_mon(m)
 local d=patk+flr(rnd(2))
 m.hp-=d
 msg="you hit "..m.n.." ("..d..")"
 if m.hp<=0 then
  del(mons,m)
  gold+=m.gd
  msg="you slay the "..m.n.."!"
 end
end

function pickup(it)
 if it.k=="potion" then
  php=min(pmax,php+8)
  msg="quaff potion (+8 hp)"
 elseif it.k=="gold" then
  local g=flr(rnd(6))+3
  gold+=g msg="+"..g.." gold"
 else
  patk+=1
  msg="a sharper blade! atk="..patk
 end
 del(items,it)
end

function descend()
 depth+=1
 pmax+=2 php=min(pmax,php+4)
 gen_level()
 msg="you descend to depth "..depth
end

function enemy_turn()
 for m in all(mons) do
  local md=abs(m.x-px)+abs(m.y-py)
  if md==1 then
   local d=m.atk+flr(rnd(2))
   php-=d
   msg="the "..m.n.." hits you ("..d..")"
   if php<=0 then
    php=0 dead=true
    msg="slain by a "..m.n.." on depth "..depth
   end
  elseif md<=m.sight then
   step_toward(m)
  elseif rnd()<0.3 then
   local r=flr(rnd(4))
   move_mon(m,
    r==0 and 1 or (r==1 and -1 or 0),
    r==2 and 1 or (r==3 and -1 or 0))
  end
 end
end

function step_toward(m)
 local dx=px>m.x and 1 or (px<m.x and -1 or 0)
 local dy=py>m.y and 1 or (py<m.y and -1 or 0)
 if abs(px-m.x)>=abs(py-m.y) then
  if not (dx!=0 and move_mon(m,dx,0)) then
   if dy!=0 then move_mon(m,0,dy) end
  end
 else
  if not (dy!=0 and move_mon(m,0,dy)) then
   if dx!=0 then move_mon(m,dx,0) end
  end
 end
end

function move_mon(m,dx,dy)
 local nx,ny=m.x+dx,m.y+dy
 if iswall(nx,ny) then return false end
 if nx==px and ny==py then return false end
 if mon_at(nx,ny) then return false end
 m.x=nx m.y=ny return true
end

-->8
-- fov & draw

function compute_fov()
 vis={}
 local r=5
 for dy=-r,r do
  for dx=-r,r do
   if dx*dx+dy*dy<=r*r then
    local tx,ty=px+dx,py+dy
    if tx>=0 and tx<w and ty>=0 and ty<h
    and los(tx,ty) then
     vis[tx+ty*w]=true
     seen[tx+ty*w]=true
    end
   end
  end
 end
end

function los(tx,ty)
 local d=max(abs(tx-px),abs(ty-py))
 if d==0 then return true end
 local sx=(tx-px)/d
 local sy=(ty-py)/d
 local x,y=px+0.5,py+0.5
 for i=1,d-1 do
  x+=sx y+=sy
  if iswall(flr(x),flr(y)) then
   return false
  end
 end
 return true
end

function _draw()
 cls(0)
 camx=mid(0,px*ts-60,w*ts-128)
 camy=mid(0,py*ts-60,h*ts-128)
 local tx0=flr(camx/ts)
 local ty0=flr(camy/ts)
 for ty=ty0,ty0+16 do
  for tx=tx0,tx0+16 do
   if tx>=0 and tx<w and ty>=0 and ty<h then
    local i=tx+ty*w
    if seen[i] then
     local sx,sy=tx*ts-camx,ty*ts-camy
     local v=vis[i]
     if map[i]==0 then
      rectfill(sx,sy,sx+7,sy+7,v and 6 or 13)
     else
      rectfill(sx,sy,sx+7,sy+7,v and 5 or 1)
      if v then pset(sx+3,sy+3,6) end
     end
    end
   end
  end
 end
 -- stairs
 draw_glyph(stx,sty,">",12,true)
 -- items
 for it in all(items) do
  local g,c="!",14
  if it.k=="gold" then g,c="$",9
  elseif it.k=="sword" then g,c="/",12 end
  draw_glyph(it.x,it.y,g,c)
 end
 -- monsters
 for m in all(mons) do
  draw_glyph(m.x,m.y,m.g,m.c)
 end
 -- player (bright, with a marker box)
 local sx,sy=px*ts-camx,py*ts-camy
 print("@",sx+2,sy+1,10)
 draw_ui()
end

function draw_glyph(x,y,g,c,always)
 if always or vis[x+y*w] then
  local sx,sy=x*ts-camx,y*ts-camy
  print(g,sx+2,sy+1,c)
 end
end

function draw_ui()
 rectfill(0,0,127,6,0)
 -- hp bar
 print("hp",1,1,8)
 rect(12,1,52,5,8)
 rectfill(13,2,13+(php/pmax)*38,4,8)
 print(php.."/"..pmax,16,1,7)
 print("atk"..patk,56,1,9)
 print("d"..depth,84,1,12)
 print(""..gold.."g",104,1,10)
 -- message
 rectfill(0,121,127,127,0)
 print(msg,1,122,6)
 if dead then
  rectfill(20,50,108,76,0)
  rect(20,50,108,76,8)
  print("you  died",44,56,8)
  print("depth "..depth.."  "..gold.."g",
   36,64,7)
  print("z: try again",38,70,6)
 end
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

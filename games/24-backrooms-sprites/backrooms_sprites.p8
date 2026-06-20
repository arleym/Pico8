pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- backrooms bloom 2x (sprites)
-- a backrooms bloom 2x fork
-- by claude
--
-- you are a grey alien, deep in
-- the backrooms. climb floor
-- by floor toward the entrance
-- the hazmat crews pour from,
-- devour them, spread your
-- nest, and escape into
-- reality. score = nest size.
--
-- same as cart 23, but the alien
-- and the hazmat crews are drawn
-- from the sprite sheet (animated)
-- so you can redraw them in the
-- editor. see pico8_editing_guide.md.
-- sprite blocks (2x2 / 16px):
--  0,2 = alien frames a,b
--  4,6 = human frames a,b
--   (human body uses col 7/white,
--    recoloured per prey type)

w=32 h=24 ts=16

-- hazmat npcs = prey. they
-- flee, they never harm you.
-- hp=resilience, yld=biomass.
preytypes={
 {n="straggler",g="h",c=7,hp=2,yld=2,sight=5},
 {n="hazmat crew",g="H",c=12,hp=3,yld=3,sight=6},
 {n="medic",g="+",c=11,hp=4,yld=5,sight=6},
 {n="warden",g="w",c=8,hp=6,yld=8,sight=7},
 {n="overseer",g="o",c=14,hp=9,yld=12,sight=8},
}

-- level palettes. mostly the
-- classic backrooms yellow,
-- sometimes blue or grey.
pals={
 {fl=10,fd=9, wl=4,wd=2, dot=9,  nst=3,nd=3,
  name="yellow"},
 {fl=12,fd=1, wl=1,wd=0, dot=13, nst=11,nd=3,
  name="blue"},
 {fl=6, fd=5, wl=5,wd=0, dot=13, nst=11,nd=3,
  name="grey"},
}

function _init()
 cartdata("rle_brspr_v1")
 best=dget(0)
 start_game()
end

function start_game()
 virul=2 biomass=0 nest=0
 nlev=12 lev=nlev won=false
 frames=0 finalt=0 roari=0 roart=0
 msg="you wake in the deep dark..."
 init_sfx()
 gen_level()
end

-- how close to the surface we
-- are: 1 deep (start) .. nlev
-- at the entrance. drives the
-- hazmat count + toughness.
function prox() return nlev-lev+1 end

-->8
-- generation

function pick_palette()
 local r=rnd()
 if r<0.7 then plt=pals[1]
 elseif r<0.85 then plt=pals[2]
 else plt=pals[3] end
end

function gen_level()
 pick_palette()
 map={} seen={} mould={}
 for i=0,w*h-1 do
  map[i]=0 seen[i]=false mould[i]=false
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
 levmould=0
 spread(px,py)
 local e=rooms[#rooms]
 stx=e.cx sty=e.cy
 mons={} items={}
 for i=2,#rooms do populate(rooms[i]) end
 floorcount=0
 for i=0,w*h-1 do
  if map[i]==1 then floorcount+=1 end
 end
 compute_fov()
end

-- a free taunt: cycle through a
-- few 8-bit creature screeches.
function roar()
 roari=roari%3+1
 sfx(6+roari)
 roart=14
end

-- the exit only opens once the
-- whole floor is nest, or every
-- hazmat crew is gone.
function unlocked()
 return levmould>=floorcount or #mons==0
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
 local n=min(3,flr(rnd(1.5+prox()*0.5)))
 for i=1,n do
  local x=rm.x+flr(rnd(rm.w))
  local y=rm.y+flr(rnd(rm.h))
  if free(x,y) then add_prey(x,y) end
 end
 if rnd()<0.7 then
  local x=rm.x+flr(rnd(rm.w))
  local y=rm.y+flr(rnd(rm.h))
  if free(x,y) then add_item(x,y) end
 end
end

function add_prey(x,y)
 local maxt=min(#preytypes,1+flr((prox()+1)/2))
 local t=preytypes[1+flr(rnd(maxt))]
 local hp=t.hp+flr(prox()/3)
 add(mons,{x=x,y=y,n=t.n,g=t.g,
  c=t.c,hp=hp,yld=t.yld,sight=t.sight})
end

function add_item(x,y)
 local r=rnd()
 local k="material"
 if r>=0.55 and r<0.85 then k="nutrient"
 elseif r>=0.85 then k="enzyme" end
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
 if prey_at(x,y) then return false end
 for it in all(items) do
  if it.x==x and it.y==y then return false end
 end
 return true
end

function prey_at(x,y)
 for m in all(mons) do
  if m.x==x and m.y==y then return m end
 end
end

function item_at(x,y)
 for it in all(items) do
  if it.x==x and it.y==y then return it end
 end
end

-- mark a tile as nest, count once
function spread(x,y)
 if iswall(x,y) then return end
 local i=x+y*w
 if not mould[i] then
  mould[i]=true nest+=1 levmould+=1
 end
end

-->8
-- turns

function _update60()
 if won then
  if btnp(4) or btnp(5) then start_game() end
  return
 end
 frames+=1
 if roart>0 then roart-=1 end
 if btnp(5) then roar() end
 local acted=false
 local dx,dy=0,0
 if btnp(0) then dx=-1
 elseif btnp(1) then dx=1
 elseif btnp(2) then dy=-1
 elseif btnp(3) then dy=1 end
 if dx!=0 or dy!=0 then
  acted=try_player(dx,dy)
 elseif btnp(4) then
  acted=bloom()
 end
 if acted then
  enemy_turn()
  compute_fov()
 end
end

function try_player(dx,dy)
 local nx,ny=px+dx,py+dy
 if iswall(nx,ny) then return false end
 local m=prey_at(nx,ny)
 if m then consume(m) return true end
 px=nx py=ny
 spread(px,py)
 local it=item_at(nx,ny)
 if it then pickup(it) end
 if px==stx and py==sty then
  if unlocked() then ascend()
  else msg="the door is sealed shut..." sfx(6) end
 end
 return true
end

function consume(m)
 local d=virul+flr(rnd(2))
 m.hp-=d
 msg="you tear into the "..m.n
 if m.hp<=0 then
  del(mons,m)
  biomass+=m.yld
  spread(m.x,m.y)
  msg="consumed! +"..m.yld.." biomass"
  sfx(1)
 else
  sfx(0)
 end
end

-- spend biomass to push the
-- nest into open neighbours.
function bloom()
 local grew=0
 for dy=-1,1 do
  for dx=-1,1 do
   local x,y=px+dx,py+dy
   if biomass>0 and not iswall(x,y)
   and not mould[x+y*w] then
    spread(x,y) biomass-=1 grew+=1
   end
  end
 end
 if grew>0 then
  msg="the nest blooms (+"..grew..")"
  sfx(3)
  return true
 end
 msg=biomass<=0 and "no biomass to bloom"
  or "already infested here"
 sfx(6)
 return false
end

function pickup(it)
 if it.k=="material" then
  biomass+=4 msg="absorb material (+4)"
 elseif it.k=="nutrient" then
  biomass+=9 msg="rich nutrient (+9)"
 else
  virul+=1 msg="enzyme! virulence="..virul
 end
 sfx(2)
 del(items,it)
end

-- climb toward the surface.
-- past floor 1 = escape = win.
function ascend()
 lev-=1
 if lev<1 then
  won=true
  finalt=flr(frames/60)
  if best==0 or finalt<best then
   best=finalt dset(0,best)
  end
  msg="you spill into reality. free!"
  sfx(5)
  return
 end
 biomass+=5
 sfx(4)
 gen_level()
 msg=lev==1
  and "the entrance! they swarm here..."
  or "you climb to floor "..lev
end

function enemy_turn()
 for m in all(mons) do
  -- nest material is sticky: a crew
  -- standing on mould skips ~half
  -- its turns, so it moves slower.
  if not (mould[m.x+m.y*w] and rnd()<0.5) then
   local md=abs(m.x-px)+abs(m.y-py)
   if md<=m.sight then
    flee(m)
   elseif rnd()<0.4 then
    local r=flr(rnd(4))
    move_prey(m,
     r==0 and 1 or (r==1 and -1 or 0),
     r==2 and 1 or (r==3 and -1 or 0))
   end
  end
 end
end

-- run away from the mould
function flee(m)
 local dx=m.x>px and 1 or (m.x<px and -1 or 0)
 local dy=m.y>py and 1 or (m.y<py and -1 or 0)
 if dx==0 then dx=flr(rnd(2))*2-1 end
 if dy==0 then dy=flr(rnd(2))*2-1 end
 if abs(px-m.x)>=abs(py-m.y) then
  if not move_prey(m,dx,0) then
   move_prey(m,0,dy)
  end
 else
  if not move_prey(m,0,dy) then
   move_prey(m,dx,0)
  end
 end
end

function move_prey(m,dx,dy)
 local nx,ny=m.x+dx,m.y+dy
 if iswall(nx,ny) then return false end
 if nx==px and ny==py then return false end
 if prey_at(nx,ny) then return false end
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
 -- 16px tiles: center the player's
 -- tile on the 128px screen.
 camx=mid(0,px*ts-56,w*ts-128)
 camy=mid(0,py*ts-56,h*ts-128)
 local tx0=flr(camx/ts)
 local ty0=flr(camy/ts)
 for ty=ty0,ty0+8 do
  for tx=tx0,tx0+8 do
   if tx>=0 and tx<w and ty>=0 and ty<h then
    local i=tx+ty*w
    if seen[i] then
     local sx,sy=tx*ts-camx,ty*ts-camy
     local v=vis[i]
     if map[i]==0 then
      rectfill(sx,sy,sx+15,sy+15,
       v and plt.wl or plt.wd)
     else
      rectfill(sx,sy,sx+15,sy+15,
       v and plt.fl or plt.fd)
      if v then
       pset(sx+4,sy+10,plt.dot)
       pset(sx+11,sy+4,plt.dot)
       pset(sx+9,sy+12,plt.dot)
      end
      if mould[i] then
       draw_mould(sx,sy,v)
      end
     end
    end
   end
  end
 end
 -- stairs up / exit: only when it's
 -- in view (no peeking through the
 -- dark). bright green at entrance.
 if vis[stx+sty*w] then
  local dx,dy=stx*ts-camx,sty*ts-camy
  local up=unlocked()
  local c=up and 11 or 8
  rectfill(dx+2,dy+2,dx+13,dy+13,0)
  rect(dx+2,dy+2,dx+13,dy+13,c)
  print("\^w\^t"..(up and "^" or "x"),dx+4,dy+4,c)
 end
 -- material
 for it in all(items) do
  local g,c="*",11
  if it.k=="nutrient" then g,c="@",3
  elseif it.k=="enzyme" then g,c="%",14 end
  draw_glyph(it.x,it.y,g,c)
 end
 -- hazmat crews: stick-figure humans
 for m in all(mons) do
  draw_npc(m)
 end
 -- you: a grey et-style alien
 local sx,sy=px*ts-camx,py*ts-camy
 draw_alien(sx,sy)
 if roart>0 then
  local rr=(14-roart)*3
  circ(sx+8,sy+8,rr,7)
  circ(sx+8,sy+8,rr+5,10)
 end
 draw_ui()
end

-- speckled nest overlay (16px)
function draw_mould(sx,sy,v)
 local c=v and plt.nst or plt.nd
 pset(sx+2,sy+4,c)
 pset(sx+8,sy+2,c)
 pset(sx+12,sy+8,c)
 pset(sx+4,sy+12,c)
 pset(sx+10,sy+13,c)
 pset(sx+13,sy+3,c)
 pset(sx+6,sy+9,c)
end

function draw_glyph(x,y,g,c,always)
 if always or vis[x+y*w] then
  local sx,sy=x*ts-camx,y*ts-camy
  -- 2x glyph, centred in the tile
  print("\^w\^t"..g,sx+4,sy+4,c)
 end
end

-- frame index for the 2-frame walk
-- cycle (swaps ~4x/second).
function aframe() return flr(frames/15)%2 end

-- hazmat human, drawn from the sprite
-- sheet (blocks at sprites 4 & 6) and
-- recoloured to the prey's type colour
-- (the body is painted in white / 7).
function draw_npc(m)
 if not vis[m.x+m.y*w] then return end
 local sx,sy=m.x*ts-camx,m.y*ts-camy
 ovalfill(sx+5,sy+14,sx+11,sy+15,1) -- ground shadow
 pal(7,m.c)                         -- white -> type colour
 spr(4+aframe()*2,sx,sy,2,2)
 pal()
end

-- you: a grey alien, drawn from the
-- sprite sheet (blocks at sprites 0&2).
function draw_alien(sx,sy)
 ovalfill(sx+5,sy+14,sx+11,sy+15,1) -- ground shadow
 spr(aframe()*2,sx,sy,2,2)
end

function draw_ui()
 rectfill(0,0,127,6,0)
 print("bio"..biomass,1,1,11)
 print("nst"..nest,32,1,3)
 print("itm"..(#items+#mons),64,1,10)
 print("f"..lev.."/"..nlev,96,1,7)
 rectfill(0,121,127,127,0)
 print(msg,1,122,6)
 print("\142blm \151roar",88,122,5)
 if won then draw_win() end
end

function draw_win()
 rectfill(14,38,114,90,0)
 rect(14,38,114,90,11)
 print("escaped into reality!",22,44,11)
 print("nest size "..nest,40,54,7)
 print("time "..tstr(finalt),40,62,10)
 print("best "..(best>0 and tstr(best)
  or "--:--"),40,70,6)
 print("\142 play again",38,82,5)
end

-- seconds -> m:ss
function tstr(s)
 local ss=s%60
 return flr(s/60)..":"..(ss<10 and "0" or "")..ss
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
 mksfx(0,4,{{34,3,4,0},{26,3,3,0}})              -- bite
 mksfx(1,5,{{30,6,5,3},{18,6,4,0},{8,6,3,5}})    -- devour
 mksfx(2,6,{{30,4,4,0},{38,4,5,0},{44,4,4,0}})   -- pickup
 mksfx(3,7,{{16,5,4,0},{22,5,4,0}})              -- bloom
 mksfx(4,8,{{24,0,5,0},{31,0,5,0},{38,0,4,0}})   -- ascend
 mksfx(5,9,{{31,4,5,0},{38,4,5,0},{43,4,6,0},{50,4,6,0}}) -- escape
 mksfx(6,8,{{8,2,3,0}})                          -- fail thunk
 -- 7,8,9: creature roars (cycled by x)
 mksfx(7,7,{{20,7,5,1},{40,7,6,1},{30,6,6,3},{14,6,4,5}})
 mksfx(8,9,{{16,6,6,1},{10,6,6,3},{6,6,5,0},{22,7,5,3}})
 mksfx(9,6,{{36,7,5,6},{46,7,6,1},{54,7,6,3},{30,6,4,5}})
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000066660000000000006666000000000000077000000000000007700000000000000000000000000000000000000000000000000000000000000000000000
00000666666000000000066666600000000000777700000000000077770000000000000000000000000000000000000000000000000000000000000000000000
00000616616000000000061661600000000000777700000000000077770000000000000000000000000000000000000000000000000000000000000000000000
00000616616000000000061661600000000000077000000000000007700000000000000000000000000000000000000000000000000000000000000000000000
00000666666000000000066666600000000000077000000000000007700000000000000000000000000000000000000000000000000000000000000000000000
00000066660000000000006666000000000077777777000000007777777700000000000000000000000000000000000000000000000000000000000000000000
00000006600000000000000660000000000000077000000000000007700000000000000000000000000000000000000000000000000000000000000000000000
00006606606600000006600660066000000000077000000000000007700000000000000000000000000000000000000000000000000000000000000000000000
00060006600060000000600660060000000000077000000000000007700000000000000000000000000000000000000000000000000000000000000000000000
00000006600000000000000660000000000000700700000000000007700000000000000000000000000000000000000000000000000000000000000000000000
00000006600000000000000660000000000000700700000000000070070000000000000000000000000000000000000000000000000000000000000000000000
00000060060000000000000660000000000007000070000000000700070000000000000000000000000000000000000000000000000000000000000000000000
00000060060000000000006006000000000007000070000000000700007000000000000000000000000000000000000000000000000000000000000000000000
00000600006000000000006006000000000007000070000000007000007000000000000000000000000000000000000000000000000000000000000000000000
00000500005000000000050000500000000050000005000000050000000500000000000000000000000000000000000000000000000000000000000000000000

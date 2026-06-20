pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- never nuke
-- by claude
--
-- you are the officer in charge of
-- the button that launches all the
-- nukes. your one job: never press
-- it. there is no win screen --
-- only the not-pressing.
--
-- if you press it, the launch is
-- permanent: the cart locks itself
-- via cartdata, so this copy can
-- never be played again.

-- colors
red=8
dred=2  -- pico-8 "dark red"

function _init()
 -- disguised id: looks like a system
 -- file so the "spent" save isn't
 -- obvious to delete. (see readme)
 cartdata("rle_biosbackup")
 init_sfx()
 -- 0 = launched (permanent)
 if dget(0)==1 then
  st="locked"
 else
  st="title"
 end
 t=0
 ft=0      -- flash timer
 kt=0      -- klaxon retrigger
 push=0    -- button press anim
 guard=false
end

-->8
-- update

function _update60()
 t+=1
 if st=="title" then
  if btnp(4) or btnp(5) then
   sfx(2) st="terms" t=0
  end

 elseif st=="terms" then
  if btnp(4) or btnp(5) then
   sfx(2) st="armed" t=0 guard=true
  end

 elseif st=="armed" then
  -- require a release after arming so
  -- the start press can't roll over
  -- into an instant launch.
  if guard then
   if not(btn(4) or btn(5)) then
    guard=false
   end
  -- the whole game: don't press it.
  elseif btn(4) or btn(5) then
   push=min(push+1,4)
   if push>=4 then detonate() end
  else
   push=max(push-1,0)
  end

 elseif st=="boom" then
  ft+=1
  kt-=1
  if kt<=0 then sfx(0) kt=42 end
  if ft>300 then st="over" end

 elseif st=="over" or st=="locked" then
  -- no escape. the button was pressed.
 end
end

function detonate()
 dset(0,1)  -- write lock immediately
 st="boom" ft=0 kt=0 push=0
end

-->8
-- draw

function _draw()
 if st=="title" then
  draw_title()
 elseif st=="terms" then
  draw_terms()
 elseif st=="armed" then
  draw_armed()
 elseif st=="boom" then
  draw_boom()
 else
  draw_over()
 end
end

function draw_title()
 cls(0)
 -- header
 print("** officer's briefing **",16,8,red)
 local y=24
 txt("you are the officer in",y) y+=8
 txt("charge of the button that",y) y+=8
 txt("launches all of the nukes.",y) y+=12
 print("your job:",36,y,7) y+=10
 print("never press the button.",16,y,red) y+=16
 -- 3d start button
 btn3d_rect(38,98,90,114)
 print("start",55,103,dred)
 if (t\30)%2==0 then
  print("\142/\151 to begin",36,122,5)
 end
end

function txt(s,y)
 print(s,8,y,6)
end

-- legalese / consent screen between
-- the briefing and the button.
function draw_terms()
 cls(0)
 print("** the covenant **",24,8,red)
 local y=24
 txt("by pressing the i agree",y) y+=8
 txt("button below, i enter a",y) y+=8
 txt("solemn covenant to never",y) y+=8
 txt("press the nuke button --",y) y+=8
 txt("no matter how curious i am,",y) y+=8
 txt("or how pressable it looks.",y) y+=14
 -- 3d "i agree" button
 btn3d_rect(34,92,94,108)
 print("i agree",50,97,dred)
 if (t\30)%2==0 then
  print("\142/\151 to agree",36,118,5)
 end
end

function draw_armed()
 cls(0)
 -- the big button (a touch smaller now
 -- to leave room for text around it)
 draw_bigbutton(64,62,push)
 -- flashing warning up top
 if (t\45)%2==0 then
  print("do not press",40,3,dred)
 end
 -- bottom: either button launches
 print("press either button",26,114,8)
 print("to launch all the nukes",18,121,8)
end

function draw_boom()
 -- flashing warning light above +
 -- klaxon strobe over the whole room
 local on=(ft\6)%2==0
 if on then
  cls(red)
 else
  cls(0)
 end
 -- the flashing lamp at the top
 if on then
  circfill(64,-6,22,10)
  circ(64,-6,22,9)
 end
 -- big alarm text, jittered
 local jx=on and 0 or 1
 if ft%8<6 then
  local c=on and 7 or red
  prbig("launch",24+jx,46,c)
  prbig("detected",12+jx,62,c)
 end
 print("\151 missiles away \151",30,108,
  on and 0 or 7)
end

function draw_over()
 cls(0)
 -- scorched, dead screen with a big
 -- radiation trefoil overhead
 trefoil(64,40,32,dred)
 trefoil(64,40,26,red)
 print("game over",44,76,red)
 print("you pressed the button.",18,90,7)
 print("we all died.",40,98,7)
 if st=="locked" then
  print("this launcher is spent.",18,114,5)
 else
  print("there is no reset.",30,114,5)
 end
end

-->8
-- button art

-- 3d round button: dark-red base /
-- rim, red domed face, gloss, with
-- a dark-red trefoil engraved on it.
-- p = press depth (0..4)
function draw_bigbutton(cx,cy,p)
 local r=48
 -- raised dome: the red top sits just
 -- above the dark-red base, so the rim
 -- reads as the button's side wall --
 -- thin at the top, a little wider at
 -- the bottom. pressing sinks the top.
 local fy=cy-2+p
 circfill(cx,cy,r,dred)   -- base / side wall
 circfill(cx,fy,r-4,red)  -- domed top face
 -- engraved trefoil, dark red
 trefoil(cx,fy,26,dred)
end

-- 3d start button (rounded-ish rect)
function btn3d_rect(x0,y0,x1,y1)
 rectfill(x0,y0+2,x1,y1+3,0)    -- shadow
 rectfill(x0,y0,x1,y1,dred)     -- base
 rectfill(x0+1,y0+1,x1-1,y1-3,red) -- face
 line(x0+1,y0+1,x1-1,y0+1,14)   -- top gloss
end

-- nuclear trefoil: center disk +
-- three 60-deg blades (gaps 60 deg)
function trefoil(cx,cy,r,col)
 local r0=r*0.18   -- center hub
 local r1=r*0.32   -- blade inner
 local r2=r        -- blade outer
 -- blade centers (turns). atan2 has
 -- y down, so 0.75=up; one blade up,
 -- two below, 120 deg apart.
 local b={0.75,0.75+1/3,0.75+2/3}
 local hw=1/12     -- half blade=30deg
 for y=-r,r do
  for x=-r,r do
   local d=sqrt(x*x+y*y)
   if d<=r0 then
    pset(cx+x,cy+y,col)
   elseif d>=r1 and d<=r2 then
    local a=atan2(x,y)
    for i=1,3 do
     local da=abs(((a-b[i]+0.5)%1)-0.5)
     if da<=hw then
      pset(cx+x,cy+y,col)
      break
     end
    end
   end
  end
 end
end

-- chunky 2x text via print scaling
function prbig(s,x,y,c)
 print("\^w\^t"..s,x,y,c)
end

-->8
-- sfx

-- mksfx(slot,speed,notes) -- each
-- note {pitch,wave,vol,effect}.
-- writes raw sfx ram like the other
-- carts in this repo.
function mksfx(i,s,ns)
 local b=0x3200+i*68
 memset(b,0,68) poke(b+65,s)
 for j=1,#ns do local n=ns[j]
  local v=n[1]+n[2]*64+n[3]*512+n[4]*4096
  poke(b+(j-1)*2,v%256)
  poke(b+(j-1)*2+1,flr(v/256)) end
end

function init_sfx()
 -- 0: klaxon wail (two-tone, sawtooth)
 mksfx(0,14,{
  {19,2,6,0},{24,2,6,0},{19,2,6,0},
  {24,2,6,0},{19,2,6,0},{24,2,5,0}})
 -- 2: arm/confirm beep
 mksfx(2,8,{{28,5,4,0},{36,5,5,0}})
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

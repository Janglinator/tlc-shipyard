-- A pose is evaluated from game time, in centimetres relative to the yard.
-- No world references, sound playback, payment or saved state live here.
local Idle=require("sy_idle")
local M={}
M.__index=M
local home,back,rest=460,-2360,735
-- On the service stop both lowered tools clear the deck, but the lens
-- and the exposed wiring below the brow are within wrench range.
local serviceHeight,servicePitch=495,-42
-- Leave room for a 162 cm sideways gesture and at least 7 m between
-- centres with the two parked cars at -3440 and 2550.
local west,east=-2550,1650
local function clamp(x,a,b) return math.max(a,math.min(x,b)) end
local function mix(a,b,w) return a+(b-a)*w end
local function unit(t) return clamp(t,0,1) end
-- Zero speed and acceleration at the ends of each travel segment.
local function ease(t)
    t=unit(t)
    return unit(t*t*t*(10+t*(-15+6*t)))
end
local function pulse(t) return math.sin(math.pi*unit(t))^2 end
local function travel(a,b) return 1.3+math.abs(b-a)/1600 end

function M.new()
    return setmetatable({phase="offline",stage="offline",x=home,y=back,z=serviceHeight,progress=0,
        neutralBoom=89,wave=0,curl=-60,out=0,elbow=-23,turn=0,light=0,
        boom=89,yaw=0,pitch=servicePitch,roll=-15,sway=0,drive=0,reach=0,lens=0,arc=false,pass=0,
        tx=home,ty=-700,tz=260},M)
end

-- Reloading a powered yard may trigger an inspection, never an installation.
function M:resume()
    self.progress=0
    self.phase,self.stage="idle","idle"
    self.x,self.y,self.z=home,back,rest
    self.yaw,self.pitch,self.roll,self.sway=0,-16,0,0
    self.drive,self.reach,self.lens,self.arc,self.pass=0,0,1,false,0
    self.last,self.heading,self.idleSince,self.bearing=nil,nil,nil,nil
    self.rail,self.speed,self.flank,self.walk,self.clearance=nil,nil,nil,nil,nil
    self.flair,self.gesture,self.show,self.nextShow,self.cue=nil,nil,nil,nil,nil
    Idle.apply(self,0,nil)
end

local function begin(d,phase,time)
    d.phase,d.since,d.idleSince=phase,time,nil
    d.rail,d.speed,d.flank,d.walk,d.clearance=nil,nil,nil,nil,nil
    d.progress0=d.progress
    d.x0,d.y0,d.z0,d.r0,d.bank=d.x,d.y,d.z,d.reach,d.sway
    d.pass,d.arc=0,false
end

-- The heavy crosshead can swing up to 11.8 m off the track. Hold its
-- position once seated and let the lighter forearm ride the waves.
function M.station(y,stop,tx,angle)
    local nx,ny=M.normal(1,angle or 0)
    local lateral=((stop or 0)-(tx or 0))*nx
    local setback=math.max(715,(440-lateral)/math.max(.1,-ny))
    return clamp(y-setback,back,-1180)
end

-- The carriage stays on its rail. Share the lateral reach with the
-- upper ram and tuck the elbow in on the side nearest a quay.
function M.elbow(hand,stop,y,tx,ty,angle)
    local dir=hand and hand.dir or 1
    local span=(ty-y)*dir
    local side=hand and hand.side or 1
    local bias=math.min(hand and 128 or 254,span*.36)
    local forward=math.min(hand and 800 or 500,span*(hand and .39 or .52))
    local dx,dy=.42*(tx-stop)+side*bias,dir*forward
    -- When the trolley runs out of track near an end, simply reaching
    -- diagonally would drive the elbow through the plane of the plate.
    local nx,ny=M.normal(dir,angle or 0)
    local gap=(stop+dx-tx)*nx+(y+dy-ty)*ny
    local move=math.max(0,145-gap)
    return dx+nx*move,dy+ny*move
end

-- Project a stroke back along the local plate normal. The two rails
-- approach from opposite sides of the same rotated hull.
function M.normal(dir,angle)
    local a=math.rad(angle)
    return dir*math.sin(a),-dir*math.cos(a)
end

function M:start(kind,time,target)
    self.progress=0
    begin(self,kind,time)
    self.last=time
    self.short=false
    if kind=="install" then
        -- On rapid consecutive orders, fold at the old contact first.
        self.fold=self.reach>0 and .95 or 0
        self.goal=target
        self.stop=target and (target.stop or target.x) or home
        self.workY=target and M.station(target.y,self.stop,target.x,target.angle) or back
        self.run=math.max(travel(self.x,self.stop),target and target.travel or 0)
    end
end

-- The lens leads the carriage. Keep yaw continuous across the back of the
-- bearing. Slew limits avoid a near-instant flip when someone walks under it.
local function look(d,x,y,z,roll,dt,g)
    local dx,dy=x-d.x,y-d.y-20
    local flat=math.sqrt(dx*dx+dy*dy)
    -- Never feed an expressive offset back into the gaze straight down.
    if flat>12 then d.bearing=math.deg(math.atan(-dx,dy)) end
    local yaw=d.bearing or 0
    local pitch=clamp(math.deg(math.atan(z-d.z+95,flat)),-70,65)
    if g then
        if g.focus then
            -- Look away from the player to inspect a specific tool.
            yaw=yaw+((g.yaw-yaw+180)%360-180)*g.focus
            pitch=mix(pitch,g.pitch,g.focus)
        else
            yaw=yaw+(g.yaw or 0)
            pitch=pitch+(g.pitch or 0)
        end
        yaw=yaw+(g.glance or 0)
        pitch=clamp(pitch+(g.nod or 0),-70,65)
        roll=roll+(g.roll or 0)
    end
    local gain=1-math.exp(-8*dt)
    local turn=(yaw-d.yaw+180)%360-180
    d.yaw=d.yaw+clamp(turn*gain,-155*dt,155*dt)
    d.pitch=d.pitch+clamp((pitch-d.pitch)*gain,-110*dt,110*dt)
    d.roll=mix(d.roll,roll,1-math.exp(-5*dt))
end

-- Approach from the nearer side, then trail a walking operator. The
-- dead band keeps footsteps and boat roll from swapping sides repeatedly.
local function follow(d,time,player,dt)
    local x=d.rail or home
    local v=d.speed or 0
    local target=home
    if player then
        local dx=player.x-x
        local gap=480-260*ease((math.abs(player.y-back)-180)/800)
        if not d.flank then d.flank=dx>=0 and -1 or 1 end
        d.walk=d.walk or player.x
        if math.abs(player.x-d.walk)>82 then
            if player.z<rest then d.flank=player.x>d.walk and -1 or 1 end
            d.walk=player.x
        end
        if player.x>east-gap*.8 then d.flank=-1
        elseif player.x<west+gap*.8 then d.flank=1 end
        -- Cruise a little farther out and back even when the operator
        -- stands still.
        local drift=58*math.sin(time*.89)+30*math.sin(time*1.37)
        target=clamp(player.x+d.flank*(gap+drift),west,east)
    else
        d.flank,d.walk=nil,nil
    end
    -- Critically damped rail follower. Bound the target displacement so
    -- a teleport does not turn into a high speed dash down the track.
    local rate=4
    local delta=clamp(x-target,-195,195)
    local decay=math.exp(-rate*dt)
    local impulse=(v+rate*delta)*dt
    d.rail=x+(delta+impulse)*decay-delta
    d.speed=(v-rate*impulse)*decay
    d.x=d.rail
    d.sway=d.sway-d.speed*.006
end

local function idle(d,time,player,dt)
    d.progress=0
    d.idleSince=d.idleSince or time
    local settle=ease(time-d.idleSince)
    local drift=math.sin(time*1.23)*settle
    d.z=rest+4*drift
    d.y=back+(3+3*math.sin(time*.83))*settle
    d.x,d.sway=home,.55*drift
    d.lens=.88+.05*drift
    local near=player and (player.x-clamp(player.x,west,east))^2+
        (player.y-back)^2+(player.z-rest)^2<3800^2
    local g=Idle.apply(d,time,Idle.sample(d,time,near))
    follow(d,time,near and player or nil,math.min(dt,time-d.idleSince))
    if g then
        d.x,d.z,d.sway=d.x+(g.x or 0),d.z+(g.z or 0),d.sway+(g.bank or 0)
    end
    -- On reversals, arc out toward the water as the player passes.
    -- All folded parts remain on the quay side of the channel.
    local pass=near and (1-ease((math.abs(d.x-player.x)-135)/290))*
        (1-ease((math.abs(player.y-back)-55)/105)) or 0
    d.clearance=mix(d.clearance or 0,pass,1-math.exp(-6*math.min(dt,time-d.idleSince)))
    d.y=d.y+168*d.clearance
    d.z=d.z+68*d.clearance
    if near then
        look(d,player.x,player.y,player.z,-2,dt,g)
    else
        look(d,home+820*math.sin(time*.36),0,260+130*drift,2*drift,dt,g)
    end
end

local function inspect(d,t,heading,dt,ship)
    local u=unit(t/3.7)
    local sweep=pulse(u)
    local side=heading>0 and 1 or -1
    d.stage,d.drive="scan",pulse((2*u)%1)*.75
    local center=ship and ship.x or home
    local glance=clamp(center+(side==1 and 505 or -1190),west,east)
    d.x=mix(mix(d.x0,home,ease(u)),glance,sweep)
    d.y=mix(d.y0,back,ease(u))+68*sweep
    d.z=mix(d.z0,rest,ease(u))+247*sweep
    d.sway=d.bank*(1-ease(t/.6))-side*4*math.sin(4*math.pi*u)*sweep
    local along=1950*(1-2*ease(u))
    look(d,center+along*(ship and ship.dx or side),ship and ship.y+along*ship.dy or -520,
        225+95*math.cos(9*u),side*7*sweep,dt)
    d.lens=.8+.2*sweep
end

-- Hold contact for three strokes along a short vertical seam. Between
-- strikes, lift the torch a few centimetres before reversing the stroke.
local function weld(d,t)
    d.stage="weld"
    local h
    if t<.92 then
        h=mix(-8,6,ease(t/.92))
        d.pass=1
    elseif t<1.18 then
        h=6
        d.reach=1-.005*pulse((t-.92)/.26)
    elseif t<2.41 then
        h=mix(6,-4,ease((t-1.18)/1.23))
        d.pass=2
    elseif t<2.66 then
        h=-4
        d.reach=1-.005*pulse((t-2.41)/.25)
    else
        h=mix(-4,8,ease((t-2.66)/1.14))
        d.pass=3
    end
    d.arc=d.pass>0
    d.tz=d.tz+h
    d.lens=.85-.36*ease(t/.20)*ease((3.8-t)/.22)
end

local function install(d,t,target,dt)
    if t<d.fold then
        d.stage,d.drive="withdraw",pulse(t/d.fold)
        d.reach=d.r0*(1-ease(t/d.fold))
        d.y=mix(d.y0,back,ease(t/d.fold))
        return
    end
    t=t-d.fold
    local contact=target or d.goal
    d.tx,d.ty,d.tz=contact.x,contact.y,contact.z
    d.angle=contact.angle or 0
    d.ex,d.ey=M.elbow(nil,d.stop,d.workY,d.tx,d.ty,d.angle)
    local lift=ease(t)
    local rail=(t-1)/d.run
    local brake=t-1-d.run
    local lower=ease(brake)
    local extend=brake-1
    d.progress=ease(rail)
    d.x=mix(d.x0,d.stop,d.progress)
    local advance=ease((extend+.46)/1.93)
    local approach=math.min(95,d.workY-back)
    d.y=mix(mix(d.fold>0 and back or d.y0,back,lift)+approach*lower,d.workY,advance)
    d.z=mix(d.z0,1260,lift)-363*lower-88*advance
    -- A suspended body trails acceleration and catches up at the stop.
    local sign=d.stop>d.x0 and 1 or -1
    d.sway=d.bank*(1-lift)-sign*5*math.sin(2*math.pi*unit(rail))
    if brake>0 then d.sway=sign*4*math.sin(8*brake)*math.exp(-3*brake) end
    d.reach=ease(extend/1.65)
    if t<1 then
        d.stage,d.drive="hoist",pulse(t)
    elseif rail<1 then
        d.stage,d.drive="traverse",pulse(rail)
    elseif brake<1 then
        d.stage,d.drive="align",.85*pulse(brake)
    elseif extend<1.65 then
        d.stage,d.drive="extend",pulse(extend/1.65)
        d.tz=d.tz-8*d.reach
    else
        weld(d,extend-1.65)
    end
    look(d,d.tx,d.ty,d.tz,-sign*7*lower,dt)
end

local function retract(d,t,dt)
    local fold=unit(t/1.3)
    local duration=math.max(travel(d.x0,home),d.progress0*(d.run or 0))+.7
    local rail=(t-1.3)/duration
    local settle=t-1.3-duration
    local side=d.x0>home and 1 or -1
    d.reach=d.r0*(1-ease(fold))
    d.progress=d.progress0*(1-ease(rail))
    d.x=mix(d.x0,home,ease(rail))
    d.y=mix(d.y0,back,ease(fold))
    d.z=mix(d.z0,1200,ease(fold))-465*ease(settle)
    d.sway=d.bank*(1-ease(fold))+side*4*math.sin(2*math.pi*unit(rail))
    if settle>=1 then return true end
    if t<1.3 then
        d.stage,d.drive="withdraw",pulse(fold)
        look(d,d.tx,d.ty,d.tz,0,dt)
    elseif rail<1 then
        d.stage,d.drive="return",pulse(rail)
        look(d,home,-1200,340,side*5,dt)
    else
        d.stage,d.drive="settle",pulse(settle)
        d.sway=side*2*math.sin(settle*10)*math.exp(-3*settle)
        look(d,home,-750,280,0,dt)
    end
    return false
end

-- heading is ±1 for a moored ship and nil otherwise. A blocked path or
-- departure extinguishes the arc on this frame, then withdraws in place.
function M:step(time,heading,player,clear,target,ship)
    self.cue=nil
    if self.phase=="offline" then return self end
    local dt=clamp(time-(self.last or time),0,.2)
    self.last=time
    local watch=self.phase=="inspect" or self.phase=="wake"
    local angle=watch and 39 or 71-54*math.sqrt(self.reach)+3*math.sin(time*1.4)
    self.neutralBoom=mix(self.neutralBoom,angle,1-math.exp(-4*dt))
    self.arc,self.pass,self.drive,self.lens=false,0,0,1
    if self.phase=="idle" and heading and heading~=self.heading then
        begin(self,"inspect",time)
    elseif self.phase=="install" and (not heading or not clear or not self.goal) then
        self.short=true
        begin(self,"retract",time)
    elseif self.phase=="inspect" and not heading then
        begin(self,"retract",time)
    end
    self.heading=heading
    local t=math.max(0,time-(self.since or time))
    if self.phase=="wake" then
        if t<2.1 then
            local release=ease((t-.65)/1.45)
            self.stage=t<.65 and "ignition" or "release"
            self.lens=t<.65 and (.5-.48*math.cos(t*32)) or 1
            self.drive=pulse((t-.65)/1.45)
            self.z=mix(self.z0,heading and 910 or rest,release)
            if t>1.4 and player then
                look(self,player.x,player.y,player.z,7,dt)
            else
                local lift=ease((t-.65)/.75)
                self.pitch=mix(servicePitch,-13,lift)
                self.roll=mix(-15,7,lift)
            end
            Idle.apply(self,time,nil)
            self.curl=-60*(1-release)
            self.elbow=-23*(1-release)
            return self
        end
        if heading then
            begin(self,"inspect",self.since+2.1)
            t=t-2.1
        else self.phase="idle" end
    end
    if self.phase=="inspect" then
        inspect(self,t,heading,t<3.7 and dt or 0,ship)
        if t>=3.7 then self.phase="idle" end
    elseif self.phase=="install" then
        local work=self.fold+2+self.run+1.65+3.8
        install(self,math.min(t,work),target,t<work and dt or 0)
        if t>=work then
            begin(self,"retract",self.since+work)
            t=t-work
        end
    end
    if self.phase=="retract" and retract(self,t,dt) then self.phase="idle" end
    if self.phase=="idle" then
        self.stage,self.drive="idle",0
        idle(self,time,player,dt)
    else
        Idle.apply(self,time,nil)
        if self.reach>0 then
            -- Keep the inspection arm aimed at the same seam as the
            -- torch. The folded lamp swings down again on withdrawal.
            local dx,dy=self.tx-self.x+185,self.ty-self.y-125
            local angle=math.deg(math.atan(self.z-141-self.tz,math.sqrt(dx*dx+dy*dy)))
            self.boom=mix(self.boom,angle,self.reach)
            self.wave=-math.deg(math.atan(dx,dy))*self.reach
            self.light=1.25*self.reach
        end
    end
    return self
end

-- Both banks share the main rail clock. Their order stays fixed while
-- each drop, tool and safety interlock can operate independently.
local Helper={}
Helper.__index=Helper
-- Park X, tool, working height, strike offset, stroke count.
local bays={
    {-4150,"weld",  1060,-.29},
    {-3440,"hammer",1310,-.12,5},
    {  460,"main",   809},
    { 2550,"impact",1160, .05,6},
    { 3280,"weld",  1390, .17},
    { 4010,"hammer", 980, .11,4},
    {-4050,"impact",1340,-.17,7},
    {-3290,"weld",   960, .08},
    {-2530,"hammer",1220, .02,6},
    { 2530,"weld",  1430,-.06},
    { 3290,"hammer",1070, .18,5},
    { 4050,"weld",  1260,-.21}
}

function M.helper(i)
    assert(bays[i] and i~=3,"Invalid auxiliary bay")
    local x,kind,height,offset,cycles=table.unpack(bays[i])
    local dir=i<7 and 1 or -1
    return setmetatable({index=i,side=x<0 and -1 or 1,park=x,x=x,y=-2330*dir,z=1930,
        dir=dir,height=height,kind=kind,offset=offset,cycles=cycles,
        tx=x,ty=-700*dir,tz=260,active=false,phase="idle",stage="park",
        spin=0,torque=0,strike=0,reach=0,drive=0,arc=false,pass=0},Helper)
end

function Helper:start(time,target,run,fold,stow)
    if self.active or not target then return false end
    begin(self,"install",time)
    self.active,self.stow,self.stage=true,stow or false,"traverse"
    self.stop,self.seam=target.stop or target.x,target.x
    self.tx,self.ty,self.tz=target.x,target.y,target.z
    self.ex,self.ey=M.elbow(self,self.stop,self.y,self.tx,self.ty,target.angle)
    self.depart,self.arrive=1+(fold or 0),1+run
    self.work=self.arrive+2.65+self.offset
    self.finish=self.arrive+2.65+3.8
    self.withdraw=nil
    return true
end

-- Each blow starts with a long piston pull, a short acceleration to the
-- plate, then a contact dwell. Keep the recoil on the near side of the hull.
local function recoil(h,distance)
    local x,y=M.normal(h.dir,h.angle)
    h.tx,h.ty=h.tx+x*distance,h.ty+y*distance
end

local function hammer(h,t)
    h.stage="hammer"
    local n=math.floor(t)
    local u=t-n
    local pull=ease(u/.52)*(1-ease((u-.60)/.16))
    recoil(h,126*pull)
    h.strike=n+(u>=.76 and 1 or 0)
    h.drive=.6*pull+.4*pulse((u-.60)/.16)
end

local function impact(h,t)
    h.stage="impact"
    local n=math.floor(t)
    local u=t-n
    -- Seat the driver, wind against load, chatter, then release torque.
    local seat=ease((u-.08)/.67)
    local torque=pulse((u-.16)/.75)
    local chatter=math.sin(10*math.pi*u)*torque
    recoil(h,10*pulse(u/.16)+4*math.abs(chatter))
    h.spin=h.dir*(360*(n+seat)+9*chatter)
    h.torque=h.dir*(16*torque+4*chatter)
    h.strike=n+(u>=.16 and 1 or 0)
    h.drive=torque
end

local function work(h,t)
    local u=(t-h.work)/(h.finish-h.work)
    h.drive=0
    if h.kind=="weld" then
        weld(h,3.8*u)
    elseif h.kind=="hammer" then
        hammer(h,h.cycles*u)
    else
        impact(h,h.cycles*u)
    end
end

local function withdraw(h,t)
    -- Losing a seam cancels just this tool. Fold immediately, then hold
    -- the trolley in formation until the whole bank leaves the vessel.
    if not h.withdraw then
        h.phase,h.withdraw="retract",math.min(t,h.finish)
        h.r0,h.z0,h.twist=h.reach,h.z,h.torque
    end
    local u=(t-h.withdraw)/1.14
    h.reach=h.r0*(1-ease(u))
    h.z=mix(h.z0,1930,ease(u))
    h.torque=h.twist*(1-ease(u))
    if t<h.arrive then
        h.stage="traverse"
    elseif u<1 then
        h.stage,h.drive="withdraw",pulse(u)
    else
        h.stage,h.drive="stow",0
    end
end

function Helper:step(time,clear,target)
    if not self.active then return self end
    self.arc,self.pass=false,0
    local t=math.max(0,time-self.since)
    local rail=(t-self.depart)/(self.arrive-self.depart)
    local backtrack=(t-self.finish-1.3)/(self.arrive-self.depart+.7)
    self.x=mix(self.park,self.stop,ease(rail))
    self.drive=pulse(rail)
    if self.withdraw or t>=self.finish or (not self.stow and
        (not clear or not target or math.abs(target.x-self.seam)>1)) then
        withdraw(self,t)
        if backtrack>=1 then
            self.active,self.stage,self.phase=false,"park","idle"
            self.x,self.z,self.reach=self.park,1930,0
            self.spin,self.torque,self.strike,self.drive=0,0,0,0
        elseif backtrack>=0 then
            self.stage,self.drive="return",pulse(backtrack)
            self.x=mix(self.stop,self.park,ease(backtrack))
        end
    elseif self.stow then
        self.stage=rail<1 and "traverse" or "stow"
    else
        self.tx,self.ty,self.tz=target.x,target.y,target.z
        self.angle=target.angle or 0
        local drop=t-self.arrive
        local extend=(drop-1)/(self.work-self.arrive-1)
        self.z=mix(1930,self.height,ease(drop))
        self.reach=ease(extend)
        if drop<0 then
            self.stage="traverse"
        elseif drop<1 then
            self.stage,self.drive="align",pulse(drop)
        elseif t<self.work then
            self.stage,self.drive="extend",pulse(extend)
            if self.kind=="weld" then self.tz=self.tz-8*self.reach end
        else
            self.reach=1
            work(self,t)
        end
    end
    return self
end

return M

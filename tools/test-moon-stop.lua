local actors,scans={},0
local env=setmetatable({FindAllOf=function(class)
    scans=scans+1
    return actors[class]
end},{__index=_G})
local stop=assert(loadfile("src/ShipYard/Scripts/sy_moon_stop.lua","t",env))()
local function valid(self) return not self.invalid end
local function destroying(self) return self.destroying end
local boat={IsValid=valid,IsActorBeingDestroyed=destroying,throttle=0,drops=0}
function boat:GetThrottleActual() return self.throttle end
function boat:DropAnchors()
    assert(not self.AnchorsDropped)
    self.AnchorsDropped=true
    self.drops=self.drops+1
end
local function engine(owner,kind)
    local c={IsValid=valid,throttle=0,on=true,stops=0}
    function c:GetThrottle() assert(self:IsValid()) return self.throttle end
    function c:SetThrottle(v) assert(v==0) self.throttle=v end
    function c:SetEngineState(on)
        assert(on==false and self.throttle==0)
        self.on=false
        self.stops=self.stops+1
    end
    local class="BP_Module_Engine_"..kind.."_C"
    actors[class]=actors[class] or {}
    local a={IsValid=valid,IsActorBeingDestroyed=destroying,
        GetAttachParentActor=function() return owner end,ModuleEngineComponent=c}
    table.insert(actors[class],a)
    return c,a
end
local diesel=engine(boat,"Diesel")
local motor=engine(boat,"Electric")
local spare=engine({},"Diesel")
local dead,stale=engine(boat,"Electric")
spare.throttle=1
stale.destroying=true
local pool,pawn={boat=boat},{IsValid=valid}
local function tick(wet) stop.tick(pool,pawn,wet) end

-- A moving hull, a dry visitor, other ships and an idle dive are harmless.
diesel.throttle=1
for i=1,30 do tick(false) end
stop.tick(pool,nil,true)
stop.tick(pool,boat,true)
assert(scans==0 and boat.drops==0 and diesel.on)
diesel.throttle=0
tick(true)
assert(boat.drops==0 and diesel.on and motor.on)
tick(false)

-- Reverse under electric power still cuts both drives before speed builds.
motor.throttle=-.5
tick(true)
assert(not motor.on and not diesel.on and boat.drops==1)
local n=scans
for i=1,120 do tick(true) end
assert(scans==n and motor.stops==1 and diesel.stops==1)
tick(false)
assert(not motor.on and not diesel.on and boat.AnchorsDropped)

-- Native anchors already down, but a helm command is still active.
boat.throttle=.25
tick(true)
assert(boat.drops==1 and diesel.stops==2 and motor.stops==2)
stop.tick(pool,nil,false)

-- A missing motor must not prevent an emergency diesel stop.
boat.throttle=0
boat.AnchorsDropped=false
motor.invalid=true
diesel.throttle=.5
tick(true)
assert(boat.drops==2 and diesel.stops==3 and motor.stops==2)
assert(dead.stops==0 and spare.stops==0 and spare.throttle==1)
print("Moonpool dive, idle, reverse, isolation and re-entry passed")

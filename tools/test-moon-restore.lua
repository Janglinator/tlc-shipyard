-- Exercise the real restore path without a renderer. Stop at the skin
-- boundary if a mesh hasn't streamed yet and count the rollback.
local function yes() return true end
local function noop() end
local live,checks,opened=0,0,0
local paid,blocked,streaming=false,false,false
local function spawn()
    live=live+1
    local component={SetMobility=noop,SetCollisionEnabled=noop}
    return {IsValid=yes,StaticMeshComponent=component,RootComponent=component,
        K2_AttachToComponent=yes,K2_DestroyActor=function() live=live-1 end}
end
local boat={IsValid=yes,GetWorld=function() return {SpawnActor=spawn} end,
    GetTransform=noop,K2_GetActorLocation=noop,K2_GetActorRotation=noop}
local ctx={pc={K2_GetPawn=noop},math={TransformLocation=noop,ComposeRotators=noop,MakeTransform=noop}}
local modules={
    sy_moon_order={mark=function(_,id) return paid and id=="Room" and 1 or 0 end},
    sy_moon_power={sync=noop},
    sy_moon_med={remove=noop},
    sy_fit={beginSync=noop,space=function() return ctx end,obstruction=function()
        checks=checks+1
        if blocked then return "cable" end
    end},
    sy_moon_surface={prepare=function()
        assert(not streaming,"Missing deck")
        return {}
    end},
    sy_moon_shaft={entry=-236,half=90,bays={{},{}},y=336,ry=168,build=noop,water=noop},
    sy_moon_gate={update=function() opened=opened+1 end},
    sy_moon_audio={build=noop,remove=noop},
    sy_moon_passage={restore=noop},
}
local env=setmetatable({require=function(k) return modules[k] end,print=noop,FName=noop,
    StaticFindObject=function() return {BeginDeferredActorSpawnFromClass=spawn,FinishSpawningActor=noop} end},
    {__index=_G})
local pool=assert(loadfile("src/ShipYard/Scripts/sy_moonpool.lua","t",env))()
pool.sync(boat,0)
assert(checks==0 and live==0)
pool.sync(nil)
paid=true
pool.sync(boat,.01)
assert(opened==1 and live==2,"Room must exist on first eligible pass")
pool.sync(boat,.5)
assert(opened==1 and live==2)
pool.sync(nil)
assert(live==0)

blocked=true
assert(pool.sync(boat,0):find("cable") and live==0)
local before=checks
blocked=false
pool.sync(boat,1)
assert(before==checks and live==0)
pool.sync(boat,5)
assert(live==2 and opened==2)
pool.sync(nil)

streaming=true
assert(pool.sync(boat,.01)==nil and live==0)
streaming=false
pool.sync(boat,.51)
assert(live==2 and opened==3)
pool.sync(nil)
streaming=true
pool.sync(boat,0)
assert(pool.sync(boat,8):find("Missing deck") and live==0)
print("Moonpool first pass, obstruction, stream retry and teardown passed")

-- T09/T10 share the same readings on the bridge and in Engineering.
local modules={sy_state={},sy_storage={},sy_reserve={},sy_catalog=assert(loadfile("src/ShipYard/Scripts/sy_catalog.lua"))()}
local env=setmetatable({require=function(name) return assert(modules[name],name) end},{__index=_G})
local G=assert(loadfile("src/ShipYard/Scripts/sy_gauges.lua","t",env))()

local function check(label,amount,capacity,percent,rate,limit,available,eta)
    local r=G.reading(amount,capacity,percent,rate)
    for field,expected in pairs({limit=limit,available=available,eta=eta}) do
        local actual=r[field]
        assert(actual==expected,("%s %s expected %s, got %s"):format(label,field,expected,actual))
    end
end

-- Signed rates use the same native units as the store, per second.
check("T10 diesel",550,2000,20,-30/60,400,150,"5 min")
check("smaller tank",350,1000,20,-0.5,200,150,"5 min")
check("3600 W draw in Wh",800,2500,20,-3600/3600,500,300,"5 min")
check("no reserve",75,2000,0,-0.25,0,75,"5 min")
check("positive flow",550,2000,20,0.5,400,150,"Filling")
check("no flow",550,2000,20,0,400,150,"Steady")
check("rate unavailable",550,2000,20,nil,400,150,"Estimating")

-- Upgrading capacity can move the threshold above the current stock.
check("threshold",400,2000,20,-0.5,400,0,"At reserve")
check("after refit",550,3000,20,-0.5,600,0,"At reserve")
check("recovering",399,2000,20,0.5,400,0,"At reserve")
check("empty",0,2000,0,nil,0,0,"At reserve")
print("Storage thresholds, available supply and time to reserve passed")

-- Mount the display on a fake hull, first on foot, then piloting. The
-- fixture has no player HUD and no UI objects, even when changing pawn.
local function yes()return true end
local function noop()end
local function second(_,v)return v end
local b={IsValid=yes,IsActorBeingDestroyed=noop,RootComponent={},VoyagePersistentActor={PersistentUniqueId=7}}
local now,compact,all,cable,pawn=1,0,false,false,{IsValid=yes}
local tanks,actor,cells,builds,writes={},nil,nil,0,0
for _,r in ipairs(modules.sy_catalog.list) do
    local c={amount=500,GetPrimaryResourceType=yes,NumConnectedSockets=noop,
        GetResourceAmount=function(self)return self.amount end,GetMaxResourceAmount=function()return 1000 end}
    tanks[r.id]={IsValid=yes,ModuleComponent=c}
end
modules.sy_storage.mark=function()return all and 1 or 0 end
modules.sy_storage.resolve=function(_,r)return tanks[r.id] end
modules.sy_reserve.percent=function()return 20 end
modules.sy_state.hull=function(h,k)assert(h==b and k=="HelmCompact")return k end
modules.sy_state.read=function()return compact end
local mathLib={TransformLocation=function(_,_,p)return p end,ComposeRotators=second,Conv_RotatorToQuaternion=second}
modules.sy_fit={
    space=function(h)return {b=h,math=mathLib,pc={K2_GetPawn=function()return pawn end}} end,
    obstruction=function(_,_,_,_,_,_,ignore)
        assert(ignore[1]==b and #ignore==(pawn==b and 1 or 2))
        return cable
    end
}
modules.sy_mount={fixtureBlocked=noop,panelOverlap=function(_,_,_,f,x,y,z)
    return f.x==-415 and x>=43 and y>=6 and z>=37
end}
modules.sy_moon_parts=function()return noop end
local L=assert(loadfile("src/ShipYard/Scripts/sy_letter.lua","t",env))()
modules.sy_letter=L
env.FText,env.FName=tostring,tostring
env.StaticFindObject=function(path)
    if path:find("GameplayStatics") then return {GetTimeSeconds=function()return now end} end
    assert(path:find("/Script/Engine."))return path
end
function b:GetWorld()return b end
function b:SpawnActor(_,pos,rot)
    assert(pos.X==-415 and pos.Y==136 and pos.Z==716 and rot.Yaw==180)
    builds,cells=builds+1,{}
    actor={StaticMeshComponent={SetMobility=noop,SetCollisionEnabled=noop},
        IsValid=yes,IsActorBeingDestroyed=function(self)return self.dead end,
        GetAttachParentActor=function()return b end,K2_AttachToComponent=function(_,parent)return parent==b.RootComponent end,
        K2_DestroyActor=function(self)self.dead=true end,SetActorEnableCollision=function(_,on)assert(not on)end}
    function actor:AddComponentByClass(_,_,xf)
        assert(xf.Translation.Y==L.glass(0,9) and xf.Rotation.Yaw==90)
        local t={SetHorizontalAlignment=noop,SetWorldSize=noop,SetMobility=noop,SetCollisionEnabled=noop,
            SetTextRenderColor=noop,K2_SetText=function(self,v)self.value=v writes=writes+1 end}
        cells[#cells+1]=t
        return t
    end
    return actor
end
local function has(text)
    for _,t in ipairs(cells)do if t.value==text then return true end end
    return false
end
G.sync(b)
assert(has("INTERNAL STORAGE") and has("Diesel") and has("Battery") and not has("Petrol"))
assert(has("500 / 1000 L") and has("500 / 1000 Wh") and has("--") and G.reserved(b,{},14,14))
local prior=writes
pawn=b
G.sync(b)
assert(writes==prior and builds==1)
now,all=2,true
tanks.Diesel.ModuleComponent.amount=299
tanks.Battery.ModuleComponent.amount=501
G.sync(b)
assert(has("! Diesel") and has("-12060.0 L/min") and has("+3600 W"))
assert(has("Fresh water") and has("Crude oil") and has("INTERNAL STORAGE    /    ! LOW"))
compact,all,now=1,false,3
tanks.Diesel,tanks.Battery.ModuleComponent.amount=nil,500
G.sync(b)
assert(has("Check fitting") and has("50%") and not has("Crude oil"))
cable=true
for i=1,10 do G.sync(b) end
assert(actor.dead and not G.reserved(b,{},14,14))
cable=false
for i=1,10 do G.sync(b) end
assert(builds==2 and not actor.dead)
G.sync(nil)
assert(actor.dead)
print("Bridge display, installed lines, signed rates, reserve warnings, compact mode and clearance passed")

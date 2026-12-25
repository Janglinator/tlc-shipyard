local R=assert(loadfile("src/ShipYard/Scripts/sy_recipes.lua"))()
local b,engine={},{}
local power,fuel,gas,gain,loss=1,5000,10,.1,.1
local function flow(fn)
    return {ForEach=function(_,call)
        call({get=function()return 18 end},{get=fn})
    end}
end
local c={
    IsValid=function()return true end,
    GetPower=function()return power end,
    GetResourceConsumption=function(_,t)assert(t==16) return fuel end,
    GetResourceAmount=function(_,t)assert(t==17) return gas end,
    GetMaxResourceAmount=function(_,t)assert(t==17) return 10 end,
    ResourceGainsLastFrame=flow(function()return gain end),
    ResourceLossesLastFrame=flow(function()return loss end)
}
engine.ModuleEngineComponent=c
engine.IsValid=c.IsValid
function engine:IsActorBeingDestroyed()return false end
function engine:GetAttachParentActor()return b end
local env=setmetatable({
    require=function(n)assert(n=="sy_recipes") return R end,
    FindAllOf=function(n)assert(n=="BP_Module_Engine_Diesel_C") return {engine} end
},{__index=_G})
local H=assert(loadfile("src/ShipYard/Scripts/sy_recovery.lua","t",env))()
local function check(m,x,h)
    local f,_,s=H.exhaust(b,R.byId.Exhaust,m,1)
    assert(math.abs(f-x)<1e-6)
    if x>0 then
        assert(s.c==c and s.t==17 and math.abs(s.amount-x*R.speed[m]*1000/3600)<1e-6)
    else assert(not s) end
    assert(math.abs(H.heat(b,R.byId.Heat,m)-h)<1e-6)
end
for m=1,3 do check(m,1,1) end
power=0
check(3,0,0)
power=1
fuel=0
check(3,0,0)
fuel=2500
check(3,.5,.5)
gas=4
check(3,0,.5)
gain=0
check(3,0,0)
gain,loss=.1,0
check(3,0,0)
gas=5.1
check(3,.18,0)
assert(H.heat({},R.byId.Heat,1)==0)
print("Checked diesel-only recovery, native losses, competing draws and efficiency caps")

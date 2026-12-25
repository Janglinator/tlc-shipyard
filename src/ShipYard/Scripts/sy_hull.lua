local H=require("sy_handling")
local U={}
local stock,reinforced=10000,12500
local active,body,stabilizer
local function damper(b)
    for _,a in ipairs(FindAllOf("BP_Module_Boat_Stabilizer_C") or {}) do
        if a:IsValid() and not a:IsActorBeingDestroyed() and a:GetAttachParentActor()==b
            and a.ModuleComponent:IsValid() then return a end
    end
end
local function mesh(b)
    local water=b.BuoyancyComponent
    local m=water and water:IsValid() and water.SimulatingComponent
    if m and m:IsValid() then return m end
end
local function original(p)
    return p.DirectDamageMultiplier==1 and math.abs(p.CollisionDamageMultiplier-.01)<1e-6
end
function U.supported(b,id)
    local h=b.DestructibleObjectComponent
    if not h or not h:IsValid() or not h.bInitialized or h.Health<=0 then return false,"Repair hull first" end
    local p=h.DestructibleObjectProperties
    if id=="Hull" and p.Health==stock and h.Health<=stock then return true end
    if id=="Armor" and original(p) then return true end
    if id=="Stabilizer" then
        if damper(b) and mesh(b) then return true end
        return false,"Need stock stabilizer"
    end
    return false,"Check stock hull"
end

-- The native save stores absolute health, even above the factory cap. Only
-- raise current health inside the paid transaction. Never heal on load.
function U.reinforce(b)
    local h,prior
    local function apply()
        if not U.supported(b,"Hull") then return false end
        h=b.DestructibleObjectComponent
        prior=h.Health
        h.DestructibleObjectProperties.Health=reinforced
        h:OverrideHealth(prior+(reinforced-stock))
        return math.abs(h.Health-prior-(reinforced-stock))<.01
            and b.VoyageModule:GetMaxDurability()==reinforced
    end
    local function undo()
        if not h then return true end
        h.DestructibleObjectProperties.Health=stock
        h:OverrideHealth(prior)
        return h.Health==prior
    end
    return apply,undo
end

function U.sync(b)
    active,body,stabilizer=nil,nil,nil
    if not b then return end
    local h=b.DestructibleObjectComponent
    if not h or not h:IsValid() or not h.bInitialized then return end
    local p=h.DestructibleObjectProperties
    if H.mark(b,"Hull")==1 and p.Health==stock then p.Health=reinforced end
    if H.mark(b,"Armor")==1 and original(p) then
        -- This barge routes a normal actor hit through two equal terms.
        -- Only one is scaled by DirectDamageMultiplier (100+60 vs 100+100).
        p.DirectDamageMultiplier=.6
        p.CollisionDamageMultiplier=.008
    end
    if H.mark(b,"Stabilizer")==1 then
        active,body,stabilizer=b,mesh(b),damper(b)
    end
end

-- Additional angular drag on roll and pitch only. Leave yaw, heave,
-- rudder input, buoyancy, anchor forces and the power switch alone.
function U.frame(b)
    local a=stabilizer
    if active~=b or not body or not body:IsValid() or not a or not a:IsValid()
        or a:IsActorBeingDestroyed() or a:GetAttachParentActor()~=b then return end
    local c=a.ModuleComponent
    if not c:IsValid() or c:IsBroken() or not c:IsWorking(.001) or c:GetResourceConsumption(0)<=0 then return end
    local bone=FName("None")
    local v=body:GetPhysicsAngularVelocityInRadians(bone)
    body:AddTorqueInRadians({X=-2*v.X,Y=-2*v.Y,Z=0},bone,true)
end
return U

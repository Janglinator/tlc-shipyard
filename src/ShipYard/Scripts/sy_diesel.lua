local S = require("sy_state")
local boat = require("sy_boat")
local D = {}
local bonus = FName("ShipYard.Diesel.MkI")

local function internal(actor)
    return actor:GetOuter():GetFullName():find("TestBoat_LevelInstance",1,true) ~= nil
end

local function apply(m)
    local before = m:GetResourceAmount(16)
    assert(m:GetMaxResourceAmount(16)==2000,"Unexpected tank capacity")
    m:SetExtraCapacity(bonus,16,500)
    return m:GetMaxResourceAmount(16)==2500 and m:GetResourceAmount(16)==before
end

-- Before BeginPlay the locator and resource registry can still be empty.
-- Only the persistent hull ID and built-in container are usable here.
local function restore(actor)
    if not internal(actor) then return end
    local b = actor:GetAttachParentActor()
    if not b:IsValid() or b:GetClass():GetFName():ToString()~="BP_Boat_Barge_C" then return end
    local mark = S.read(S.hull(b))
    if mark==0 then return end
    assert(S.check())
    assert(S.read("Schema")==1 and mark==1,"Unknown diesel mark")
    local m = actor.ModuleComponent
    assert(m:IsValid() and m:GetPrimaryResourceType()==16,"Unexpected tank type")
    if m:GetMaxResourceAmount(16)~=2500 then assert(apply(m)) end
    print("[ShipYard] Diesel Mk I restored before BeginPlay\n")
end

function D.observe()
    RegisterBeginPlayPreHook(function(param)
        local a = param:get()
        if a:GetClass():GetFName():ToString()=="BP_Module_Diesel_Container_C" then
            local ok, err = pcall(restore,a)
            if not ok then print("[ShipYard] Restore failed: "..tostring(err).."\n") end
        end
    end)
end

local function resolve(b)
    local tank
    for _,a in ipairs(FindAllOf("BP_Module_Diesel_Container_C") or {}) do
        if internal(a) and a:GetAttachParentActor()==b and not a:IsActorBeingDestroyed() then
            if tank then return end
            tank = a.ModuleComponent
        end
    end
    if tank and tank:IsValid() and tank:GetPrimaryResourceType()==16
        and tank:GetMaxResourceAmount(16)==b:GetModuleMaxResources(16) then return tank end
end

function D.verify()
    local b = boat()
    if not b or b:GetModuleMaxResources(16)==0 then return true end
    local mark = S.read(S.hull(b))
    local m = resolve(b)
    if m and (mark==0 or mark==1) and m:GetMaxResourceAmount(16)==2000+500*mark then return true end
    return false,"Diesel mismatch. Exit and restore backup."
end

function D.install(b,key,cost,validate,site,time)
    local m, before
    local ok, message = S.buy(key,cost,function()
        local valid, why = validate()
        if not valid then return false,why end
        if b~=boat() or S.hull(b)~=key then return false,"Vessel changed" end
        m = resolve(b)
        if not m or m:GetMaxResourceAmount(16)~=2000 then return false,"Check tank capacity" end
        before = m:GetResourceAmount(16)
        return before>=0 and before<=2000,"Check tank level"
    end,function()
        return apply(m) and b:GetModuleMaxResources(16)==2500
    end,function()
        if m:GetResourceAmount(16)~=before or before>2000 then return false end
        m:RemoveExtraCapacity(bonus)
        return m:GetMaxResourceAmount(16)==2000 and m:GetResourceAmount(16)==before
    end)
    if not ok then return message end
    site.animate(time)
    if S.read("Pinned")==1 then S.set("Pinned",0) end
    return "Diesel Mk I installed"
end
return D

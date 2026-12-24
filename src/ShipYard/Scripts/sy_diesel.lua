-- The original Diesel.<vessel> key remains valid for installed M1 tanks.
-- Both built-in stores load before the ship's resource registry is ready.
local K=require("sy_catalog")
local S=require("sy_state")
local stock={BP_Module_Diesel_Container_C=K.list[1],BP_Module_Battery_C=K.list[2]}
local D={}

local function internal(a)
    return a:GetOuter():GetFullName():find("TestBoat_LevelInstance",1,true)~=nil
end
function D.resolve(b,r)
    local found
    for class,row in pairs(stock) do
        if r==row then
            for _,a in ipairs(FindAllOf(class) or {}) do
                if a:IsValid() and internal(a) and a:GetAttachParentActor()==b and not a:IsActorBeingDestroyed() then
                    if found then return end
                    found=a
                end
            end
        end
    end
    return found
end
function D.restore(a,r,resize)
    if not internal(a) then return end
    local b=a:GetAttachParentActor()
    if not b:IsValid() or b:GetClass():GetFName():ToString()~="BP_Boat_Barge_C" then return end
    local mark=S.read(S.hull(b,r.id))
    if mark==0 then return end
    assert(S.check())
    assert(S.read("Schema")==1 and K.marks[mark],"Unknown store mark")
    assert(resize(a,r,K.capacity(r,mark)))
end
function D.observe(resize)
    RegisterBeginPlayPreHook(function(param)
        local a=param:get()
        local r=stock[a:GetClass():GetFName():ToString()]
        if r then
            local ok,err=pcall(D.restore,a,r,resize)
            if not ok then print("[ShipYard] Early restore failed: "..tostring(err).."\n") end
        end
    end)
end
return D

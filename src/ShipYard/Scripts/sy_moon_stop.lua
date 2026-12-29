-- A swimmer can remain inside the hull's normal onboard bounds. Trip the
-- native controls at water entry, even before the moving hull gains speed.
local M={}
local engines={"BP_Module_Engine_Diesel_C","BP_Module_Engine_Electric_C"}

-- Resolve only on an anchor command or a new swim. Do not use speed
-- through waves as a proxy for throttle.
function M.engage(b,force)
    if not b:IsValid() or b:IsActorBeingDestroyed() then return end
    local drives={}
    local underway=math.abs(b:GetThrottleActual())>.001
    for _,class in ipairs(engines) do
        for _,a in ipairs(FindAllOf(class) or {}) do
            if a:IsValid() and not a:IsActorBeingDestroyed() and a:GetAttachParentActor()==b then
                local c=a.ModuleEngineComponent
                if c and c:IsValid() then
                    drives[#drives+1]=c
                    underway=underway or math.abs(c:GetThrottle())>.001
                end
            end
        end
    end
    if not force and not underway then return end
    if not b.AnchorsDropped then b:DropAnchors() end
    for _,c in ipairs(drives) do
        c:SetThrottle(0)
        c:SetEngineState(false)
    end
end

function M.tick(pool,pawn,inPoolWater)
    if not inPoolWater or not pawn or not pawn:IsValid() or pawn==pool.boat then
        pool.diver=nil
    elseif pool.diver~=pawn then
        pool.diver=pawn
        M.engage(pool.boat,false)
    end
end
return M

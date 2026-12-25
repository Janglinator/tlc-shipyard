-- Voyage fuel 16, exhaust 17, waste heat 18. Never read the electric motor
-- or a downstream storage tank. The native outlet retains first call on gas.
local R=require("sy_recipes")
local H={}
local function diesel(b)
    for _,a in ipairs(FindAllOf("BP_Module_Engine_Diesel_C") or {}) do
        if a:IsValid() and not a:IsActorBeingDestroyed() and a:GetAttachParentActor()==b then
            local c=a.ModuleEngineComponent
            if c:IsValid() and c:GetPower()>0 then
                local fuel=c:GetResourceConsumption(16)
                if fuel>0 then return c,fuel end
            end
        end
    end
end
function H.exhaust(b,r,m,dt)
    local c,fuel=diesel(b)
    if not c then return 0,"Waiting for diesel engine" end
    local wanted=R.amount(r.outputs.CO2,m,dt)
    local headroom=c:GetResourceAmount(17)-c:GetMaxResourceAmount(17)*.5
    local amount=math.min(headroom,wanted,fuel*.4*dt/3600)
    if amount<=0 then return 0,"Exhaust already in use" end
    return amount/wanted,nil,{c=c,t=17,amount=amount,label="exhaust"}
end

local function heat(map)
    local n=0
    map:ForEach(function(k,v) if k:get()==18 then n=v:get() end end)
    return n
end

function H.heat(b,r,m)
    local c,fuel=diesel(b)
    if not c then return 0,"Waiting for diesel engine" end
    -- Heat vents in the same 0.1 game-second step it is generated. Cap
    -- by the smaller side of that flow and the 3000:5000 heat/fuel ratio.
    local vented=math.min(heat(c.ResourceGainsLastFrame),heat(c.ResourceLossesLastFrame))
    local watts=math.min(vented*36000,fuel*.6)/5
    return math.min(1,watts/(r.outputs.Battery*R.speed[m])),"No waste heat"
end
return H

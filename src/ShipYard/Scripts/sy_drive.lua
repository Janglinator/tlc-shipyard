-- Tune only the running main hull. Never change a shared asset, add fuel
-- after consumption, move the hull directly or bypass the native controls.
local D={}
local live
local specs={
    Injection={class="BP_Module_Engine_Diesel_C",fuel=16,base=5000},
    Motors={class="BP_Module_Engine_Electric_C",fuel=0,base=10000}
}
local function engine(b,s)
    for _,a in ipairs(FindAllOf(s.class) or {}) do
        if a:IsValid() and not a:IsActorBeingDestroyed() and a:GetAttachParentActor()==b then
            local c=a.ModuleEngineComponent
            if c and c:IsValid() and #c.Consumption==1 then
                local item=c.Consumption[1]
                if item.FuelType==s.fuel and item.FuelConsumption==s.base then return c end
            end
        end
    end
end
local function rotor(b)
    -- A child of the rudder. GetAttachParentActor() is not the hull.
    for _,a in ipairs(FindAllOf("BP_Module_BoatRotor_C") or {}) do
        if a:IsValid() and not a:IsActorBeingDestroyed() and a:GetOwner()==b and a.Power==7 then return a end
    end
end
function D.supported(b,id)
    if specs[id] then
        if engine(b,specs[id]) then return true end
        return false,"Check stock engine"
    end
    if id=="Transmission" or id=="Propellers" then
        if rotor(b) or (live and live.b==b and live.r and live.r:IsValid()
            and live.r:GetOwner()==b and live.r.Power==live.last) then return true end
        return false,"Check stock rotor"
    end
    return false,"Unknown refit"
end

local function ramp(x)
    x=math.min(1,math.max(0,x))
    return x*x*(3-2*x)
end
-- Normalized advance against measured terminal speed at the current shaft
-- rate. The ratio falls out of the calculation at rest and while coasting.
function D.factor(prop,gear,rpm,reverse,v)
    if math.abs(rpm)<1 then return 1 end
    if reverse then return gear and 1.37 or 1 end
    if rpm<0 then return 1 end
    local advance=math.max(0,v)/(1000*(rpm/1140)^.6)
    local launch=gear and .20*(1-ramp((advance-.4)/.4)) or 0
    local high=prop and .225*ramp((advance-.85)/.14) or 0
    return 1+launch+high
end
function D.frame(b)
    local r=live and live.r
    if not r or live.b~=b or not r:IsValid() or r:IsActorBeingDestroyed() or r:GetOwner()~=b then return end
    if r.Power~=live.last then live.r=nil return end
    local factor=1
    if not b.AnchorsDropped and math.abs(r.RotationSpeed)>=1 then
        local f,v=b:GetActorForwardVector(),b:GetVelocity()
        factor=D.factor(live.Propellers,live.Transmission,r.RotationSpeed,r.bReversing,v.X*f.X+v.Y*f.Y)
    end
    local target=7*factor
    if live.target~=target then
        r.Power=target
        live.target,live.last=target,r.Power
    end
end

local function release()
    if not live then return end
    local r=live.r
    if r and r:IsValid() and r.Power==live.last then r.Power=7 end
    for id,s in pairs(specs) do
        local c=live[id]
        if c and c:IsValid() and #c.Consumption==1 then
            local item=c.Consumption[1]
            if item.FuelType==s.fuel and item.FuelConsumption==s.base*.85 then item.FuelConsumption=s.base end
        end
    end
    live=nil
end

local function attached(b)
    if live.r and (not live.r:IsValid() or live.r:GetOwner()~=b) then return false end
    for id in pairs(specs) do
        local c=live[id]
        if c then
            local a=c:IsValid() and c:GetOwner()
            if not a or not a:IsValid() or a:GetAttachParentActor()~=b then return false end
        end
    end
    return true
end

function D.sync(b)
    if live and (live.b~=b or not attached(b)) then release() end
    if not b then return end
    local H=require("sy_handling")
    live=live or {b=b}
    for id,s in pairs(specs) do
        local c=live[id]
        if not c and H.mark(b,id)==1 then
            c=engine(b,s)
            if c then
                c.Consumption[1].FuelConsumption=s.base*.85
                live[id]=c
            end
        end
    end
    live.Propellers=H.mark(b,"Propellers")==1
    live.Transmission=H.mark(b,"Transmission")==1
    if (live.Propellers or live.Transmission) and (not live.r or not live.r:IsValid()) then
        live.r=rotor(b)
        live.target,live.last=7,7
    end
end
return D

local S = require("sy_state")
local C = require("sy_console")
local Y = require("sy_yard")
local R = require("sy_rivet")
local M = {}
local switch = {{"Iron",2},{"Copper",2},{"Plastic",2}}
local rail = {{"Iron",6},{"Copper",2},{"Plastic",2}}

function M.time(player)
    return StaticFindObject("/Script/Engine.Default__GameplayStatics"):GetTimeSeconds(player)
end

local function battery()
    local _, b = Y.berth()
    if not b then return end
    for _, v in ipairs(FindAllOf("BP_Module_Battery_C") or {}) do
        if v:GetOwner()==b and v:GetAttachParentActor()==b
            and v:GetFName():ToString():find("LevelInstance",1,true) then
            return v.ModuleComponent
        end
    end
end

local function solar()
    local spawner = FindFirstOf("BP_LocationSpawner_C")
    return spawner:IsValid() and spawner:IsDayTime()
end

local function charge(s,dt)
    local remaining = 1000-S.read("Charge")
    if remaining<=0 or S.read("Switch")==0 then s.source=nil return end
    local amount = math.min(remaining, math.floor(dt*(s.source=="Ship" and 50 or 20)))
    if amount<=0 or FindFirstOf("VoyageGameStateSubsystem"):HasPendingSaveGame() then return end
    if s.source=="Ship" then
        local m = battery()
        if not m then s.source=nil return end
        local before = m:GetResourceAmount(0)
        amount = math.min(amount,math.floor(before))
        if amount<=0 or not m:RemoveResource(0,amount,0) then s.source=nil return end
        if math.abs(before-m:GetResourceAmount(0)-amount)>.01 then
            s.source=nil
            error("Check shore power transfer")
        end
    elseif s.source~="Solar" or not solar() then return end
    S.set("Charge",1000-remaining+amount)
    if remaining==amount then s.source=nil end
end

local function repair(key,cost)
    local _,msg = S.buy(key,cost,function() return S.read("Level")==0,"Already running" end)
    return msg
end

local function build(s)
    local part = s.part
    R.build(s)
    s.work = {}
    for _, side in ipairs({-1,1}) do
        for x=-1800,1800,900 do
            s.work[#s.work+1] = s.light(x,1560*side,498,980,0)
            part(x,1560*side,652,188,49,17,"ivory")
        end
    end
    for x=-1880,-700,290 do part(x,-1630,779,278,510,28,"glass",false,{Pitch=0,Yaw=0,Roll=5}) end
    -- Reusable shore lead, captive at the switchboard. Never attach a physics constraint.
    part(-1930,-1760,216,104,102,64,"steel",false,{Pitch=0,Yaw=0,Roll=90},"Cylinder")
    part(-1930,-1700,216,66,66,65,"trim",false,{Pitch=0,Yaw=0,Roll=90},"Cylinder")
    local cable = part(-1930,-1350,195,9,750,9,"trim")
    local input = s.light(-1928,-1630,235,235,0)
    local starter = s.light(-1080,-1670,275,275,0,true)
    s.indicate = function()
        cable:SetActorHiddenInGame(s.source~="Ship")
        input:SetIntensity(S.read("Switch")==1 and 580 or 0)
        starter:SetIntensity(S.read("Charge")==1000 and 900 or 0)
    end
    C.new(s,-1700,"01   SWITCHBOARD",function()
        if S.read("Switch")==0 then
            return {"No power","2 Iron   2 Copper   2 Plastic","","F6   Repair with carried parts",
                "","Then select ship or solar","and service the carriage."}
        end
        local wh = S.read("Charge")
        local source = s.source or "Disconnected"
        if source=="Solar" and not solar() then source="Waiting for daylight" end
        if wh>=1000 then return {"Starter full   /   1 kWh","Supply isolated","Check main breaker"} end
        return {"Starter   "..wh.." / 1000 Wh",source,"","F6   Ship lead   /   50 Wh/s",
                "F7   Solar   /   20 Wh/s","F8   Disconnect","Ship must be ready"}
    end,function(key)
        if S.read("Switch")==0 then
            if key==6 then return repair("Switch",switch) end
        elseif S.read("Charge")<1000 then
            if key==6 then
                if not battery() then return "Anchor main ship in bay" end
                s.source="Ship"
            elseif key==7 then s.source="Solar"
            elseif key==8 then s.source=nil end
        end
    end)
    C.new(s,0,"02   CARRIAGE",function()
        if S.read("Rail")==1 then return {"Rail unlocked","Return to main breaker"} end
        return {"Carriage jammed","6 Iron   2 Copper   2 Plastic","","F6   Repair with carried parts"}
    end,function(key) if key==6 then return repair("Rail",rail) end end)
    C.new(s,-1150,"03   MAIN BREAKER",function()
        if S.read("Level")==1 then return {"Level 1   /   Powered","Rivet online","Ship Engineering open"} end
        return {"Switchboard   "..(S.read("Switch")==1 and "OK" or "Repair"),
                "Carriage   "..(S.read("Rail")==1 and "OK" or "Repair"),
                "Bank   "..S.read("Charge").." / 1000 Wh","","F6   Throw breaker"}
    end,function(key,time)
        if key~=6 or S.read("Level")==1 then return end
        if S.read("Switch")~=1 or S.read("Rail")~=1 or S.read("Charge")~=1000 then
            return "Finish repairs and charging"
        end
        S.set("Level",1)
        s.animate(time)
        return "Starting Rivet"
    end)
end

function M.update(site,player)
    local time = M.time(player)
    if not site.frame then build(site) end
    local dt = math.min(1,math.max(0,time-(site.last or time)))
    site.last = time
    if site.source then charge(site,dt) end
    site.indicate()
    if S.read("Level")==1 then
        if not site.lit then
            for _, light in ipairs(site.work) do light:SetIntensity(5200) end
            site.lit = true
        end
        site.frame(time)
    end
    C.refresh(site,time)
end
return M

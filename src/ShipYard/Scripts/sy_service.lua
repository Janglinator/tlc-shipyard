local S=require("sy_state")
local C=require("sy_console")
local Y=require("sy_yard")
local R=require("sy_rivet")
local P=require("sy_inlet")
local G=require("sy_geometry")
local M={}
local switch={{"Iron",2},{"Copper",2},{"Plastic",2}}
local rail={{"Iron",6},{"Copper",2},{"Plastic",2}}

function M.time(player)
    return StaticFindObject("/Script/Engine.Default__GameplayStatics"):GetTimeSeconds(player)
end

local function repair(key,cost)
    local _,msg=S.buy(key,cost,function() return S.read("Level")==0,"Already running" end)
    return msg
end

function M.build(s)
    require("sy_powerhall").build(s)
    R.build(s)
    require("sy_restoration")(s)
    s.restore(S.read("Level"))
    s.switch=C.new(s,-380,C.room,"01   SWITCHBOARD",function()
        if S.read("Switch")==0 then
            return {"Input damaged","2 Iron   2 Copper   2 Plastic","","[ E ]   Repair switchboard",
                "","Connect power at wall socket","02   Carriage on quay"}
        end
        local wh=S.read("Charge")
        if S.read("Level")>0 then return {"Starter charged   /   1 kWh","Input isolated","Yard supply online"} end
        if s.feedFault then return {"Starter feed paused","Check supply and reload"} end
        if not s.inlet then return {"Waiting for wall socket","Check again after loading"} end
        if wh>=1000 then return {"Starter full   /   1 kWh","Input isolated","Check breaker 03"} end
        return {"Starter   "..wh.." / 1000 Wh",s.feeding and "Charging" or s.wired and "Waiting for supply" or "No cable",
            "","Route power to the blue socket","Use a battery or generator","Extend the lead if needed"}
    end,function()
        if S.read("Switch")==0 then return repair("Switch",switch) end
    end)
    s.carriage=C.new(s,0,C.quay,"02   CARRIAGE",function()
        if S.read("Level")>=1 then return {"Rail unlocked","Rivet in service"} end
        if S.read("Rail")==1 then return {"Rail unlocked","Power room   /   Breaker 03"} end
        return {"Carriage jammed","6 Iron   2 Copper   2 Plastic","","[ E ]   Repair carriage"}
    end,function() if S.read("Rail")==0 then return repair("Rail",rail) end end)
    C.new(s,380,C.room,"03   MAIN BREAKER",function()
        if S.read("Level")>=1 then return {"Level "..S.read("Level").."   /   Powered","Rivet online","Ship Engineering open"} end
        return {"Switchboard   "..(S.read("Switch")==1 and "OK" or "Repair"),
            "Carriage   "..(S.read("Rail")==1 and "OK" or "Repair"),
            "Bank   "..S.read("Charge").." / 1000 Wh","",
            s.released and "Throw the lever to your left" or "Interlock engaged"}
    end,function()end)
end

function M.update(s,player)
    local time=M.time(player)
    local dt=math.min(.5,math.max(0,time-(s.last or time)))
    s.last=time
    P.update(s,player,time,dt)
    local level=S.read("Level")
    local online=level>=1
    s.restore(level)
    s.shutters(online,player)
    s.indicate(S.read("Switch")==1,S.read("Charge"),online)
    s.online=online
    if online then s.ship=select(2,Y.berth()) end
    C.refresh(s,time)
end

function M.frame(s,player,time,dt)
    if s.needle and s.needle~=s.gauge then
        s.needle=math.min(s.gauge,s.needle+dt*math.max(55,(s.gauge-s.needle)*10))
        s.pointer(-465+s.needle*.93,-4389,429,G.rot())
    end
    if s.online then s.frame(time,s.ship,player) end
end
return M

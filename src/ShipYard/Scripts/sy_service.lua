local S=require("sy_state")
local C=require("sy_console")
local Y=require("sy_yard")
local R=require("sy_rivet")
local P=require("sy_inlet")
local repair=require("sy_repair")
local M={}

function M.time(player)
    return StaticFindObject("/Script/Engine.Default__GameplayStatics"):GetTimeSeconds(player)
end

local function status(key)
    return S.read(key)==1 and "Ready" or "Repair"
end

function M.build(s)
    require("sy_powerhall").build(s)
    R.build(s)
    require("sy_restoration")(s)
    s.restore(S.read("Level"))
    repair.build(s)
    C.new(s,-380,C.room,"STARTER   /   1 kWh",function()
        local wh=S.read("Charge")
        if S.read("Level")>0 then return {"Starter charged   /   1 kWh","Input isolated","Yard supply online"} end
        if s.feedFault then return {"Starter feed paused","Check supply and reload"} end
        if s.refused and not s.feeding and wh<1000 then
            return {"Transfer declined","Reconnect the cable","or change the supply"}
        end
        if not s.inlet then return {"Waiting for wall socket","Check again after loading"} end
        if S.read("Switch")==0 then
            return {"03   Power switch","Use the repair tool","on the damaged switch","to the right","","4 Iron"}
        end
        if S.read("Rail")==0 or S.read("Engineering")==0 then
            return {"Starter offline","Repair Rivet and","Ship Engineering first"}
        end
        if wh>=1000 then return {"Starter full   /   1 kWh","Input isolated","Throw the yellow lever"} end
        local gauge="Starter   "..wh.." / 1000 Wh"
        if s.feeding then
            return {gauge,"Charging","","Stops at 1 kWh","Unplug to pause","Charge retained"}
        end
        return {gauge,s.wired and "Waiting for supply" or "No cable",
            "","Connect the blue socket","to your power port, ship","or a charged battery"}
    end)
    C.new(s,0,C.quay,"RIVET   /   SERVICE",function()
        if S.read("Level")>=1 then return {"Rail unlocked","Rivet in service"} end
        if S.read("Rail")==0 then
            return {"01   Rivet offline","Aim your wrench at","the sparks on his head","","4 Iron   2 Copper   2 Plastic"}
        end
        if S.read("Engineering")==0 then return {"Drive ready","Repair cabinet 02","by Ship Engineering"} end
        return {"Drive ready","Awaiting power","Follow the green lights","under the west stairs"}
    end)
    C.new(s,380,C.room,"YARD   /   STARTUP",function()
        if S.read("Level")>=1 then return {"Level "..S.read("Level").."   /   Powered","Rivet online","Ship Engineering open"} end
        local hint=S.read("Rail")==0 and "01   Rivet's sparking head"
            or S.read("Engineering")==0 and "02   By Ship Engineering"
            or S.read("Switch")==0 and "03   Use wrench to the left"
            or s.released and "Throw the yellow lever"
            or s.feedFault and "Check supply and reload"
            or s.feeding and "Charging" or s.refused and "Reconnect the cable"
            or "Supply power to the socket"
        return {"01   Rivet   /   "..status("Rail"),"02   Engineering   /   "..status("Engineering"),
            "03   Switch   /   "..status("Switch"),"","Bank   "..S.read("Charge").." / 1000 Wh","",hint}
    end)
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
    if s.refitFrame then s.refitFrame(player,time,dt) end
    s.powerFrame(time,dt)
    if s.online then s.frame(time,s.ship,player)
    else s.faultFrame(time,player) end
end
return M

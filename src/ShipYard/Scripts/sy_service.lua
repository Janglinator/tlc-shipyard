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

local function drive(name,key,online)
    if online then return {name,"Online","ok"} end
    if S.read(key)==1 then return {name,"Ready","idle"} end
    return {name,"Offline","fault"}
end

local function transfer(s,wh,online)
    if online or wh>=1000 then return {"Transfer","Isolated","ok"} end
    if s.feedFault then return {"Transfer","Fault","fault"} end
    if not s.inlet then return {"Transfer","Unavailable","fault"} end
    if S.read("Rail")==0 or S.read("Engineering")==0 or S.read("Switch")==0 then
        return {"Transfer","Interlocked","idle"}
    end
    if s.wired and s.feeding then return {"Transfer","Charging","live"} end
    if s.wired and s.refused then return {"Transfer","Declined","fault"} end
    return {"Transfer",s.wired and "No supply" or "Idle","idle"}
end

function M.build(s)
    require("sy_powerhall").build(s)
    R.build(s)
    require("sy_restoration")(s)
    s.restore(S.read("Level"))
    repair.build(s)
    C.new(s,-380,C.room,"STARTER   /   1 kWh",function()
        local wh,online=S.read("Charge"),S.read("Level")>0
        return {
            {"Inlet",not s.inlet and "Offline" or s.wired and "Connected" or "Open",
                not s.inlet and "fault" or s.wired and "live" or "idle"},
            transfer(s,wh,online),
            {"Bank",wh.." / 1000 Wh",wh>=1000 and "ok" or "live"},
            {"Breaker",online and "Closed" or s.released and "Released" or "Locked",
                (online or s.released) and "ok" or "idle"}
        }
    end)
    C.new(s,0,C.quay,"RIVET   /   SERVICE",function()
        local online=S.read("Level")>0
        return {
            drive("01  Rivet","Rail",online),
            {"Rail lock",online and "Released" or "Set",online and "ok" or "idle"},
            drive("02  Engineering","Engineering",online),
            {"Mains",online and "Online" or "Offline",online and "ok" or "fault"}
        }
    end)
    C.new(s,380,C.room,"YARD   /   STARTUP",function()
        local level=S.read("Level")
        local online=level>0
        return {
            drive("01  Rivet","Rail",online),
            drive("02  Engineering","Engineering",online),
            drive("03  Switch","Switch",online),
            {"Mains",online and ("Online   /   L"..level) or "Offline",online and "ok" or "fault"}
        }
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
    if s.operationsFrame then s.operationsFrame(player,time,dt) end
    if s.refitFrame then s.refitFrame(player,time,dt) end
    s.powerFrame(time,dt)
    if s.online then s.frame(time,s.ship,player)
    else s.faultFrame(time,player) end
end
return M

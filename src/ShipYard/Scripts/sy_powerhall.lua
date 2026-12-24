-- Switchgear behind the service quay. The two end doors share a clear
-- cross-aisle, so the stairs and waterside entrance work in the dark.
local G = require("sy_geometry")
local H = {}
local sides = {-1,1}

local function shell(s)
    local m = s.mesh
    -- Gallery deck above the room. Top of steel at 785, underside at 725.
    for i=-2,2 do
        for _,side in ipairs(sides) do
            local y=-3840+side*430
            m("deck",i*776,y,766,777,861,38)
            m("ceiling",i*776,y,736,777,861,24,G.rot(0,0,180))
        end
    end
    s.solid(0,-3840,755,3880,1720,60)

    -- Pair the interior and exterior faces. Doorways run from 100 to 480.
    local function front(x,w,z,h)
        m("wall",x,-3001,z,w,40,h)
        m("liner",x,-3039,z,w,40,h,180)
        s.solid(x,-3020,z,w,80,h)
    end
    front(-1575,650,413,626)
    for i=0,3 do front(-445+i*670,670,413,626) end
    front(-1015,470,603,246)
    local function endWall(side,y,w,z,h)
        m("wall",side*1919,y,z,w,40,h,-90*side)
        m("liner",side*1881,y,z,w,40,h,90*side)
        s.solid(side*1900,y,z,80,w,h)
    end
    for _,side in ipairs(sides) do
        endWall(side,-4310,780,413,626)
        endWall(side,-3230,420,413,626)
        endWall(side,-3680,480,603,246)
        for _,edge in ipairs(sides) do
            m("yellow",side*1900,-3680+edge*257,300,112,46,400)
            s.solid(side*1900,-3680+edge*257,300,112,46,400)
        end
        m("girder",side*1900,-3680,493,586,114,47,90)
        m("lamp",side*1950,-3680,649,32,60,112,side==1 and 0 or 180)
        s.label(side*1944,-3680,548,side==1 and 0 or 180,51,"POWER")
        s.solid(side*1900,-3680,581,132,590,224)
        local x=-1015+side*251
        m("yellow",x,-3020,300,46,114,400)
        m("lamp",x,-2955,358,26,43,88,90)
        s.solid(x,-3008,300,46,140,400)
    end
    m("girder",-1015,-3020,493,584,114,47)
    m("yellow",-1015,-2960,499,580,18,22)
    s.solid(-1015,-3014,493,584,128,47)
    s.label(-1015,-2977,552,90,65,"POWER ROOM")
    s.label(-1015,-3063,552,-90,57,"SERVICE HALL")
    s.light(-1015,-2820,386,577,2400,true):SetSpecularScale(0)
    -- Two recessed lighting rails span the room. Each strip seats against
    -- a rail, each rail against the ceiling and the end walls.
    for _,y in ipairs({-3420,-4120}) do
        m("girder",0,y,704,3800,128,50)
        s.solid(0,y,694,3800,128,72)
        for i=-2,2 do m("strip",i*736,y,670,462,86,23) end
    end
    for i=-2,2 do
        m("beam",i*784,-3840,699,1610,64,58,90)
    end
end

local function plant(s)
    local m = s.mesh
    -- The bus duct rises directly out of the generators. Both ends of
    -- the two red lines terminate inside the sleeved wall cabinets.
    for _,side in ipairs(sides) do
        local x=side*1430
        m("generator",x,-4528,331,586,344,462)
        m("power",x,-4575,612,176,235,170)
        m("yellow",x,-4352,112,613,32,24)
        s.solid(x,-4520,331,590,360,462)
        s.solid(x,-4575,616,176,235,184)
        for i=0,1 do
            local px=side*(702+246*i)
            m("panel",px,-4661,342,250,80,487)
            m("power",px,-4550,245,174,166,290)
            m("box",px,-4583,476,89,78,176)
            s.solid(px,-4583,342,248,234,484)
        end
    end
    for _,z in ipairs({586,648}) do
        m("pipe",0,-4575,z,2800,44,44)
        s.solid(0,-4575,z,2800,55,55)
        for i=-2,2 do
            m("coupler",i*546,-4575,z,20,55,55)
            m("beam",i*546,-4640,z,120,25,26,90)
        end
    end
    -- Captive charge lead sits on the input cabinet. Its feed runs
    -- through the back wall instead of crossing the walking route.
    m("reel",-702,-4443,225,134,134,96,G.rot(0,0,90))
    s.solid(-702,-4443,225,134,96,134)
    m("panel",0,-4638,342,1150,119,487)
    m("steel",0,-4540,228,278,253,256)
    s.solid(0,-4544,228,278,260,256)
    m("leverBase",0,-4391,243,102,75,158)
    s.solid(0,-4384,245,107,126,173)
    s.label(0,-4408,127,90,21,"F6   SWITCH")
    -- Cabinet row on the service side of the cross-aisle.
    for i=0,3 do
        local x=-374+i*589
        m("panel",x,-3098,348,510,92,496,180)
        m("power",x,-3194,266,227,157,332,180)
        m("box",x,-3180,510,78,96,154,180)
        s.solid(x,-3166,348,510,216,496)
    end
end

local function controls(s)
    local m = s.mesh
    local _,throw=s.moving("lever",80,32,77)
    local _,pointer=s.moving("yellow",30,24,73)
    -- A moving index and engraved scale show the starter charge even
    -- from the far door. The numeric reading stays on both monitors.
    m("wall",0,-4500,457,1150,168,197)
    m("beam",0,-4409,425,982,27,25)
    s.solid(0,-4549,457,1150,288,200)
    for i=-5,5 do m("yellow",i*93,-4410,447,9,18,i%5==0 and 44 or 22) end
    s.label(0,-4410,489,90,42,"STARTER BANK")
    s.label(-465,-4410,480,90,23,"0")
    s.label(465,-4410,480,90,23,"1 kWh")
    local state=s.label(0,-4410,372,90,27,"")
    local input=s.light(-702,-4312,225,265,0)
    local pilot=s.light(0,-4256,268,322,0,true)
    local wash={}
    for i=-1,1 do
        local lamp=s.light(i*1210,-3860,552,1050,4800)
        lamp:SetSpecularScale(0)
        wash[#wash+1]=lamp
    end
    local oldCharge,oldPower,oldStatus
    function s.indicate(repaired,wh,online)
        if oldPower~=online then
            -- The handle pivots around the fixed shaft, 15 cm below the
            -- manufactured mesh centre, and stays thrown on reload.
            local angle=online and 38 or 142
            local t=math.rad(angle)
            throw(0,-4357+15*math.sin(t),243+15*math.cos(t),G.rot(0,0,angle))
            for _,lamp in ipairs(wash) do
                lamp:SetLightColor(online and {R=.72,G=.92,B=1,A=1} or {R=1,G=.14,B=.05,A=1},false)
                lamp:SetIntensity(online and 6800 or 4100)
            end
            oldPower=online
        end
        if oldCharge~=wh then
            pointer(-465+wh*.93,-4389,429,G.rot())
            oldCharge=wh
        end
        local status=online and "ONLINE" or not repaired and "REPAIR  01"
            or wh==1000 and "CHARGED" or s.source=="Ship" and "SHIP LEAD"
            or s.source=="Solar" and "SOLAR INPUT" or "DISCONNECTED"
        if status~=oldStatus then
            state:K2_SetText(FText(status))
            input:SetIntensity(repaired and (s.source=="Ship" and 1260 or 440) or 0)
            pilot:SetIntensity(wh==1000 and 720 or 0)
            oldStatus=status
        end
    end
end

function H.build(s)
    shell(s)
    plant(s)
    controls(s)
end

return H

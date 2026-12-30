-- All construction happens above the counters, on the blind face of
-- the lab or on the crane track. Existing floors and loot never move.
local G=require("sy_geometry")
local L=require("sy_letter")
local vertical=G.rot(0,90)
local stages={}

local function canopy(s,x)
    local m=s.mesh
    -- Keep the 4.7 m power-room shutter and the west stair approach clear.
    -- The wing displays sit on the same continuous sill as Engineering.
    m("yellow",x,-2853,93,854,266,32)
    for _,v in ipairs({{-302,240},{0,350},{302,240}}) do
        local dx,w=table.unpack(v)
        m("console",x+dx,L.center(-2710,159),236,w,159,264)
        m("girder",x+dx,-2849,113,w,260,32)
        m("beam",x+dx,-2916,264,w-8,138,105)
        s.solid(x+dx,-2853,224,w,266,292)
    end
    for _,d in ipairs({-1,1}) do
        m("beam",x+d*347,-2785,403,411,44,45,90)
        m("lamp",x+d*388,-2567,406,40,42,74,90)
        s.light(x+d*308,-2535,401,476,1450,true):SetSpecularScale(0)
    end
    m("girder",x,-2617,406,862,74,66)
    -- Bring the header meter to the leading edge. The canopy must not
    -- eclipse the lower readout when looking up from the control desk.
    m("console",x,L.center(-2590,174),565,441,174,259)
    m("beam",x,-2870,565,400,245,183)
    s.solid(x,-2781,406,864,428,66)
    s.solid(x,-2798,563,444,388,262)
end

-- First ignition already opens all six shutters and relights the trusses.
stages[1]=function(s)
    s.power(true)
end

-- The pair of amber control banks flank the illuminated level indicators.
stages[2]=function(s)
    local m=s.mesh
    for _,d in ipairs({-1,1}) do
        local x=s.operationsX+d*318
        m("deck",x,-2830,445,202,295,25)
        m("box",x,-2890,579,182,179,252)
        m("wiring",x,-2778,566,107,61,190)
        s.solid(x,-2840,575,202,300,280)
        s.light(x,-2610,610,425,1110,true)
    end
end

-- Tie the pressure vessels into one return header. Both ends terminate
-- in wall feeds. Keep the door and its existing task lamp free.
stages[3]=function(s)
    local m=s.mesh
    m("pipe",0,2750,689,3540,76,76)
    s.solid(0,2750,689,3540,78,78)
    for _,side in ipairs({-1,1}) do
        for _,d in ipairs({790,1530}) do
            local x=d*side
            m("pipe",x,2750,631,129,60,60,vertical)
            m("coupler",x,2750,689,74,102,102)
            s.solid(x,2750,637,81,92,189)
        end
        local x=side*1770
        m("pipe",x,2880,689,294,76,76,90)
        m("coupler",x,2750,689,108,111,111,90)
        s.solid(x,2860,689,110,310,111)
        s.light(1160*side,2510,710,672,2800,true)
    end
end

-- Three wall drives above the pump house. Leave both observation
-- windows and the return passage behind the lab unobstructed.
stages[4]=function(s)
    local m=s.mesh
    for _,x in ipairs({300,870,1440}) do
        m("panel",x,3045,1090,562,63,329,180)
        m("generator",x,2880,1090,326,293,305,180)
        m("yellow",x,2910,934,563,350,29)
        s.solid(x,2906,1090,563,350,344)
        s.light(x,2570,1120,680,1120)
    end
end

-- Refit gallery eaves on both quays, above the glazing.
stages[5]=function(s)
    for _,v in ipairs({-1,1}) do
        for i=-2,2 do
            local x=i*740
            s.mesh("girder",x,v*2980,1340,741,199,96)
            s.mesh("yellow",x,v*2882,1340,741,24,44)
            s.mesh("strip",x,v*2955,1284,546,105,22)
            s.solid(x,v*2970,1330,741,210,122)
            s.light(x,v*2710,1230,795,3750)
        end
    end
end

-- Keep the full length of the tracks free. The final twin drive bank
-- stands on the reinforced gallery eave, outside both trolley runs.
stages[6]=function(s)
    local m=s.mesh
    for _,x in ipairs({-530,530}) do
        for _,dx in ipairs({-172,172}) do
            m("girder",x+dx,2960,1588,486,97,98,vertical)
            s.solid(x+dx,2960,1588,98,97,486)
        end
        m("wiring",x,2950,1588,184,110,431)
        s.solid(x,2950,1588,184,110,431)
        m("gearbox",x,2930,1900,546,274,252,180)
        m("winch",x,2750,1890,244,142,162,180)
        s.solid(x,2890,1900,546,428,252)
        s.light(x,2610,1890,970,8400,true)
    end
    m("girder",0,2960,2020,1620,260,146)
    m("yellow",0,2810,2020,1620,42,88)
    s.solid(0,2940,2020,1620,301,146)
end

return function(s)
    s.operationsX=-1775
    canopy(s,s.operationsX)
    local built=0
    function s.restore(level)
        if level<=built then return end
        for i=built+1,level do stages[i](s) end
        built=level
        if s.ready then s.flush() end
    end
end

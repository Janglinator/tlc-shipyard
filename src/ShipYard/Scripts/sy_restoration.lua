-- All construction happens above the counters, on the blind face of
-- the lab or on the crane track. Existing floors and loot never move.
local G=require("sy_geometry")
local vertical=G.rot(0,90)
local stages={}

local function canopy(s,x,ops)
    local m=s.mesh
    -- Two cantilevers reach the switch room wall. Leave room for the
    -- carriage on the western edge of the engineering canopy.
    for _,d in ipairs({-172,172}) do
        m("beam",x+d,-2785,412,412,42,43,90)
    end
    m("girder",x,-2600,411,456,70,76)
    m("yellow",x,-2564,411,459,13,39)
    s.solid(x,-2780,412,460,433,76)
    for _,d in ipairs(ops and {-157,157} or {-99,0,99}) do
        m("lamp",x+d,-2550,411,41,52,74,90)
    end
    local l=s.light(x,-2420,418,490,2230,ops)
    if not ops then l:SetLightColor({R=.05,G=.69,B=1,A=1},false) end
    l:SetSpecularScale(0)
    if not ops then
        m("panel",1470,-2964,549,320,64,236)
        m("winch",1470,-2855,549,278,182,192)
        s.solid(1470,-2878,549,320,222,236)
    end
end

-- First ignition already opens all six shutters and relights the trusses.
stages[1]=function(s)
    s.power(true)
end

-- The new control bank sits on the two amber canopy beams.
stages[2]=function(s)
    local m=s.mesh
    m("deck",-1550,-2830,445,480,295,25)
    for i=-1,1 do
        local x=-1550+i*146
        m("box",x,-2890,579,136,179,252)
        m("wiring",x,-2778,566,82,61,190)
    end
    s.solid(-1550,-2840,575,480,300,280)
    s.light(-1550,-2610,610,495,2200,true)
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

-- A twin lift on the travelling crane above Rivet. The lowest point is
-- over 16 m above water and entirely landward of the 40 m clear lane.
stages[6]=function(s)
    local m=s.mesh
    for _,x in ipairs({-530,530}) do
        m("gearbox",x,-2330,2670,546,274,252)
        s.solid(x,-2330,2670,546,274,252)
        for _,d in ipairs({-62,62}) do
            m("pole",x+d,-2330,2290,25,25,614)
        end
        s.solid(x,-2330,2290,154,25,614)
        m("crane",x,-2330,1770,198,210,310,90)
        s.solid(x,-2330,1770,210,198,310)
        s.light(x,-2100,1890,970,8400,true)
    end
    m("girder",0,-2330,1960,1520,185,146)
    m("yellow",0,-2230,1960,1520,28,88)
    s.solid(0,-2326,1960,1520,203,146)
end

return function(s)
    canopy(s,-1550,true)
    canopy(s,1280,false)
    local built=0
    function s.restore(level)
        if level<=built then return end
        for i=built+1,level do stages[i](s) end
        built=level
        if s.ready then s.flush() end
    end
end

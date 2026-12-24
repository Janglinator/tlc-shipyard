-- The west door connects the quay to the pump gallery. An unmarked
-- passage behind the reduction gear leads to the night shift's workbench.
local G = require("sy_geometry")
local vertical = G.rot(0,90)

-- The central cut in each bulkhead is a real opening, including collision.
local function shell(s)
    local m = s.mesh
    local function wall(x,y,length,angle,bottom)
        local height = 715-(bottom or 100)
        local z = 715-height/2
        local dx,dy = angle==90 and -14 or 0,angle==90 and 0 or 14
        m("wall",x+dx,y+dy,z,length,32,height,angle)
        m("liner",x-dx,y-dy,z,length,32,height,angle+180)
        s.solid(x,y,z,angle==90 and 60 or length,angle==90 and length or 60,height)
    end
    for _,side in ipairs({-1,1}) do
        wall(side*1115,3020,1630,0)
        m("yellow",side*312,3020,288,52,110,376)
        s.solid(side*312,3020,288,52,110,376)
    end
    wall(0,3020,600,0,460)
    wall(1900,3875,1650,90)
    wall(-1900,3495,890,90)
    wall(-1900,4530,340,90)
    wall(-1900,4150,420,90,460)
    for _,y in ipairs({3930,4370}) do
        m("yellow",-1900,y,284,48,100,368,90)
        s.solid(-1900,y,284,100,48,368)
    end
    m("beam",-1900,4150,480,505,116,44,90)

    -- Roof doubles as the first landing of the gallery circuit.
    for i=-2,2 do
        for _,y in ipairs({3418,4272}) do
            m("deck",772*i,y,760,773,856,50)
            m("ceiling",772*i,y,724,773,856,26,G.rot(0,0,180))
        end
    end
    s.solid(0,3845,748,3860,1710,74)
    for _,y in ipairs({3420,4060}) do
        m("girder",0,y,681,3800,75,70)
        m("strip",-490,y,639,382,67,20)
        s.solid(0,y,674,3800,75,90)
    end
    s.light(-490,3600,553,1290,7900)
end

local function intake(s)
    local m = s.mesh
    m("girder",0,2982,485,1200,113,56)
    m("strip",0,2939,451,352,68,20)
    s.solid(0,2982,485,1200,113,56)
    s.solid(0,2939,451,352,68,20)
    s.light(0,2840,404,740,2800,true)
    for _,side in ipairs({-1,1}) do
        -- The feed passes through both tank shells. The return crosses
        -- the front wall and meets the header inside the building.
        m("pipe",side*1160,2750,365,740,94,94)
        m("coupler",side*1160,2750,365,38,126,126)
        s.solid(side*1160,2750,365,740,106,106)
        for _,offset in ipairs({790,1530}) do
            local x = side*offset
            m("foot",x,2750,202,421,421,210)
            m("tank",x,2750,391,364,364,180)
            m("lid",x,2750,532,366,366,111)
            m("winch",x,2560,397,152,51,87,180)
            s.solid(x,2750,344,409,432,488)
        end
        local x=side*1530
        m("pipe",x,3150,511,815,76,76,90)
        m("coupler",x,2968,511,45,109,109,90)
        m("coupler",x,3072,511,45,109,109,90)
        s.solid(x,3150,511,815,80,80,G.rot(90))
    end
end

local function machinery(s)
    local m=s.mesh
    -- Both ends penetrate the side walls. Each branch lands on a pump
    -- casing, and the hangers meet the lower flange of the ceiling beam.
    m("pipe",0,3550,511,3800,101,101)
    s.solid(0,3550,511,3800,108,108)
    for _,x in ipairs({-1380,-765,-150}) do
        m("generator",x,4530,329,463,340,461,180)
        m("pipe",x,3990,511,896,67,67,90)
        m("coupler",x,3613,511,34,84,84,90)
        m("pole",x,4060,585,22,22,159)
        s.solid(x,4530,329,463,340,461)
        s.solid(x,3990,511,75,896,75)
    end
    for _,x in ipairs({-1620,-990,-410,280,1620}) do
        m("coupler",x,3550,511,32,129,129)
        m("beam",x,3550,629,177,35,36,vertical)
    end
    -- An overlapping pair of partitions masks the entrance from the
    -- quay. The return aisle is 4.5 m wide at its narrowest.
    m("wall",520,3360,407,670,64,614,90)
    m("girder",520,3680,407,614,84,84,G.rot(90,90))
    m("gearbox",433,3370,319,526,137,295,90)
    s.solid(520,3371,407,84,702,614)
    s.solid(433,3370,319,137,526,295)
    m("liner",1060,4100,407,1200,60,614,90)
    m("liner",1060,3270,567,460,60,294,90)
    s.solid(1060,4100,407,60,1200,614)
    s.solid(1060,3270,567,60,460,294)
    m("strip",1060,3275,414,250,58,18,90)
    s.light(1102,3275,370,554,1050,true)
end

local function workshop(s)
    local m=s.mesh
    -- A scale tug pieced together on two chocks. Its small fenders and
    -- single lit mast face the open aisle, away from the tool boards.
    m("gearbox",1470,4627,303,685,146,370,180)
    s.solid(1470,4627,303,685,146,370)
    m("deck",1470,4420,193,632,292,24)
    for _,x in ipairs({1210,1730}) do
        m("steel",x,4420,148,98,236,105)
        s.solid(x,4420,148,98,236,105)
    end
    s.solid(1470,4420,193,632,292,24)
    for _,x in ipairs({1350,1590}) do
        m("girder",x,4410,214,137,25,23,90)
    end
    m("tank",1470,4410,259,78,122,356,vertical)
    for _,side in ipairs({-1,1}) do
        m("lid",1470+side*195,4410,259,80,122,47,G.rot(0,-90*side))
    end
    m("grate",1470,4410,298,403,125,9)
    for i=-1,1 do m("tire",1470+121*i,4346,276,38,19,38,180) end
    m("yellow",1530,4410,322,111,99,43)
    m("girder",1530,4410,351,108,94,20)
    m("deck",1530,4410,363,127,113,9)
    m("pipe",1425,4410,343,91,34,34,vertical)
    m("coupler",1425,4410,385,11,44,44,vertical)
    m("pole",1530,4410,400,8,8,74)
    m("lamp",1530,4400,425,16,18,26,-90)
    s.solid(1470,4410,254,438,145,99)
    s.solid(1498,4410,344,193,113,90)
    s.solid(1530,4410,412,20,36,51)
    m("beam",1470,4400,682,808,110,70)
    m("strip",1470,4400,639,330,83,18)
    s.solid(1470,4400,674,808,110,90)
    s.light(1470,4320,569,930,4020,true)
end

return function(s)
    shell(s)
    intake(s)
    machinery(s)
    workshop(s)
    s.find("Workshop","crayon",1200,4330,205,24)
    s.find("PumpA","pipe",-1715,3290,100)
    s.find("PumpB","scrap",-1625,3280,100)
    s.find("PumpTube","pipe",-1540,3280,100,4)
    s.find("PumpCrate","case",-1670,3490,100)
    s.find("PumpSpare","crate",-1550,3490,100,-5)
    -- Spares rack backing onto the intake wall.
    for _,u in ipairs({-1280,-860}) do
        s.mesh("steel",u,3150,220,38,130,240)
        s.solid(u,3150,220,38,130,240)
    end
    for _,z in ipairs({188,290}) do
        s.mesh("deck",-1070,3150,z-7,405,128,14)
        s.solid(-1070,3150,z-7,405,128,14)
    end
    s.find("PumpC","iron",-1210,3160,188,11)
    s.find("PumpHub","iron",-1120,3160,188)
    s.find("PumpFuse","circuitry",-949,3160,188)
    s.find("PumpLead","copper",-1190,3160,290)
    s.find("PumpCharge","battery",-1100,3160,290)
end

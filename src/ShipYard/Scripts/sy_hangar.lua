local G = require("sy_geometry")
local H = {}
local sides = {-1,1}

-- The face of the dock is 48 m across. Keep the upper lintels above
-- 24 m and vessel collision outside the central 24 m water lane.
local function portal(s,dir)
    local mesh = s.mesh
    local yaw = dir==1 and 0 or 180
    local function front(id,x,y,z,width,depth,height,rot)
        return mesh(id,x*dir,y*dir,z,width,depth,height,rot or yaw-90)
    end
    for i=-3,3 do
        front("slope",3060,680*i,2860,682,611,886,yaw-90)
        front("liner",2720,680*i,2840,682,95,795)
    end
    -- Deep jambs with a second, recessed track and open door pockets.
    for _,side in ipairs(sides) do
        local sign = side*dir
        for i=0,6 do
            front("frame",3060,side*2020,2190-i*451,598,755,456,yaw)
        end
        front("yellow",2730,side*1735,960,180,280,2840)
        front("girder",2980,side*1648,1060,2750,104,65,G.rot(yaw,90))
        front("girder",3300,side*1650,1060,2750,80,60,G.rot(yaw,90))
        front("girder",3150,side*1810,2230,660,260,145,G.rot(yaw-90,-side*45))
        front("girder",3270,side*1810,2230,660,100,110,G.rot(yaw-90,-side*45))
        s.solid(dir*3070,sign*2040,1040,584,720,2770)
        -- Yellow docking guards with inset dark rubbing strakes.
        front("yellow",3380,side*2060,60,510,165,840)
        for k=-1,1 do
            front("girder",3474,side*2060+k*152,44,719,90,81,G.rot(yaw-90,90))
        end
        front("steel",3373,side*2060,1390,581,105,1430)
        front("yellow",3435,side*2060,1505,492,54,910)
        for k=-1,1 do
            front("girder",3473,side*2060,1250+k*108,520,23,59,G.rot(yaw-90,22))
        end
        s.label(3470*dir,sign*2060,1605,yaw,244,dir==1 and "01" or "02")
        for k=0,1 do
            front("vent",3397,side*(1780+k*385),2650,76,360,260,yaw)
        end
        front("beam",3400,side*1960,2460,806,100,60)
        front("strip",3420,side*1960,2424,500,85,26)
        s.light(3650*dir,sign*2060,1940,985,6900,true)
        front("lamp",3362,side*1730,730,31,78,157,yaw)
        s.light(3380*dir,sign*1680,724,560,1850,true)
    end
    front("girder",2780,0,2450,3340,178,88)
    front("yellow",3350,0,2443,3290,94,81)
    front("girder",3369,0,2806,3030,119,86)
    front("girder",3389,0,2507,3030,125,55)
    front("wall",3382,0,2667,2980,84,295)
    s.label(3431*dir,0,2576,yaw,209,"S H I P Y A R D")
    for _,k in ipairs(sides) do
        front("strip",3460,k*986,2810,550,120,44)
        s.light(dir*3650,k*850,2900,1460,6800)
        front("yellow",3430,k*1360,2660,94,35,234)
    end
    -- Under-lintel status board and central guidance lamps.
    front("girder",3400,0,2460,2590,124,120)
    s.signs[#s.signs+1] = s.label(3468*dir,0,2414,yaw,84,"APPROACH")
end

local function envelope(s)
    local mesh = s.mesh
    for _,side in ipairs(sides) do
        local yaw = side>0 and 0 or 180
        for i=0,6 do
            local x = (i-3)*800
            for row=-1,2 do
                local z = 535+row*1070
                mesh(row==-1 and "plinth" or "wall",x,2370*side,z,802,70,1073,yaw)
                if row>=0 then mesh("liner",x,2312*side,z,801,53,1072,yaw+180) end
            end
            mesh("girder",x,2428*side,3150,804,95,100)
            mesh("column",x,2435*side,848,147,162,1800,90)
        end
        s.solid(0,2350*side,1440,5600,107,3475)
        for _,x in ipairs({-2200,-735,735,2200}) do
            -- Concrete breakwaters with sloping caps, painted uprights and
            -- dark diagonal bands like those on open-ocean installations.
            for k=0,3 do mesh("pier",x,2510*side,2090-851*k,637,336,855,yaw) end
            mesh("cap",x,2510*side,2915,637,336,807,yaw)
            for k=0,3 do
                mesh("yellow",x,2680*side,2080-830*k,450,171,834)
            end
            mesh("yellow",x,2607*side,2870,450,176,850,G.rot(0,0,-side*13))
            for k=-1,1 do
                mesh("girder",x,2775*side,1400+k*131,486,52,73,G.rot(0,31))
            end
            mesh("lamp",x,2785*side,2280,34,92,161,90*side)
            s.light(x,2895*side,2340,815,2300,true)
        end
        -- A grated inspection ledge wraps the outside of each pump riser.
        for _,x in ipairs({-1470,1470}) do
            for i=-1,1 do
                mesh("grate",x+i*278,side*2540,1895,280,304,29)
                mesh("rail",x+i*278,side*2685,1963,16,277,122,90)
                mesh("beam",x+i*278,side*2540,1767,376,36,37,G.rot(90,side*36))
            end
            mesh("vent",x,side*2420,2202,106,473,285,90*side)
            mesh("beam",x,side*2670,1870,843,70,48)
        end
        for i=-3,3 do
            local x=i*800
            mesh("pipe",x,2460*side,735,805,115,115)
            mesh("coupler",x,2460*side,735,50,169,169)
        end
    end

    for i=0,3 do
        for j=-1,1 do
            mesh("floor",-2400+i*1600,1590*j,3245,1604,1594,55)
        end
    end
    for i=0,6 do
        for j=0,5 do
            mesh("ceiling",800*(i-3),800*(j-2.5),3180,801,801,79, G.rot(0,0,180))
        end
    end
    -- Block characters (ECC_Pawn) on the roof. Ignore the barge, its
    -- equipment and trace channels across the entire span.
    local slab = s.solid(0,0,3212,6400,4770,120)
    slab:SetCollisionResponseToAllChannels(0)
    slab:SetCollisionResponseToChannel(2,2)
    for _,dir in ipairs(sides) do portal(s,dir) end
end

local function roof(s)
    local m = s.mesh
    -- Raised utility islands, PV arrays and a ventilated machinery shed.
    for _,side in ipairs(sides) do
        for i=-3,3 do
            m("beam",i*838,side*2328,3305,840,72,97)
            m("rail",i*838,side*2290,3393,14,826,118,90)
        end
        for i=-2,2 do
            local x=580*i-462
            m("deck",x,side*1500,3300,566,1020,80)
            for k=-1,1 do
                m("solar",x,side*1500+k*304,3373,560,494,36,G.rot(0,0,side*10))
            end
        end
        for _,x in ipairs({-2950,2950}) do
            m("stanchion",x,side*2130,3470)
            m("aerial",x,side*2130,3855,49,49,510)
            m("lamp",x,side*2130,4110,45,65,99)
        end
        for i=-2,2 do
            m("pipe",i*780,side*690,3340,780,90,90)
            m("coupler",i*780-300,side*690,3340,42,133,133)
        end
        for k=0,1 do
            local x=1710+k*480
            m("foot",x,side*1610,3490,484,485,444)
            m("tank",x,side*1610,3820,404,401,237)
            m("lid",x,side*1610,4030,403,400,192)
            m("exhaust",x,side*1610,4116,228,225,36)
        end
        for i=0,2 do m("vent",-2400,side*(567+i*477),3360,130,393,268,180) end
        m("wall",-575,side*430,3510,2000,94,480)
        for i=-1,1 do m("steel",-575+i*440,side*495,3510,428,116,448,side>0 and 0 or 180) end
    end
    for _,x in ipairs({-1550,400}) do m("wall",x,0,3510,860,72,490,90) end
    m("deck",-575,0,3750,2134,1040,80)
    for i=-2,2 do m("exhaust",i*337-575,0,3810,288,648,44) end
    s.solid(-575,0,3525,2070,910,504)
    for _,x in ipairs({-1950,1950}) do
        for _,y in ipairs({-690,690}) do
            m("pipe",x,y,3282,207,88,88,G.rot(0,90))
            m("coupler",x,y,3340,62,152,150)
        end
    end
    m("antenna",890,0,3640)
end

local function quays(s,side)
    local m,y = s.mesh,side
    local towards = side<0 and 0 or 180
    -- Scuffed apron slabs above a continuous, smooth collision surface.
    s.solid(0,y*1750,-95,5000,1100,390)
    for i=-3,3 do
        local x=i*714
        m("deck",x,y*1750,77,715,1101,46,towards)
        m("plinth",x,y*1244,-300,715,78,739,towards)
        m("girder",x,y*1236,57,715,74,65)
        m("yellow",x,y*1256,99,715,71,5)
        m("beam",x,y*1308,100,715,32,5)
        for k=-1,1 do
            m("beam",x+200*k,y*1232,66,31,79,60,G.rot(0,0,26))
        end
        m("cleat",x+225,y*1370,104,122,48,9,towards)
        m("tire",x,y*1222,-28,168,96,168,towards)
    end
    for _,dir in ipairs(sides) do
        -- Keep both submerged ramp toes clear of the portal columns.
        local rot = G.rot(0,-dir*19.3)
        s.solid(2900*dir,y*1420,-60,850,320,35,rot)
        for k=-1,1 do
            m("grate",dir*(2900+k*267),y*1420,-50-k*93.5,287,325,17,rot)
            for _,v in ipairs(sides) do
                m("yellow",dir*(2900+k*267),y*1420+v*147,-51-k*93.5,287,24,26,rot)
            end
        end
        m("plinth",dir*2462,y*1750,-300,1095,82,753,dir*-90)
        m("lamp",dir*2490,y*1730,298,35,78,151,dir*90)
        s.light(2490*dir,y*1530,278,592,1750,true)
        for dist=4800,14800,2500 do
            s.solid(dir*dist,1450*y,-475,94,94,1250)
            m("pole",dir*dist,1450*y,-475,106,106,1250)
            m("yellow",dir*dist,1450*y,122,100,100,46)
            m("lamp",dir*dist,1450*y,183,54,71,90,dir>0 and 0 or 180)
            local buoy = s.light(dir*dist,1450*y,203,379,1030)
            buoy:SetLightColor(y==1 and {R=.02,G=1,B=.31,A=1} or {R=1,G=.035,B=.011,A=1},false)
        end
    end
end

local function gallery(s,side)
    local m = s.mesh
    local yaw = side==1 and 180 or 0
    for i=-5,5 do
        local x=i*428
        m("grate",x,side*2080,700,428,446,30)
        m("rail",x,side*1865,766,18,425,135,90)
        m("beam",x,side*1870,675,429,52,57)
        m("beam",x,side*2100,654,510,50,48,90)
        m("beam",x,side*2100,477,573,41,43,G.rot(90,-side*36))
        m("pipe",x,side*2210,1187,430,113,115)
        m("coupler",x-166,side*2210,1187,33,136,136)
        m("pipe",x,side*2220,1320,430,75,74)
        m("column",x,side*2250,1992,125,124,1207,90)
        if side<0 then
            m("grate",x,-1590,700,428,524,30)
            m("rail",x,-1336,766,17,427,132,90)
            m("girder",x,-1350,650,430,88,89)
            m("beam",x,-1620,663,650,65,40,90)
        end
    end
    s.solid(0,side*2080,694,4708,450,42)
    if side<0 then s.solid(0,-1590,694,4708,530,42) end
    for _,dir in ipairs(sides) do
        -- Upper pipe bridges and a service staircase on the pump quay.
        local x=dir*1988
        m("gearbox",x,side*2130,949,593,188,348,yaw)
        m("hose",x,side*1910,1395,492,75,175,yaw)
        if side==1 then
            m("grate",x,1519,700,724,673,30)
            s.solid(x,1527,693,724,650,44)
            s.solid(x,1220,770,700,15,115)
            s.solid(dir*2340,1518,770,15,610,115)
            m("rail",x,1220,766,14,700,125,90)
            m("rail",dir*2340,1518,766,14,610,125)
            s.solid(x,1865,770,700,15,115)
            local pitch=dir*35
            for k=0,19 do
                m("step",dir*(770+44*k),1520,122+k*30.8,526,66,20,dir*90)
            end
            for _,v in ipairs(sides) do
                local y=1520+v*255
                m("girder",dir*1188,y,374,1075,36,79,G.rot(0,pitch))
                for k=0,4 do m("pole",dir*(772+k*208),y,178+k*146,13,13,140) end
                m("pole",dir*1188,y,526,14,14,1087,G.rot(0,pitch-90))
            end
            s.solid(dir*1189,1520,386,1096,504,32,G.rot(0,pitch))
        end
        for j=-1,1 do
            local xx=dir*2540
            local zz=1450+j*856
            m("brace",xx,side*2050,zz,420,62,862,yaw)
            m("brace",xx,side*1850,zz,407,62,862,90)
        end
    end
    for i=-2,2 do
        local x=i*1028
        -- Cross-braced load paths for the roof crane.
        for _,dx in ipairs(sides) do
            m("girder",x+dx*148,side*2050,1910,2210,98,61,G.rot(0,90))
        end
        for j=0,4 do m("brace",x,side*2045,1034+j*442,312,55,455) end
        m("girder",x,side*1620,2588,1550,116,127,G.rot(90,-side*44))
        m("lamp",x,side*1982,1490,30,64,123,-90*side)
        m("beam",x,side*1580,3040,1530,66,80,90)
        m("strip",x,side*1620,612,303,84,33)
        m("loop",x,side*1840,578,322,64,107,yaw)
    end
end

local function equipment(s)
    local m=s.mesh
    -- Cable chases and wall-mounted tools behind the repair panels.
    for i=-5,5 do
        local x=i*415
        m("liner",x,-2200,384,418,88,610)
        m("pipe",x,-2060,532,416,64,61)
        m("coupler",x-143,-2060,532,22,86,85)
        m("pipe",x,-2060,605,416,42,45)
        m("beam",x,-2120,335,455,45,59,G.rot(0,90))
        m("box",x+104,-2110,382,62,33,156)
        m("wiring",x+104,-2100,239,82,64,160)
    end
    for _,x in ipairs({-2220,-1428,-302,1870,2190}) do
        m("panel",x,-2046,303,228,72,391)
        m("hose",x,-1970,445,248,72,120)
        m("power",x,-1970,252,115,87,245)
    end
    -- Two machinery banks flank the pressure vessels, leaving the
    -- waterside edge free for boarding.
    for _,dir in ipairs(sides) do
        m("generator",dir*1042,2073,355,434,395,508,180)
        m("generator",dir*1576,2073,355,434,395,508,180)
        s.solid(dir*1309,2070,355,953,395,508)
        m("pallet",dir*2126,2060,113,279,280,31)
        m("crate",dir*2110,2060,209,156,168,166)
        m("crate",dir*2182,1900,178,106,107,109)
    end
    for i=-1,1 do
        local x=i*486
        m("foot",x,2010,205,435,454,215)
        m("tank",x,2010,403,388,390,230)
        m("lid",x,2010,558,390,390,101)
        m("winch",x,1786,420,153,62,93,180)
        s.solid(x,2010,355,405,433,510)
    end
    for _,side in ipairs(sides) do
        local y=side*1800
        m("wall",0,y,968,2085,58,270)
        m("girder",0,y-side*18,1105,2170,92,45)
        m("yellow",0,y-side*25,840,2160,78,30)
        s.label(0,y-side*44,958,-90*side,100,side==-1 and "01   /   SERVICE HALL" or "02   /   PUMP HOUSE")
        s.signs[#s.signs+1]=s.label(0,y-side*44,868,-90*side,61,"APPROACH")
    end
end

local function overhead(s)
    local m = s.mesh
    for i=-2,2 do
        local x=i*1028
        m("girder",x,0,2858,4500,114,132,90)
        for k=-2,2 do
            m("rib",x,k*830,3040,835,373,172,90)
        end
    end
    for _,side in ipairs(sides) do
        m("girder",0,side*756,2709,5370,130,175)
        m("yellow",0,side*756,2658,5390,203,59)
        for i=-3,3 do
            m("light",i*737,side*754,2590,685,210,82)
            m("pipe",i*737,side*1290,2855,744,95,94)
        end
        for _,x in ipairs({-2480,2040}) do
            m("gearbox",x,side*1476,2310,526,210,287,side<0 and 0 or 180)
            m("pole",x,side*1476,2500,45,46,668)
            m("pole",x,side*1476,1902,9,9,631)
            m("crane",x,side*1476,1530,103,114,186,90)
        end
        for i=-1,1 do
            m("hose",i*1400,side*1740,2275,1260,177,310)
            m("loop",i*1400,side*1784,2218,1190,145,317)
        end
    end
end

local function lighting(s)
    local fixtures,lights = {},{}
    for _,id in ipairs({"lamp","strip","light"}) do
        local c=s.model(id)
        local mat=c:CreateDynamicMaterialInstance(1,c:GetMaterial(1),FName("None"))
        if mat:IsValid() then fixtures[#fixtures+1]=mat end
    end
    local function row(x,y,z,r,power)
        lights[#lights+1]={s.light(x,y,z,r,0),power}
    end
    for _,side in ipairs(sides) do
        for x=-2056,2056,1028 do
            row(x,side*1560,520,880,5500)
            row(x,side*1720,1460,962,6860)
        end
        for x=-1850,1850,1850 do
            row(x,side*744,2420,2350,31800)
            local wash=s.light(x,side*1015,2,888,2710)
            wash:SetLightColor({R=.05,G=.48,B=.66,A=1},false)
        end
    end
    local on
    function s.power(enabled)
        if on==enabled then return end
        on=enabled
        local color = on and {R=.70,G=.88,B=1,A=1} or {R=1,G=.042,B=.012,A=1}
        for _,mat in ipairs(fixtures) do
            mat:SetVectorParameterValue(FName("Color"),color)
            mat:SetVectorParameterValue(FName("BaseColor"),color)
            mat:SetScalarParameterValue(FName("emission"),on and 2800 or 3300)
        end
        for _,lamp in ipairs(lights) do
            lamp[1]:SetLightColor(color,false)
            lamp[1]:SetIntensity(lamp[2]*(on and 1 or .55))
        end
    end
    s.power(false)
end

function H.build(s)
    envelope(s)
    roof(s)
    for _,side in ipairs(sides) do
        quays(s,side)
        gallery(s,side)
    end
    equipment(s)
    overhead(s)
    lighting(s)
end
return H

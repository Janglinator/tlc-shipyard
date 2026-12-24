-- Pump-house gallery. The cross passage behind these rooms links the two
-- stairs even in a blackout. The intake duct gives a second way into storage.
local G = require("sy_geometry")
local floor, ceiling = 785, 1325
local vertical = G.rot(0,90)

local function rooms(s)
    local m = s.mesh
    -- Double-skinned bulkheads, specified by their end coordinates. Leave
    -- actual cuts through both skins and the collision for windows and ducts.
    local function wall(a,b,line,alongY,base,top)
        local lo,hi = base or floor,top or ceiling
        local z,h,w = (hi+lo)/2,hi-lo,b-a
        local x,y = (a+b)/2,line
        if alongY then x,y = y,x end
        local yaw = alongY and 90 or 0
        local dx,dy = alongY and -10 or 0,alongY and 0 or 10
        m("liner",x+dx,y+dy,z,w,22,h,yaw)
        m("wall",x-dx,y-dy,z,w,22,h,yaw+180)
        s.solid(x,y,z,alongY and 42 or w,alongY and w or 42,h)
    end
    for _,x in ipairs({-1850,1850}) do wall(3065,4060,x,true) end
    for i=-2,2 do
        local x = i*748
        m("ceiling",x,3563,1346,749,998,42,G.rot(0,0,180))
        m("deck",x,3563,1381,749,998,29)
        m("beam",x,3068,1305,750,55,70)
    end
    s.solid(0,3563,1360,3740,998,70)
    s.solid(0,3068,1305,3740,55,70)

    -- A view across the ship channel from the sample desk. A second,
    -- smaller aperture admits a little light to the inner workbench.
    wall(-1830,-1440,3085)
    wall(-780,-420,3085)
    wall(-40,1060,3085)
    wall(1060,1830,3085)
    for _,span in ipairs({{-1440,-780},{-420,-40}}) do
        local a,b = span[1],span[2]
        wall(a,b,3085,false,floor,928)
        wall(a,b,3085,false,1130)
        for _,z in ipairs({928,1130}) do
            m("girder",(a+b)/2,3085,z,b-a+28,62,28)
            s.solid((a+b)/2,3085,z,b-a+28,62,28)
        end
        for _,x in ipairs({a,(a+b)/2,b}) do
            m("beam",x,3085,1029,202,28,28,vertical)
            s.solid(x,3085,1029,28,28,202)
        end
    end
    wall(3105,4020,-560,true)

    -- Door headers each carry an inspection strip and two jambs. The two
    -- outside openings are permanent. The middle one is a powered shortcut.
    local edge = -1830
    for _,x in ipairs({-950,-190,1310}) do
        wall(edge,x-170,4040)
        wall(x-170,x+170,4040,false,1115)
        for _,u in ipairs({x-183,x+183}) do
            m("girder",u,4040,955,340,74,26,vertical)
            s.solid(u,4040,955,26,74,340)
        end
        m("girder",x,4040,1137,417,102,46)
        m("strip",x,4070,1114,221,37,12)
        s.solid(x,4040,1133,417,102,55)
        edge = x+170
    end
    wall(edge,1830,4040)
    s.gate(-190,4040,floor,340,330,0)
    for _,x in ipairs({-950,1310}) do
        s.light(x,4130,1065,655,2420,true)
    end
    -- An exposed manifold feeds both end rooms. Sleeves land on the
    -- bulkhead and conceal the joints at the back of the overhead run.
    m("pipe",0,4116,1230,3560,70,70)
    s.solid(0,4116,1230,3560,70,70)
    for _,x in ipairs({-1760,-560,560,1760}) do
        m("coupler",x,4116,1230,49,102,102)
        m("beam",x,4069,1230,111,63,104,90)
        s.solid(x,4092,1230,63,153,104)
    end
    for _,x in ipairs({-1210,-150,1430}) do
        m("beam",x,3560,1292,966,57,68,90)
        m("strip",x,3550,1247,376,72,23,90)
        s.solid(x,3560,1281,72,966,91)
        s.light(x,3550,1160,833,5050,x==1430)
    end
end

local function returnDuct(s)
    local m = s.mesh
    -- The air return folds back behind the east intake casing. A narrow
    -- branch behind the second elbow ends in a recessed maintenance shelf.
    local function skin(x,y,w,d,h)
        local axis = d>w and 90 or 0
        m("steel",x,y,floor+h/2,math.max(w,d),math.min(w,d),h,axis)
        s.solid(x,y,floor+h/2,w,d,h)
    end
    skin(1020,3720,42,640,540)
    skin(260,3370,42,540,540)
    skin(805,3400,472,42,270)
    skin(590,3565,42,330,270)
    m("deck",640,3562,1051,802,958,32)
    s.solid(640,3562,1051,802,958,32)
    -- Above the low ceiling the plenums terminate at two flanged vents.
    for _,x in ipairs({260,1020}) do
        local y = x==260 and 3830 or 3250
        m("steel",x,y,1196,383,42,260,90)
        m("vent",x,y,1194,70,267,173,x==260 and 180 or 0)
        s.solid(x,y,1196,70,383,260)
        m("girder",x,y,1035,381,73,30,90)
        s.solid(x,y,1035,73,381,30)
    end
    for _,point in ipairs({{869,3250},{422,3550},{433,3884}}) do
        local x,y = point[1],point[2]
        m("strip",x,y,1027,133,33,16)
        s.solid(x,y,1027,133,33,16)
        s.light(x,y,991,352,570):SetLightColor({R=.14,G=1,B=.63,A=1},false)
    end
    m("deck",949,3716,867,106,346,20)
    s.solid(949,3716,867,106,346,20)
    for _,y in ipairs({3570,3862}) do
        m("beam",956,y,821,91,31,75)
        s.solid(956,y,821,91,31,75)
    end
    s.find("LabRelay","circuitry",944,3800,877,90)
    s.find("LabCharge","battery",940,3720,877)
    s.find("LabSpare","battery",937,3680,877)
end

-- Supported worktops remain in place after nearby scrap is dismantled.
local function bench(s,x,y,width)
    s.mesh("deck",x,y,868,width,140,20)
    s.solid(x,y,868,width,140,20)
    for _,u in ipairs({x-width/2+31,x+width/2-31}) do
        s.mesh("steel",u,y,822,42,125,75)
        s.solid(u,y,822,42,125,75)
    end
end

local function assay(s)
    local m = s.mesh
    -- Twin sample columns feed a common overhead line between the two bulkheads.
    for _,y in ipairs({3280,3580}) do
        m("foot",-1690,y,843,222,222,116)
        m("tank",-1690,y,995,210,210,194)
        m("lid",-1690,y,1121,213,213,62)
        m("pipe",-1690,y,1185,92,52,52,vertical)
        s.solid(-1690,y,969,222,222,368)
        s.solid(-1690,y,1185,58,58,92)
    end
    m("pipe",-1690,3562,1220,956,63,63,90)
    s.solid(-1690,3562,1220,63,956,63)
    for _,y in ipairs({3130,3995}) do
        m("coupler",-1690,y,1220,48,92,92,90)
        s.solid(-1690,y,1220,92,48,92)
    end
    bench(s,-1080,3194,578)
    s.find("LabScreen","computer",-1150,3190,878)
    s.find("LabScope","monitor",-1000,3190,878,9)
    s.find("LabLead","circuitry",-875,3208,878,-18)
    s.find("LabPad","chair",-1080,3355,floor,171)
    s.find("BridgeA","crate",-1500,3920,floor,-8)
    s.find("BridgeB","case",-1650,3910,floor)
    s.find("BridgeC","circuitry",-1290,3188,878,12)
    s.find("BridgeD","copper",-1290,3241,878)
    -- The inward-facing cabinet hides the sample bench even when the
    -- shutter opens. Walk around its right side to inspect the specimens.
    m("panel",-324,3560,926,435,98,282)
    m("power",-441,3650,922,154,90,270)
    m("box",-262,3624,978,102,47,134)
    s.solid(-324,3560,926,435,98,282)
    s.solid(-441,3650,922,154,90,270)
    s.solid(-262,3624,978,102,47,134)
    bench(s,-164,3194,616)
    s.find("LabResearch","computer",-369,3190,878)
    s.find("LabCulture","growth",-236,3194,878,10)
    s.find("LabSample","nutrient",-159,3210,878)
    s.find("LabNotes","book",-52,3191,878,14)
    s.find("LabDose","hormone",34,3201,878)
end

local function receiving(s)
    -- Recovered pipe in one corner, reusable parts on a two-tier rack.
    s.find("LabBundle","scrap",1745,3275,floor)
    s.find("LabTube","pipe",1663,3290,floor)
    s.find("LabTubeB","pipe",1584,3266,floor,-5)
    s.find("LabPallet","case",1710,3510,floor)
    for _,x in ipairs({1587,1796}) do
        s.mesh("girder",x,3944,901,232,111,19,vertical)
        s.solid(x,3944,901,19,111,232)
    end
    for _,z in ipairs({845,958}) do
        s.mesh("deck",1692,3944,z,212,119,15)
        s.solid(1692,3944,z,212,119,15)
    end
    s.find("LabCopper","copper",1648,3920,966)
    s.find("LabWire","copper",1721,3919,966,-7)
    s.find("LabSeal","plastic",1658,3915,853)
    s.find("LabPlate","iron",1730,3916,853)
end

return function(s)
    rooms(s)
    returnDuct(s)
    assay(s)
    receiving(s)
end

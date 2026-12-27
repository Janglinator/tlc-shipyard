-- Separate footprints between the last stair stringer and the east
-- portal. The wall-mounted air returns and lights belong to sy_shell.
local G = require("sy_geometry")

-- Double-faced partition. Coordinates along its length are signed,
-- just like the placement coordinates of the loose cargo.
local function wall(s,from,to,axis,bottom,top,alongY)
    local mid,len = (from+to)/2,to-from
    local x,y = alongY and axis or mid,alongY and mid or axis
    local z,h = (bottom+top)/2,top-bottom
    local dx,dy = alongY and -12 or 0,alongY and 0 or 12
    local yaw = alongY and 90 or 0
    s.mesh("wall",x+dx,y+dy,z,len,25,h,yaw)
    s.mesh("liner",x-dx,y-dy,z,len,25,h,yaw+180)
    s.solid(x,y,z,len,48,h,G.rot(yaw))
end

local function shell(s,v)
    local m = s.mesh
    local y = v*3550
    local face = -90*v
    -- Tie the inner end to the portal and return across the back.
    wall(s,3890,4670,v*4475,100,730)
    for _,d in ipairs({3075,4025}) do
        m("deck",4285,v*d,750,830,951,42)
        m("ceiling",4285,v*d,724,830,951,14,G.rot(0,0,180))
        s.solid(4285,v*d,744,830,950,54)
    end
    m("girder",3900,y,735,1900,60,90,90)
    s.solid(3900,y,735,60,1900,90)
    for _,d in ipairs({2630,3580,4470}) do
        m("girder",3900,v*d,400,600,64,60,G.rot(0,90))
        s.solid(3900,v*d,400,60,64,600)
    end

    -- A recessed louvre, gussets and a light over the picking window.
    wall(s,3890,4660,v*2630,464,730)
    m("girder",4285,v*2630,478,830,106,63)
    m("beam",4285,v*2630,718,830,126,74)
    m("strip",4120,v*2612,438,305,65,21)
    s.solid(4285,v*2630,478,830,106,63)
    s.solid(4285,v*2630,718,830,126,74)
    s.solid(4120,v*2612,438,305,65,21)
    for _,x in ipairs({3995,4570}) do
        m("brace",x,v*2605,596,185,38,185)
    end
    m("vent",4285,v*2606,596,48,335,155,face)
    s.solid(4285,v*2600,596,760,36,185)
    s.light(4130,v*2540,370,512,1950,v<0)
end

-- A rack fixed to the partition, with two usable solid shelves.
local function rack(s,x,y,yaw)
    local alongY = yaw==90
    for _,i in ipairs({-1,1}) do
        local u = x+(alongY and 0 or i*139)
        local v = y+(alongY and i*139 or 0)
        s.mesh("steel",u,v,216,21,103,232,yaw)
        s.solid(u,v,216,21,103,232,G.rot(yaw))
    end
    for _,z in ipairs({178,265}) do
        s.mesh("deck",x,y,z-7,278,102,14,yaw)
        s.solid(x,y,z-7,278,102,14,G.rot(yaw))
    end
end

local function reclaim(s)
    local m = s.mesh
    wall(s,-4475,-2630,3900,100,730,true)
    -- Half-height cargo stop makes the stack visible from the water.
    wall(s,4370,4660,-2630,100,195)
    m("yellow",4515,-2630,197,291,61,13)
    s.solid(4515,-2630,197,291,61,13)
    rack(s,3990,-2950,90)
    s.find("FreightA","case",4490,-2880,100)
    s.find("FreightB","crate",4368,-2905,100,7)
    s.find("FreightC","crate",4480,-3000,100,-6)
    s.find("CargoPallet","crate",4594,-3000,100,2)
    s.find("Offcut","iron",3990,-2885,178,16)
    s.find("CargoStrap","iron",3994,-2980,178,-8)
    s.find("CargoMeter","circuitry",3994,-2945,265,-6)
    s.find("CargoLead","copper",3990,-3035,265)
    -- Keep the crate with the pallet, clear of the air chase. Complete
    -- the iron and copper rows at opposite ends of the two shelves.
    s.find("ReceivingCarton","crate",4300,-3025,100)
    s.find("ReceivingBlank","iron",3990,-3050,178)
    s.find("ReceivingWire","copper",3990,-2855,265)

    -- The stockroom's powered shutter is visible from the entrance.
    -- Its unpowered bypass runs inside the air chase on the left.
    wall(s,4180,4310,-3600,100,730)
    wall(s,4310,4660,-3600,459,730)
    s.gate(4485,-3600,100,350,359,0)
    wall(s,-3725,-3290,4180,100,730,true)
    wall(s,-4000,-3725,4180,351,730,true)
    wall(s,3900,4180,-4000,100,730)
    wall(s,3900,4180,-3290,351,730)
    m("steel",4040,-3300,497,228,62,211)
    m("vent",4040,-3260,497,62,196,185,90)
    s.solid(4040,-3285,497,228,114,211)
    m("strip",4040,-3275,355,166,36,23)
    s.solid(4040,-3275,355,166,36,23)
    -- Confine the duct pilots to the receiving side of the stair wall.
    local pilot = s.light(4040,-3230,320,140,296)
    pilot:SetLightColor({R=.08,G=1,B=.45,A=1},false)
    m("ceiling",4040,-3645,362,282,710,23,G.rot(0,0,180))
    s.solid(4040,-3645,362,282,710,23)
    for _,v in ipairs({-3360,-3650,-3930}) do
        m("beam",4040,v,342,272,21,20)
        s.solid(4040,v,342,272,21,20)
        for _,u in ipairs({3930,4150}) do
            if u==3930 or v>=-3650 then
                m("beam",u,v,217,235,22,17,G.rot(0,90))
                s.solid(u,v,217,17,22,235)
            end
        end
    end
    m("lamp",3933,-3860,232,35,42,77)
    s.solid(3933,-3860,232,35,42,77)
    local glow = s.light(4045,-3780,174,135,940)
    glow:SetLightColor({R=.08,G=1,B=.45,A=1},false)
    rack(s,4100,-4380,0)
    s.find("ReclaimA","scrap",4520,-4230,100)
    s.find("ReclaimB","pipe",4430,-4270,100)
    s.find("ReclaimC","pipe",4360,-4290,100,-5)
    s.find("ReclaimD","copper",4040,-4380,178,27)
    s.find("CargoSleeve","scrap",4615,-4260,100)
    s.find("CargoCoil","copper",4120,-4380,178)
    s.find("CargoReserve","battery",4035,-4375,265)
    s.find("CargoLog","book",4135,-4380,265,-9)
    s.find("ReclaimWinding","copper",4190,-4380,178)
end

local function dispatch(s)
    local m = s.mesh
    -- Open service counter overlooking the quay. The two screens and
    -- chair belong to the breakable desk immediately behind it.
    wall(s,4180,4660,2630,100,205)
    m("deck",4420,2630,210,487,98,18)
    s.solid(4420,2630,210,487,98,18)
    m("yellow",4180,2630,279,34,69,361)
    s.solid(4180,2630,279,34,69,361)
    wall(s,2630,3700,3900,100,730,true)
    wall(s,4060,4475,3900,100,730,true)
    wall(s,3700,4060,3900,450,730,true)
    wall(s,3900,4110,3560,100,730)
    wall(s,4420,4660,3560,100,730)
    wall(s,4110,4420,3560,450,730)
    m("girder",4265,3560,462,418,77,47)
    s.solid(4265,3560,462,418,77,47)
    for _,x in ipairs({4100,4430}) do
        m("yellow",x,3560,270,26,63,340)
        s.solid(x,3560,270,26,63,340)
    end
    m("panel",4460,3540,576,346,49,162,180)
    m("box",4470,3505,570,72,37,95,180)
    s.solid(4460,3521,576,346,70,162)
    s.find("OfficeA","desk",4380,2850,100)
    s.find("OfficeB","chair",4300,3020,100,166)
    s.find("OfficeC","monitor",4326,2850,193,-7)
    s.find("OfficeD","computer",4436,2850,193,6)
    s.find("CargoTill","battery",4400,2630,219)
    s.find("CargoInvoice","circuitry",4515,2630,219)
    s.find("DispatchBoard","circuitry",4290,2630,219,9)
    rack(s,4115,4380,0)
    s.find("IntakeA","case",4530,4340,100)
    s.find("IntakeB","scrap",4405,4290,100)
    s.find("IntakeC","crate",4548,4200,100,-9)
    s.find("IntakeD","plastic",4040,4380,178,14)
    s.find("CargoMould","plastic",4140,4380,178,-6)
    s.find("CargoRelay","circuitry",4180,4380,265)
    s.find("CargoFloat","battery",4080,4380,265)
    s.find("IntakeRelay","circuitry",4020,4380,265)
    s.find("CargoSpare","crate",4590,4080,100,5)
    s.find("CargoCoupler","pipe",4300,4330,100)
end

return function(s)
    shell(s,-1)
    shell(s,1)
    reclaim(s)
    dispatch(s)
end

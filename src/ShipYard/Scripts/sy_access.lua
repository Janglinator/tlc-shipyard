-- The sealed front and east doors overlook the switch room. The first
-- approach comes through the warm-lit landing behind the west generators.
local G = require("sy_geometry")

return function(s)
    local m=s.mesh
    s.gate(-1015,-3020,100,470,380,0)
    s.gate(1900,-3680,100,480,380,90)
    local function wall(x,y,w,d,base,top)
        local a = d>w and 90 or 0
        local z,h = (base+top)/2,top-base
        m("steel",x,y,z,math.max(w,d),math.min(w,d),h,a)
        if base==100 then
            -- A continuous kick rail under the stairs, returned around
            -- each baffle. Stagger the flanges where two runs intersect.
            m("girder",x,y,base+(a==0 and 6 or 5),math.max(w,d),math.min(w,d)+4,30,a)
        end
        s.solid(x,y,z,w,d,h)
    end
    -- Baffles force two changes of direction. Even after the breaker
    -- closes this remains a usable route from either side of the room.
    wall(-2740,-3500,1650,54,100,699)
    wall(-3550,-3745,60,510,100,699)
    wall(-3550,-4535,60,330,100,699)
    wall(-3550,-4185,60,370,364,699)
    wall(-2780,-4100,60,1200,365,698)
    wall(-2950,-4260,50,884,100,372)
    wall(-2480,-3790,50,590,100,370)
    m("ceiling",-2740,-4100,376,1640,1200,30,G.rot(0,0,180))
    s.solid(-2740,-4100,376,1640,1200,30)
    -- Repeated ribs, a torn louvre and low work lights identify the duct.
    for _,u in ipairs({-3550,-3330,-3140,-2690,-2180}) do
        m("beam",u,-4100,352,1200,23,23,90)
        s.solid(u,-4100,352,23,1200,23)
    end
    m("vent",-3590,-4185,520,92,360,248,180)
    s.solid(-3590,-4185,520,92,360,248)
    for _,sign in ipairs({-1,1}) do
        local y=-4185+sign*191
        m("girder",-3588,y,238,278,66,52,G.rot(90,90))
        s.solid(-3588,y,238,66,52,278)
        for j=0,2 do
            m("beam",-3598,y-sign*31,296+j*26,107,30,17,G.rot(90,0,24))
        end
        s.solid(-3598,y-sign*31,324,33,107,75)
    end
    for _,p in ipairs({{-3642,-3942},{-2995,-3900},{-2500,-4040},{-2110,-3537}}) do
        local x,y=p[1],p[2]
        m("beam",x+29,y,157,85,43,25)
        s.solid(x+29,y,157,85,43,25)
        m("lamp",x,y,157,31,49,23,x==-2110 and -90 or 180)
        -- These lamps have no dynamic shadows. Keep the green light inside
        -- the duct instead of painting a bright slot under the partition.
        local exit=x==-2110
        local a=s.light(x-47,exit and -3690 or y-26,184,exit and 155 or 330,1030)
        a:SetSpecularScale(0)
        a:SetLightColor({R=.03,G=1,B=.36,A=1},false)
    end
    -- The light at the foot of the stair leads around the drive housings.
    for _,x in ipairs({-3790,-4090}) do
        m("beam",x,-2730,378,24,174,35)
        m("lamp",x,-2653,376,24,47,65,90)
        s.solid(x,-2711,377,51,145,66)
        s.light(x,-2545,311,556,1160):SetLightColor({R=.05,G=1,B=.46,A=1},false)
    end
    -- Store a spare parts bin in the dead end off the first turn.
    s.find("DuctCase","crate",-3220,-4590,100,4)
    s.find("DuctTin","crate",-3350,-4590,100,-6)
    -- Compact maintenance bench inside the switch room.
    for _,x in ipairs({-1760,-1440}) do
        m("beam",x,-3195,141,154,34,82,90)
        s.solid(x,-3195,141,34,154,82)
    end
    m("deck",-1600,-3195,185,372,162,16)
    s.solid(-1600,-3195,185,372,162,16)
    s.find("ElectricA","computer",-1670,-3180,193,176)
    s.find("ElectricB","circuitry",-1554,-3220,193,-12)
    s.find("ElectricC","battery",-1480,-3165,193)
end

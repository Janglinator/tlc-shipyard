-- Air handling plant between the two starter arrays. The inspection deck
-- bridges both rooms. Below it the supply and return plenums overlap, leaving
-- a walkable dogleg between the open workshop and the shuttered stores.
local G=require("sy_geometry")
local sides={-1,1}
local rise,run=480,880
local slope=math.sqrt(run*run+rise*rise)
local angle=math.deg(math.atan(rise/run))

local function stairs(s,x,side,h)
    local y,z=side*(1780+run/2),h+rise/2
    local r=G.rot(-side*90,angle)
    -- Continuous ramp flush with the last tread and the upper deck.
    s.solid(x,y-side*20*rise/slope,z-20*run/slope,slope+8,400,40,r)
    for i=1,22 do
        local yy=y-side*(i-11.5)*40
        local zz=z+(i-11.5)*rise/22
        s.mesh("step",x,yy,zz-10,400,47,20,side<0 and 180 or 0)
        if i==1 or i==22 then s.mesh("yellow",x,yy+side*17,zz-6,390,14,16) end
    end
    for _,v in ipairs(sides) do
        local u=x+v*196
        s.mesh("girder",u,y,z-32,slope+35,42,62,r)
        for i=-2,2 do
            s.mesh("pole",u,y-side*i*run/4,z+i*rise/4+49,11,11,145)
        end
        for _,d in ipairs({54,117}) do
            s.mesh("pole",u,y,z+d,11,11,slope+8,G.rot(-side*90,angle-90))
        end
        s.solid(u,y,z+36,slope+14,38,160,r)
    end
end

return function(s,h)
    local m=s.mesh
    -- Measurements are relative to the main roof.
    local function part(id,x,y,z,w,d,t,yaw)
        m(id,x,y,h+z,w,d,t,yaw)
        s.solid(x,y,h+z,w,d,t,type(yaw)=="table" and yaw or G.rot(yaw))
    end
    local function find(key,stock,x,y,z,yaw)
        s.find("Roof"..key,stock,x,y,h+z,yaw)
    end
    local function wall(x,y,w,yaw,base)
        local height=420-(base or 0)
        local z=h+420-height/2
        local dx,dy=-math.sin(math.rad(yaw))*15,math.cos(math.rad(yaw))*15
        m("wall",x+dx,y+dy,z,w,30,height,yaw)
        m("liner",x-dx,y-dy,z,w,30,height,yaw+180)
        s.solid(x,y,z,w,60,height,G.rot(yaw))
    end
    -- Two entries on the east face. Only the stores have a powered shutter.
    for _,v in ipairs(sides) do
        wall(-3690,v*1750,1740,v==1 and 0 or 180)
        wall(-4530,v*875,1750,90)
        local door=v==1 and 1020 or -945
        wall(-2850,door,400,-90,325)
        for _,edge in ipairs(sides) do
            part("yellow",-2850,door+edge*218,167,92,36,334)
        end
        part("girder",-2840,door,349,495,111,52,90)
        part("strip",-2794,door,317,315,58,15,90)
        s.light(-2710,door,h+274,550,1520,v>0)
        for _,x in ipairs({-4530,-2850}) do
            part("girder",x,v*1750,218,436,84,84,G.rot(0,90))
        end
    end
    wall(-2850,-1447.5,605,-90)
    wall(-2850,37.5,1565,-90)
    wall(-2850,1485,530,-90)
    s.gate(-2850,1020,h,400,325,90)

    -- Outer frames carry the long side rails of the inspection deck.
    for _,v in ipairs(sides) do
        local x=-3690+v*850
        for _,y in ipairs({-880,880}) do
            part("girder",x,y,445,1810,115,70,90)
        end
        part("rail",x,0,545,22,440,130)
        for _,y in ipairs({-480,480,-1000,1000,-1520,1520}) do
            part("rail",x,y,545,22,520,130)
        end
        local stair=v==1 and -4140 or -3160
        for _,endX in ipairs({-4540,-2840}) do
            local stop=stair+(endX<stair and -200 or 200)
            local length=math.abs(stop-endX)
            local n=math.ceil(length/410)
            for i=1,n do
                part("rail",endX+(stop-endX)*(i-.5)/n,v*1770,545,22,length/n,130,90)
            end
        end
        stairs(s,stair,v,h)
        -- A fixed end cabinet supports the upper section of the flight.
        part("power",stair,v*1905,139,334,260,282,v==1 and 0 or 180)
        part("beam",stair,v*1820,354,340,92,157)
    end
    for i=0,3 do
        local y=-1335+i*890
        m("deck",-3690,y,h+455,1740,891,50)
        m("ceiling",-3690,y,h+425,1740,891,18,G.rot(0,0,180))
    end
    s.solid(-3690,0,h+448,1740,3560,64)
    -- Vented air intakes on the inspection deck leave both end turns open.
    for _,y in ipairs({-660,480}) do
        part("deck",-3950,y,506,675,584,55)
        part("gearbox",-3950,y,668,610,444,280)
        for _,v in ipairs(sides) do
            part("vent",-3950+v*299,y,677,81,367,201,v>0 and 0 or 180)
        end
        part("trim",-3950,y,817,681,492,66)
        part("yellow",-3950,y,786,640,479,23)
    end
    part("pipe",-3960,-90,656,728,124,124,90)
    for _,y in ipairs({-420,240}) do part("coupler",-3960,y,656,60,158,158,90) end

    -- A broken louvre with a low glow marks each mouth of the vent.
    -- 300 cm clear across both turns and 245 cm under the lintels.
    part("steel",-3980,-165,140,1040,330,280)
    part("steel",-3000,5,140,320,670,280)
    part("steel",-4360,335,140,280,670,280)
    part("steel",-3370,505,140,1100,330,280)
    part("ceiling",-3690,170,331,1620,1000,172,G.rot(0,0,180))
    for _,v in ipairs(sides) do
        local x=v<0 and -3310 or -4070
        local y=170+v*500
        for _,edge in ipairs(sides) do part("girder",x+edge*168,y,161,322,47,35,G.rot(0,90)) end
        for i=0,2 do part("beam",x,y,260+37*i,320,46,21,G.rot(0,0,v*18)) end
        local light=s.light(x,y+v*38,h+95,425,855)
        light:SetLightColor({R=.05,G=1,B=.42,A=1},false)
        part("lamp",x+157,y+v*28,92,25,31,76,v*90)
        local cy=v<0 and -1000 or 1210
        part("beam",-3690,cy,391,1650,75,60)
        part("strip",-3690,cy,351,546,72,21)
        s.light(-3690,cy,h+290,985,5380,v>0)
    end
    part("strip",-3690,170,237,288,48,16)
    s.light(-3690,170,h+171,510,1440,true)
    part("vent",-3930,-355,206,67,618,279,-90)
    part("vent",-3480,694,206,67,554,279,90)
    part("vent",-2809,158,217,76,663,292,0)
    part("vent",-4572,158,217,76,663,292,180)

    -- Each loose item has its own support, independent of other salvage.
    for _,v in ipairs(sides) do
        local y=v*1590
        part("deck",-3690,y,83,605,180,20)
        for _,x in ipairs({-3945,-3435}) do part("steel",x,y,37,63,142,74) end
    end
    find("Monitor","monitor",-3830,-1590,93,8)
    find("Terminal","computer",-3560,-1590,93,0)
    find("Chips","circuitry",-3665,-1545,93,4)
    find("Seat","chair",-3790,-1375,0,168)
    find("Log","book",-3530,1560,93,172)
    find("Cell","battery",-3610,1580,93)
    find("Food","growth",-3890,1570,93)
    find("Mix","nutrient",-3830,1545,93)
    for _,y in ipairs({-1200,-720}) do part("girder",-4410,y,119,238,39,140,G.rot(90,90)) end
    for _,z in ipairs({70,163}) do part("deck",-4410,-960,z-7,142,485,14) end
    find("Wire","copper",-4380,-1080,70)
    find("Plate","iron",-4380,-980,70)
    find("Spool","plastic",-4380,-860,163)
    find("Relay","circuitry",-4380,-1000,163,10)
    find("Stack","scrap",-4410,-505,0)
    find("Drum","pipe",-4330,-520,0)
    find("Box","case",-4380,1510,0)
    find("Spare","crate",-4200,1540,0,-5)
    find("Kit","crate",-4380,1370,0,6)
    find("SkyCrate","crate",-4200,-1200,rise,8)
    find("SkyCase","case",-4060,-1210,rise)
    find("SkyMetal","scrap",-4120,-211,rise)
    find("SkyTube","pipe",-4210,-241,rise)
end

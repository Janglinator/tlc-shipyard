-- Upper service gallery. The west office looks out over the quay.
-- The recovery suite and scrap plant share an external service corridor.
local G = require("sy_geometry")
local floor,top=785,1375
local function wall(s,a,b,c,rotate,lo,hi)
    lo,hi=lo or floor,hi or top
    local x,y,w,h=(a+b)/2,c,b-a,hi-lo
    local yaw=0
    if rotate then x,y,yaw=y,x,90 end
    local dx,dy=rotate and -12 or 0,rotate and 0 or 12
    s.mesh("wall",x+dx,y+dy,(lo+hi)/2,w,25,h,yaw)
    s.mesh("liner",x-dx,y-dy,(lo+hi)/2,w,25,h,yaw+180)
    s.solid(x,y,(lo+hi)/2,w,48,h,G.rot(yaw))
end

local function shell(s)
    local m=s.mesh
    for _,x in ipairs({-1860,-870,40,1860}) do
        wall(s,-4050,-3100,x,true)
        m("girder",x,-3105,1080,590,90,84,G.rot(0,90))
        s.solid(x,-3105,1080,84,90,590)
    end
    -- Window cuts through both faces. Equipment mounts on the solid middle bay.
    for _,span in ipairs({{-1860,-870},{40,1860}}) do
        local a,b=span[1],span[2]
        wall(s,a,b,-3115,false,floor,908)
        wall(s,a,b,-3115,false,1145,top)
        for _,z in ipairs({915,1138}) do
            m("girder",(a+b)/2,-3115,z,b-a,85,25)
            s.solid((a+b)/2,-3115,z,b-a,85,25)
        end
        for i=1,math.floor((b-a)/440) do
            local x=a+(b-a)*i/(math.floor((b-a)/440)+1)
            m("beam",x,-3115,1025,240,55,24,G.rot(0,90))
            s.solid(x,-3115,1025,24,55,240)
        end
    end
    wall(s,-870,40,-3115)
    local x=-1860
    for _,opening in ipairs({{-1400,320},{-435,390},{655,490}}) do
        local u,w=opening[1],opening[2]
        wall(s,x,u-w/2,-4025)
        wall(s,u-w/2,u+w/2,-4025,false,1150,top)
        m("girder",u,-4025,1160,w+76,88,47)
        s.solid(u,-4025,1160,w+76,88,47)
        for _,sign in ipairs({-1,1}) do
            m("yellow",u+sign*(w/2+9),-4025,962,24,66,354)
            s.solid(u+sign*(w/2+9),-4025,962,24,66,354)
        end
        s.light(u,-4170,1090,640,2610,u>0)
        x=u+w/2
    end
    wall(s,x,1860,-4025)
    local lo,hi = G.at(-870,-4075,floor),G.at(40,-3115,top)
    s.gate(-435,-4025,floor,390,365,0,function(p)
        return p.Z>lo.Z and p.Z<hi.Z and p.X>lo.X and p.X<hi.X and p.Y>lo.Y and p.Y<hi.Y
    end)
    for i=-2,2 do
        local u=i*753
        m("ceiling",u,-3570,1364,754,994,24,G.rot(0,0,180))
        m("deck",u,-3570,1393,754,994,37)
        m("girder",u,-3570,1321,965,98,78,90)
        m("strip",u,-3570,1274,420,82,21,90)
        s.solid(u,-3570,1299,98,965,106)
        s.light(u,-3610,1188,834,3900,i==2)
    end
    s.solid(0,-3570,1382,3765,994,60)
end

local function clinic(s)
    local m=s.mesh
    -- The tall green unit stands on the deck. The backup drive is
    -- wall-mounted and its native collision begins above the floor.
    s.find("MedRepair","heal",-334,-3176,floor,180)
    s.find("MedBackup","checkpoint",-599,-3140,floor,180)
    for _,x in ipairs({-599,-334}) do
        m("grate",x,-3360,786,212,240,6)
        m("steel",x,-3128,936,198,29,302)
    end
    -- White light leaks through the shutter slot before startup.
    m("strip",-475,-3151,1120,564,33,55)
    s.solid(-475,-3151,1120,564,33,55)
    s.light(-475,-3380,1054,604,4350):SetLightColor({R=.26,G=.69,B=1,A=1},false)
    m("deck",-64,-3520,878,310,105,17,90)
    s.solid(-64,-3520,878,105,310,17)
    for _,v in ipairs({-3645,-3395}) do
        m("steel",-60,v,828,90,49,86)
        s.solid(-60,v,828,90,49,86)
    end
    s.find("MedBook","book",-71,-3610,887,90)
    s.find("MedSupply","nutrient",-65,-3500,887)
    s.find("MedCell","battery",-65,-3450,887)
end

local function office(s)
    -- Shift desk and low locker. Leave the door and chair pull-out clear.
    s.find("GalleryA","desk",-1400,-3295,floor)
    s.find("GalleryB","chair",-1415,-3470,floor,-13)
    s.find("GalleryC","monitor",-1455,-3295,878,185)
    s.find("OfficeRadio","computer",-1344,-3295,878,184)
    for _,u in ipairs({-1760,-963}) do
        s.mesh("panel",u,-3560,930,413,134,289,u< -1400 and -90 or 90)
        s.solid(u,-3560,930,134,413,289)
        s.mesh("deck",u,-3560,1080,425,154,13,90)
        s.solid(u,-3560,1080,154,425,13)
    end
    s.find("GalleryD","plastic",-1760,-3490,1087,-18)
    s.find("OfficeChip","circuitry",-1750,-3570,1087,36)
    s.find("OfficePlans","book",-962,-3620,1087,87)
    s.find("OfficePack","battery",-962,-3540,1087)
    s.find("OfficeCase","crate",-1090,-3240,floor,8)
end

local function salvage(s)
    -- An independent native circuit. Run a normal cable from the battery
    -- to the recycler. Neither is part of the ship's starter lead.
    s.find("Recycling","recycler",794,-3310,floor,180)
    -- Keep clear of the former gallery desk on older saves.
    s.find("PlantBank","bank",1300,-3800,floor,90)
    s.find("PlantIron","scrap",1740,-3340,floor)
    s.find("PlantTube","pipe",1650,-3360,floor,4)
    s.find("PlantTube2","pipe",1566,-3350,floor)
    s.find("PlantBins","case",1730,-3850,floor)
    s.find("PlantBins2","crate",1590,-3845,floor,5)
    s.find("PlantBins3","crate",1720,-3730,floor)
    s.mesh("reel",1770,-3640,1054,176,161,144,90)
    s.solid(1770,-3640,1054,161,176,144)
    s.mesh("girder",1770,-3640,1211,163,61,61,G.rot(0,90))
    s.solid(1770,-3640,1211,61,61,163)
    s.mesh("beam",1770,-3640,1316,145,76,56)
    s.solid(1770,-3640,1316,145,76,56)
end

return function(s)
    shell(s)
    clinic(s)
    office(s)
    salvage(s)
end

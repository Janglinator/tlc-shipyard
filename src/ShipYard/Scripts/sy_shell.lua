-- Dimensions in cm. Hatches in the roof and quay faces align with sy_stairs.
local G=require("sy_geometry")
local sides={-1,1}
local S={}

-- Dock 37 has a deep closed concrete underbody, with its bottom about
-- 39 m below the water. Tie the two wings together below the keel.
local function foundation(s)
    local m=s.mesh
    -- The side caissons enclose the volume down to the common bottom.
    s.solid(0,0,-3510,9600,9600,780)
    for i=-6,5 do
        local x=i*800+400
        for j=-6,5 do m("underside",x,j*800+400,-3875,801,801,50) end
        for j=-2,2 do m("concrete",x,j*800,-3170,801,801,100) end
        for _,v in ipairs(sides) do
            for k=1,4 do
                m("plinth",x,v*2040,70-(k-.5)*800,801,82,801,v<0 and 0 or 180)
            end
            m("girder",x,v*2040,-3090,801,100,130)
        end
    end
    for _,v in ipairs(sides) do
        s.solid(0,v*3400,-1510,9600,2800,3220)
        -- Stay 2 cm inside the concrete. Leave the channel, both ends
        -- and the submerged sections of the four ramps in open water.
        s.dry(0,v*3400,0,9596,2796,1600)
        for j=-2,2 do m("plinth",v*4762,j*800,-3510,801,78,781,v*90) end
        -- Continuous end caps beneath the boarding ramps. The gap below
        -- the lane stays open all the way down to the submerged sill.
        for _,dir in ipairs(sides) do
            for i=0,3 do
                local y=v*(2350+i*700)
                for j=0,4 do
                    m("plinth",dir*4762,y,70-3970*(j+.5)/5,701,78,795,dir*90)
                end
            end
        end
        for i=-4,4 do
            m("girder",i*1000,v*2045,-1520,3120,87,86,G.rot(0,90))
        end
    end
end

local function apron(s,v)
    local m=s.mesh
    for i=-6,5 do
        local x=400+i*800
        for j=0,3 do m("deck",x,v*(2350+j*700),77,801,701,46,v<0 and 0 or 180) end
        m("girder",x,v*2050,52,801,100,87)
        m("yellow",x,v*2050,99,801,92,7)
        m("beam",x,v*2120,99,800,30,7)
        -- Fenders are recessed into the face, clear of the channel.
        m("tire",x,v*2046,-36,176,90,176,v<0 and 0 or 180)
        m("cleat",x+180,v*2200,104,110,48,10,v<0 and 0 or 180)
    end
    for _,dir in ipairs(sides) do
        local rot=G.rot(0,-dir*math.deg(math.atan(.35)))
        local x,y=dir*5200,v*2220
        s.solid(x,y,-57,854,398,32,rot)
        for i=-1,1 do
            m("grate",x+dir*i*266.67,y,-50-i*93.33,286,398,20,rot)
            for _,edge in ipairs(sides) do
                m("yellow",x+dir*i*266.67,y+edge*186,-50-i*93.33,286,24,29,rot)
            end
        end
        m("beam",x,y,-87,862,82,59,rot)
        s.light(dir*4910,y,168,650,2080,true)
    end
end

local function sideshell(s,v)
    local m=s.mesh
    local yaw=v>0 and 0 or 180
    s.solid(0,v*4750,1775,9600,100,3350)
    for i=-6,5 do
        local x=400+i*800
        for j=0,3 do
            m("wall",x,v*4775,100+(j+.5)*850,801,51,851,yaw)
            m("liner",x,v*4725,100+(j+.5)*850,801,51,851,yaw+180)
        end
        for j=0,4 do m("plinth",x,v*4764,100-(j+.5)*800,801,75,801,yaw) end
        m("girder",x,v*4820,3420,808,87,140)
        m("girder",x,v*4820,-3790,808,87,140)
    end
    for i=-2,2 do
        local x=i*2080
        -- End each rib at the bottom frame and bury the caps in the cornice.
        for k=0,7 do m("pier",x,v*4970,-3900+(k+.5)*820,780,400,822,yaw) end
        m("cap",x,v*4970,3080,785,400,865,yaw)
        for k=0,3 do m("yellow",x,v*5140,-80+k*759,503,158,761,yaw) end
        for k=-1,1 do m("girder",x,v*5218,1290+k*136,566,58,88,G.rot(0,31)) end
        m("lamp",x,v*5220,2238,35,78,145,90*v)
        s.solid(x,v*4980,-620,780,400,6560)
        s.solid(x,v*5090,1110,510,275,3170)
        s.solid(x,v*4950,3055,780,350,795)
        for _,edge in ipairs(sides) do
            -- Exterior chases are captured by brackets at both ends.
            local xx=x+edge*488
            m("pipe",xx,v*4854,445,5480,95,94,G.rot(0,90))
            for k=-2,3 do
                m("coupler",xx,v*4854,440+k*904,50,135,135,G.rot(0,90))
                m("girder",xx,v*4812,440+k*904,173,143,85)
            end
            m("girder",xx,v*4828,-2295,158,175,152)
            m("girder",xx,v*4828,3185,158,175,152)
            s.solid(xx,v*4850,440,135,135,5590)
        end
    end
end

-- The inboard face of the east portal forms the receiving bays. Two
-- task lights per quay hang from a shared steel header over the freight.
local function receiving(s,v)
    local m=s.mesh
    local y=v*3580
    for _,u in ipairs({2640,3540,4530}) do
        m("girder",4720,v*u,417,634,76,96,G.rot(0,90))
        m("yellow",4677,v*u,180,22,85,160)
        s.solid(4714,v*u,417,99,85,634)
    end
    m("beam",4708,y,688,2030,121,92,90)
    s.solid(4708,y,688,121,2030,92)
    for _,u in ipairs({2940,4210}) do
        -- Recess the paired returns in the wall with a small electrical
        -- cabinet between them, clear of loose salvage on the floor.
        m("steel",4755,v*u,398,620,72,351,90)
        s.solid(4755,v*u,398,72,620,351)
        for _,offset in ipairs({-172,172}) do
            m("vent",4718,v*(u+offset),401,64,204,261,180)
            s.solid(4718,v*(u+offset),401,64,204,261)
        end
        m("box",4712,v*u,365,106,68,162,90)
        s.solid(4712,v*u,365,68,106,162)
        m("beam",4580,v*u,677,281,64,63)
        m("strip",4470,v*u,631,370,106,31,90)
        s.solid(4580,v*u,677,281,64,63)
        s.solid(4470,v*u,631,106,370,31)
        s.light(4440,v*u,526,780,5100)
    end
end

local function portal(s,dir)
    local m=s.mesh
    local yaw=dir==1 and 0 or 180
    for i=-6,5 do
        local y=400+i*800
        m("slope",dir*5140,y,3110,801,710,830,yaw-90)
        m("liner",dir*4770,y,3090,801,73,790,yaw-90)
        m("beam",dir*5120,y,2695,803,720,57,90)
    end
    s.solid(5145*dir,0,3093,740,9600,854)
    s.solid(5520*dir,0,2982,114,4510,638)
    for _,v in ipairs(sides) do
        -- Massive returns run down to the bottom slab. Their inner faces
        -- form the jambs framing the lit boarding ramps.
        local y=v*3650
        s.solid(5100*dir,y,-590,620,2300,6620)
        for i=-2,2 do
            for j=0,13 do
                m("frame",dir*5100,y+v*460*i,-3900+(j+.5)*472,621,462,473,yaw)
            end
        end
        for j=0,3 do
            m("liner",dir*4790,y,100+(j+.5)*650,2300,62,651,yaw+90)
        end
        for _,u in ipairs({2600,4620}) do
            m("girder",dir*5432,v*u,1100,3240,123,100,G.rot(yaw,90))
            s.solid(5432*dir,v*u,1100,115,123,3240)
        end
        m("yellow",dir*5432,v*2830,1028,169,380,3390)
        m("yellow",dir*5432,v*4300,1028,169,380,3390)
        for _,u in ipairs({2830,4300}) do s.solid(5432*dir,v*u,1028,169,380,3390) end
        m("steel",dir*5410,y,1370,1022,120,1780,yaw-90)
        m("yellow",dir*5475,y,1440,74,982,1520)
        s.solid(5460*dir,y,1370,128,1022,1780)
        for k=-1,1 do
            m("girder",dir*5510,y,1080+k*120,975,80,65,G.rot(yaw-90,24))
        end
        for k=-1,1 do
            m("vent",dir*5460,y+k*525,3010,105,491,296,yaw)
            m("girder",dir*5457,y+k*294,40,1420,150,164,G.rot(yaw,90))
            s.solid(dir*5457,y+k*294,40,164,150,1420)
        end
        -- Bolted corner beacons replace the former offshore guides.
        for _,h in ipairs({408,1930}) do
            m("lamp",dir*5495,v*2590,h,45,85,155,yaw)
            s.beacons[#s.beacons+1] = s.light(dir*5625,v*2590,h,990,5400,true)
        end
        m("yellow",dir*5110,v*2520,1245,653,102,2960)
        m("girder",dir*5110,v*2475,1200,3000,72,78,G.rot(90,90))
        s.solid(dir*5110,v*2490,1210,653,95,3000)
        m("beam",dir*4850,v*2473,276,165,67,149)
        m("lamp",dir*4822,v*2435,276,43,74,126,v<0 and 90 or -90)
    end
    m("girder",dir*5384,0,2740,5220,180,137,90)
    m("yellow",dir*5470,0,2720,5150,67,72,90)
    m("wall",dir*5460,0,3076,4410,123,377,yaw-90)
    s.part(dir*5520,0,3076,8,920,242,"dark",false)
    s.label(dir*5524.15,0,3018,yaw,154,"SHIPYARD")
    for _,z in ipairs({2888,3258}) do m("girder",dir*5510,0,z,4520,124,64,90) end
    for _,v in ipairs(sides) do
        m("strip",dir*5545,v*1450,3220,770,134,25,90)
        s.light(dir*5760,v*1450,3250,1750,11900)
    end
    m("girder",dir*5510,0,2770,3580,73,161,90)
end

function S.build(s)
    foundation(s)
    for _,v in ipairs(sides) do
        apron(s,v)
        sideshell(s,v)
        portal(s,v)
        receiving(s,v)
    end
end
return S

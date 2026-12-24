local G = require("sy_geometry")
local shell = require("sy_shell")
local stairs = require("sy_stairs")
local roof = require("sy_roof")
local pumps = require("sy_pumps")
local sides = {-1,1}
local access = require("sy_access")
local clinic = require("sy_clinic")
local laboratory = require("sy_pumplab")
local freight = require("sy_freight")
local H = {}

local function rail(s,x,y,len,alongX)
    local n=math.ceil(len/390)
    for i=1,n do
        local d=len*((i-.5)/n-.5)
        s.mesh("rail",x+(alongX and d or 0),y+(alongX and 0 or d),846,17,len/n,126,alongX and 90 or 0)
    end
    s.solid(x,y,846,alongX and len or 19,alongX and 19 or len,126)
end

local function gallery(s,v)
    local m=s.mesh
    -- The roofs of the two rooms are the central gallery floors. Short
    -- bridges connect them to the first landing of each eastern tower.
    m("grate",2050,v*4325,773,300,450,24)
    s.solid(2050,v*4325,765,300,450,40)
    for _,y in ipairs({4120,4520}) do m("beam",2050,v*y,742,360,47,47) end
    rail(s,2050,4110*v,300,true)
    rail(s,2050,4540*v,300,true)
    rail(s,1910,3560*v,1100,false)
    rail(s,1910,4610*v,160,false)
    rail(s,0,3030*v,3830,true)

    -- A second ground route at the west end. Walk up from the waterside,
    -- turn on the landing and come back along the enclosed service duct.
    local angle=math.deg(math.atan(685/1200))
    local rot=G.rot(180,angle)
    local len=math.sqrt(1200^2+685^2)
    local y=3160*v
    s.solid(-3000-21*685/len,y,442.5-21*1200/len,len+8,651,42,rot)
    for i=1,30 do
        m("step",-2380-i*40,y,90+(i-.5)*685/30,630,55,20,90)
    end
    for _,side in ipairs(sides) do
        local edge=y+side*308
        m("girder",-3000,edge,410,len+30,41,76,rot)
        for i=-4,4 do m("pole",-3000-150*i,edge,493+685*i/8,11,11,147) end
        for _,dz in ipairs({61,120})do m("pole",-3000,edge,442.5+dz,12,12,len+6,G.rot(180,angle-90)) end
        s.solid(-3000,edge,486,len,44,158,rot)
    end
    -- Continuous ledge behind the stair with a sheltered maintenance nook below.
    local function bridge(x,width,b,d)
        local cy=v*b
        m("grate",x,cy,768,width,d,34)
        s.solid(x,cy,742,width,d,86)
        for _,side in ipairs(sides) do
            local ry=cy+side*(d/2-35)
            m("girder",x,ry,728,width+8,76,66)
        end
    end
    bridge(-4160,1120,3625,2150)
    bridge(-2760,1680,4120,1160)
    for _,x in ipairs({-4670,-3638,-2290}) do
        for _,d in ipairs({x==-2290 and 4590 or 3610,2630}) do
            if x~=-2290 or d==4590 then
                m("girder",x,d*v,422,667,86,86,G.rot(0,90))
                s.solid(x,d*v,422,86,86,667)
            end
        end
    end
    rail(s,-4150,2570*v,1100,true)
    rail(s,-2760,3560*v,1680,true)
    rail(s,-3615,2690*v,235,false)
    rail(s,-1910,3275*v,550,false)
    for _,x in ipairs({-4120,-2780}) do
        m("girder",x,v*3890,713,1210,84,78,90)
        s.solid(x,v*3890,713,84,1210,78)
        s.solid(x,v*3900,662,540,90,32)
        m("strip",x,v*3900,662,540,90,32)
        s.light(x,v*3840,589,950,4700,true)
    end

    -- The amber task lamp picks out a service panel in the recess
    -- behind the pump drives. Accessible from the cross aisle.
    -- A person-sized opening in the drive bank leads under the landing.
    -- Give the portal an actual header and leave the outer pillar intact.
    local yaw=v>0 and 0 or 180
    m("liner",-3935,v*3060,405,620,74,610,yaw)
    s.solid(-3935,v*3060,405,620,74,610)
    m("liner",-4465,v*3060,548,440,74,324,yaw)
    s.solid(-4465,v*3060,548,440,74,324)
    for _,x in ipairs({-4090,-3790}) do
        m("generator",x,v*2880,330,290,338,399,yaw+180)
        s.solid(x,v*2880,330,290,338,399)
        m("girder",x,v*2900,116,291,325,34)
        s.solid(x,v*2900,116,291,325,34)
    end
    m("girder",-4438,v*3022,389,444,124,39)
    s.solid(-4438,v*3022,389,444,124,39)
    m("vent",-4450,v*3022,521,102,324,188,-90*v)
    s.solid(-4450,v*3022,521,102,324,188)
    m("strip",-4450,v*3015,362,215,68,19)
    local pilot=s.light(-4450,v*2900,288,520,1450,true)
    if v<0 then pilot:SetLightColor({R=.08,G=1,B=.34,A=1},false) end
    m("panel",-3940,v*3110,396,591,60,389,yaw)
    for _,x in ipairs({-4100,-3820}) do
        m("box",x,v*3150,386,112,46,213,yaw)
    end
    s.solid(-3940,v*3128,390,591,110,405)
    m("deck",-4030,v*3260,180,388,160,20)
    s.solid(-4030,v*3260,180,388,160,20)
    for _,x in ipairs({-4180,-3880}) do
        m("steel",x,v*3260,135,52,136,70)
        s.solid(x,v*3260,135,52,136,70)
    end
    if v<0 then
        s.find("InfirmaryA","book",-4160,-3270,190,168)
        s.find("InfirmaryB","hormone",-4060,-3295,190)
        s.find("InfirmaryC","battery",-3950,-3250,190)
    else
        s.find("StoresA","growth",-3950,3260,190,155)
        s.find("StoresB","nutrient",-4060,3290,190)
    end
    m("beam",-4140,v*3094,627,162,84,139)
    m("lamp",-4140,v*3140,625,47,83,110,v*90)
    s.light(-4140,v*3360,470,657,3040,true)
end

local function rig(s,v)
    local m=s.mesh
    local yaw=-v*90
    -- Pipes pass through both end walls. Clamps bridge to the wall
    -- brackets. No cut elbows or loose vertical extensions.
    for _,z in ipairs({1680,1900}) do
        for i=-6,5 do
            local x=400+i*800
            m("pipe",x,4490*v,z,803,115,114)
            m("coupler",x,v*4490,z,56,143,147)
            m("girder",x,v*4610,z,235,87,115,90)
        end
        s.solid(0,4515*v,z,9600,190,154)
    end
    for _,x in ipairs({-4530,-3400,-2080,-1030,0,1030,2080,4010,4545}) do
        -- Keep the tower and the landing turn clear.
        for _,offset in ipairs({-152,152}) do
            m("girder",x+offset,v*4610,2105,2690,90,95,G.rot(0,90))
            m("beam",x+offset,v*4640,782,142,184,106)
            s.solid(x+offset,v*4610,2105,95,90,2690)
        end
        for k=1,6 do m("brace",x,4610*v,785+440*(k-.5),316,55,458) end
        m("beam",x,v*4540,2170,412,160,86)
        s.solid(x,v*4540,2170,412,160,86)
        m("lamp",x,v*4450,2170,41,58,101,yaw)
    end
    -- Single unbroken travelling crane rail. Rigid hangers carry the hoists.
    m("girder",0,2330*v,2870,9570,140,178)
    s.solid(0,2330*v,2867,9570,172,186)
    m("yellow",0,2330*v,2806,9570,172,64)
    for _,x in ipairs({-3820,1740}) do
        m("gearbox",x,2330*v,2670,583,269,272,v<0 and 0 or 180)
        m("pole",x,2330*v,2160,23,23,912)
        m("crane",x,2330*v,1660,112,123,193,90)
        s.solid(x,2330*v,2670,583,269,272)
        s.solid(x,2330*v,2160,23,23,912)
        s.solid(x,2330*v,1660,123,112,193)
    end
end

local function overhead(s)
    local m=s.mesh
    for _,x in ipairs({-4520,-3390,-2260,-1130,0,1130,2260,3950,4600}) do
        m("girder",x,0,3260,9530,133,167,90)
        m("beam",x,0,3382,9530,176,78,90)
        s.solid(x,0,3298,149,9530,245)
        for _,v in ipairs(sides) do
            local slope=G.rot(90,-32*v)
            m("girder",x,v*3560,2470,2890,88,98,slope)
            s.solid(x,v*3560,2470,2890,88,98,slope)
            s.solid(x,v*2330,3060,116,104,370)
            s.solid(x,v*1020,3050,106,103,345)
            s.solid(x,v*4580,2510,131,114,1680)
            m("girder",x,v*2330,3060,370,104,116,G.rot(0,90))
            m("girder",x,v*1020,3050,345,103,106,G.rot(0,90))
            m("girder",x,v*4580,2510,1680,114,131,G.rot(0,90))
        end
    end
    for _,v in ipairs(sides) do
        -- The two continuous lighting tracks bear on the hangers above.
        m("girder",0,v*1020,2900,9570,158,153)
        m("yellow",0,v*1020,2854,9570,195,52)
        for i=-6,6 do m("light",722*i,v*1020,2802,690,214,66) end
        s.solid(0,v*1020,2870,9570,204,205)
    end
end

local function lighting(s)
    local fixtures,lights={},{}
    for _,id in ipairs({"lamp","strip","light"}) do
        local c=s.model(id)
        local mat=c:CreateDynamicMaterialInstance(1,c:GetMaterial(1),FName("None"))
        if mat:IsValid() then fixtures[#fixtures+1]=mat end
    end
    for _,v in ipairs(sides) do
        local function row(x,y,z,r,power)
            lights[#lights+1]={s.light(x,y*v,z,r,0),power}
        end
        for i=-2,2 do
            local x=1830*i
            row(x,1090,2630,2730,44800)
            row(x,3280,2040,1590,16200)
            row(x,2170,733,1040,6140)
            local wash=s.light(x,1820*v,-3,1050,2880)
            wash:SetLightColor({R=.05,G=.48,B=.66,A=1},false)
        end
    end
    local on
    function s.power(enabled)
        if on==enabled then return end
        on=enabled
        local color=on and {R=.70,G=.88,B=1,A=1} or {R=1,G=.042,B=.012,A=1}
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
    shell.build(s)
    roof(s)
    pumps(s)
    for _,v in ipairs(sides) do
        stairs(s,v)
        gallery(s,v)
        rig(s,v)
    end
    access(s)
    laboratory(s)
    clinic(s)
    freight(s)
    overhead(s)
    lighting(s)
end
return H

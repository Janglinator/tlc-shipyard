-- The west duct stays open. Power releases the east and quay shutters.
local G = require("sy_geometry")
local H = {}
local sides = {-1,1}

local function shell(s)
    local m = s.mesh
    -- Gallery deck above the room. Top of steel at 785, underside at 725.
    for i=-2,2 do
        for _,side in ipairs(sides) do
            local y=-3840+side*430
            m("deck",i*776,y,766,777,861,38)
            m("ceiling",i*776,y,736,777,861,24,G.rot(0,0,180))
        end
    end
    s.solid(0,-3840,755,3880,1720,60)

    -- Pair the interior and exterior faces. Doorways run from 100 to 480.
    local function front(x,w,z,h)
        m("wall",x,-3001,z,w,40,h)
        m("liner",x,-3039,z,w,40,h,180)
        s.solid(x,-3020,z,w,80,h)
    end
    front(-1575,650,413,626)
    for i=0,3 do front(-445+i*670,670,413,626) end
    front(-1015,470,603,246)
    local function endWall(side,y,w,z,h)
        m("wall",side*1919,y,z,w,40,h,-90*side)
        m("liner",side*1881,y,z,w,40,h,90*side)
        s.solid(side*1900,y,z,80,w,h)
    end
    for _,side in ipairs(sides) do
        endWall(side,-4310,780,413,626)
        endWall(side,-3230,420,413,626)
        endWall(side,-3680,480,603,246)
        for _,edge in ipairs(sides) do
            m("yellow",side*1900,-3680+edge*257,300,112,46,400)
            s.solid(side*1900,-3680+edge*257,300,112,46,400)
        end
        m("girder",side*1900,-3680,493,586,114,47,90)
        m("lamp",side*1950,-3680,649,32,60,112,side==1 and 0 or 180)
        s.solid(side*1900,-3680,581,132,590,224)
        local x=-1015+side*251
        m("yellow",x,-3020,300,46,114,400)
        m("lamp",x,-2955,358,26,43,88,90)
        s.solid(x,-3008,300,46,140,400)
    end
    m("girder",-1015,-3020,493,584,114,47)
    m("yellow",-1015,-2960,499,580,18,22)
    s.solid(-1015,-3014,493,584,128,47)
    s.part(-1015,-2979,576,280,6,84,"dark",false)
    s.label(-1015,-2975.85,552,90,49,"POWER")
    s.light(-1015,-2820,386,577,2400,true):SetSpecularScale(0)
    -- Two recessed lighting rails span the room. Each strip seats against
    -- a rail, each rail against the ceiling and the end walls.
    for _,y in ipairs({-3420,-4120}) do
        m("girder",0,y,704,3800,128,50)
        s.solid(0,y,694,3800,128,72)
        for i=-2,2 do m("strip",i*736,y,670,462,86,23) end
    end
    for i=-2,2 do
        m("beam",i*784,-3840,699,1610,64,58,90)
    end
end

local function plant(s)
    local m = s.mesh
    -- The bus duct rises directly out of the generators. Both ends of
    -- the two red lines terminate inside the sleeved wall cabinets.
    for _,side in ipairs(sides) do
        local x=side*1430
        m("generator",x,-4528,331,586,344,462)
        m("power",x,-4575,612,176,235,170)
        m("yellow",x,-4352,112,613,32,24)
        s.solid(x,-4520,331,590,360,462)
        s.solid(x,-4575,616,176,235,184)
        for i=0,1 do
            local px=side*(702+246*i)
            m("panel",px,-4661,342,250,80,487)
            m("power",px,-4550,245,174,166,290)
            m("box",px,-4583,476,89,78,176)
            s.solid(px,-4583,342,248,234,484)
        end
    end
    for _,z in ipairs({586,648}) do
        m("pipe",0,-4575,z,2800,44,44)
        s.solid(0,-4575,z,2800,55,55)
        for i=-2,2 do
            m("coupler",i*546,-4575,z,20,55,55)
            m("beam",i*546,-4640,z,120,25,26,90)
        end
    end
    -- A saved RoomOutlet provides the real lever and electrical input.
    m("panel",0,-4638,342,1150,119,487)
    m("steel",0,-4524,228,278,159,256)
    s.solid(0,-4524,228,278,159,256)
    -- Cabinet row on the service side of the cross-aisle.
    for i=0,3 do
        local x=-374+i*589
        m("panel",x,-3098,348,510,92,496,180)
        m("power",x,-3194,266,227,157,332,180)
        m("box",x,-3180,510,78,96,154,180)
        s.solid(x,-3166,348,510,216,496)
    end
end

-- Keep the lit insert seated in the scale. Its left edge is fixed and its
-- right edge stays under the index, including on a partial-charge reload.
local function meter(s)
    local _,move=s.moving("yellow",30,24,73)
    local fill,glass,visible,full
    local tip=s.light(-465,-4364,425,136,0)
    tip:SetLightColor({R=.08,G=.84,B=1,A=1},false)
    return function(wh)
        local width=.93*wh
        local x=-465+width
        move(x,-4385,429,G.rot())
        tip:GetOwner():K2_SetActorLocation(G.at(x,-4364,425),false,{},true)
        if visible~=(wh>0) then
            visible=wh>0
            tip:SetIntensity(visible and 206 or 0)
            if fill then fill:SetActorHiddenInGame(not visible) end
        end
        if not visible then return end
        if not fill then
            fill=s.part(-465+width/2,-4394,425,width,7,16,"trim",false)
            local c=fill.StaticMeshComponent
            c:SetCastShadow(false)
            local path="/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst"
            local base=StaticFindObject(path)
            if not base:IsValid() then base=LoadAsset(path) end
            if base and base:IsValid() then
                glass=c:CreateDynamicMaterialInstance(0,base,FName("None"))
            end
        end
        fill:SetActorScale3D({X=width/100,Y=.07,Z=.16})
        fill:K2_SetActorLocation(G.at(-465+width/2,-4394,425),false,{},true)
        if full~=(wh==1000) and glass and glass:IsValid() then
            full=wh==1000
            glass:SetVectorParameterValue(FName("Color"),full and
                {R=.08,G=2.2,B=.54,A=1} or {R=.038,G=1.08,B=1.8,A=1})
        end
    end
end

local function controls(s)
    local m = s.mesh
    -- A moving index and engraved scale show the starter charge even
    -- from the far door. The numeric reading stays on both monitors.
    m("wall",0,-4500,457,1150,168,197)
    m("beam",0,-4409,425,982,27,25)
    s.solid(0,-4549,457,1150,288,200)
    for i=-5,5 do m("yellow",i*93,-4410,447,9,18,i%5==0 and 44 or 22) end
    s.part(0,-4414,492,1080,8,41,"dark",false)
    s.label(-465,-4409.85,480,90,23,"0")
    s.label(465,-4409.85,480,90,23,"1 kWh")
    local input=s.light(42,-4260,225,216,0)
    local pilot=s.light(0,-4256,268,322,0,true)
    local wash={}
    for i=-1,1 do
        local lamp=s.light(i*1210,-3860,552,1050,0)
        s.circuit(lamp,i*1210,-3860,552,6800)
        lamp:SetSpecularScale(0)
        wash[#wash+1]=lamp
    end
    local oldCharge,oldPower,oldInput
    s.pointer=meter(s)
    function s.indicate(repaired,wh,online)
        if oldPower~=online then
            for _,lamp in ipairs(wash) do
                lamp:SetLightColor(online and {R=.72,G=.92,B=1,A=1} or {R=1,G=.14,B=.05,A=1},false)
                lamp:SetIntensity(online and 6800 or 2200)
            end
            oldPower=online
        end
        if oldCharge~=wh then
            s.gauge=wh
            if not s.needle then s.needle=wh s.pointer(wh) end
            pilot:SetIntensity(wh==1000 and 720 or 0)
            oldCharge=wh
        end
        local intensity=repaired and (s.feeding and 1260 or 440) or 0
        if oldInput~=intensity then
            input:SetIntensity(intensity)
            oldInput=intensity
        end
    end
end

function H.build(s)
    shell(s)
    plant(s)
    controls(s)
end

return H

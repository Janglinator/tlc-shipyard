-- Standalone readout on the forward bulkhead. All coordinates are ship
-- local. Looking forward, screen right is starboard and up is the bow.
local scan=require("sy_moon_scan")
local L=require("sy_letter")
local glass=-L.glass(1564,22) -- +Y rotated into -X
local scope={}
local radius,cy,cz=42,-51,-246
local teal={R=93,G=244,B=238,A=255}
local white={R=215,G=239,B=255,A=255}
local amber={R=255,G=196,B=75,A=255}

-- One fixed graticule, one expanding ping. No mesh rebuild per frame.
local function dial(add,material,pulse,rings)
    local v=add("/Script/ProceduralMeshComponent.ProceduralMeshComponent",pulse and glass-.1 or glass,cy,cz)
    local points,indices={},{}
    local function stroke(y,z,u,w,width)
        local dy,dz=u-y,w-z
        local f=.5*width/math.sqrt(dy*dy+dz*dz)
        local a,b=-dz*f,dy*f
        local n=#points
        points[n+1]={X=0,Y=y-a,Z=z-b}
        points[n+2]={X=0,Y=u-a,Z=w-b}
        points[n+3]={X=0,Y=u+a,Z=w+b}
        points[n+4]={X=0,Y=y+a,Z=z+b}
        for _,i in ipairs({0,1,2,0,2,3}) do indices[#indices+1]=n+i end
    end
    for i=1,96 do
        local angle=i*math.pi/48
        local c,s=math.cos(angle),math.sin(angle)
        local u,w=math.cos(angle-math.pi/48),math.sin(angle-math.pi/48)
        for j=pulse and rings or 1,rings do
            local r=radius*j/rings
            stroke(c*r,s*r,u*r,w*r,pulse and 1.05 or j==rings and .58 or .32)
        end
        if not pulse and i%2==0 then
            local r=radius+(i%8==0 and 3 or 1.4)
            stroke(c*radius,s*radius,c*r,s*r,.55)
        end
    end
    if not pulse then
        stroke(-radius,0,radius,0,.32)
        stroke(0,-radius,0,radius,.32)
        for _,s in ipairs({1,-1}) do stroke(0,3,s*2,-2,1) end
    end
    v:CreateMeshSection(0,points,indices,{},{},{},{},false)
    v:SetCastShadow(false)
    local mat=v:CreateDynamicMaterialInstance(0,material,FName("None"))
    mat:SetVectorParameterValue(FName("Color"),pulse and {R=.04,G=.92,B=.86,A=1} or {R=.03,G=.32,B=.39,A=1})
    return v
end

local function put(label,value)
    if label.value==value then return end
    L.write(label.text,value,label.width)
    label.value=value
end

function scope.build(pool,part,bar,asset)
    part("console",-1564,0,-246,244,22,154,90)
    bar(-1562,0,-246,26,237,148)
    local function add(path,x,y,z,flip)
        local v=pool.shell:AddComponentByClass(asset(path),false,{
            Translation={X=x,Y=y,Z=z},Rotation={X=0,Y=0,Z=flip and 1 or 0,W=flip and 0 or 1},
            Scale3D={X=1,Y=1,Z=1}},false)
        v:SetMobility(2)
        v:SetCollisionEnabled(0)
        v:SetGenerateOverlapEvents(false)
        return v
    end
    local function label(y,z,size,color,value,alignment,width)
        local t=add("/Script/Engine.TextRenderComponent",glass-.2,y,z-size*.45,true)
        t:SetHorizontalAlignment(alignment or 0)
        t:SetWorldSize(size)
        t:SetTextRenderColor(color)
        local field={text=t,width=width or 86}
        put(field,value or "")
        return field
    end
    local glow=asset("/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst")
    local range=require("sy_moon_order").range(pool.sonar)
    local rings=({4,5,3})[pool.sonar]
    dial(add,glow,false,rings)
    local d={range=range,rows={},marks={},ping=dial(add,glow,true,rings)}
    label(-91,-190,10,amber,"DIVE SONAR")
    label(-51,-302,5.7,teal,"BOW UP   /   "..(range//rings).." m RINGS",1)
    label(92,-190,7,teal,range.." m",2,28)
    d.count=label(4,-190,7,white,nil,0,56)
    d.status=label(4,-239,7,white)
    d.gate=label(4,-302,6,teal)
    for i=1,4 do
        local z=-207-(i-1)*24
        d.rows[i]={name=label(4,z,7.5,white),fix=label(4,z-10,6,teal)}
    end
    for i=1,12 do
        local mark=label(0,0,7,i<=4 and amber or white,i<=4 and tostring(i) or "+",1)
        mark.text:SetVisibility(false,false)
        d.marks[i]=mark.text
    end
    pool.scope=d
end

-- Keep the nearest return legible when several nodes occupy one
-- screen cell. The range list still gives their individual positions.
local function distinct(points,y,z)
    for _,p in ipairs(points) do
        if math.abs(y-p.y)<5 and math.abs(z-p.z)<7 then return false end
    end
    points[#points+1]={y=y,z=z}
    return true
end

local function paint(d,contacts,status)
    put(d.count,status or (#contacts==12 and "12 NEAREST" or #contacts==1 and "1 RETURN" or #contacts.." RETURNS"))
    put(d.status,status and "Scan unavailable" or #contacts==0 and "No mineral returns" or "")
    local points={}
    for i,mark in ipairs(d.marks) do
        local a=contacts[i]
        local k=radius/d.range
        local visible=a and distinct(points,a.y*k,a.x*k)
        if visible then
            mark:K2_SetRelativeLocation({X=glass-.2,Y=cy+k*a.y,Z=cz+k*a.x-3},false,{},false)
        end
        mark:SetVisibility(visible or false,false)
        local row=d.rows[i]
        if row then
            put(row.name,a and (i.."   "..a.name) or "")
            local bearing=a and math.floor(math.deg(math.atan(a.y,a.x))+.5)%360
            put(row.fix,a and ("%03d deg   %.0f m   %.0f m deep"):format(bearing,a.range,a.depth) or "")
        end
    end
end

function scope.update(pool,time)
    local d=pool.scope
    if not d or not pool.pass or pool.pass.wet then return end
    local contacts,status=scan.read(pool,time)
    if contacts~=d.last then
        paint(d,contacts,status)
        d.last=contacts
        d.ping:SetVisibility(not status,false)
    end
    put(d.gate,pool.gate.status)
    local t=math.max(.02,time-pool.survey.time)
    d.ping:SetRelativeScale3D({X=1,Y=t,Z=t})
end
return scope

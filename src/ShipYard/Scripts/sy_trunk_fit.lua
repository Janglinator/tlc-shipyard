-- The fixed banks face the bow beside the cabin and engine room doors.
-- The portable node has its own hull-relative pose.
local fit=require("sy_fit")
local kit=require("sy_kit")
local K=require("sy_catalog")
local S=require("sy_state")
local mount=require("sy_mount")
local hatches=require("sy_cargo_ports")
local cabinet=require("sy_cabinet")
local F={}
local banks={}
local upper={{x=-345,y=-228,z=263},{x=-345,y=-251,z=270}}
local lower={{x=-251,y=-236,z=-164},{x=-253,y=219,z=-164}}

local function bankRoute(index,n)
    if index>=10000 then return index end
    return n==1 and index//10 or index%10
end

local function station(index,n)
    -- Pre-wall development saves can have connected native leads. Keep
    -- those exact endpoints rather than stretching leads across the hull.
    if index>=10000 then
        local y=assert(({-285,285,-110,110})[index//10000])
        local j=n==1 and index//100%100 or index%100
        return {x=50+125*j,y=y,z=221,legacy=y<0 and 1 or -1}
    end
    local f=(n==1 and upper or lower)[bankRoute(index,n)]
    assert(f and index<100,"Unknown wall route")
    return f
end
-- The housing has no collision. Include the tap's 14 cm plug clearance,
-- but leave the reverse face of the same bulkhead available.
local function overlaps(f,m)
    return f and m and math.abs(f.x-m.x)<10 and math.abs(f.y-m.y)<70 and math.abs(f.z-m.z)<83
end
function F.reserved(index,m)
    if not index or index<=0 or index>=100 then return false end
    return overlaps(upper[index//10],m) or overlaps(lower[index%10],m) or false
end
function F.site(index,n)
    if index>0 and bankRoute(index,n)~=0 then return station(index,n) end
end

local function space(b)
    local ctx=fit.space(b)
    ctx.taps={}
    local tx=mount.read(S.read,S.hull(b,"Wireless")..".Mount")
    if tx then ctx.taps[#ctx.taps+1]=tx end
    for _,r in ipairs(K.list) do
        local key=S.hull(b,r.id)..".Flow"
        if S.read(key)==1 then
            for i=1,2 do
                local m=mount.read(S.read,key.."."..i)
                if m then ctx.taps[#ctx.taps+1]=m end
            end
        end
    end
    return ctx
end
local function clear(ctx,f)
    for _,m in ipairs(ctx.taps) do if overlaps(f,m) then return false end end
    local function at(x,y,z)
        return ctx.math:TransformLocation(ctx.tf,{X=f.x+x,Y=f.y+y,Z=f.z+z})
    end
    for _,y in ipairs({-50,0,50}) do
        for _,z in ipairs({-64,0,64}) do
            local h={}
            if not ctx.k:LineTraceSingleByProfile(ctx.pc,at(12,y,z),at(-8,y,z),
                FName("BlockAll"),false,{},0,h,false,{},{},0)
                or h.Component:get():GetOwner()~=ctx.b
                or math.abs(ctx.math:InverseTransformLocation(ctx.tf,h.ImpactPoint).X-f.x)>3 then
                return false
            end
        end
    end
    local plugs={x=f.x+13,y=f.y,z=f.z}
    local access={x=f.x+92,y=f.y,z=f.z}
    return not fit.obstruction(ctx,plugs,17,58,73,0)
        and not fit.obstruction(ctx,access,60,47,73,0,{})
end
local function workshop(ctx)
    local hatch,screen=hatches.lower(ctx.b),cabinet.site(ctx.b)
    for j,f in ipairs(lower) do
        if not overlaps(f,hatch) and not overlaps(f,screen) and clear(ctx,f) then return j end
    end
    return nil,"Clear lower workshop wall"
end
function F.workshop(b)
    return workshop(space(b))
end
function F.fit(b,existing)
    local ctx=space(b)
    for i,a in ipairs(upper) do
        if clear(ctx,a) then
            -- An installed B may already have connected hoses.
            if lower[existing] then return i*10+existing end
            local j,reason=workshop(ctx)
            if j then return i*10+j end
            return nil,reason
        end
    end
    return nil,"Clear port cabin doorway"
end

local function center(i)
    return ((i-1)%3-1)*34,34-math.floor((i-1)/3)*40
end
-- On the front of the panel, increasing X runs opposite hull-local right
-- when facing the bow. Rotate that entire basis for player-placed nodes.
local function offset(m,depth,x,z)
    local n,right,up=mount.axes(m)
    return {x=m.x+n.X*depth-right.X*x+up.X*z,
        y=m.y+n.Y*depth-right.Y*x+up.Y*z,
        z=m.z+n.Z*depth-right.Z*x+up.Z*z,pitch=m.pitch,yaw=m.yaw}
end
function F.slot(index,i,n)
    local dx,z=center(i)
    if n==3 then return offset(index,7,dx,z) end
    local f=station(index,n)
    if f.legacy then
        return {x=f.x+dx*f.legacy,y=f.y+14*f.legacy,z=f.z+z,pitch=0,yaw=f.legacy*90}
    end
    return {x=f.x+7,y=f.y-dx,z=f.z+z,pitch=0,yaw=0}
end

local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
local function remove(n)
    local p=banks[n]
    if p and valid(p.actor) then p.actor:K2_DestroyActor() end
    banks[n]=nil
end

local function build(b,index,n,route,blanks)
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local f=n==3 and index or station(index,n)
    local base=n==3 and offset(f,-7,0,-111) or {x=f.legacy and f.x or f.x-7,y=f.y,z=f.z-111}
    local pos=lib:TransformLocation(b:GetTransform(),{X=base.x,Y=base.y,Z=base.z})
    local face=b:K2_GetActorRotation()
    if n==3 then face=lib:ComposeRotators({Yaw=f.yaw,Pitch=f.pitch,Roll=0},face) end
    local rot=lib:ComposeRotators({Yaw=f.legacy and (f.legacy==1 and 0 or 180) or -90,Pitch=0,Roll=0},face)
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),pos,rot)
    banks[n]={actor=a,route=route,blanks=blanks}
    assert(valid(a),"Missing trunk housing")
    a:SetActorEnableCollision(false)
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Trunk attachment failed")
    local function add(kind,dx,y,z,scale,yaw,roll)
        local xf={Translation={X=dx,Y=y,Z=z},Scale3D=scale or {X=1,Y=1,Z=1},
            Rotation=lib:Conv_RotatorToQuaternion({Pitch=0,Yaw=yaw or 0,Roll=roll or 0})}
        local c=a:AddComponentByClass(StaticFindObject("/Script/Engine."..kind),false,xf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        return c
    end
    local function part(id,dx,y,z,l,w,h)
        local path="/Game/"..kit[id].."."..kit[id]:match("[^/]+$")
        local m=StaticFindObject(path)
        if not m:IsValid() then m=LoadAsset(path) end
        assert(m:IsValid(),"Missing trunk part "..id)
        local bb=m:GetBoundingBox()
        local lo,hi=bb.Min,bb.Max
        local sx,sy,sz=l/(hi.X-lo.X),w/(hi.Y-lo.Y),h/(hi.Z-lo.Z)
        local c=add("StaticMeshComponent",dx-(lo.X+hi.X)*sx/2,y-(lo.Y+hi.Y)*sy/2,
            z-(lo.Z+hi.Z)*sz/2,{X=sx,Y=sy,Z=sz})
        assert(c:SetStaticMesh(m))
    end
    -- Uniform, mesh-local finish. The former electrical box and exterior
    -- panel both ended at Y=14, with their trim showing through each other.
    local cube=StaticFindObject("/Engine/BasicShapes/Cube.Cube")
    local paint=StaticFindObject("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial")
    local finishes={}
    local function plate(x,y,z,width,depth,height,r,g,blue,cap,finish)
        if cap then depth,height=height,depth end
        local c=add("StaticMeshComponent",x,y,z,{X=width/100,Y=depth/100,Z=height/100},0,cap and 90)
        assert(c:SetStaticMesh(cap or cube))
        if finish and finishes[finish] then c:SetMaterial(0,finishes[finish]) return end
        local mat=c:CreateDynamicMaterialInstance(0,paint,FName("None"))
        mat:SetVectorParameterValue(FName("Color"),{R=r,G=g,B=blue,A=1})
        if finish then finishes[finish]=mat end
    end
    local function text(dx,z,size,color,s,y)
        local t=add("TextRenderComponent",dx,y or 14.15,z,nil,90)
        t:SetHorizontalAlignment(1)
        t:SetWorldSize(size)
        t:SetTextRenderColor(color)
        t:K2_SetText(FText(s))
    end
    if f.legacy then
        part("deck",0,0,2,112,42,6)
        part("pole",0,9,24,21,21,46)
    end
    -- One face between the guards, with a raised title strip. The front
    -- planes are 14 and 14.5 cm. Float each caption 1.5 mm clear.
    plate(0,9,111,101,10,138,.057,.078,.086)
    plate(0,14,173,100,1,10,.012,.018,.021)
    for _,side in ipairs({-1,1}) do
        part("yellow",53*side,10,111,5,10,138)
        plate(32*side,14.5,173,26,.5,.52,.77,.36,.045)
    end
    -- The cabin bank faces outside. Confine the night light to the panel
    -- and keep specular glare off the resource symbols.
    if n==1 and not f.legacy then
        local xf={Translation={X=0,Y=116,Z=130},Scale3D={X=1,Y=1,Z=1},
            Rotation=lib:Conv_RotatorToQuaternion({Pitch=-10,Yaw=-90,Roll=0})}
        local lamp=a:AddComponentByClass(StaticFindObject("/Script/Engine.SpotLightComponent"),false,xf,false)
        lamp:SetMobility(2)
        lamp:SetCastShadows(false)
        lamp:SetSpecularScale(0)
        lamp:SetMaxDrawDistance(1000)
        lamp:SetAttenuationRadius(175)
        lamp:SetOuterConeAngle(47)
        lamp:SetInnerConeAngle(36)
        lamp:SetLightColor({R=.75,G=.90,B=1,A=1},false)
        lamp:SetIntensity(62)
    end
    text(0,170,6,{R=255,G=195,B=80,A=255},({"TRUNK   /   A","TRUNK   /   B","NODE"})[n],14.65)
    local cap
    if blanks~=0 then
        local path="/Engine/BasicShapes/Cylinder.Cylinder"
        cap=StaticFindObject(path)
        if not cap:IsValid() then
            local ok,m=pcall(LoadAsset,path)
            cap=ok and m and m:IsValid() and m or cube
        end
    end
    for i,r in ipairs(K.list) do
        local dx,z=center(i)
        -- Unavailable lanes have a grey collar, gasket and slotted dust cap.
        -- Each layer stands proud of the last. All are non-interactive trim.
        local capped=blanks & (1<<i) ~= 0
        if capped then
            plate(dx,16,z+111,24,5,24,.23,.25,.26,cap,"collar")
            plate(dx,18.5,z+111,20,1.6,20,.015,.021,.024,cap,"gasket")
            plate(dx,19.5,z+111,16,2,16,.095,.11,.12,cap,"cover")
            plate(dx,20.5,z+111,9,.6,1.6,.015,.021,.024,nil,"gasket")
        end
        local color=capped and {R=137,G=146,B=151,A=255}
            or r.id=="Battery" and {R=255,G=195,B=80,A=255}
            or (r.id=="Fresh" or r.id=="Salt") and {R=116,G=231,B=255,A=255}
            or {R=233,G=239,B=236,A=255}
        text(dx,z+129,4.3,color,r.id=="Battery" and "Power" or r.label)
    end
end

local function caps(installed)
    local blanks=0
    if installed then
        for i=1,#K.list do if not installed[i] then blanks=blanks | (1<<i) end end
    end
    return blanks
end

local function housing(b,index,n,route,blanks)
    local p=banks[n]
    if route==0 then remove(n)
    elseif not p or p.route~=route or p.blanks~=blanks or not valid(p.actor) or p.actor:GetAttachParentActor()~=b then
        remove(n)
        local ok,why=pcall(build,b,index,n,route,blanks)
        if not ok then remove(n) error(why) end
    end
end
function F.syncNode(b,m,installed)
    if not b or not m then remove(3) return end
    housing(b,m,3,table.concat({m.x,m.y,m.z,m.pitch,m.yaw},"/"),caps(installed))
end

function F.sync(b,index,installed)
    if not b or not index or index==0 then remove(1) remove(2) return end
    local blanks=caps(installed)
    -- Route 1/2 supplies B alone. Adding A leaves the existing B in place.
    for n=1,2 do
        housing(b,index,n,bankRoute(index,n),blanks)
    end
end
return F

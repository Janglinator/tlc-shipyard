-- Both banks face the bow. One beside the cabin entrance, one beside
-- the engine room door on the deck below. Never occupy a deck mount.
local fit=require("sy_fit")
local kit=require("sy_kit")
local K=require("sy_catalog")
local F={}
local banks={}
local upper={{x=-345,y=-228,z=263},{x=-345,y=-251,z=270}}
local lower={{x=-251,y=-236,z=-164},{x=-253,y=219,z=-164}}

local function station(index,n)
    -- Pre-wall development saves can have connected native leads. Keep
    -- those exact endpoints rather than stretching leads across the hull.
    if index>=10000 then
        local y=assert(({-285,285,-110,110})[index//10000])
        local j=n==1 and index//100%100 or index%100
        return {x=50+125*j,y=y,z=221,legacy=y<0 and 1 or -1}
    end
    local f=n==1 and upper[index//10] or lower[index%10]
    assert(f and index<100,"Unknown wall route")
    return f
end
local function clear(ctx,f)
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
function F.fit(b)
    local ctx=fit.space(b)
    for i,a in ipairs(upper) do
        if clear(ctx,a) then
            for j,d in ipairs(lower) do if clear(ctx,d) then return i*10+j end end
            return nil,"Clear lower workshop wall"
        end
    end
    return nil,"Clear port cabin doorway"
end

local function center(i)
    return ((i-1)%3-1)*34,34-math.floor((i-1)/3)*40
end
function F.slot(index,i,n)
    local f=station(index,n)
    local dx,z=center(i)
    if f.legacy then
        return {x=f.x+dx*f.legacy,y=f.y+14*f.legacy,z=f.z+z,pitch=0,yaw=f.legacy*90}
    end
    return {x=f.x+7,y=f.y-dx,z=f.z+z,pitch=0,yaw=0}
end

local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
local function remove()
    for _,p in ipairs(banks) do
        if valid(p.actor) then p.actor:K2_DestroyActor() end
    end
    banks={}
end

local function build(b,index,n,lib)
    local f=station(index,n)
    local pos=lib:TransformLocation(b:GetTransform(),{X=f.legacy and f.x or f.x-7,Y=f.y,Z=f.z-111})
    local rot=lib:ComposeRotators({Yaw=f.legacy and (f.legacy==1 and 0 or 180) or -90,Pitch=0,Roll=0},b:K2_GetActorRotation())
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),pos,rot)
    banks[n]={actor=a,index=index}
    assert(valid(a),"Missing trunk housing")
    a:SetActorEnableCollision(false)
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Trunk attachment failed")
    local function add(kind,dx,y,z,scale,yaw)
        local xf={Translation={X=dx,Y=y,Z=z},Scale3D=scale or {X=1,Y=1,Z=1},
            Rotation=lib:Conv_RotatorToQuaternion({Pitch=0,Yaw=yaw or 0,Roll=0})}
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
    local function plate(x,y,z,width,depth,height,r,g,blue)
        local c=add("StaticMeshComponent",x,y,z,{X=width/100,Y=depth/100,Z=height/100})
        assert(c:SetStaticMesh(cube))
        local mat=c:CreateDynamicMaterialInstance(0,paint,FName("None"))
        mat:SetVectorParameterValue(FName("Color"),{R=r,G=g,B=blue,A=1})
    end
    local function text(dx,z,size,color,s)
        local t=add("TextRenderComponent",dx,15,z,nil,90)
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
    -- planes are 14, 14.5 and 14.75 cm. All lettering sits at 15 cm.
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
    text(0,170,6,{R=255,G=195,B=80,A=255},n==1 and "TRUNK   /   A" or "TRUNK   /   B")
    for i,r in ipairs(K.list) do
        local dx,z=center(i)
        local color=r.id=="Battery" and {R=255,G=195,B=80,A=255}
            or (r.id=="Fresh" or r.id=="Salt") and {R=116,G=231,B=255,A=255}
            or {R=233,G=239,B=236,A=255}
        text(dx,z+129,4.3,color,r.id=="Battery" and "Power" or r.label)
    end
end

function F.sync(b,index)
    if not b or not index or index==0 then remove() return end
    local ready=#banks==2
    for _,p in ipairs(banks) do
        if p.index~=index or not valid(p.actor) or p.actor:GetAttachParentActor()~=b then ready=false end
    end
    if ready then return end
    remove()
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    for n=1,2 do
        local ok,why=pcall(build,b,index,n,lib)
        if not ok then remove() error(why) end
    end
end
return F

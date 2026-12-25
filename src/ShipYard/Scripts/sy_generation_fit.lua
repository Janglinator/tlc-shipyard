-- Side faces of the forward roof lip. Nothing rests on the build surface.
local F=require("sy_fit")
local kit=require("sy_kit")
local Roof={}
local positions={Solar={},Wind={}}
local installed={}
for i,x in ipairs({-342,-378,-414}) do
    positions.Solar[i]={x=x,y=-465,z=800,side=-1,rx=86,ry=59,h=10}
    positions.Wind[i]={x=x,y=277,z=800,side=1,rx=50,ry=50,h=157}
end

local function clear(ctx,f)
    -- Trace across the fascia at both bolts and check the bracket back to
    -- the hull separately from the equipment and entire swept volume.
    local function point(dx,d)
        return ctx.math:TransformLocation(ctx.tf,{X=f.x+dx,Y=f.y-f.side*d,Z=f.z-13})
    end
    for _,dx in ipairs({-24,24}) do
        local hit={}
        if not ctx.k:LineTraceSingleByProfile(ctx.pc,point(dx,55),point(dx,84),
            FName("BlockAll"),false,{},0,hit,false,{},{},0)
            or hit.Component:get():GetOwner()~=ctx.b then return end
        local y=ctx.math:InverseTransformLocation(ctx.tf,hit.ImpactPoint).Y
        if math.abs(f.y-f.side*72-y)>2 then return end
    end
    local bracket={x=f.x,y=f.y-f.side*24,z=f.z}
    if F.obstruction(ctx,bracket,35,51,18,-14) then return end
    if F.obstruction(ctx,f,f.rx,f.ry,(f.h+6)/2,(f.h-6)/2,{}) then return end
    return f.z
end

local function find(ctx,id,index)
    local t=positions[id]
    if index==0 then
        for i,f in ipairs(t) do
            local z=clear(ctx,f)
            if z then return i,nil,z end
        end
    elseif t[index] then
        local z=clear(ctx,t[index])
        if z then return index,nil,z end
    end
    return nil,id=="Solar" and "Clear front port corner" or "Clear front starboard corner"
end

function Roof.fit(b,id,index)
    return find(F.space(b),id,index or 0)
end

local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end

local function remove(id)
    local p=installed[id]
    if p and valid(p.actor) then p.actor:K2_DestroyActor() end
    installed[id]=nil
end

local function build(ctx,p,f,z)
    local b,lib=ctx.b,ctx.math
    local pos=lib:TransformLocation(ctx.tf,{X=f.x,Y=f.y,Z=z})
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),pos,ctx.rot)
    p.actor=a
    assert(valid(a),"No roof holder")
    a:SetActorEnableCollision(false)
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Roof attachment failed")
    local class=StaticFindObject("/Script/Engine.StaticMeshComponent")
    local function part(id,x,y,h,l,w,d,yaw)
        local path="/Game/"..kit[id].."."..kit[id]:match("[^/]+$")
        local m=StaticFindObject(path)
        if not m:IsValid() then m=LoadAsset(path) end
        assert(m:IsValid(),"Missing roof piece "..id)
        local bb=m:GetBoundingBox()
        local lo,hi=bb.Min,bb.Max
        local sx,sy,sz=l/(hi.X-lo.X),w/(hi.Y-lo.Y),d/(hi.Z-lo.Z)
        local rot={Pitch=0,Roll=0,Yaw=yaw or 0}
        local off=lib:GreaterGreater_VectorRotator(
            {X=(hi.X+lo.X)*sx/2,Y=(hi.Y+lo.Y)*sy/2,Z=(hi.Z+lo.Z)*sz/2},rot)
        local tf={Translation={X=x-off.X,Y=y-off.Y,Z=h-off.Z},
            Rotation=lib:Conv_RotatorToQuaternion(rot),Scale3D={X=sx,Y=sy,Z=sz}}
        local c=a:AddComponentByClass(class,false,tf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        assert(c:SetStaticMesh(m))
        if p.rotor then assert(c:K2_AttachToComponent(p.rotor,FName("None"),0,0,0,false)) end
    end
    local side=f.side
    part("box",0,-side*70,-13,68,8,31)
    for _,x in ipairs({-24,24}) do
        part("beam",x,-side*20,-5,98,9,10,90)
        part("beam",x,-side*45,-14,43,10,10,90)
        part("yellow",x,-side*64,-14,12,5,23)
        part("lid",x,-side*60,-15,7,6,7)
    end
    if p.id=="Solar" then
        part("deck",0,0,.5,162,110,2)
        for _,sign in ipairs({-1,1}) do
            part("solar",sign*39,0,3.7,77,106,5)
            part("beam",sign*79,0,2.6,4,110,5)
        end
        return
    end
    -- Compact vertical-axis turbine. One rotating parent keeps all three
    -- foils and their end struts aligned as the ship rolls.
    part("deck",0,0,1,54,54,4)
    part("foot",0,0,11,45,45,18)
    part("pole",0,0,30,16,16,25)
    part("lid",0,0,38,25,25,10)
    local xf={Translation={X=0,Y=0,Z=0},Scale3D={X=1,Y=1,Z=1},Rotation={X=0,Y=0,Z=0,W=1}}
    p.rotor=a:AddComponentByClass(StaticFindObject("/Script/Engine.SceneComponent"),false,xf,false)
    p.rotor:SetMobility(2)
    part("pole",0,0,93,9,9,105)
    for _,h in ipairs({47,140}) do part("tank",0,0,h,20,20,10) end
    part("lid",0,0,147,18,18,7)
    for angle=0,240,120 do
        local x,y=math.cos(math.rad(angle)),math.sin(math.rad(angle))
        part("steel",37*x,37*y,93.5,5,17,91,angle+10)
        for _,h in ipairs({47,140}) do
            part("beam",19*x,19*y,h,38,6,4,angle)
            part("yellow",37*x,37*y,h,7,18,7,angle+10)
        end
    end
end

local function update(ctx,id,index)
    local p=installed[id]
    if p and (not ctx or p.b~=ctx.b or p.index~=index or not valid(p.actor)
        or p.actor:GetAttachParentActor()~=p.b) then
        remove(id)
        p=nil
    end
    if not ctx or not index or index==0 then return end
    local ok,why,z=find(ctx,id,index)
    if not ok then
        if p and not p.blocked then p.actor:SetActorHiddenInGame(true) p.blocked=why end
        return
    end
    if not p then
        p={b=ctx.b,id=id,index=index,angle=0}
        installed[id]=p
        local built,err=pcall(build,ctx,p,positions[id][index],z)
        if not built then remove(id) error(err) end
    elseif p.blocked then
        p.actor:SetActorHiddenInGame(false)
        p.blocked=nil
    end
end

function Roof.sync(b,solarIndex,windIndex)
    local ctx
    if b and ((solarIndex or 0)>0 or (windIndex or 0)>0) then ctx=F.space(b) end
    update(ctx,"Solar",solarIndex)
    update(ctx,"Wind",windIndex)
end

function Roof.ready(b,id,index)
    local p=installed[id]
    if not p or p.b~=b or p.index~=index or not valid(p.actor) then
        return false,id=="Solar" and "Check solar roof" or "Check rotor clearance"
    end
    return not p.blocked,p.blocked
end

function Roof.frame(time,windFraction)
    local p=installed.Wind
    if not p or p.blocked or not valid(p.actor) or not p.rotor:IsValid() then return end
    local dt=math.min(.1,math.max(0,time-(p.last or time)))
    p.last=time
    local fraction=math.max(0,math.min(1,windFraction or 0))
    if dt==0 or fraction==0 then return end
    p.angle=(p.angle+dt*285*fraction^(1/3))%360
    p.rotor:K2_SetRelativeRotation({Yaw=p.angle,Pitch=0,Roll=0},false,{},true)
end
return Roof

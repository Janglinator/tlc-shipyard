-- Recessed cargo-deck trunk. Both ends use the same local +Y face so the
-- grid reads in the same order from the aisle on either side of the ship.
local fit=require("sy_fit")
local kit=require("sy_kit")
local K=require("sy_catalog")
local F={}
local banks={}
local deck=110
local rows={-285,285,-110,110}
local function x(i) return 50+125*i end

-- The index is a saved route. Preserve row and station numbers across loads.
local function station(index,n)
    local row=math.floor(index/10000)
    local y=assert(rows[row],"Unknown trunk route")
    local i=n==1 and math.floor(index/100)%100 or index%100
    assert(i>=1 and i<=11,"Unknown trunk station")
    return {x=x(i),y=y,z=deck,sign=y<0 and 1 or -1}
end

local function clear(ctx,f)
    local function at(dx,dy,dz)
        return ctx.math:TransformLocation(ctx.tf,{X=f.x+dx,Y=f.y+dy,Z=deck+dz})
    end
    local access={x=f.x,y=f.y+f.sign*86,z=deck}
    if fit.obstruction(ctx,f,58,26,92,94,{})
        or fit.obstruction(ctx,access,47,60,98,100,{}) then return false end
    for _,dx in ipairs({-50,50}) do
        for _,dy in ipairs({-17,17,86*f.sign}) do
            local hit={}
            if not ctx.k:LineTraceSingleByProfile(ctx.pc,at(dx,dy,5),at(dx,dy,-5),
                FName("BlockAll"),false,{},0,hit,false,{},{},0)
                or hit.Component:get():GetOwner()~=ctx.b
                or math.abs(ctx.math:InverseTransformLocation(ctx.tf,hit.ImpactPoint).Z-deck)>1.5 then
                return false
            end
        end
    end
    return true
end

function F.fit(b)
    local ctx=fit.space(b)
    for row=1,#rows do
        local cache={}
        local function available(i)
            if cache[i]==nil then cache[i]=clear(ctx,station(row*10000+i,2)) end
            return cache[i]
        end
        -- Choose the longest useful run on a clear outboard strip first.
        for gap=10,5,-1 do
            for i=1,11-gap do
                if available(i) and available(i+gap) then
                    return row*10000+i*100+i+gap
                end
            end
        end
    end
    return nil,"Clear two cargo deck bays"
end

local function center(i)
    return ((i-1)%3-1)*34,145-math.floor((i-1)/3)*40
end
function F.slot(index,i,n)
    local f=station(index,n)
    local dx,z=center(i)
    return {x=f.x+dx*f.sign,y=f.y+14*f.sign,z=f.z+z,pitch=0,yaw=f.sign*90}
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
    local pos=lib:TransformLocation(b:GetTransform(),{X=f.x,Y=f.y,Z=f.z})
    local rot=lib:ComposeRotators({Yaw=f.sign==1 and 0 or 180,Pitch=0,Roll=0},b:K2_GetActorRotation())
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
    local function text(dx,z,size,color,s)
        local t=add("TextRenderComponent",dx,15,z,nil,90)
        t:SetHorizontalAlignment(1)
        t:SetWorldSize(size)
        t:SetTextRenderColor(color)
        t:K2_SetText(FText(s))
    end
    -- The single riser enters a deck gland between the two supporting legs.
    part("deck",0,0,2,112,42,6)
    part("foot",0,0,9,33,33,11)
    part("pole",0,0,26,21,21,32)
    part("lid",0,0,40,29,29,9)
    for _,side in ipairs({-1,1}) do
        part("beam",46*side,0,26,9,21,45)
        part("yellow",53*side,0,111,5,27,138)
    end
    part("box",0,-2,111,103,27,138)
    part("steel",0,12,111,101,4,136)
    for _,h in ipairs({46,86,126,166}) do part("beam",0,13,h,102,4,2) end
    text(0,170,6,{R=255,G=195,B=80,A=255},n==1 and "TRUNK   /   A" or "TRUNK   /   B")
    for i,r in ipairs(K.list) do
        local dx,z=center(i)
        local color=r.id=="Battery" and {R=255,G=195,B=80,A=255}
            or (r.id=="Fresh" or r.id=="Salt") and {R=116,G=231,B=255,A=255}
            or {R=233,G=239,B=236,A=255}
        text(dx,z+14,4.6,color,r.id=="Battery" and "Power" or r.label)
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

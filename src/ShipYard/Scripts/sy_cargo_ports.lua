-- Two bulkhead hatches look into one inventory. The meshes carry no
-- items or physics and can be rebuilt independently of the saved hold.
local F=require("sy_fit")
local M=require("sy_mount")
local S=require("sy_state")
local kit=require("sy_kit")
local P={}
local ports={}
local cyan={R=113,G=240,B=248,A=255}
local white={R=240,G=237,B=209,A=255}
local amber={R=255,G=193,B=75,A=255}
-- Local centimetres from VehicleMesh. The first hatch fits between the
-- starboard door jamb and bridge ladder. Try the inside of the same wall
-- if it is covered. On the lower deck also try further along the bulkhead.
local sites={
    {{x=-344,y=201,z=261,d=1},{x=-398,y=228,z=261,d=-1},{x=-398,y=-228,z=261,d=-1}},
    {{x=-253,y=219,z=-168,d=1},{x=-253,y=328,z=-168,d=1},
     {x=-293,y=219,z=-168,d=-1},{x=-293,y=328,z=-168,d=-1}}
}
local reasons={"Clear cabin doorway wall","Clear workshop bulkhead"}

local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
local function clear(ctx,f)
    if M.fixtureBlocked(ctx.b,f,32,42) then return false end
    local function at(x,y,z)
        return ctx.math:TransformLocation(ctx.tf,{X=f.x+f.d*x,Y=f.y+y,Z=f.z+z})
    end
    -- Ignore the operator standing against the hatch. At the helm the
    -- controller possesses the barge itself, which must remain traceable.
    local pawn=ctx.pc:K2_GetPawn()
    local ignore=pawn~=ctx.b and pawn:IsValid() and {pawn} or {}
    for _,y in ipairs({-28,0,28}) do
        for _,z in ipairs({-37,0,37}) do
            local h={}
            if not ctx.k:LineTraceSingleByProfile(ctx.pc,at(24,y,z),at(-6,y,z),
                FName("BlockAll"),false,ignore,0,h,false,{},{},0)
                or h.Component:get():GetOwner()~=ctx.b
                or math.abs(ctx.math:InverseTransformLocation(ctx.tf,h.ImpactPoint).X-f.x)>3 then
                return false
            end
        end
    end
    local back={x=f.x+f.d*10,y=f.y,z=f.z}
    local front={x=f.x+f.d*84,y=f.y,z=f.z}
    return not F.obstruction(ctx,back,13,30,40,0,{ctx.b,ignore[1]})
        and not F.obstruction(ctx,front,60,34,91,-36,ignore)
end

local function choose(ctx,n)
    -- The trunk's alternate workshop panel has no collision.
    local route=n==2 and S.read(S.hull(ctx.b,"Trunk")..".Route") or 0
    for i,f in ipairs(sites[n]) do
        if not (i==1 and route<100 and route%10==2) and clear(ctx,f) then return f end
    end
end
function P.ready(b)
    local ctx=F.space(b)
    for n=1,2 do if not choose(ctx,n) then return false,reasons[n] end end
    return true
end

-- The hatch has no collision. Reserve its actual wall footprint for other
-- adaptive fixtures without reserving space on the opposite face.
function P.site(b,n)
    local p=ports[n]
    if p and p.b==b and valid(p.actor) then return p.fit end
end
function P.lower(b) return P.site(b,2) end

local function remove(n)
    local p=ports[n]
    if p and valid(p.actor) then p.actor:K2_DestroyActor() end
    ports[n]=nil
end

-- The chest lid is mounted vertically with the hinge at the top. Turning
-- the shallow base with it keeps its lip under the latch on either side.
local chest="AssetSets/Items/Player_box/SM_PlayerBox_Small_"
local function build(p)
    local b,f,lib=p.b,p.fit,p.math
    local pos=lib:TransformLocation(b:GetTransform(),{X=f.x,Y=f.y,Z=f.z})
    local rot=lib:ComposeRotators({Yaw=-90*f.d,Pitch=0,Roll=0},b:K2_GetActorRotation())
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),pos,rot)
    p.actor=a
    assert(valid(a),"No cargo hatch")
    a:SetActorEnableCollision(false)
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Cargo hatch detached")
    local function add(kind,x,y,z,scale,yaw,roll)
        local xf={Translation={X=x,Y=y,Z=z},Scale3D=scale or {X=1,Y=1,Z=1},
            Rotation=lib:Conv_RotatorToQuaternion({Pitch=0,Yaw=yaw or 0,Roll=roll or 0})}
        local c=a:AddComponentByClass(StaticFindObject("/Script/Engine."..kind),false,xf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        return c
    end
    local chestScale
    local function part(path,y,z,d,w,h)
        local id="/Game/"..path.."."..path:match("[^/]+$")
        local m=StaticFindObject(id)
        if not m:IsValid() then m=LoadAsset(id) end
        assert(m:IsValid(),"Missing cargo hatch mesh")
        local box=m:GetBoundingBox()
        local lo,hi=box.Min,box.Max
        local sx,sy,sz
        if w then
            sx,sy,sz=w/(hi.X-lo.X),d/(hi.Y-lo.Y),h/(hi.Z-lo.Z)
        else
            -- Base and lid share one closed footprint. The lid has an
            -- offset pivot, so center its bounds after the quarter turn.
            chestScale=chestScale or 56/(hi.X-lo.X)
            sx,sy,sz=chestScale,chestScale,d/(hi.Z-lo.Z)
        end
        local cx,cy,cz=(lo.X+hi.X)*sx/2,(lo.Y+hi.Y)*sy/2,(lo.Z+hi.Z)*sz/2
        if not w then cy,cz=cz,-cy end
        local c=add("StaticMeshComponent",-cx,y-cy,z-cz,{X=sx,Y=sy,Z=sz},0,not w and 90)
        assert(c:SetStaticMesh(m))
    end
    -- Align the latch and display faces at 13 cm to avoid side-view parallax.
    part(kit.steel,0,0,6,58,78)
    part(chest.."Base",3,-12,8)
    part(chest.."Lid",9,-12,8)
    part(kit.console,7,26,12,58,24)
    local function label(z,size,color,text)
        local t=add("TextRenderComponent",0,14,z,nil,90)
        t:SetHorizontalAlignment(1)
        t:SetWorldSize(size)
        t:SetTextRenderColor(color)
        t:K2_SetText(FText(text))
        return t
    end
    p.title=label(26,6.2,white,"CARGO HOLD")
    p.status=label(18,5.3,cyan,"")
end

local retry=0
local function display(p,capacity)
    p.status:SetWorldSize(math.min(5.3,100/#capacity))
    p.status:K2_SetText(FText(capacity))
    p.capacity=capacity
end
function P.sync(b,mark,capacity)
    if not valid(b) or not mark or mark==0 then
        remove(1) remove(2) retry=0
        return
    end
    for n=1,2 do
        local p=ports[n]
        if p and (p.b~=b or not valid(p.actor) or p.actor:GetAttachParentActor()~=b) then
            remove(n) retry=0
        elseif p and p.capacity~=capacity then
            display(p,capacity)
        end
    end
    if retry>0 then retry=retry-1 return end
    retry=7
    local ctx=F.space(b)
    for n=1,2 do
        local f=choose(ctx,n)
        local p=ports[n]
        if p and p.fit~=f then remove(n) p=nil end
        if f and not p then
            p={b=b,fit=f,math=ctx.math,k=ctx.k}
            ports[n]=p
            local ok,why=pcall(build,p)
            if not ok then remove(n) error(why) end
            display(p,capacity)
        end
    end
end

-- Ray in the attached hatch's current frame, including ship roll and
-- pitch. The hull and equipment still occlude the nonblocking hatch.
local function aimed(p,pc,player)
    local cam=pc.PlayerCameraManager
    local detector=player.InteractiveDetectorPointerComponent
    if pc.bShowMouseCursor or pc:HasCameraWidgetFocus() or not cam:IsValid()
        or not detector or not detector:IsValid() or not detector.bAllowInteract then return false end
    local tf=p.actor:GetTransform()
    local pos=p.math:InverseTransformLocation(tf,player:K2_GetActorLocation())
    if math.abs(pos.X)>185 or pos.Y<12 or pos.Y>260 or math.abs(pos.Z)>150 then return false end
    local eye=cam:GetCameraLocation()
    local dir=p.math:GreaterGreater_VectorRotator({X=260,Y=0,Z=0},cam:GetCameraRotation())
    local from=p.math:InverseTransformLocation(tf,eye)
    local to=p.math:InverseTransformLocation(tf,{X=eye.X+dir.X,Y=eye.Y+dir.Y,Z=eye.Z+dir.Z})
    if from.Y<=13 or to.Y>13 then return false end
    local d=(from.Y-13)/(from.Y-to.Y)
    local x,z=from.X+(to.X-from.X)*d,from.Z+(to.Z-from.Z)*d
    if math.abs(x)>29 or math.abs(z)>39 then return false end
    local target=p.math:TransformLocation(tf,{X=x,Y=13,Z=z})
    return not p.k:LineTraceSingleByProfile(player,eye,target,FName("BlockAll"),
        false,{},0,{},true,{},{},0)
end
function P.focus(pc,player)
    local found
    for n=1,2 do
        local p=ports[n]
        if p and valid(p.b) and valid(p.actor) and p.actor:GetAttachParentActor()==p.b then
            local hot=aimed(p,pc,player)
            if hot~=p.hot then
                p.hot=hot
                p.title:SetTextRenderColor(hot and amber or white)
            end
            if hot then found=n end
        end
    end
    return found
end
return P

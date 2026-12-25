-- Two segmented rub strakes. Only this transient holder and its children
-- change visibility. The protection, hull materials and paint are separate.
local S=require("sy_state")
local F=require("sy_fit")
local H=require("sy_handling")
local kit=require("sy_kit")
local A={}
local live
local stations={300,500,700,900}
local skin=749

local function key(b) return S.hull(b,"HideArmor") end
function A.fitted(b) return H.mark(b,"Armor")==1 end
function A.hidden(b) return S.read(key(b))~=0 end
local function valid(a) return a and a:IsValid() and not a:IsActorBeingDestroyed() end

local function clear(ctx)
    -- Verify both rows of fasteners on each plate against the hull. Never
    -- mount on an overhanging module or cross a player's cable.
    for _,side in ipairs({-1,1}) do
        local label=side<0 and "Port" or "Starboard"
        local f={x=600,y=side*(skin+6),z=43}
        local why=F.obstruction(ctx,f,400,11,42,0)
        if why then return label.." / "..why end
        for _,x in ipairs(stations) do
            for _,dx in ipairs({-84,84}) do
                for _,z in ipairs({10,76}) do
                    local function point(d)
                        return ctx.math:TransformLocation(ctx.tf,{X=x+dx,Y=side*(skin+d),Z=z})
                    end
                    local hit={}
                    if not ctx.k:LineTraceSingleByProfile(ctx.pc,point(12),point(-9),
                        FName("BlockAll"),false,{},0,hit,false,{},{},0)
                        or hit.Component:get():GetOwner()~=ctx.b
                        or math.abs(ctx.math:InverseTransformLocation(ctx.tf,hit.ImpactPoint).Y-side*skin)>2 then
                        return label.." / Check hull"
                    end
                end
            end
        end
    end
end

local function build(p)
    local b=p.b
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),
        b:K2_GetActorLocation(),b:K2_GetActorRotation())
    p.actor=a
    assert(valid(a))
    a:SetActorEnableCollision(false)
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false))
    local class=StaticFindObject("/Script/Engine.StaticMeshComponent")
    local function part(kind,x,y,z,l,w,h)
        local path="/Game/"..kit[kind].."."..kit[kind]:match("[^/]+$")
        local mesh=StaticFindObject(path)
        if not mesh:IsValid() then mesh=LoadAsset(path) end
        assert(mesh:IsValid())
        local bb=mesh:GetBoundingBox()
        local lo,hi=bb.Min,bb.Max
        local sx,sy,sz=l/(hi.X-lo.X),w/(hi.Y-lo.Y),h/(hi.Z-lo.Z)
        local tf={Translation={X=x-(lo.X+hi.X)*sx/2,Y=y-(lo.Y+hi.Y)*sy/2,Z=z-(lo.Z+hi.Z)*sz/2},
            Rotation={X=0,Y=0,Z=0,W=1},Scale3D={X=sx,Y=sy,Z=sz}}
        local c=a:AddComponentByClass(class,false,tf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        assert(c:SetStaticMesh(mesh))
    end
    for _,side in ipairs({-1,1}) do
        -- The backing overlaps the surveyed skin by 3 cm. Recess the
        -- steel faces between the continuous top and lower rubbing bars.
        local function add(kind,x,d,z,l,w,h) part(kind,x,side*(skin+d),z,l,w,h) end
        add("deck",600,1,43,798,8,78)
        for _,z in ipairs({9,77}) do add("beam",600,8,z,798,12,10) end
        for _,x in ipairs(stations) do
            add("steel",x,7,43,193,9,58)
            for _,dx in ipairs({-89,89}) do add("beam",x+dx,10,43,6,6,58) end
        end
        for _,x in ipairs({214,986}) do add("yellow",x,11,43,14,9,50) end
    end
end

local function remove()
    if live and valid(live.actor) then live.actor:K2_DestroyActor() end
    live=nil
end

local function show(b,ctx)
    if live and (live.b~=b or (live.actor and
        (not valid(live.actor) or live.actor:GetAttachParentActor()~=b))) then
        remove()
    end
    if live and live.failed then return live.reason end
    local why=clear(ctx and ctx() or F.space(b))
    if not live then live={b=b} end
    live.reason=why
    if not why and not live.actor then
        local ok,err=pcall(build,live)
        if not ok then
            remove()
            live={b=b,failed=true,reason="Plates unavailable"}
            print("[ShipYard] Armor trim unavailable. "..tostring(err).."\n")
            return live.reason
        end
    end
    local blocked=why~=nil
    if live.actor and live.blocked~=blocked then live.actor:SetActorHiddenInGame(blocked) end
    live.blocked=blocked
    return why
end

function A.change(b,hide,ctx)
    if not A.fitted(b) then return "Check armor" end
    if not hide then
        local why=show(b,ctx)
        if why then return why end
    end
    S.set(key(b),hide and 1 or 0)
    if hide then remove() end
end

function A.sync(b)
    if not b or not A.fitted(b) or A.hidden(b) then remove() return end
    if live and live.b==b and live.cooldown and live.cooldown>0 then
        live.cooldown=live.cooldown-1
        return
    end
    show(b)
    live.cooldown=3  -- recheck live cables and obstructions every two seconds
end

function A.status(b)
    if A.hidden(b) then return "Hidden" end
    if not live or live.b~=b then return "Checking" end
    return live.reason or "On"
end
return A

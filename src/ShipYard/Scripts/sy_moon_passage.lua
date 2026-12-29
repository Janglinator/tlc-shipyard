-- The boat owns compound collision. Never open it for other actors. The
-- character has both a sweep capsule and a physical capsule. While passing
-- through the shaft both must see the replacement ledges instead of Vehicle.
local P={}
local shaft=require("sy_moon_shaft")
local blendBottom=shaft.level-295
local VEHICLE=6

local function well(p,margin)
    return math.abs(p.X-shaft.x)<shaft.rx-margin and math.abs(p.Y-shaft.y)<shaft.ry-margin
end

function P.inside(p,active,sealed)
    -- Keep the upper deck and the remaining flight of stairs on stock collision.
    -- Both entrances have a short overlap for restoring the original responses.
    if p.Z>=(active and -100 or -145) then return false end
    if p.Z<=-395 then
        return not sealed and p.Z>=(active and -795 or -760) and well(p,active and 0 or 30)
    end
    if p.X<-1540 and p.X>-1995 and math.abs(p.Y)<565 then return true end
    if active then return p.X>=-1540 and p.X<-1040 and p.Y>-238 and p.Y<-46 end
    return p.X>=-1540 and p.X<-1070 and p.Y>-218 and p.Y<-61
end

-- When the character hits the surface the game crouches the capsule. The
-- resulting 30 cm change can pull the buoyancy sensor back above water,
-- triggering an immediate uncrouch and another fall on the very next tick.
-- Keep the standing height through entry, then hand the crouch back while
-- fully submerged. Never write the pawn transform, velocity or movement mode.
local function releaseHeight(state)
    if not state.height then return end
    local p=state.pawn
    if p:IsValid() and p.CharacterMovement:IsValid()
        and p.CharacterMovement:GetCrouchedHalfHeight()==state.standing then
        p.CharacterMovement:SetCrouchedHalfHeight(state.height)
        local c=p.CapsuleComponent
        if p.bIsCrouched and c:IsValid() and c:GetUnscaledCapsuleHalfHeight()>state.height then
            c:SetCapsuleHalfHeight(state.height,true)
        end
    end
    state.height=nil
end

local function surface(state,z)
    local p=state.pawn
    if z<=blendBottom or z>=-300 or (p:IsUsingLadder() and not p.bIsCrouched) then
        releaseHeight(state)
        return
    end
    if not state.height and (not p.bIsCrouched or p:IsSwimming()) then
        local h=p.CharacterMovement:GetCrouchedHalfHeight()
        local standing=state.fullHeight
        if standing>h then
            state.height,state.standing=h,standing
            p.CharacterMovement:SetCrouchedHalfHeight(standing)
        end
    end
    if state.height and p.bIsCrouched and p:IsSwimming() then
        -- Blend the two capsule sizes in deep water in both directions.
        -- At the surface, even the first native uncrouch has zero offset.
        local t=math.max(0,math.min(1,(z-blendBottom)/145))
        local h=state.height+(state.standing-state.height)*t*t*(3-2*t)
        local c=p.CapsuleComponent
        if math.abs(c:GetUnscaledCapsuleHalfHeight()-h)>.01 then c:SetCapsuleHalfHeight(h,true) end
    end
end

-- A diving animation can put the head socket more than a metre ahead of
-- the collision capsule. Ease the first-person lens away from the walls
-- only between the two lips. Leave the pawn and the view direction alone.
local function limit(v,extent)
    local d=math.abs(v)-(extent-45)
    if d<=0 then return v end
    return (v>0 and 1 or -1)*(extent-45+d/(1+d/22))
end

local function clearView(s)
    if s.hidden then
        for _,part in ipairs(s.hidden) do
            if part:IsValid() then part:SetOwnerNoSee(false) end
        end
        s.hidden=nil
    end
    if s.camera and s.camera:IsValid() then
        s.camera:K2_SetRelativeLocation(s.home,false,{},false)
    end
    s.camera=nil
end

local function hideEquipment(s,actor)
    local cls=StaticFindObject("/Script/Engine.MeshComponent")
    for _,ref in ipairs(actor:K2_GetComponentsByClass(cls)) do
        local part=ref:get()
        if part:IsVisible() and not part.bOwnerNoSee then
            s.hidden[#s.hidden+1]=part
            part:SetOwnerNoSee(true)
        end
    end
end

local function view(s,ship,m)
    local cam=s.pawn.FirstPersonCameraComponent
    if not cam or not cam:IsValid() or not cam:IsActive() then clearView(s) return end
    local parent=cam:GetAttachParent()
    if not parent or not parent:IsValid() then clearView(s) return end
    if s.camera~=cam then
        clearView(s)
        local v=cam.RelativeLocation
        s.home={X=v.X,Y=v.Y,Z=v.Z}
        s.camera=cam
    end
    local head=parent:GetSocketTransform(cam:GetAttachSocketName(),0)
    local p=m:InverseTransformLocation(ship,m:TransformLocation(head,s.home))
    local t=math.max(0,math.min(1,(-320-p.Z)/75,(p.Z+755)/100))
    if t==0 then clearView(s) return end
    -- The socket can move through the diver's own collar when constrained.
    -- Suppress only the owner's view of their suit during the passage.
    if not s.hidden then
        s.hidden={}
        hideEquipment(s,s.pawn)
        local gear={}
        s.pawn:GetAttachedActors(gear,true,false)
        for _,ref in ipairs(gear) do
            local actor=ref:get()
            if actor:IsValid() and actor:GetOwner()==s.pawn then hideEquipment(s,actor) end
        end
    end
    t=t*t*(3-2*t)
    local x,y=p.X-shaft.x,p.Y-shaft.y
    local target={X=p.X+(limit(x,shaft.rx)-x)*t,Y=p.Y+(limit(y,shaft.ry)-y)*t,Z=p.Z}
    local offset=m:InverseTransformLocation(head,m:TransformLocation(ship,target))
    cam:K2_SetRelativeLocation(offset,false,{},false)
end

-- The native mesh smoother follows the uncut stair and can lift the head
-- and feet up to a metre above the capsule. Keep the original posture and
-- animation offsets but use the swept capsule as the visual base here.
local function footing(state,enter)
    local pawn=state.pawn
    if not pawn:IsValid() then return end
    local mesh=pawn.Mesh
    if not mesh or not mesh:IsValid() then return end
    if enter then
        local smoother=pawn.MeshSmoother
        if smoother and smoother:IsValid() and mesh:GetAttachParent():GetAddress()==smoother:GetAddress()
            and mesh:K2_AttachToComponent(pawn.CapsuleComponent,FName("None"),0,0,0,false) then
            state.smoother=smoother
        end
    elseif state.smoother and state.smoother:IsValid() and mesh:GetAttachParent():GetAddress()==pawn.CapsuleComponent:GetAddress() then
        mesh:K2_AttachToComponent(state.smoother,FName("None"),0,0,0,false)
    end
end

function P.restore(state)
    if not state then return end
    clearView(state)
    releaseHeight(state)
    footing(state,false)
    for _,entry in ipairs(state) do
        local c=entry.c
        if c:IsValid() and c:GetCollisionResponseToChannel(VEHICLE)==0 then
            c:SetCollisionResponseToChannel(VEHICLE,entry.old)
        end
    end
end

function P.tick(pool,pawn)
    local state=pool.pass
    if state and (not state.pawn:IsValid() or state.pawn~=pawn) then
        P.restore(state)
        pool.pass,state=nil,nil
    end
    if not pawn or not pawn:IsValid() or pawn==pool.boat then return end
    local ship=pool.boat:GetTransform()
    local p=pool.math:InverseTransformLocation(ship,pawn:K2_GetActorLocation())
    if not P.inside(p,state~=nil,pool.sealed) then
        if state then P.restore(state) pool.pass=nil end
        return
    end
    local wet=not pool.sealed and well(p,0) and p.Z<-300 and pawn.CharacterMovement.MovementMode~=1
    if state then
        state.wet=wet
        if state.wet then
            surface(state,p.Z)
            view(state,ship,pool.math)
        else
            releaseHeight(state)
            clearView(state)
        end
        return
    end
    local entries={pawn=pawn}
    for _,ref in ipairs(pawn:K2_GetComponentsByClass(StaticFindObject("/Script/Engine.CapsuleComponent"))) do
        local c=ref:get()
        local name=c:GetFName():ToString()
        if name=="CollisionCylinder" or name=="CollisionCylinderPhysical" then
            entries[#entries+1]={c=c,old=c:GetCollisionResponseToChannel(VEHICLE)}
        end
    end
    if #entries~=2 then return end
    entries.fullHeight=pawn.bIsCrouched and 100 or pawn.CapsuleComponent:GetUnscaledCapsuleHalfHeight()
    pool.pass=entries
    for _,entry in ipairs(entries) do entry.c:SetCollisionResponseToChannel(VEHICLE,0) end
    footing(entries,true)
    entries.wet=wet
    if entries.wet then surface(entries,p.Z) end
end
return P

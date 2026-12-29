-- The boat owns compound collision. Never open it for other actors. The
-- character has both a sweep capsule and a physical capsule. While passing
-- through the shaft both must see the replacement ledges instead of Vehicle.
local P={}
local blendBottom=require("sy_moon_shaft").level-295
local VEHICLE=6

function P.inside(p,active)
    local r=math.max(math.abs(p.X+1800),math.abs(p.Y-370))
    if active then
        return p.Z>=-795 and p.Z<=165 and r<117
    end
    if p.Z>=-68 then return r<74 and p.Z<135 end
    if p.Z<=-620 then return r<37 and p.Z>=-760 end
    return r<37 -- already in the bore, e.g. when resuming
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
    if z<=blendBottom or z>=-95 or (p:IsUsingLadder() and not p.bIsCrouched) then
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
local function limit(v)
    local d=math.abs(v)-20
    if d<=0 then return v end
    return (v>0 and 1 or -1)*(20+d/(1+d/22))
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
    local t=math.max(0,math.min(1,(50-p.Z)/85,(p.Z+755)/100))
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
    local x,y=p.X+1800,p.Y-370
    local target={X=p.X+(limit(x)-x)*t,Y=p.Y+(limit(y)-y)*t,Z=p.Z}
    local offset=m:InverseTransformLocation(head,m:TransformLocation(ship,target))
    cam:K2_SetRelativeLocation(offset,false,{},false)
end

function P.restore(state)
    if not state then return end
    clearView(state)
    releaseHeight(state)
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
    if not P.inside(p,state~=nil) then
        if state then P.restore(state) pool.pass=nil end
        return
    end
    if state then
        surface(state,p.Z)
        view(state,ship,pool.math)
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
    surface(entries,p.Z)
end
return P

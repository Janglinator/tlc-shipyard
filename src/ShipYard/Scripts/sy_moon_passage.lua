-- The boat owns compound collision. Never open it for other actors. The
-- character has both a sweep capsule and a physical capsule. While passing
-- through the shaft both must see the replacement ledges instead of Vehicle.
local P={}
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
    if z<=-580 or z>=-95 or (p:IsUsingLadder() and not p.bIsCrouched) then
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
        local t=math.max(0,math.min(1,(z+580)/145))
        local h=state.height+(state.standing-state.height)*t*t*(3-2*t)
        local c=p.CapsuleComponent
        if math.abs(c:GetUnscaledCapsuleHalfHeight()-h)>.01 then c:SetCapsuleHalfHeight(h,true) end
    end
end

function P.restore(state)
    if not state then return end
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
    local p=pool.math:InverseTransformLocation(pool.boat:GetTransform(),pawn:K2_GetActorLocation())
    if not P.inside(p,state~=nil) then
        if state then P.restore(state) pool.pass=nil end
        return
    end
    if state then surface(state,p.Z) return end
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

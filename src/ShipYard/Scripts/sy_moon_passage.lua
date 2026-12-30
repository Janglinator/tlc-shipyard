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
    if p.X>shaft.aft and p.X<shaft.front and math.abs(p.Y)<shaft.side then
        if p.X<-1540 or p.Y<shaft.bays[1].inner or p.Y>shaft.bays[2].inner then return true end
    end
    local reach=active and shaft.half+4 or shaft.half-10
    return p.X>=-1540 and p.X<(active and -1010 or -1040) and math.abs(p.Y-shaft.entry)<reach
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
        local parent=s.camera:GetAttachParent()
        if s.head and s.head:IsValid() and parent and parent:IsValid() and s.pawn:IsValid()
            and parent:GetAddress()==s.pawn.CapsuleComponent:GetAddress() then
            s.camera:K2_AttachToComponent(s.head,s.socket,0,1,1,false)
        end
        s.camera:K2_SetRelativeLocation(s.home,false,{},false)
    end
    s.head,s.socket=nil,nil
    s.camera=nil
    s.adjusted=nil
    s.climb=nil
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

-- Clip the horizontal reach at eye height. A crouch or a fast turn can
-- put the eye all the way through a thin panel in a single frame.
local function slab(start,delta,extent,lo,hi)
    if delta==0 then
        if math.abs(start)<extent then return lo,hi end
        return
    end
    local a,b=(-extent-start)/delta,(extent-start)/delta
    if a>b then a,b=b,a end
    lo,hi=math.max(a,lo),math.min(b,hi)
    if lo<hi then return lo,hi end
end
local function clearFittings(boxes,body,p)
    local dx,dy=p.X-body.X,p.Y-body.Y
    local reach=1
    for _,v in ipairs(boxes) do
        if math.abs(p.Z-v.z)<v.c then
            local x,y=body.X-v.x,body.Y-v.y
            if math.abs(x)>=v.a or math.abs(y)>=v.b then
                local lo,hi=slab(x,dx,v.a,0,reach)
                if lo then reach=slab(y,dy,v.b,lo,hi) or reach end
            end
        end
    end
    if reach<1 then p.X,p.Y=body.X+dx*reach,body.Y+dy*reach end
end

-- The grab animation lowers the head as swimming hands off to climbing.
-- Keep the ascent continuous at the ladder, then let the socket catch up.
-- Descending deliberately or swimming away releases the correction.
function P.board(s,body,eye,time,climbing)
    local edge=shaft.y-shaft.ry
    local last=s.climb
    if body.Y>edge+135 or math.abs(body.X-shaft.x)>75 or body.Z< -530 or body.Z> -301 then
        s.climb=nil
        return
    end
    local height=eye.Z
    if last then
        local dt=math.min(.1,math.max(0,time-last.time))
        local loss=climbing and 0 or (body.Z<last.z-150*dt and 120 or 10)*dt
        height=math.max(height,math.min(height+22,last.height-loss))
    end
    local weight=math.min(1,math.max(0,(-eye.Z-320)/28))
    eye.Z=eye.Z+(height-eye.Z)*weight
    eye.Y=eye.Y+math.max(0,edge+34-eye.Y)*weight
    s.climb={time=time,height=height,z=body.Z}
end

local function view(s,ship,m,pool,body)
    if not s.wet and not pool.guards then clearView(s) return end
    local cam=s.pawn.FirstPersonCameraComponent
    if not cam or not cam:IsValid() or not cam:IsActive() then clearView(s) return end
    local parent=cam:GetAttachParent()
    if not parent or not parent:IsValid() then clearView(s) return end
    if not s.camera or not s.camera:IsValid() or s.camera:GetAddress()~=cam:GetAddress() then
        clearView(s)
        local v=cam.RelativeLocation
        s.home={X=v.X,Y=v.Y,Z=v.Z}
        s.camera=cam
    end
    local socket=s.socket or cam:GetAttachSocketName()
    local source=s.head or parent
    if not source:IsValid() then clearView(s) return end
    local head=source:GetSocketTransform(socket,0)
    local p=m:InverseTransformLocation(ship,m:TransformLocation(head,s.home))
    local t=math.max(0,math.min(1,(-320-p.Z)/75,(p.Z+755)/100))
    if not s.wet then t=0 end
    t=t*t*(3-2*t)
    local x,y=p.X-shaft.x,p.Y-shaft.y
    local target={X=p.X+(limit(x,shaft.rx)-x)*t,Y=p.Y+(limit(y,shaft.ry)-y)*t,Z=p.Z}
    if s.wet and pool.clock then
        P.board(s,body,target,pool.clock:GetTimeSeconds(s.pawn),s.pawn:IsUsingLadder())
    elseif pool.guards then
        clearFittings(pool.guards,body,target)
    end
    if t==0 and target.X==p.X and target.Y==p.Y and target.Z==p.Z then
        if s.adjusted or s.hidden then clearView(s) else s.camera=nil end
        return
    end
    -- On deck as well as in water, shortening the camera arm can expose
    -- the inside of the suit. Restore exactly the meshes we changed as
    -- soon as the normal head position clears the guard.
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
    s.adjusted=true
    -- The movement tick advances the head animation before the next
    -- correction runs. Follow the capsule during the grab so that even
    -- that first frame uses the smoothed height. Sample the original
    -- socket above and restore it as soon as the lens clears the lip.
    local c=s.pawn.CapsuleComponent
    if s.climb and not s.head and cam.bUsePawnControlRotation
        and cam:K2_AttachToComponent(c,FName("None"),1,1,1,false) then
        s.head,s.socket=parent,socket
    end
    local base=s.head and c:K2_GetComponentToWorld() or head
    local offset=m:InverseTransformLocation(base,m:TransformLocation(ship,target))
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
        if state.wet and not wet then clearView(state) end
        state.wet=wet
        if state.wet then
            surface(state,p.Z)
        else
            releaseHeight(state)
        end
        view(state,ship,pool.math,pool,p)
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

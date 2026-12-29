-- The diving outlet belongs to the ship battery, not the disposable room.
-- Give native leads a stable endpoint even while the cut hull is loading.
local battery=require("sy_catalog").list[2]
local storage=require("sy_storage")
local flow=require("sy_flow")
local shaft=require("sy_moon_shaft")
local P={}
local active

-- Forward wall, 80 cm above the keel seam, away from the boarding ladder.
-- The liner is inset 2 cm. The socket heel sits on the raised gasket.
local mount={x=shaft.x+shaft.rx-6,y=shaft.y-51,z=-560,pitch=0,yaw=180}
function P.build(pool,bar)
    pool.powerPlate=function(parts)
        local x,y,z=mount.x,mount.y,mount.z
        parts[1]=bar(x+2,y,z,5,39,42,"rubber")
        parts[2]=bar(x,y,z,2,34,38,"steel")
        for _,s in ipairs({-1,1}) do
            parts[#parts+1]=bar(x,y+s*18,z,4,3,42,"yellow")
            parts[#parts+1]=bar(x-1.5,y,z+s*16,1,22,1,"guide")
        end
    end
end

local function present(v) return v and v:IsValid() end

function P.ready(pool)
    if not pool or not present(pool.shell) then return false,"Check moonpool access" end
    if not storage.resolve(pool.boat,battery) then return false,"Check ship battery" end
    return true
end

-- Block aiming through the closed hull. Keep the native resource port,
-- socket ID and any lead intact. Restore the original collision profiles.
local function access(port,open)
    if port.open==open or not present(port.socket) then return end
    local v=port.socket
    v:SetHiddenInGame(not open,true)
    v:SetCollisionEnabled(open and port.collision or 0)
    if present(port.mesh) then port.mesh:SetCollisionEnabled(open and port.meshCollision or 0) end
    port.open=open
end

function P.connected(pool)
    local p=pool and pool.power
    return p~=nil and present(p.socket) and p.socket:IsSocketConnectedOrHasCable()
end

-- From inside the cutout the native pointer can start inside the original
-- Vehicle collider. Only bridge a hit on that hull. Other equipment and
-- native socket prompts keep priority. The game still owns cable and cost.
function P.control(pool,pc,pawn,pressed,time)
    local port=pool and pool.power
    if not port or not port.open or not pool.pass or not pool.pass.wet
        or pool.pass.pawn~=pawn or pc.bShowMouseCursor or not present(port.socket) then return end
    local detector,cam=pawn.InteractiveDetectorPointerComponent,pc.PlayerCameraManager
    if not present(detector) or not detector.bAllowInteract or not present(cam) then return end
    local m,t=pool.math,pool.boat:GetTransform()
    local p=m:InverseTransformLocation(t,cam:GetCameraLocation())
    if p.X>=mount.x or math.abs(p.Y-shaft.y)>shaft.ry or p.Z>shaft.level then return end
    local d=m:InverseTransformDirection(t,m:GetForwardVector(cam:GetCameraRotation()))
    if d.X<=0 then return end
    local reach=(mount.x-p.X)/d.X
    if reach>200 or (p.Y+d.Y*reach-mount.y)^2+(p.Z+d.Z*reach-mount.z)^2>19^2 then return end
    local hit=detector:GetHoverResult().Component:get()
    if not present(hit) or hit:GetOwner()~=pool.boat then return end
    local v=port.socket
    local busy=v:IsSocketConnectedOrHasCable()
    if busy and pawn:IsGrabbingObject() then return end
    if port.nextUse and time<port.nextUse then return port.message end
    if pressed or pc:WasInputKeyJustPressed({KeyName=FName("E")})
        or pc:WasInputKeyJustPressed({KeyName=FName("Gamepad_FaceButton_Left")}) then
        port.nextUse=time+.45
        if busy then
            v:ReleaseSocketCable(pawn)
            port.message="Dive power   /   Disconnected"
        elseif v:ConnectCableToSocket(pawn)~=0 then
            port.message="Check electric cable"
        else
            port.message="Dive power"
        end
        return port.message
    end
    return busy and "E  /  X    Disconnect dive power" or "E  /  X    Connect dive power"
end

function P.update(pool)
    if pool.power then access(pool.power,pool.sealed==false) end
end

local function attach(b,pool,created)
    local a=storage.resolve(b,battery)
    if not a then return false,"Check ship battery" end
    local v=flow.bank(b,a,battery,"Moonpool",mount,created)
    if not active or active.socket~=v then
        local mesh=v.mesh
        active={socket=v,collision=v:GetCollisionEnabled(),mesh=mesh,
            meshCollision=present(mesh) and mesh:GetCollisionEnabled()}
    end
    if pool then
        pool.power=active
        if not pool.powerParts and pool.powerPlate then
            pool.powerParts={}
            pool.powerPlate(pool.powerParts)
        end
    end
    access(active,pool~=nil and pool.sealed==false)
    return true
end

function P.sync(b,owned,pool)
    if not b or not owned then
        if active then access(active,false) end
        if pool then pool.power=nil end
        return true
    end
    if pool then pool.powerUndo=nil end
    return attach(b,pool)
end

function P.install(pool)
    assert(P.ready(pool))
    pool.powerUndo={}
    return attach(pool.boat,pool,pool.powerUndo)
end

function P.rollback(pool)
    if not pool or not pool.powerUndo then return true end
    flow.undoBanks(pool.powerUndo)
    for _,v in ipairs(pool.powerParts or {}) do
        if present(v) then v:K2_DestroyComponent(pool.shell) end
    end
    pool.powerParts,pool.power,pool.powerUndo,active=nil,nil,nil,nil
    return true
end
return P

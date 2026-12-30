-- Native anchor state is authoritative for both the helm and local lever.
-- Open the hull first, seal the walking surface first on departure.
local power=require("sy_moon_power")
local stop=require("sy_moon_stop")
local surface=require("sy_moon_surface")
local shaft=require("sy_moon_shaft")
local G={}
local leverX,leverY=shaft.aft+40,-202
local function valid(v) return v and v:IsValid() end
local function clamp(v) return math.max(0,math.min(1,v)) end
local function ease(v)
    local t=clamp(v)
    return t*t*(3-2*t)
end

local function helm(boat)
    for _,button in ipairs(FindAllOf("BP_AnchorButton_C") or {}) do
        if valid(button) and button:GetAttachParentActor()==boat and valid(button.Switch) then
            local handle=button.Switch.ChildActor
            if valid(handle) then return handle end
        end
    end
end

local function collect(list,v)
    local p=v.RelativeLocation
    list[#list+1]={v=v,x=p.X,y=p.Y,z=p.Z}
end

function G.build(pool,part,bar,asset,ladder)
    local x,y,w,d=shaft.x,shaft.y,shaft.rx*2,shaft.ry*2
    local gate={cover={},rail={},button=helm(pool.boat)}
    pool.gate=gate
    for _,v in ipairs(ladder) do collect(gate.rail,v) end
    gate.floor=bar(x,y,-405,w,d,18)
    -- Steel shutters on a common carriage. Hide all parked geometry so
    -- it cannot show through the grating or the forward equipment bay.
    collect(gate.cover,bar(x,y,-405,w,d,13,"enamel"))
    for i=-1,1 do
        collect(gate.cover,part("deck",x+i*w/3,y,-400,w/3-1,d-2,9))
    end
    for _,side in ipairs({-1,1}) do
        collect(gate.cover,bar(x+side*(w/2-11),y,-395,5,d-18,1,"yellow"))
        collect(gate.cover,bar(x,y+side*(d/2-11),-395,w-23,5,1,"yellow"))
    end

    -- Display-only parts avoid adding a second persistent anchor module.
    -- This is the same pivot and swing as the boat's large lever assembly.
    bar(leverX-26,leverY,-253,17,59,98,"enamel")
    bar(leverX-17,leverY,-253,4,53,92,"steel")
    bar(leverX-14,leverY,-216,3,49,15,"rubber")
    bar(leverX-14,leverY,-290,3,49,15,"rubber")
    bar(leverX-11,leverY,-253,48,60,99)
    local kit=require("sy_kit")
    local function add(class,x,z,yaw)
        local q=pool.math:Conv_RotatorToQuaternion({Pitch=0,Roll=0,Yaw=yaw})
        local v=pool.shell:AddComponentByClass(asset("/Script/Engine."..class),false,{
            Translation={X=x,Y=leverY,Z=z},Rotation={X=q.X,Y=q.Y,Z=q.Z,W=q.W},
            Scale3D={X=1,Y=1,Z=1}},false)
        v:SetMobility(2)
        v:SetCollisionEnabled(0)
        v:SetGenerateOverlapEvents(false)
        return v
    end
    local function lever(path,x,yaw)
        local v=add("StaticMeshComponent",x,-253,yaw)
        assert(v:SetStaticMesh(asset("/Game/"..path.."."..path:match("[^/]+$"))))
        return v
    end
    lever(kit.leverBase,leverX-2,-90)
    gate.handle=lever(kit.lever,leverX,90)
    local function label(z,size)
        local t=add("TextRenderComponent",leverX-12.35,z,0)
        t:SetHorizontalAlignment(1)
        t:SetWorldSize(size)
        return t
    end
    label(-219,7):K2_SetText(FText("ANCHOR"))
    gate.sign=label(-293,5.5)
end

local function shift(list,dx,dz,visible)
    for _,p in ipairs(list) do
        p.v:SetVisibility(visible,false)
        if visible then p.v:K2_SetRelativeLocation({X=p.x+dx,Y=p.y,Z=p.z+dz},false,{},false) end
    end
end

local function paint(pool)
    local g=pool.gate
    local t=g.travel
    local open=t==1
    if g.last~=t then
        surface.setOpen(pool,ease(t/.46))
        local deck=ease((t-.46)/.43)
        shift(g.cover,(shaft.rx*2+3)*ease((deck-.12)/.88),-10*clamp(deck/.12),deck<1)
        shift(g.rail,0,-56*(1-ease((t-.89)/.11)),t>.89)
        if pool.sealed==nil or pool.sealed==open then
            pool.sealed=not open
            g.floor:SetCollisionEnabled(open and 0 or 3)
            pool.ladder:SetActorEnableCollision(open)
        end
        g.last=t
    end
    local status=open and "POOL OPEN" or t==0 and (g.down and "STEP CLEAR" or "SEALED")
        or g.down and "OPENING" or "CLOSING"
    if g.status~=status then
        g.sign:K2_SetText(FText(status))
        g.sign:SetTextRenderColor(open and {R=85,G=249,B=246,A=255} or {R=255,G=181,B=53,A=255})
        g.status=status
    end
    if g.angle~=g.throw then
        g.angle=g.throw
        g.handle:K2_SetRelativeRotation({Pitch=0,Yaw=90,Roll=-180*ease(g.throw)},false,{},false)
    end
end

function G.advance(g,down,occupied,dt,diver)
    local target=down and 1 or 0
    if g.travel==nil then
        g.travel,g.throw=target,target
        -- Travel is transient. Restore a floor under a standing player,
        -- but leave the shaft open around a swimmer or ladder user.
        if occupied then g.travel=diver and 1 or 0 end
    end
    local trip=occupied and g.travel==1 and not down
    down=down or trip
    g.down=down
    local direction=down and 1 or -1
    g.throw=clamp(g.throw+direction*dt/.28)
    -- A player standing on the sealed cover must step off before it moves.
    -- A swimmer or a climber in an open well takes priority over departure.
    if occupied and g.travel==1 then return trip end
    if down and occupied and g.travel<1 then
        g.travel=math.max(0,g.travel-dt/2.4)
    else
        g.travel=clamp(g.travel+direction*dt/2.4)
    end
    return false
end

local function mirror(pool,down,notify)
    local g=pool.gate
    if not valid(g.button) then g.button=helm(pool.boat) end
    if valid(g.button) and g.button:IsOnWithThreshold()~=down then
        g.button:SetValue(down and 1 or 0,not notify)
    end
end

function G.update(pool,pawn,time)
    local g,b=pool.gate,pool.boat
    local down=b.AnchorsDropped
    local dt=g.time and math.max(0,math.min(.1,time-g.time)) or 0
    g.time=time
    local occupied,diver=false,false
    if valid(pawn) and pawn~=b then
        local p=pool.math:InverseTransformLocation(b:GetTransform(),pawn:K2_GetActorLocation())
        local startup=g.travel==nil
        occupied=p.Z< -115 and p.Z>((startup or g.travel==1) and -743 or -395) and math.abs(p.X-shaft.x)<shaft.rx+8
            and math.abs(p.Y-shaft.y)<shaft.ry+8
        if startup and occupied then
            diver=p.Z<=-395 or pawn:IsSwimming() or pawn:IsUsingLadder()
        end
    end
    -- Native leads can reconnect several seconds after loading the hull.
    -- Reopen a shut gate for a late lead without overriding STEP CLEAR.
    local hold=not down and power.connected(pool)
    local old=g.down
    if G.advance(g,down or hold,occupied,dt,diver) or hold then
        stop.engage(b,true)
        mirror(pool,true,false)
    elseif old~=down then
        if down and old~=nil then stop.engage(b,true) end
        mirror(pool,down,false)
    end
    paint(pool)
end

function G.control(pool,pc,player,pressed,time)
    if not pool or not pool.pass or pool.pass.pawn~=player or pc.bShowMouseCursor
        or not valid(pool.boat) then return end
    local detector=player.InteractiveDetectorPointerComponent
    local camera=pc.PlayerCameraManager
    if not valid(detector) or not detector.bAllowInteract or not valid(camera) then return end
    local m,t=pool.math,pool.boat:GetTransform()
    local p=m:InverseTransformLocation(t,camera:GetCameraLocation())
    if p.X<=leverX or p.X>leverX+220 or math.abs(p.Y-leverY)>111 then return end
    local dir=m:InverseTransformDirection(t,m:GetForwardVector(camera:GetCameraRotation()))
    if dir.X>=0 then return end
    local reach=(leverX-p.X)/dir.X
    if reach>220 or math.abs(p.Y+dir.Y*reach-leverY)>25 or math.abs(p.Z+dir.Z*reach+253)>42 then return end
    local g=pool.gate
    if (not g.nextUse or time>=g.nextUse) and (pressed
        or pc:WasInputKeyJustPressed({KeyName=FName("E")})
        or pc:WasInputKeyJustPressed({KeyName=FName("Gamepad_FaceButton_Left")})) then
        g.nextUse=time+.45
        local b=pool.boat
        if b.AnchorsDropped and power.connected(pool) then return "Disconnect dive power" end
        local down=not b.AnchorsDropped
        -- Route the command through the existing helm button and use the
        -- boat's anchor functions if the button isn't streamed in.
        mirror(pool,down,true)
        if down then stop.engage(b,true)
        elseif b.AnchorsDropped then b:LiftAnchors() end
        g.down=b.AnchorsDropped
    end
    if power.connected(pool) then return "Disconnect dive power" end
    return pool.boat.AnchorsDropped and "E  /  X    Raise anchor" or "E  /  X    Drop anchor"
end
return G

-- Keep Voyage's healing station, reeled lead, recharge timer and HUD.
-- The station persists on the hull. Only the backing and pawn guard belong
-- to the temporary room, so refitting the room cannot refill the station.
local S=require("sy_state")
local med={}
local class="BP_Module_BotHealStation_C"
local path="/Game/Data/Assets/Modules/DA_Item_Module_Heal_Station.DA_Item_Module_Heal_Station"
local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end

local function key(b,a)
    local id=a.PersistentComponent.PersistentUniqueId
    if math.type(id)=="integer" and id~=0 then
        return S.hull(b,"Moonpool.Med")..(".Unit.%016x"):format(id)
    end
end

local function station(b)
    for _,a in ipairs(FindAllOf(class) or {}) do
        if valid(a) and a:GetAttachParentActor()==b then
            local id=key(b,a)
            if id and S.read(id)==1 then return a end
        end
    end
end

-- The native floor model faces +Y. Seat its back 3 cm inside the mounting
-- plate and leave a clear approach from the ladder, including its hose.
local function mount(a,x,y)
    local c=a.ModuleComponent
    assert(c:GetNumSockets()==1 and c.Sockets[1].Port.ResourceType==6,"Check health reel")
    a.bCollectable=false
    a.DestructibleObjectComponent.bIsDestructible=false
    local root=a.RootComponent
    root:SetSimulatePhysics(false)
    root:SetCollisionEnabled(1)
    root:SetRelativeScale3D({X=.79,Y=.53,Z=.79})
    root:K2_SetRelativeLocationAndRotation({X=x+22,Y=y,Z=-340},{Pitch=0,Yaw=-90,Roll=0},false,{},true)
end

local function spawn(b,x,y)
    local data=StaticFindObject(path)
    if not data:IsValid() then data=LoadAsset(path) end
    assert(data:IsValid(),"Health station unavailable")
    local sys=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local misc=StaticFindObject("/Script/Voyage.Default__VoyageMiscBlueprintFunctionLibrary")
    local xf={Translation=lib:TransformLocation(b:GetTransform(),{X=x+22,Y=y,Z=-340}),
        Rotation=lib:Conv_RotatorToQuaternion(b:K2_GetActorRotation()),Scale3D={X=1,Y=1,Z=1}}
    local result=misc:SpawnActorForItem(b:GetWorld(),sys:Conv_ObjectToSoftObjectReference(data),xf,
        {ItemCount=1},{bSimulatePhysics=false,bAwake=false,bResolveOverlaps=false,bForceAutoCollect=false,AutoCollectRadius=0})
    assert(result and #result==1,"Health station placement failed")
    return result[1]:get()
end

function med.install(b)
    local a
    return function(record)
        local trim=require("sy_moon_trim")
        assert(not station(b),"Health station already fitted")
        a=spawn(b,trim.medX,trim.medY)
        assert(valid(a) and a:GetClass():GetFName():ToString()==class,"Unexpected health station")
        a.RootComponent:SetCollisionEnabled(0)
        assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Check health station mount")
        local id=key(b,a)
        assert(id and S.read(id)==0 and a:GetAttachParentActor()==b,"Health station identity unavailable")
        mount(a,trim.medX,trim.medY)
        record(id,1)
        return true
    end,function()
        if valid(a) then a:K2_DestroyActor() end
        return true
    end
end

-- A saved component may stream in after its boat. Wait for the original
-- ID rather than creating a charged duplicate when the berth appears.
function med.sync(pool)
    if not pool or not pool.med or not pool.medMount then return end
    local m=pool.medMount
    if valid(m.actor) and m.actor:GetAttachParentActor()==pool.boat then return end
    local a=station(pool.boat)
    if a then
        mount(a,m.x,m.y)
        m.actor=a
    end
end

function med.build(pool,part,bar,asset,x,y)
    pool.medMount={x=x,y=y}
    med.sync(pool)
    bar(x+2,y,-245,9,101,205,"enamel")
    bar(x+20,y,-245,43,87,191)
end

-- The hull can intercept the native grab trace inside this compartment.
-- Start the station's own integrated data lead at its face. Voyage owns
-- the plug animation, charge, health ticks, sound and recharge timer.
local function reachable(pool,m,pawn)
    if not pool.pass or pool.pass.wet or pool.pass.pawn~=pawn or not valid(pawn)
        or not valid(m.actor) or m.actor:GetAttachParentActor()~=pool.boat then return false end
    local v,s=m.actor.VoyageModuleSocketView,pawn.ElectricSocket
    if not v:IsValid() or not s:IsValid() then return false end
    local p,q=s:K2_GetComponentLocation(),v:K2_GetComponentLocation()
    return (p.X-q.X)^2+(p.Y-q.Y)^2+(p.Z-q.Z)^2<=v.IntegratedCableLength^2
end

local function misc()
    return StaticFindObject("/Script/Voyage.Default__VoyageMiscBlueprintFunctionLibrary")
end

function med.remove(pool)
    local m=pool.medMount
    if not m or not m.lead then return end
    local c=m.lead
    m.lead,m.patient=nil,nil
    if valid(c) then
        misc():DisconnectCable(c,true)
        -- Disconnect clears the ports but can leave the unowned lead alive.
        if valid(c) then c:K2_DestroyActor() end
    end
end

local function connect(pool,m,pawn)
    local v,s=m.actor.VoyageModuleSocketView,pawn.ElectricSocket
    local reel=v.IntegratedCable
    if not reel:IsValid() or not reel.CableClass:IsValid() or not v:IsValidConnection(s) then return false end
    local t=pool.math:MakeTransform(v:K2_GetComponentLocation(),v:K2_GetComponentRotation(),{X=1,Y=1,Z=1})
    local g=pool.clock
    local c=g:BeginDeferredActorSpawnFromClass(m.actor,reel.CableClass,t,1,nil,0)
    if not valid(c) then return false end
    c.bIntegratedCable=true
    c.MaxLengthBase,c.MaxLength=v.IntegratedCableLength,v.IntegratedCableLength
    c.ItemsConsumed=0
    g:FinishSpawningActor(c,t,0)
    if not valid(c) then return false end
    m.lead,m.patient=c,pawn
    misc():ConnectCable(c,v,s)
    if valid(c) and c:IsConnected() then return true end
    med.remove(pool)
    return false
end

function med.frame(pool,pawn)
    local m=pool.medMount
    if not m or not m.lead then return end
    local c=m.lead
    if not valid(c) or not c:IsConnected() or m.patient~=pawn or not reachable(pool,m,pawn)
        or m.actor.VoyageModuleSocketView.ConnectionCable:get():GetAddress()~=c:GetAddress()
        or pawn.ElectricSocket.ConnectionCable:get():GetAddress()~=c:GetAddress() then
        med.remove(pool)
    end
end

function med.control(pool,pc,pawn,pressed,time)
    local m=pool and pool.medMount
    if not m or not pool.pass or pc.bShowMouseCursor then return end
    local detector,cam=pawn.InteractiveDetectorPointerComponent,pc.PlayerCameraManager
    if not detector:IsValid() or not detector.bAllowInteract or not cam:IsValid() then return end
    local lib,t=pool.math,pool.boat:GetTransform()
    local p=lib:InverseTransformLocation(t,cam:GetCameraLocation())
    if p.X<=m.x+41 or p.X>m.x+220 or math.abs(p.Y-m.y)>160 then return end
    local dir=lib:InverseTransformDirection(t,lib:GetForwardVector(cam:GetCameraRotation()))
    if dir.X>=0 then return end
    local reach=(m.x+41-p.X)/dir.X
    if reach>185 or math.abs(p.Y+dir.Y*reach-m.y)>42 or math.abs(p.Z+dir.Z*reach+245)>94 then return end
    local a=m.actor
    if not valid(a) then return "Heal station unavailable" end
    local v=a.VoyageModuleSocketView
    if not v:IsValid() then return "Heal station unavailable" end
    local function use()
        -- The key hook and frame poll can both see the same press.
        if m.lastUse and time-m.lastUse<.3 then return false end
        if pressed or pc:WasInputKeyJustPressed({KeyName=FName("E")})
            or pc:WasInputKeyJustPressed({KeyName=FName("Gamepad_FaceButton_Left")}) then
            m.lastUse=time
            return true
        end
    end
    if m.lead then
        if use() then med.remove(pool) return "Disconnected" end
        return "E  /  X    Disconnect"
    end
    if a.bIsCableConnected or v:IsSocketConnectedOrHasCable() then return end
    if not reachable(pool,m,pawn) then return "Heal station   /   Move closer" end
    if pawn:IsGrabbingObject() or pawn.ElectricSocket:IsSocketConnectedOrHasCable() then
        return "Heal station   /   Free chest socket"
    end
    local now,max={},{}
    if not pawn:GetHealth(now,max) or now.Health<=0 or now.Health>=max.MaxHealth then return "Health full" end
    if a.Charge<a.ConsumePerTick then return "Heal station   /   Recharging" end
    if use() then return connect(pool,m,pawn) and "Connected" or "Check heal cable" end
    return "E  /  X    Connect to heal"
end
return med

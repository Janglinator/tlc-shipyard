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

-- The native data reel remains usable. The station face also starts a
-- hands-free cycle with the same charge, rate and attribute as that reel.
local function available(pool,m,pawn)
    local a=m.actor
    if not pool.pass or pool.pass.wet or pool.pass.pawn~=pawn or not valid(pawn)
        or not valid(a) or a:GetAttachParentActor()~=pool.boat
        or a.bIsCableConnected or a.VoyageModuleSocketView:IsSocketConnectedOrHasCable() then return false end
    local p=pool.math:InverseTransformLocation(pool.boat:GetTransform(),pawn:K2_GetActorLocation())
    local dx=p.X-m.x-38
    return dx>0 and dx*dx+(p.Y-m.y)^2+(p.Z+237)^2<=a.VoyageModuleSocketView.IntegratedCableLength^2
end

local function health(pawn)
    local now,max={},{}
    if pawn:GetHealth(now,max) and now.Health>0 and max.MaxHealth>0 then
        return now.Health,max.MaxHealth
    end
end

function med.frame(pool,pawn,time)
    local m=pool.medMount
    if not m or not m.patient or time<m.nextTick then return end
    local a=m.actor
    local first=m.start
    local patient=m.patient
    m.patient=nil
    if patient~=pawn or not available(pool,m,pawn) then return end
    local hp,max=health(pawn)
    if not hp or hp>=max or a.Charge<a.ConsumePerTick then return end
    local gain=math.min(max-hp,max*a.PercentageChange)
    if gain<=0 or not pawn.SurvivalComponent:ChangeAttributeValue(a.Attribute,gain) then return end
    a:SetCharge(math.max(0,a.Charge-a.ConsumePerTick))
    a:BeginTick() -- resume native regeneration even if the player leaves
    if hp+gain<max and a.Charge>=a.ConsumePerTick then
        m.patient,m.nextTick,m.start=pawn,time+a.IntervalTime,false
    end
    if first then
        local mix=require("sy_audio")(a)
        mix.play("heal",a:K2_GetActorLocation(),"Audio/SFX/World/Systems/Sys_HealStation/SW_Sys_HealStation_HealthBeep",.45,1,850)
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
    local hit=detector:GetHoverReference()
    if hit and hit:IsValid() and hit:GetAddress()==a.VoyageModuleSocketView:GetAddress() then return end
    if a.bIsCableConnected or a.VoyageModuleSocketView:IsSocketConnectedOrHasCable() then return end
    if not available(pool,m,pawn) then return "Heal station   /   Move closer" end
    local hp,max=health(pawn)
    if not hp or hp>=max then return "Health full" end
    if a.Charge<a.ConsumePerTick then return "Heal station   /   Recharging" end
    if not m.patient and (pressed or pc:WasInputKeyJustPressed({KeyName=FName("E")})
        or pc:WasInputKeyJustPressed({KeyName=FName("Gamepad_FaceButton_Left")})) then
        m.patient,m.nextTick,m.start=pawn,time,true
        med.frame(pool,pawn,time)
    end
    return m.patient and "Healing" or "E  /  X    Heal"
end
return med

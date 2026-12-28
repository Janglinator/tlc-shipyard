-- Both hatches open one persistent Voyage container. Inventory, weight,
-- stack metadata, transfers and saving stay entirely in the native game.
local S=require("sy_state")
local order=require("sy_cargo_order")
local ports=require("sy_cargo_ports")
local C={}
local hold,ship,nextOpen
local class="BP_Inventory_PlayerBox_Small_C"
local path="/Game/Data/Assets/Items/DA_Item_PlayerBoxSmall.DA_Item_PlayerBoxSmall"

local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
local function key(b,a)
    local id=a.VoyagePersistentActor.PersistentUniqueId
    if math.type(id)=="integer" and id~=0 then
        return S.hull(b,"Cargo")..(".Box.%016x"):format(id)
    end
end
local function belongs(b,a)
    if not valid(a) or a:GetAttachParentActor()~=b then return false end
    local k=key(b,a)
    return k and S.read(k)==1
end
local function resolve(b)
    if ship==b and belongs(b,hold) then return hold end
    for _,a in ipairs(FindAllOf(class) or {}) do
        if belongs(b,a) then return a end
    end
end

local function isolate(a)
    -- Disable contact before attaching. Even a single simulation step
    -- inside the bulkhead can send an impulse through the whole boat.
    a:SetActorEnableCollision(false)
    a:SetActorHiddenInGame(true)
    a.VoyageDestructibleObject.bIsDestructible=false
    a.VoyageDynamicCollision.bAutoWeld=false
    a.RootComponent:SetSimulatePhysics(false)
    a.RootComponent:SetCollisionEnabled(0)
    for _,o in ipairs({a.VoyageDynamicCollision,a.BP_BuoyancyComponent,a.BP_DynamicWavesComponent}) do
        if o:IsValid() then o:Deactivate() o:SetComponentTickEnabled(false) end
    end
end
local function resize(c,limit)
    if c:GetCurrentMaxWeightLimit()==limit then return true end
    local count=c:GetTotalNumItems()
    c:SetMaxWeightLimit(limit)
    return c:GetCurrentMaxWeightLimit()==limit and c:GetTotalNumItems()==count
end
local function spawn(b)
    local data=StaticFindObject(path)
    if not data:IsValid() then data=LoadAsset(path) end
    assert(data:IsValid(),"Small container unavailable")
    local sys=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local misc=StaticFindObject("/Script/Voyage.Default__VoyageMiscBlueprintFunctionLibrary")
    -- The backing object lives inside the steel between cabin faces.
    -- The two independently fitted hatch meshes supply its visible shell.
    local xf={Translation=lib:TransformLocation(b:GetTransform(),{X=-370,Y=201,Z=244}),
        Rotation=lib:Conv_RotatorToQuaternion(b:K2_GetActorRotation()),Scale3D={X=.05,Y=.05,Z=.05}}
    local result=misc:SpawnActorForItem(b:GetWorld(),sys:Conv_ObjectToSoftObjectReference(data),xf,
        {ItemCount=1},{bSimulatePhysics=false,bAwake=false,bResolveOverlaps=false,bForceAutoCollect=false,AutoCollectRadius=0})
    assert(result and #result==1,"Hold installation failed")
    return result[1]:get()
end

function C.supported(b,mark)
    if not order.capacity(mark) or mark~=order.mark(b)+1 then return false,"Check hold mark" end
    if mark>1 then
        local a=resolve(b)
        if not a or a.VoyageInventoryWeightLimited:GetCurrentMaxWeightLimit()~=order.capacity(mark-1) then
            return false,"Hold inventory unavailable"
        end
    end
    return ports.ready(b)
end

function C.install(b,mark)
    local a,before,weight
    return function(record)
        if mark==1 then
            a=spawn(b)
            assert(valid(a) and a:GetClass():GetFName():ToString()==class,"Unexpected container")
            isolate(a)
            assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Hold attachment failed")
            local id=key(b,a)
            assert(id and S.read(id)==0 and a:GetAttachParentActor()==b,"Hold identity unavailable")
            local c=a.VoyageInventoryWeightLimited
            assert(c:GetTotalNumItems()==0,"Hold must be empty")
            c:SetInventoryName(FText("Cargo hold"))
            -- The fabricator and food processor already query this chest.
            -- Use the stock Proximity setting once, then honor player edits.
            c:SetAllowNearbyQueries(true)
            assert(c:AllowNearbyQueries(),"Cargo proximity unavailable")
            record(id,1)
        else
            a=assert(resolve(b),"Existing hold unavailable")
        end
        local c=a.VoyageInventoryWeightLimited
        before,weight=c:GetCurrentMaxWeightLimit(),c:GetTotalWeight()
        if mark>1 and before~=order.capacity(mark-1) then return false end
        return resize(c,order.capacity(mark)) and c:GetTotalWeight()==weight
    end,function()
        if mark==1 then
            if valid(a) then a:K2_DestroyActor() end
            return true
        end
        if not before then return true end
        return valid(a) and resize(a.VoyageInventoryWeightLimited,before)
            and a.VoyageInventoryWeightLimited:GetTotalWeight()==weight
    end
end

function C.sync(b)
    local mark=valid(b) and order.mark(b) or 0
    if mark==0 then
        if ship then ports.sync(nil) end
        hold,ship,nextOpen=nil,nil,nil
        return true
    end
    local a=resolve(b)
    local limit=order.capacity(mark)
    -- Never replace a missing hold with an empty chest or adopt a
    -- player-built chest. Wait for the original actor on streamed loads.
    if a and limit and (a~=hold or b~=ship) then isolate(a) end
    if not a or not limit or not resize(a.VoyageInventoryWeightLimited,limit) then
        ports.sync(nil)
        hold,ship,nextOpen=nil,nil,nil
        return false,a and "Cargo capacity mismatch" or "Cargo hold missing. Check save."
    end
    hold,ship=a,b
    ports.sync(b,mark,limit.." kg")
    return true
end

function C.frame(pc,player,pressed,time)
    if not valid(hold) or not valid(ship) or hold:GetAttachParentActor()~=ship then return end
    -- E also closes the stock inventory. Let that input finish before
    -- accepting another press, even if the reticle still hits the hatch.
    if pc.bShowMouseCursor then nextOpen=time+.2 return end
    if not ports.focus(pc,player) then return end
    local c=hold.VoyageInventoryWeightLimited
    if not pressed and (not nextOpen or time>=nextOpen)
        and (pc:WasInputKeyJustPressed({KeyName=FName("E")})
        or pc:WasInputKeyJustPressed({KeyName=FName("Gamepad_FaceButton_Left")}))
        and hold.IsClosed and hold.InteractEnabled and not hold.IsLocked
        and S.check() and belongs(ship,hold) then
        nextOpen=time+.4
        pc:OnPlayerInteraction(hold,hold.InteractiveObject)
    end
    return ("E   Cargo hold     %.1f / %d kg     Crafting: %s"):format(
        c:GetTotalWeight(),c:GetCurrentMaxWeightLimit(),c:AllowNearbyQueries() and "On" or "Off")
end
return C

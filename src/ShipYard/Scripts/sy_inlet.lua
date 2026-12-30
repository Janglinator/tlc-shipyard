-- Native wall outlet, input-only electric socket and its captive lever.
-- The standard room circuit continuously consumes its buffer. Isolate that
-- consumer and draw the starter's finite bill from this socket's graph.
local G=require("sy_geometry")
local S=require("sy_state")
local R=require("sy_repair")
local P={}
-- EModuleResourceRemovalType.Transfer. Consumption (0) applies character
-- efficiency perks and can debit as little as half the requested amount.
local transfer=2

-- The starter bypasses continuous room consumption, so Voyage doesn't
-- publish its transfer to the hose. Use the cable's own visual/audio
-- override. Positive flow is into A, negative into B. Leave other
-- overrides alone and release our previous lead even after unplugging.
local function stopFlow(s)
    local c=s.starterCable
    if c and c:IsValid() and not c:IsActorBeingDestroyed() and c.ForcedFlow==s.starterFlow then
        c.ForcedFlow=0
    end
    s.starterCable,s.starterFlow=nil,nil
end

local function showFlow(s,x,rate)
    local c=x.ConnectionCable:get()
    if not c:IsValid() or c:IsActorBeingDestroyed() or not c:IsConnected() or c.ForcedFlow~=0 then return end
    local a,b=c.CachedSocketA,c.CachedSocketB
    if not a:IsValid() or not b:IsValid() then return end
    if b:GetAddress()==x:GetAddress() then rate=-rate
    elseif a:GetAddress()~=x:GetAddress() then return end
    c.ForcedFlow=rate
    s.starterCable,s.starterFlow=c,c.ForcedFlow
end

local function spawn(s)
    local path="/Game/Data/Assets/Modules/DA_Item_Module_RoomOutlet.DA_Item_Module_RoomOutlet"
    local data=StaticFindObject(path)
    if not data:IsValid() then data=LoadAsset(path) end
    assert(data:IsValid(),"Room outlet unavailable")
    local sys=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local misc=StaticFindObject("/Script/Voyage.Default__VoyageMiscBlueprintFunctionLibrary")
    local q=math.sqrt(.5)
    local result=misc:SpawnActorForItem(s.world,sys:Conv_ObjectToSoftObjectReference(data),
        {Translation=G.at(-42,-4445,100),Rotation={X=0,Y=0,Z=q,W=q},Scale3D={X=1,Y=1,Z=1}},
        {ItemCount=1},{bSimulatePhysics=false,bAwake=false,bResolveOverlaps=false,bForceAutoCollect=false,AutoCollectRadius=0})
    assert(result and #result==1,"Room outlet placement failed")
    return result[1]:get()
end

local function controls(a)
    if not a or not a:IsValid() or a:IsActorBeingDestroyed() then return end
    local c,child=a.ModuleComponent,a.ChildActor_Lever
    if not c:IsValid() or not child:IsValid() or #c.Sockets~=1 then return end
    local x,l=c.Sockets[1],child.ChildActor
    if not x:IsValid() or not l:IsValid() or l:IsActorBeingDestroyed() or x.Port.ResourceType~=0 then return end
    return x,l
end

local function bind(s)
    local a=s.inlet
    local x,l=controls(a)
    if x and s.lever and s.lever:IsValid() and l:GetAddress()==s.lever:GetAddress() then return x,l end
    s.inlet,s.lever,s.released,s.lockAt=nil,nil,nil,nil
    s.wired,s.feeding=false,false
    a=nil
    -- Native equipment persists across visits, even if the hall unloads.
    -- Avoid duplicating a previously issued module while it is streaming.
    for _,o in ipairs(FindAllOf("BP_Module_RoomOutlet_C") or {}) do
        if o:IsValid() and not o:IsActorBeingDestroyed() and o:GetWorld():GetAddress()==s.world:GetAddress() then
            local p=o:K2_GetActorLocation()
            if math.abs(p.X-469958)<25 and math.abs(p.Y-81555)<25 and math.abs(p.Z-100)<25 then
                a=o
                break
            end
        end
    end
    if not a or not a:IsValid() or a:IsActorBeingDestroyed() then
        if S.read("Inlet")~=0 then return end
        a=spawn(s)
        assert(a:IsValid())
        S.set("Inlet",1)
    end
    x,l=controls(a)
    if not x then return end
    a.bCollectable=false
    a.DestructibleObjectComponent.bIsDestructible=false
    a.ModuleComponent:SetReceiveResourcesState(false)
    l.bFollowParentModuleState=false
    s.inlet,s.lever=a,l
    return x,l
end

local function draw(s,socket,wh,dt)
    local sources={}
    socket:GetReachableModules(sources,1) -- upstream, through cable extenders
    local allowance=math.min(1000-wh,50*dt+(s.fraction or 0))
    local due=math.floor(allowance)
    s.fraction=allowance-due
    local taken,refused=0,nil
    for _,v in ipairs(sources) do
        if taken==due then break end
        local c=v:get()
        if c:IsValid() and c:GetOwner():IsValid() and not c:GetOwner():IsActorBeingDestroyed() then
            local before=c:GetResourceAmount(0)
            local n=math.min(due-taken,math.floor(c:GetShareableResourceAmount(0)),math.floor(before))
            local id=c:GetAddress()
            if s.refused and s.refused[id] then
                -- Don't retry a rejected transfer every frame. If the
                -- source goes away (even behind a splitter) forget it.
                refused=refused or {}
                refused[id]=true
            elseif n>0 then
                -- Reconcile one source at a time on the game thread. Stop on
                -- unexpected native results instead of retrying a partial debit.
                local old=wh+taken
                local ok,err=pcall(function()
                    c:RemoveResource(0,n,transfer)
                    local debit=before-c:GetResourceAmount(0)
                    if debit==0 then return end
                    if math.abs(debit-n)>=.01 then
                        if debit>0 then c:ForceAddResource(0,debit) end
                        assert(math.abs(c:GetResourceAmount(0)-before)<.01,"Starter refund failed")
                        refused=refused or {}
                        refused[id]=true
                        return
                    end
                    S.set("Charge",old+n)
                    taken=taken+n
                end)
                if not ok then
                    s.feedFault,s.feeding=true,false
                    if S.read("Charge")==old and c:IsValid() then
                        local debit=before-c:GetResourceAmount(0)
                        if debit>0 then c:ForceAddResource(0,debit) end
                    end
                    error(err)
                end
            end
        end
    end
    if due>0 then
        s.feeding=taken>0
        s.refused=refused
    end
    return wh+taken
end

function P.update(s,p,time,dt)
    stopFlow(s)
    local where=p:K2_GetActorLocation()
    if (where.X-470000)^2+(where.Y-86000)^2>12000^2 then return end
    local game=FindFirstOf("VoyageGameStateSubsystem")
    if not game:IsValid() or game:HasPendingSaveGame() then return end
    local x,l=bind(s)
    local online=S.read("Level")>0
    R.update(s,online)
    if not x then return end
    local wh=S.read("Charge")
    s.wired=x:IsSocketConnected()
    if not s.wired then s.refused=nil end
    local restored=S.read("Rail")==1 and S.read("Engineering")==1 and S.read("Switch")==1
    if not online and restored and wh<1000 and s.wired and not s.feedFault then
        local before=wh
        wh=draw(s,x,wh,dt)
        if wh>before and wh<1000 and dt>0 then showFlow(s,x,(wh-before)/dt) end
    else s.feeding=false s.fraction=0 end
    local ready=wh==1000 and restored
    -- Wait for the native mechanical action to finish. A lever that
    -- happened to be up in an older save cannot commission a new yard.
    if not online and ready and s.released and l:IsOn() then
        S.set("Level",1)
        online=true
        s.animate(time)
    end
    local release=ready and not online and not l:IsOn()
    if s.released~=release then
        s.released=release
        l.IsLocked=false
        if online and not l:IsOn() then l:TurnON()
        elseif not online and l:IsOn() then l:TurnOFF() end
        l:ToggleInteract(release)
        s.lockAt=time+.45
    end
    -- A saved outlet can restore its ON target after bind. TurnOFF may
    -- be ignored once interaction is disabled. Seat the handle before
    -- arming it, even if the bank filled during the reset.
    if not online and not release and l:IsOn() and (not s.lockAt or time>=s.lockAt) then
        l.IsLocked=false
        l:SetValue(0,true)
        l.IsLocked=true
        s.lockAt=nil
    elseif s.lockAt and time>=s.lockAt then
        l.IsLocked=not release
        s.lockAt=nil
    end
end

return P

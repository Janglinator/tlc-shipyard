local S=require("sy_state")
local K=require("sy_catalog")
local P=require("sy_preview")
local stock=require("sy_diesel")
local boat=require("sy_boat")
local trim=require("sy_cradle")
local D={}
-- Native resource, unmodified capacity, fixture class and item suffix.
local spec={
    Diesel={16,2000}, Battery={0,6000},
    Petrol={1,500,"Petrol_Barrel","PetrolTank"},
    Fresh={4,500,"Fresh_Water_Barrel","WaterTank"},
    Salt={3,200,"Salt_Water_Barrel","SaltWaterTank"},
    Oxygen={11,500,"Oxygen_SmallContainer","O2tank"},
    Methane={10,500,"Methane_SmallContainer","MethaneTank"},
    CO2={17,500,"CarbonDioxide_Small_Container","CO2Tank"},
    Oil={2,500,"Oil_Barrel","OilTank"}
}
local byClass={}
for _,r in ipairs(K.list) do
    local kind=spec[r.id][3]
    if kind then byClass["BP_Module_"..kind.."_C"]=r end
end

function D.mark(b,r) return S.read(S.hull(b,r.id)) end

local function portKey(a)
    local id=a.PersistentComponent.PersistentUniqueId
    if id~=0 then return ("Port.%016x"):format(id) end
end
local function resize(a,r,total,prior)
    local c=a.ModuleComponent
    local t,base=table.unpack(spec[r.id],1,2)
    assert(c:IsValid() and c:GetPrimaryResourceType()==t,"Wrong store")
    local before=c:GetResourceAmount(t)
    local key=FName("ShipYard.Capacity")
    if c:GetMaxResourceAmount(t)~=total then
        assert(c:GetMaxResourceAmount(t)==(prior or base),"Capacity conflict")
        if total==base then c:RemoveExtraCapacity(key)
        else c:SetExtraCapacity(key,t,total-base) end
    end
    return c:GetMaxResourceAmount(t)==total and c:GetResourceAmount(t)==before
end

local function restorePort(a,r)
    if not a:IsValid() or a:IsActorBeingDestroyed() then return end
    local key=portKey(a)
    if not key then return end
    local mark=S.read(key)
    if mark==0 then return end
    assert(S.check())
    assert(K.marks[mark] and S.read("Schema")==1,"Invalid installation")
    a.DestructibleObjectComponent.bIsDestructible=false
    assert(resize(a,r,K.capacity(r,mark)))
end

function D.observe()
    stock.observe(resize)
    -- Player-built modules receive their persistent ID after BeginPlay.
    -- Resolve by ID on the first game thread update. Do not match by name.
    RegisterBeginPlayPostHook(function(param)
        local a=param:get()
        local r=byClass[a:GetClass():GetFName():ToString()]
        if not r then return end
        local timer
        timer=LoopInGameThreadAfterFrames(1,function()
            CancelDelayedAction(timer)
            local ok,err=pcall(restorePort,a,r)
            if not ok then print("[ShipYard] Socket restore failed: "..tostring(err).."\n") end
        end)
    end)
end

-- Only cache a positive match. Never trust the same class, an old actor
-- reference or a nearby player tank as a substitute for the journalled ID.
local matched={}
local function attached(a,b,r)
    return a and a:IsValid() and byClass[a:GetClass():GetFName():ToString()]==r
        and not a:IsActorBeingDestroyed() and a:GetAttachParentActor()==b
end
function D.resolve(b,r)
    local a=matched[r.id]
    if r.stock>0 then
        if stock.matches(a,b,r) then return a end
        matched[r.id]=stock.resolve(b,r)
        return matched[r.id]
    end
    local key=S.hull(b,r.id)
    local code=S.read(key..".Mount")
    if code==0 then return end
    local function owns(v)
        local id=attached(v,b,r) and portKey(v)
        return id and S.read(id)>0 and S.read(key.."."..id)==code
    end
    if owns(a) then return a end
    matched[r.id]=nil
    local class="BP_Module_"..spec[r.id][3].."_C"
    for _,v in ipairs(FindAllOf(class) or {}) do
        if owns(v) then matched[r.id]=v return v end
    end
end

-- Keep the actual storage module for native flow and save/load. Its body
-- cannot collide or be targeted. Only the dedicated socket remains interactive.
local function isolate(a)
    a.bCollectable=false
    a.DestructibleObjectComponent.bIsDestructible=false
    local dyn=a.VoyageDynamicCollision
    if dyn and dyn:IsValid() then dyn.bAutoWeld=false end
    a.RootComponent:SetSimulatePhysics(false)
    a.RootComponent:SetCollisionEnabled(0)
    for _,id in ipairs({"VoyageDynamicCollision","BP_BuoyancyComponent","BP_DynamicWavesComponent"}) do
        local c=a[id]
        if c and c:IsValid() then c:Deactivate() c:SetComponentTickEnabled(false) end
    end
end

local function fixture(b,r,f,remember)
    local id="DA_Item_Module_Portable"..spec[r.id][4]
    local path="/Game/Data/Assets/Modules/"..id.."."..id
    local data=StaticFindObject(path)
    if not data:IsValid() then data=LoadAsset(path) end
    assert(data:IsValid(),"Missing port")
    local sys=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local mathlib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local misc=StaticFindObject("/Script/Voyage.Default__VoyageMiscBlueprintFunctionLibrary")
    local xf={Translation=mathlib:TransformLocation(b:GetTransform(),{X=f.x,Y=f.y,Z=f.z}),
        Rotation=mathlib:Conv_RotatorToQuaternion(b:K2_GetActorRotation()),Scale3D={X=1,Y=1,Z=1}}
    local result=misc:SpawnActorForItem(b:GetWorld(),sys:Conv_ObjectToSoftObjectReference(data),xf,
        {ItemCount=1},{bSimulatePhysics=false,bAwake=false,bResolveOverlaps=false,bForceAutoCollect=false,AutoCollectRadius=0})
    assert(result and #result==1,"Port placement failed")
    local a=result[1]:get()
    assert(a:IsValid(),"Port unavailable")
    remember(a)
    assert(byClass[a:GetClass():GetFName():ToString()]==r and portKey(a),"Port identity failed")
    local c=a.ModuleComponent
    local t=spec[r.id][1]
    assert(c:GetResourceAmount(t)==0 and c:GetNumSockets()==1 and c.Sockets[1].Port.ResourceType==t
        and c.Sockets[1].Port.Type==0,"Port mismatch")
    isolate(a)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Cannot secure fitting")
    assert(a:GetAttachParentActor()==b,"Mount failed")
    trim.mount(b,r,a,f)
end

function D.install(b,q,fit,near,site,time)
    local r=q.resource
    local key=S.hull(b,r.id)
    local old=q.mark-1
    local fresh=old==0 and r.stock==0
    local a,created,original
    local ok,why=S.buy(key,q.cost,function()
        if b~=boat() or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        local valid,msg=K.allowed(q,D.mark(b,r),S.read("Level"),K.skill(r),true)
        if not valid then return false,msg end
        if fresh then
            if S.read(key..".Mount")~=0 then return false,"Check existing store" end
            local clear,reason,position=P.check(b,r)
            fit=position
            return clear,reason
        end
        a=D.resolve(b,r)
        if not a then return false,"Check store" end
        local c,t=a.ModuleComponent,spec[r.id][1]
        original=c:GetResourceAmount(t)
        return original>=0 and original<=q.before and c:GetMaxResourceAmount(t)==q.before,"Check store"
    end,function(record)
        if fresh then
            fixture(b,r,fit,function(actor) a,created=actor,true end)
            record(S.hull(b,"Trunk")..".Route",fit.route)
            require("sy_trunk").connect(b,fit.route,r,a)
            local mount=fit.index
            record(key..".Mount",mount)
            record(key.."."..portKey(a),mount)
        end
        if r.stock==0 then record(portKey(a),q.mark) end
        return resize(a,r,q.total,not fresh and q.before or nil)
    end,function()
        if created then
            a:K2_DestroyActor()
            return not a:IsValid() or a:IsActorBeingDestroyed()
        end
        if fresh then return true end
        -- A failed resize may itself have changed the stored amount.
        -- Never shrink around a surplus or treat a loss as the new baseline.
        local c,t=a.ModuleComponent,spec[r.id][1]
        return c:GetResourceAmount(t)==original and resize(a,r,q.before,q.total)
            and c:GetResourceAmount(t)==original
    end,old,q.mark)
    if not ok then return why end
    site.animate(time,b,a)
    return r.label.." Mk "..K.marks[q.mark].." fitted"
end

local waiting={}
function D.verify()
    local b=boat()
    if not b or b:GetModuleMaxResources(16)==0 then
        waiting,matched={},{}
        return true
    end
    local flow=require("sy_flow")
    local stores={}
    for i,r in ipairs(K.list) do
        local mark=D.mark(b,r)
        if mark~=0 or r.stock>0 then
            local a=D.resolve(b,r)
            local msg=r.label.." mismatch. Restore backup."
            if mark<0 or not K.marks[mark] and mark~=0 then return false,msg end
            if not a then
                -- On travel the hull is registered before every module has
                -- its persistent ID. Suspend orders until the exact ID returns.
                local pending=waiting[r.id]
                if not pending or pending.b~=b then pending={b=b,tries=0} waiting[r.id]=pending end
                pending.tries=pending.tries+1
                if pending.tries<=20 then return false end
                return false,r.label.." missing. Check save."
            end
            waiting[r.id]=nil
            local t=spec[r.id][1]
            if r.stock==0 then
                if S.read(portKey(a))~=mark then return false,msg end
                local c=a.ModuleComponent
                if c:GetMaxResourceAmount(t)~=K.capacity(r,mark) then restorePort(a,r) end
                local f=P.layout(r,S.read(S.hull(b,r.id)..".Mount"))
                if not f or c.Sockets[1].Port.ResourceType~=t or c.Sockets[1].Port.Type~=0 then
                    return false,msg
                end
                if not trim.ready(a,r) then
                    isolate(a)
                    trim.mount(b,r,a,f)
                end
            end
            flow.restore(b,r,a)
            if r.stock==0 and not flow.valid(a,r) then return false,msg end
            if a.ModuleComponent:GetMaxResourceAmount(t)~=K.capacity(r,mark) then return false,msg end
            stores[i]=a
        end
    end
    return true,nil,stores
end
return D

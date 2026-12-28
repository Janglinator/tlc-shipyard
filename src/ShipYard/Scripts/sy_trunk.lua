-- One paid, recessed run. Each resource owns one native virtual junction.
-- Its first and second permanent socket IDs appear at opposite banks.
local S=require("sy_state")
local K=require("sy_catalog")
local storage=require("sy_storage")
local boat=require("sy_boat")
local F=require("sy_trunk_fit")
local mount=require("sy_mount")
local T={list={{id="Trunk",label="Universal trunk",installed="Cabin / Workshop"}}}
local channels={
    Diesel={"Fuel",16},Battery={"Electricity",0},Petrol={"Fuel",1},
    Fresh={"Water",4},Salt={"Water",3},Oxygen={"Gas",11},
    Methane={"Gas",10},CO2={"Gas",17},Oil={"Fuel",2}
}
local function key(b) return S.hull(b,"Trunk") end
local function identity(a)
    local id=a.PersistentComponent.PersistentUniqueId
    if id~=0 then return (".%016x"):format(id) end
end
local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
function T.mark(b) return S.read(key(b)) end
function T.quote(r,m)
    if m~=1 then return end
    return {kind="trunk",resource=r,level=5,mark=1,title="Universal trunk",
        rate="9 paired lines",hint="10 L/s each   +   500 kW",
        cost={{"AlloyFrame",4},{"ConnectorPorts",18},{"AdvancedAlloyMesh",4},
            {"LogicChip",3},{"Plastic",18},{"Copper",12}}}
end
function T.allowed(b,r,q)
    if not b or S.read("Level")<5 or T.mark(b)~=0 or not q or q.resource~=T.list[1] then
        return false,"Check trunk order"
    end
    local route,reason=F.fit(b)
    return route~=nil,reason,route
end

-- A virtual junction has neutral trim and a blank resource badge. Copy
-- only those two material slots from the matching tank, leaving the
-- junction's mesh, cable state, socket IDs and resource routing intact.
local function dress(b,a,i)
    local r=K.list[i]
    if r.id=="Battery" then return true end -- already marked, different mesh
    local tank=storage.resolve(b,r)
    if not tank then return false end
    local src=tank.ModuleComponent.Sockets[1]
    if not src or src.Port.ResourceType~=channels[r.id][2] then return false end
    local m=src.mesh
    if not m:IsValid() or m:GetNumMaterials()<3 then return false end
    local trim,icon=m:GetMaterial(0),m:GetMaterial(2)
    if not trim:IsValid() or not icon:IsValid() then return false end
    for n=1,2 do
        local dst=a.ModuleComponent.Sockets[n].mesh
        if not dst:IsValid() or dst:GetNumMaterials()<3 then return false end
        dst:SetMaterial(0,trim)
        dst:SetMaterial(2,icon)
    end
    return true
end
local waiting,cursor={},0
local function refresh(b,a,i)
    local ok,done=pcall(dress,b,a,i)
    waiting[i]=ok and not done or nil
    if not ok then print("[ShipYard] Trunk badge skipped: "..tostring(done).."\n") end
end

local function configure(b,a,index,i)
    local r=K.list[i]
    local kind,t=table.unpack(channels[r.id])
    local c=a.ModuleComponent
    assert(c:GetNumSockets()==4 and c:GetItemData():GetFName():ToString()=="DA_Cable_Extender_"..kind,
        "Check trunk junction")
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    a.DestructibleObjectComponent.bIsDestructible=false
    local button=a.Button.ChildActor
    if button:IsValid() then
        button:SetActorHiddenInGame(true)
        button:SetActorEnableCollision(false)
    end
    a.RootComponent:SetVisibility(false,false)
    a.RootComponent:SetCollisionEnabled(0)
    local limit=t==0 and 500000 or 36000
    for n=1,4 do
        local s=c.Sockets[n]
        local p=s.Port
        assert(s.bIsVirtual and #p.AdditionalAcceptedResourceTypes==0,"Check trunk filter")
        p.ResourceType=t
        p.bMatchByResourceCategory=false
        p.bIgnoreCableBandwidth=false
        p.Bandwidth.Input,p.Bandwidth.Output=limit,limit
        if n<=2 then
            local loc,rot=mount.pose(b,F.slot(index,i,n))
            local offset=lib:GreaterGreater_VectorRotator({X=5,Y=0,Z=0},rot)
            s:K2_SetWorldLocationAndRotation({X=loc.X+offset.X,Y=loc.Y+offset.Y,Z=loc.Z+offset.Z},
                lib:ComposeRotators({Pitch=0,Yaw=-90,Roll=0},
                    lib:ComposeRotators({Pitch=90,Yaw=0,Roll=0},rot)),false,{},true)
            assert(s:GetSocketBandwidth(t).Input==limit and s:GetSocketBandwidth(t).Output==limit)
        else
            s:SetHiddenInGame(true,true)
            s:SetVisibility(false,true)
            s:SetCollisionEnabled(0)
            if s.mesh:IsValid() then s.mesh:SetCollisionEnabled(0) end
        end
    end
    refresh(b,a,i)
end

local loaded={}
local function channel(b,index,i,record,created)
    local r=K.list[i]
    local id="DA_Cable_Extender_"..channels[r.id][1]
    local path="/Game/Data/Assets/Cable/"..id.."."..id
    local data=StaticFindObject(path)
    if not data:IsValid() then data=LoadAsset(path) end
    assert(data:IsValid(),"Missing junction")
    local sys=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local misc=StaticFindObject("/Script/Voyage.Default__VoyageMiscBlueprintFunctionLibrary")
    local f=F.slot(index,i,1)
    local xf={Translation=lib:TransformLocation(b:GetTransform(),{X=f.x-6,Y=f.y,Z=f.z}),
        Rotation=lib:Conv_RotatorToQuaternion(b:K2_GetActorRotation()),Scale3D={X=1,Y=1,Z=1}}
    local result=misc:SpawnActorForItem(b:GetWorld(),sys:Conv_ObjectToSoftObjectReference(data),xf,
        {ItemCount=1},{bSimulatePhysics=false,bAwake=false,bResolveOverlaps=false,bForceAutoCollect=false,AutoCollectRadius=0})
    assert(result and #result==1,"Cannot place junction")
    local a=result[1]:get()
    created[i]=a
    assert(valid(a) and identity(a),"Missing trunk identity")
    a.RootComponent:SetSimulatePhysics(false)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false))
    configure(b,a,index,i)
    record(key(b)..identity(a),i)
end

function T.buy(b,r,near,site,time,q)
    local route
    local created={}
    local ok,why=S.buy(key(b),T.quote(r,1).cost,function()
        if boat()~=b or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        local yes,msg,index=T.allowed(b,r,q)
        route=index
        return yes,msg
    end,function(record)
        for i in ipairs(K.list) do channel(b,route,i,record,created) end
        record(key(b)..".Route",route)
        F.sync(b,route)
        return true
    end,function()
        F.sync(nil)
        for _,a in ipairs(created) do if valid(a) then a:K2_DestroyActor() end end
        return true
    end)
    if not ok then return why end
    loaded=created
    site.animate(time,b,created[1])
    return "Cabin + workshop walls"
end

function T.sync(b)
    if not b or T.mark(b)==0 then loaded,waiting={},{} F.sync(nil) return end
    local index=S.read(key(b)..".Route")
    local missing=false
    for i in ipairs(K.list) do
        if not valid(loaded[i]) or loaded[i]:GetAttachParentActor()~=b then
            loaded[i],waiting[i]=nil,nil
            missing=true
        end
    end
    -- Tanks may be purchased after the trunk. Revisit at most one
    -- neutral lane per sync, and stop once every badge is in place.
    if next(waiting) then
        for _=1,#K.list do
            cursor=cursor%#K.list+1
            if waiting[cursor] then refresh(b,loaded[cursor],cursor) break end
        end
    end
    if missing then
        for _,a in ipairs(FindAllOf("BP_Cable_Extender_Socket_Base_C") or {}) do
            if valid(a) and a:GetAttachParentActor()==b and identity(a) then
                local i=S.read(key(b)..identity(a))
                if K.list[i] and not loaded[i] then
                    configure(b,a,index,i)
                    loaded[i]=a
                end
            end
        end
    end
    F.sync(b,index)
end
return T

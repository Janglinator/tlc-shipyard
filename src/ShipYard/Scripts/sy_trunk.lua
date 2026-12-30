-- Fixed sockets belong to the actual stores. The first additional tank
-- supplies B. The gallery order adds A without disturbing B's connections.
local S=require("sy_state")
local K=require("sy_catalog")
local storage=require("sy_storage")
local boat=require("sy_boat")
local F=require("sy_trunk_fit")
local flow=require("sy_flow")
local T={list={{id="Trunk",label="Universal trunk",installed="Cabin and workshop storage ports",hint="Place node via Build > Shipyard"}}}
local function key(b) return S.hull(b,"Trunk") end
local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
function T.mark(b) return S.read(key(b)) end
function T.quote(r,m)
    if m~=1 then return end
    return {kind="trunk",resource=r,level=5,mark=1,title="Universal trunk",
        rate="10 L/s or 500 kW per port",hint="Storage ports and movable node",
        cost={{"AlloyFrame",4},{"ConnectorPorts",18},{"AdvancedAlloyMesh",4},
            {"LogicChip",3},{"Plastic",18},{"Copper",12}}}
end
function T.allowed(b,r,q)
    if not b or S.read("Level")<5 or T.mark(b)~=0 or not q or q.resource~=T.list[1] then
        return false,"Check trunk order"
    end
    local route,reason=F.fit(b,S.read(key(b)..".Route"))
    return route~=nil,reason,route
end

local lanes={}
for i,r in ipairs(K.list) do lanes[r.id]=i end
function T.connect(b,index,r,a,created)
    local i=assert(lanes[r.id])
    flow.bank(b,a,r,"B",F.slot(index,i,2),created)
    if index>=10 then flow.bank(b,a,r,"A",F.slot(index,i,1),created) end
end

local function installed(b)
    local stores={}
    for i,r in ipairs(K.list) do
        if r.stock>0 or storage.mark(b,r)>0 then
            stores[i]=assert(storage.resolve(b,r),"Check "..r.label.." storage")
        end
    end
    return stores
end
local function commission(b,index,stores,created)
    for i,r in ipairs(K.list) do
        if stores[i] then T.connect(b,index,r,stores[i],created) end
    end
    F.sync(b,index,stores)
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
        record(key(b)..".Route",route)
        record(key(b)..".Direct",1)
        commission(b,route,installed(b),created)
        return true
    end,function()
        flow.undoBanks(created)
        F.sync(nil)
        return true
    end)
    if not ok then return why end
    site.animate(time,b,storage.resolve(b,K.list[1]))
    return "Cabin + workshop walls"
end

-- Earlier saves contain nine virtual splitters. Match the exact journal
-- IDs, never a player-built extender of the same class. Keep their saved
-- leads recoverable: a connected old plug sits proud of the new fitting
-- until disconnected. No empty splitter can be targeted or carry flow.
local old
local function retire(b,index,i,a)
    local c=a.ModuleComponent
    assert(c:GetNumSockets()==4,"Check old trunk")
    a.DestructibleObjectComponent.bIsDestructible=false
    local button=a.Button.ChildActor
    if button:IsValid() then
        button:SetActorHiddenInGame(true)
        button:SetActorEnableCollision(false)
    end
    a.RootComponent:SetVisibility(false,false)
    a.RootComponent:SetCollisionEnabled(0)
    local r=K.list[i]
    local tank=storage.resolve(b,r)
    for n=1,4 do
        local v=c.Sockets[n]
        assert(v.bIsVirtual,"Check old junction")
        local p=v.Port
        if tank then p.ResourceType=tank.ModuleComponent:GetPrimaryResourceType() end
        p.bMatchByResourceCategory=false
        p.bIgnoreCableBandwidth=false
        p.Bandwidth.Input,p.Bandwidth.Output=0,0
        v:SetHiddenInGame(true,true)
        v:SetCollisionEnabled(0)
        if v.mesh:IsValid() then v.mesh:SetCollisionEnabled(0) end
        -- Native reconnection checks the lead's reach. At load all four
        -- sockets start near A, several metres from the workshop.
        local m=F.slot(index,i,n==1 and 1 or 2)
        flow.position(b,v,m,true)
        old.plugs[#old.plugs+1]={v=v,i=i,n=n,m=m}
    end
end

local function recover(b,index)
    if not old or old.b~=b then
        old={b=b,actors={},plugs={},checks=0,count=0,untilTime=require("sy_service").time(b)+60}
    end
    if old.count<#K.list and old.checks<20 then
        old.checks=old.checks+1
        for _,a in ipairs(FindAllOf("BP_Cable_Extender_Socket_Base_C") or {}) do
            if valid(a) and a:GetAttachParentActor()==b then
                local id=a.PersistentComponent.PersistentUniqueId
                local i=id~=0 and S.read(key(b)..(".%016x"):format(id))
                if K.list[i] and not old.actors[i] then
                    retire(b,index,i,a)
                    old.actors[i]=a
                    old.count=old.count+1
                end
            end
        end
    end
    -- Native leads can finish restoring after their owner. Stop polling
    -- each empty connector after the initial load window.
    if #old.plugs==0 then return end
    local elapsed=require("sy_service").time(b)>old.untilTime
    local warning
    for k=#old.plugs,1,-1 do
        local entry=old.plugs[k]
        local v=entry.v
        if v:IsValid() and v:IsSocketConnectedOrHasCable() then
            if not entry.shown then
                local m=entry.m
                local depth=entry.n<=2 and 22 or 44
                m.x=m.x+depth*math.cos(math.rad(m.yaw))
                m.y=m.y+depth*math.sin(math.rad(m.yaw))
                flow.position(b,v,m,true)
                v:SetHiddenInGame(false,true)
                v:SetCollisionEnabled(1)
                entry.shown=true
            end
            warning="Old trunk "..(entry.n==1 and "A" or "B").." lead\nDisconnect "..K.list[entry.i].label
        elseif entry.shown or elapsed then
            if v:IsValid() then
                v:SetHiddenInGame(true,true)
                v:SetCollisionEnabled(0)
            end
            table.remove(old.plugs,k)
        end
    end
    return warning
end

function T.sync(b,stores)
    if not b then old=nil F.sync(nil) return end
    -- The main boat locator can appear before its module registry.
    if not stores then
        if b:GetModuleMaxResources(16)==0 then return end
        stores=installed(b)
    end
    local index=S.read(key(b)..".Route")
    if index==0 then
        -- A pre-trunk save can already have paid tanks on the old side wall.
        for i,r in ipairs(K.list) do
            if r.stock==0 and stores[i] then
                local route,why=F.workshop(b)
                if not route then return why end
                index=route
                S.set(key(b)..".Route",index)
                break
            end
        end
        if index==0 then F.sync(nil) return end
    end
    commission(b,index,stores)
    if index>=10 and S.read(key(b)..".Direct")==0 then return recover(b,index) end
end
return T

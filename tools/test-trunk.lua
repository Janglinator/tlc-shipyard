-- T10. Exercise the real order and cold restore against native-shaped junctions.
local K=assert(loadfile("src/ShipYard/Scripts/sy_catalog.lua"))()
local types={Diesel=16,Battery=0,Petrol=1,Fresh=4,Salt=3,Oxygen=11,Methane=10,CO2=17,Oil=2}
local function yes() return true end
local function noop() end
local function second(_,v) return v end
local b={RootComponent={},GetTransform=noop,GetWorld=noop,K2_GetActorRotation=noop}
local route,paid,actors,data=nil,0,{},{Level=4}
local function mesh(tag)
    return {IsValid=yes,SetCollisionEnabled=noop,GetNumMaterials=function()return 3 end,
        [0]={IsValid=yes,tag=tag},[1]="socket",[2]={IsValid=yes,tag=tag},
        GetMaterial=function(m,j)return m[j]end,
        SetMaterial=function(m,j,v)assert(j==0 or j==2) m[j]=v end}
end
local stores,lookups={},0
for id,t in pairs(types) do
    stores[id]={ModuleComponent={Sockets={{Port={ResourceType=t},mesh=mesh(id)}}}}
end
local storage={resolve=function(h,r)
    assert(h==b and r.id~="Battery")
    lookups=lookups+1
    return stores[r.id]
end}
local function junction(item,id)
    local sockets={}
    for n=1,4 do
        sockets[n]={bIsVirtual=true,SocketId=100+n,
            Port={AdditionalAcceptedResourceTypes={},Bandwidth={},bMatchByResourceCategory=true},
            mesh=mesh("original"),
            GetSocketBandwidth=function(s,t)assert(t==s.Port.ResourceType) return s.Port.Bandwidth end,
            K2_SetWorldLocationAndRotation=function(s,p)s.location=p end,
            SetHiddenInGame=function(s,h)s.hidden=h end,SetVisibility=noop,
            SetCollisionEnabled=function(s,v)s.collision=v end}
    end
    local a={IsValid=yes,IsActorBeingDestroyed=noop,GetAttachParentActor=function()return b end,
        Button={ChildActor={IsValid=function() return false end}},PersistentComponent={PersistentUniqueId=id},DestructibleObjectComponent={},
        RootComponent={SetVisibility=noop,SetCollisionEnabled=noop,SetSimulatePhysics=noop},
        ModuleComponent={Sockets=sockets,GetNumSockets=function()return #sockets end,
            GetItemData=function()return item end},
        K2_AttachToComponent=function(_,root)return root==b.RootComponent end}
    return a
end
local lib={TransformLocation=function(_,_,p)return p end,Conv_RotatorToQuaternion=noop,
    GreaterGreater_VectorRotator=second,ComposeRotators=second,Conv_ObjectToSoftObjectReference=second}
function lib:SpawnActorForItem(_,item)
    local a=junction(item,-401-#actors)
    actors[#actors+1]=a
    return {{get=function()return a end}}
end
local function find(path)
    local id=path:match("%.(DA_Cable_Extender_%w+)$")
    if not id then return lib end
    return {IsValid=yes,GetFName=function(self)return self end,ToString=function()return id end}
end
local S={hull=function(h,k)assert(h==b) return k end,read=function(k)return data[k] or 0 end}
function S.buy(k,cost,check,apply)
    local ok,msg=check()
    if not ok then return false,msg end
    assert(#cost>0 and not data[k])
    assert(apply(function(field,v)assert(not data[field]) data[field]=v end))
    paid,data[k]=paid+1,1
    return true
end
local F={fit=function()return route,"blocked" end,sync=function(h,index)
    if h then assert(h==b and index==11) end
end}
function F.slot(index,i,n)
    assert(index==11)
    return {x=n*1000,y=i,z=100,yaw=0}
end
local deps={sy_catalog=K,sy_state=S,sy_storage=storage,sy_trunk_fit=F,sy_boat=function()return b end,
    sy_yard={berth=function()return "READY",b end},
    sy_mount={pose=function(_,p)return {X=p.x,Y=p.y,Z=p.z},{} end}}
local env=setmetatable({require=function(k)return assert(deps[k],k) end,
    StaticFindObject=find,FindAllOf=function()return actors end,FName=noop},{__index=_G})
local function loadTrunk()
    return assert(loadfile("src/ShipYard/Scripts/sy_trunk.lua","t",env))()
end
local T=loadTrunk()
local r=T.list[1]
local q=T.quote(r,1)
assert(q.level==5 and not T.quote(r,2))
local function order()
    T.buy(b,r,yes,{animate=noop},1,q)
end
order()
data.Level=5
order()
assert(paid==0 and #actors==0)
route=11
order()
order()
assert(paid==1 and #actors==9)
local function verify(a,i)
    local id=K.list[i].id
    local t=assert(types[id])
    local rate=t==0 and 500000 or 36000
    for n,s in ipairs(a.ModuleComponent.Sockets) do
        local p=s.Port
        assert(s.SocketId==100+n and p.ResourceType==t)
        assert(p.bMatchByResourceCategory==false and p.bIgnoreCableBandwidth==false)
        assert(p.Bandwidth.Input==rate and p.Bandwidth.Output==rate)
        if n<=2 and id~="Battery" and stores[id] then
            local source=stores[id].ModuleComponent.Sockets[1].mesh
            assert(s.mesh[0]==source[0] and s.mesh[2]==source[2])
        else
            assert(s.mesh[0].tag=="original" and s.mesh[2].tag=="original")
        end
        assert(s.mesh[1]=="socket")
        if n<=2 then assert(s.location.Y==i and s.location.X==n*1000+5)
        else assert(s.collision==0 and s.hidden) end
    end
end
local before=actors
actors={}
for i,a in ipairs(before) do
    verify(a,i)
    -- The two water junctions are the same item. Reverse enumeration so
    -- only persistent ID, not actor search order, can restore their types.
    actors[10-i]=junction(a.ModuleComponent:GetItemData(),a.PersistentComponent.PersistentUniqueId)
end
actors[10]=junction(before[4].ModuleComponent:GetItemData(),777)
route=nil
local salt,oxygen=stores.Salt,stores.Oxygen
stores.Salt,stores.Oxygen=nil,nil
T=loadTrunk()
T.sync(b)
for i=1,9 do verify(actors[10-i],i) end
-- A later purchase should update both faces with no new junctions.
-- A wrong resource must never label a physically similar socket.
stores.Salt,stores.Oxygen=stores.Fresh,oxygen
local prior=lookups
T.sync(b)
T.sync(b)
assert(lookups==prior+2 and actors[5].ModuleComponent.Sockets[1].mesh[2].tag=="original")
stores.Salt=salt
T.sync(b)
prior=lookups
T.sync(b)
assert(lookups==prior)
for i=1,9 do verify(actors[10-i],i) end
assert(not actors[10].ModuleComponent.Sockets[1].location and paid==1 and #actors==10)
assert(actors[10].ModuleComponent.Sockets[1].mesh[2].tag=="original")
print("Checked trunk fit, payment, nine fixed filters and rates, socket IDs, tank badges and shuffled reload")

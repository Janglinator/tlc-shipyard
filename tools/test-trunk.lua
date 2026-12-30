-- T10. Real payment journal, direct bank sockets and Build service taps.
-- Stub only the ship, native component registry, inventory, traces and artwork.
local base="src/ShipYard/Scripts/"
local types={Diesel=16,Battery=0,Petrol=1,Fresh=4,Salt=3,Oxygen=11,Methane=10,CO2=17,Oil=2}
local function yes() return true end
local function no() return false end
local function noop() end
local function self(v) return v end
local function second(_,v) return v end
local b={VoyagePersistentActor={PersistentUniqueId=17},IsValid=yes,IsActorBeingDestroyed=no,
    GetTransform=noop,K2_GetActorRotation=noop}
function b:GetModuleMaxResources(t)assert(t==16) return self.streaming and 0 or 2000 end
function b:GetWorld()error("Direct fittings must not spawn actors")end
local vars,parts,actors,stores={},{},{},{}
local game={IsValid=yes}
function game:HasPendingSaveGame() return self.saving end
function game:GetQuestVariable(k,fallback) return vars[k] or fallback end
function game:SetQuestVariable(k,v) vars[k]=v end
function game:GetNumItems(id) return parts[id] or 100 end
function game:RemoveItem(id,n) parts[id]=self:GetNumItems(id)-n end
function game:AddItem(id,s) parts[id]=self:GetNumItems(id)+s.ItemCount end
local lib={TransformLocation=function(_,_,p)return p end,
    GreaterGreater_VectorRotator=second,ComposeRotators=second}
local deps={sy_boat=function()return b end,sy_yard={berth=function()return "READY",b end},
    sy_service={time=function()return game.age end},
    sy_reel={owned=yes,configure=function(v)v.reel=true end,check=noop},
    sy_kit={},sy_fit={},sy_cabinet={site=noop},sy_cargo_ports={site=noop},
    sy_node={reserved=no},sy_wireless={reserved=no},sy_gauges={reserved=no}}
local env=setmetatable({require=function(k)return assert(deps[k],k)end,FName=tostring,
    StaticFindObject=function(path)assert(path:find("KismetMathLibrary")) return lib end,
    FindFirstOf=function()return game end,
    FindAllOf=function(class)assert(class=="BP_Cable_Extender_Socket_Base_C") return actors end},
    {__index=_G})
local function loadModule(name)
    deps[name]=assert(loadfile(base..name..".lua","t",env))()
    return deps[name]
end
local K,S=loadModule("sy_catalog"),loadModule("sy_state")
S.asset,S.bag=self,function()return game end
local key=S.hull(b,"Trunk")
local function mark(h,r)return S.read(S.hull(h,r.id)) end
deps.sy_storage={mark=mark,resolve=function(h,r)assert(h==b) return stores[r.id] end}
local M,F=loadModule("sy_mount"),loadModule("sy_trunk_fit")
local preview,drawn,active,blocked
function M.clear(h,m)
    assert(h==b)
    if m~=preview then return false,"Aim at the preview again" end
    return true
end
function F.sync(h,index,installed)
    assert(not h or h==b)
    drawn,active=index,installed
end
function F.workshop(h)
    assert(h==b)
    if blocked then return nil,"Clear lower workshop wall" end
    return 2
end
function F.fit(h,lower)
    assert(h==b and lower==S.read(key..".Route"))
    if blocked then return nil,"Clear cabin" end
    return 10+(lower==0 and 1 or lower)
end

-- Each external socket registers on exactly one native tank. The original
-- socket lives at index 1 and is never eligible for component destruction.
local failId,added,removed=nil,0,0
local function socket(a,id)
    local c=a.ModuleComponent
    local v={SocketId=id,DataAsset={},IsValid=function(s)return not s.dead end,
        GetOwner=function()return a end,GetModule=function()return c end,GetAddress=self,
        GetClass=function()return "TankSocket" end,SetSocketID=function(s,k)s.SocketId=k end,
        IsSocketConnectedOrHasCable=function(s)return s.cable end,
        Port={ResourceType=c.kind,AdditionalAcceptedResourceTypes={},Bandwidth={Input=73,Output=73}}}
    function v:GetSocketBandwidth(t)assert(t==c.kind) return self.Port.Bandwidth end
    function v:K2_SetWorldLocationAndRotation(p)self.pos=p end
    function v:K2_DestroyComponent(owner)
        assert(owner==a and self~=c.Sockets[1] and not self.dead)
        self.dead=true
    end
    return v
end
local function tank(r)
    local c={kind=types[r.id],Sockets={},GetAddress=self,
        GetPrimaryResourceType=function(m)return m.kind end,GetNumSockets=function(m)return #m.Sockets end}
    local a={ModuleComponent=c,IsValid=yes}
    c.Sockets[1]=socket(a,"Original")
    function c:GetSocketWithID(id)
        for _,v in ipairs(self.Sockets) do if v.SocketId==id then return v end end
    end
    function a:AddComponentByClass(class)
        assert(class=="TankSocket")
        return socket(self)
    end
    function a:FinishAddComponent(v)assert(v.DataAsset==c.Sockets[1].DataAsset and v.SocketId) end
    function c:AddExternalSocket(v)
        assert(v:GetOwner()==a and not self:GetSocketWithID(v.SocketId))
        table.insert(self.Sockets,v)
        added=added+1
        if v.SocketId==failId then error("Rejected socket") end
    end
    function c:RemoveExternalSocket(v)
        for i=2,#self.Sockets do
            if self.Sockets[i]==v then table.remove(self.Sockets,i) removed=removed+1 return end
        end
        error("Unregistered socket")
    end
    return a
end

local P,T
local function reload()
    P,T=loadModule("sy_flow"),loadModule("sy_trunk")
    stores={}
    for _,r in ipairs(K.list) do
        if r.stock>0 or mark(b,r)>0 then stores[r.id]=tank(r) end
    end
end
local function verifySocket(v,a,r)
    local p=v.Port
    local rate=r.id=="Battery" and 500000 or 36000
    assert(not v.bIsVirtual and v:IsValid() and v:GetOwner()==a and v:GetModule()==a.ModuleComponent)
    assert(p.ResourceType==types[r.id] and p.Type==0 and p.DefaultDirection==0)
    assert(p.bBalanceResourceLevels and not p.bMatchByResourceCategory and not p.bIgnoreCableBandwidth)
    assert(p.Bandwidth.Input==rate and p.Bandwidth.Output==rate)
end
local function verify(index)
    assert(drawn==index)
    for i,r in ipairs(K.list) do
        local a=stores[r.id]
        assert(active[i]==a,r.id)
        if a then
            local c=a.ModuleComponent
            local src=c.Sockets[1]
            assert(src.SocketId=="Original")
            if r.stock>0 then assert(not src.pos and src.Port.Bandwidth.Input==73)
            else assert(P.valid(a,r)) end
            local count=r.stock>0 and 1 or 0
            for n,bank in ipairs({"A","B"}) do
                local v=c:GetSocketWithID("ShipYardBank"..bank..r.id)
                if n==1 and index<10 then assert(not v)
                else
                    if n==2 and r.stock==0 then assert(not v) v=src end
                    local m=F.slot(index,i,n)
                    verifySocket(v,a,r)
                    assert(not v.reel and v.pos.X==m.x+7 and v.pos.Y==m.y and v.pos.Z==m.z)
                    count=count+1
                end
            end
            for j=1,2 do
                local v,m=P.tap(b,r,j,a)
                if m then
                    verifySocket(v,a,r)
                    assert(v.reel and v.SocketId=="ShipYard"..r.id..j and v.pos.X==m.x+7)
                    count=count+1
                else assert(not v) end
            end
            assert(c:GetNumSockets()==count,r.id)
        end
    end
end

-- A save with no optional tanks has no side ports. The first paid tank
-- supplies the workshop. Keep its original ID and already-connected lead.
local petrol=K.list[3]
S.set("Level",2)
reload()
T.sync(b)
assert(not drawn and added==0 and not P.allowed(b,petrol))
S.set(S.hull(b,petrol.id),1)
reload()
local src=stores.Petrol.ModuleComponent.Sockets[1]
src.cable=true
b.streaming=true
T.sync(b)
assert(not drawn and added==0 and S.read(key..".Route")==0)
b.streaming=false
blocked=true
assert(T.sync(b)=="Clear lower workshop wall" and S.read(key..".Route")==0)
blocked=false
T.sync(b)
verify(2)
assert(src.cable and added==2 and S.read(key..".Route")==2)
local pos=src.pos

-- PECO only reports the branch. Build rejects a locked tap, other vessels,
-- a lost trace and occupied wall space before registering any new sockets.
local site={animate=noop}
local one={x=120,y=140,z=160,yaw=0,pitch=0}
local two={x=220,y=140,z=160,yaw=0,pitch=0}
preview=one
assert(not P.canPlace(b,petrol,1) and not P.place(b,petrol,1,one))
assert(P.buy(b,petrol,yes,site,0):find("Build"))
local afterPurchase=S.quote(P.quote(petrol).cost)
local view={}
local page=P.page(b,view,"apply",{petrol},2)
assert(page:find("Build > Shipyard",1,true) and page:find("Petrol socket") and page:find("1/1"))
assert(page:find("integrated storage") and P.page(b,view,"down",{petrol},2)==page)
assert(not view.notice and not P.tap(b,petrol,1,stores.Petrol))
assert(P.canPlace(b,petrol,1) and not P.canPlace(b,petrol,2) and not P.canPlace(b,petrol,3))
assert(not P.place({},petrol,1,one) and not P.place(b,petrol,2,two))
assert(not P.place(b,petrol,1,two))
local ok,why=P.place(b,petrol,1,F.slot(2,3,2))
assert(not ok and why=="Keep trunk clear")
deps.sy_node.reserved=yes
assert(not P.place(b,petrol,1,one))
deps.sy_node.reserved=no
game.saving=true
assert(not P.place(b,petrol,1,one))
game.saving=false
assert(P.place(b,petrol,1,one))
preview=two
game.age=1
assert(not P.place(b,petrol,1,two))
game.age=31
-- The paid socket is movable at level 2 without replacing it or billing again.
local tap=P.tap(b,petrol,1,stores.Petrol)
assert(P.place(b,petrol,1,two) and P.tap(b,petrol,1,stores.Petrol)==tap)
preview=one
assert(P.place(b,petrol,1,one))
preview=two
local checked
function deps.sy_reel.check(player,sockets)
    assert(player==game and sockets.ShipYardPetrol1==tap)
    checked=true
end
P.checkReels(game)
assert(checked and P.canPlace(b,petrol,1))
tap.cable=true
assert(not P.canPlace(b,petrol,1) and not P.place(b,petrol,1,two))
preview=one
assert(not P.place(b,petrol,2,one))
preview=two
assert(not P.place(b,petrol,2,two))
-- Only older saves can have two mounts. Restore the second and make sure
-- moving it keeps the first one's existing cable and native identity.
M.write(S.set,S.hull(b,petrol.id)..".Flow.2",two)
P.restore(b,petrol,stores.Petrol)
assert(P.wallSocket(b,petrol)==2 and tap.cable)
local secondTap=P.tap(b,petrol,2,stores.Petrol)
preview={x=two.x,y=two.y+2,z=two.z,yaw=0,pitch=0}
assert(P.place(b,petrol,2,preview))
assert(P.tap(b,petrol,1,stores.Petrol)==tap and tap.cable)
assert(P.tap(b,petrol,2,stores.Petrol)==secondTap and secondTap.pos.Y==preview.y)
assert(S.read("Level")==2)
for _,row in ipairs(afterPurchase) do assert(game:GetNumItems(row.item)==row.have) end
verify(2)

-- Reject an order late in registration. Refund the entire bill and remove
-- only the new bank, retaining B and both manual taps. Retry and reload.
local function order()
    local r=T.list[1]
    return T.buy(b,r,yes,site,1,T.quote(r,1))
end
assert(order():find("Check trunk order"))
S.set("Level",5)
blocked=true
assert(order():find("Clear cabin"))
blocked=false
local bill=S.quote(T.quote(T.list[1],1).cost)
assert(T.quote(T.list[1],1).hint:find("Storage ports") and T.list[1].hint:find("Build > Shipyard"))
local function paid(factor)
    for _,row in ipairs(bill) do assert(game:GetNumItems(row.id)==row.have-factor*row.need) end
end
local baseline=added-removed
failId="ShipYardBankAPetrol"
assert(order():find("Rejected socket"))
assert(T.mark(b)==0 and S.read(key..".Direct")==0 and S.read(key..".Route")==2)
assert(S.check() and added-removed==baseline)
paid(0)
T.sync(b)
verify(2)
failId=nil
assert(order()=="Cabin + workshop walls")
assert(T.mark(b)==1 and S.read(key..".Direct")==1 and S.read(key..".Route")==12)
assert(src.pos==pos and src.cable and tap.cable and tap==P.tap(b,petrol,1,stores.Petrol))
verify(12)
assert(order():find("Order changed"))
paid(1)
preview=F.slot(12,8,1)
assert(not P.place(b,petrol,2,preview))
local prior=added
for i=4,9 do
    local r=K.list[i]
    S.set(S.hull(b,r.id),1)
    stores[r.id]=tank(r)
    T.connect(b,12,r,stores[r.id])
    T.sync(b)
    verify(12)
end
assert(added==prior+6)
reload()
P.restore(b,petrol,stores.Petrol)
T.sync(b)
verify(12)
prior=added
local verified={}
for i,r in ipairs(K.list) do verified[i]=stores[r.id] end
local resolve=deps.sy_storage.resolve
deps.sy_storage.resolve=function()error("Repeated lookup after verification")end
T.sync(b,verified)
deps.sy_storage.resolve=resolve
P.restore(b,petrol,stores.Petrol)
verify(12)
assert(added==prior and #actors==0)

-- Older junctions can arrive out of order and restore cables later.
-- Only journalled actors are retired. Old leads remain disconnectable.
local function junction(id)
    local c={Sockets={},GetNumSockets=function()return 4 end}
    local a={IsValid=yes,IsActorBeingDestroyed=no,GetAttachParentActor=function()return b end,
        ModuleComponent=c,PersistentComponent={PersistentUniqueId=id},DestructibleObjectComponent={},
        Button={ChildActor={IsValid=no}},RootComponent={SetVisibility=noop,SetCollisionEnabled=noop}}
    for i=1,4 do
        local v=socket(a,i)
        v.bIsVirtual=true
        v.SetHiddenInGame=function(s,on)s.hidden=on end
        v.SetCollisionEnabled=function(s,n)s.collision=n end
        v.mesh={IsValid=yes,SetCollisionEnabled=noop}
        c.Sockets[i]=v
    end
    return a
end
S.set(key..".Direct",0)
local player=junction(777)
actors={player}
for i=1,9 do
    S.set(key..(".%016x"):format(i),i)
    table.insert(actors,1,junction(i))
end
assert(not T.sync(b))
for i=1,9 do
    for _,v in ipairs(actors[10-i].ModuleComponent.Sockets) do
        assert(v.hidden and v.collision==0 and v.Port.ResourceType==types[K.list[i].id])
        assert(v.Port.Bandwidth.Input==0 and v.Port.Bandwidth.Output==0)
    end
end
local lead=actors[7].ModuleComponent.Sockets[2]
lead.cable=true
assert(T.sync(b):find("Disconnect Petrol") and not lead.hidden and lead.collision==1)
assert(lead.pos.X==F.slot(12,3,2).x+7+22)
lead.cable=false
assert(not T.sync(b) and lead.hidden and lead.collision==0)
assert(player.ModuleComponent.Sockets[1].hidden==nil and added==prior)
verify(12)
T.sync(nil)
assert(not drawn)
-- A gallery bought before any optional tank enables only the two native
-- resources on each panel. Buying a tank later fills both capped positions.
vars,parts,actors={},{},{}
S.set("Level",5)
reload()
assert(order()=="Cabin + workshop walls")
verify(11)
S.set(S.hull(b,petrol.id),1)
stores.Petrol=tank(petrol)
T.connect(b,11,petrol,stores.Petrol)
T.sync(b)
verify(11)
print("Checked direct tank sockets, fixed IDs, costs, rollback, Build taps, PECO status, cold restore and legacy leads")

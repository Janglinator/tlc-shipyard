-- Run with Lua 5.4 from the repository root. Fail at the inventory,
-- physical application and world-write boundaries of the real S.buy.
local function world()
    return {vars={},parts={AlloyFrame=6,ConnectorPorts=9},installed=0}
end
local w=world()
local function valid() return true end
local bag={IsValid=valid}
function bag:GetNumItems(item) return w.parts[item] end
function bag:RemoveItem(item,count)
    if w.skipDebit~=item then w.parts[item]=w.parts[item]-count end
end
function bag:AddItem(item,stack) w.parts[item]=w.parts[item]+stack.ItemCount end
local quest={IsValid=valid}
function quest:GetQuestVariable(name,fallback) return w.vars[name] or fallback end
function quest:SetQuestVariable(name,value)
    if name==w.failWrite then
        w.failWrite=nil -- Simulate a single rejected write, then permit rollback.
        return
    end
    w.vars[name]=value
end
local native={
    VoyageQuestSubsystem=quest,
    VoyageGameStateSubsystem={IsValid=valid,HasPendingSaveGame=function() return w.saving end},
    PlayerController={K2_GetPawn=function() return {IsValid=valid,WeightInventory=bag} end}
}
local env={math=math,assert=assert,tostring=tostring,ipairs=ipairs,pairs=pairs,pcall=pcall,
    FName=tostring,FindFirstOf=function(name) return assert(native[name]) end}
local S=assert(loadfile("src/ShipYard/Scripts/sy_state.lua","t",env))()
S.asset=function(id) return id end
local key=S.hull({VoyagePersistentActor={PersistentUniqueId=54}},"Fresh")
local port="Port.0000000000000abc"
local cost={{"AlloyFrame",2},{"ConnectorPorts",3}}
local function order(old)
    return S.buy(key,cost,function() return not w.left,"Recheck berth" end,function(record)
        local ok,why=S.buy("Rail",cost,valid)
        assert(not ok and why=="Order in progress")
        if old==0 then
            record(key..".Mount",-7)
            record(key.."."..port,-7)
        end
        record(port,old+1)
        w.installed=old+1
        if w.interrupt then error("Interrupted installation") end
        return true
    end,function()
        if w.failUndo then return false end
        w.installed=old
        return true
    end,old,old+1)
end
local function check(mark)
    assert(S.check() and S.read("Pending")==0 and S.read("Rail")==0)
    assert(w.parts.AlloyFrame==6-mark*2 and w.parts.ConnectorPorts==9-mark*3)
    assert(w.installed==mark and S.read(key)==mark and S.read(port)==mark)
    local mount=mark>0 and -7 or 0
    assert(S.read(key..".Mount")==mount and S.read(key.."."..port)==mount)
end
for _,fault in ipairs({"saving","left","skipDebit","interrupt","failWrite"}) do
    w=world()
    w[fault]=fault=="skipDebit" and "ConnectorPorts"
        or fault=="failWrite" and "ShipYard."..key or true
    assert(not order(0),fault)
    check(0)
end
w=world()
w.parts.ConnectorPorts=2
assert(not order(0) and w.parts.AlloyFrame==6 and w.parts.ConnectorPorts==2)
w.parts.ConnectorPorts=9
assert(order(0))
assert(not order(0))
check(1)
w.interrupt=true
assert(not order(1))
check(1)
w.interrupt=false
assert(order(1))
check(2)

-- If undo itself fails the journal must stay locked, including after a
-- world switch. A different world with identical hull and port IDs is safe.
local good=w
w=world()
w.interrupt,w.failUndo=true,true
assert(not order(0))
local broken=w
assert(not S.check() and S.read("Pending")==1)
w=world()
check(0)
w=good
check(2)
w=broken
assert(not order(0) and not S.check() and S.read("Pending")==1)
assert(w.parts.AlloyFrame==4 and w.parts.ConnectorPorts==6)
print("Checked payment, port journal, rollback, lockout and world isolation")

-- Use the actual installer with a native store that unexpectedly loses
-- a litre during resize. Rollback cannot reconstruct that litre.
local b={VoyagePersistentActor={PersistentUniqueId=54}}
local c={IsValid=valid,amount=850,capacity=2000,GetPrimaryResourceType=function() return 16 end}
function c:GetResourceAmount() return self.amount end
function c:GetMaxResourceAmount() return self.capacity end
function c:SetExtraCapacity(_,_,extra)
    self.capacity=2000+extra
    if self.leak then self.amount=self.amount-1 end
end
function c:RemoveExtraCapacity() self.capacity=2000 end
local K=assert(loadfile("src/ShipYard/Scripts/sy_catalog.lua","t",env))()
K.skill=valid
local deps={sy_state=S,sy_catalog=K,sy_boat=function() return b end,sy_fit={},sy_preview={},sy_cradle={},
    sy_yard={berth=function() return "READY",b end},
    sy_diesel={matches=function(a) return a~=nil end,resolve=function() return {ModuleComponent=c,IsValid=valid,IsActorBeingDestroyed=function()return false end,GetAttachParentActor=function()return b end} end}}
env.require=function(id) return assert(deps[id]) end
env.select,env.string,env.table=select,string,table
local D=assert(loadfile("src/ShipYard/Scripts/sy_storage.lua","t",env))()
local q=K.quote(K.list[1],1)
for _,leak in ipairs({false,true}) do
    w=world()
    w.parts.FilteringSystem=1
    w.parts.StorageCylinder=1
    S.set("Level",1)
    c.leak=leak
    w.failWrite="ShipYard."..S.hull(b)
    D.install(b,q,nil,valid,{animate=function() error("Unpaid animation") end},1)
    if leak then
        assert(c.amount==849 and c.capacity==2500 and not S.check())
    else
        assert(c.amount==850 and c.capacity==2000 and S.check())
        assert(w.parts.FilteringSystem==1 and w.parts.ConnectorPorts==9)
    end
end
print("Checked failed capacity changes with and without a resource mismatch")

-- Travel can recycle a valid actor pointer for a different module on the
-- same hull. Check the real verifier before and after each substitution.
w=world()
deps.sy_diesel=assert(loadfile("src/ShipYard/Scripts/sy_diesel.lua","t",env))()
deps.sy_flow={restore=function() end}
D=assert(loadfile("src/ShipYard/Scripts/sy_storage.lua","t",env))()
local diesel,battery="BP_Module_Diesel_Container_C","BP_Module_Battery_C"
local function store(class,capacity)
    local a={IsValid=valid,class=class,outer="TestBoat_LevelInstance",ModuleComponent={}}
    function a:GetClass() return self end
    function a:GetFName() return self end
    function a:ToString() return self.class end
    function a:GetOuter() return self end
    function a:GetFullName() return self.outer end
    function a:GetAttachParentActor() return b end
    function a:IsActorBeingDestroyed() return false end
    function a.ModuleComponent:GetMaxResourceAmount() return capacity end
    return a
end
function b:GetModuleMaxResources() return 2000 end
local tank,cell=store(diesel,2000),store(battery,6000)
local list,scans={[diesel]={tank},[battery]={cell}},0
env.FindAllOf=function(class) scans=scans+1 return list[class] end
assert(D.verify() and D.verify() and scans==2)
local replacement=store(battery,6000)
cell.class=diesel
list[battery]={replacement}
local ok,_,stores=D.verify()
assert(ok and stores[2]==replacement and scans==3)
replacement.outer="PersistentLevel" -- same class, but built on deck
local factory=store(battery,6000)
list[battery]={replacement,factory}
ok,_,stores=D.verify()
assert(ok and stores[2]==factory and scans==4)
tank.outer="PersistentLevel"
assert(not D.verify() and not D.resolve(b,K.list[1]))
print("Checked recycled factory store references and player-built lookalikes")

-- Exercise the real hold lifecycle. A streamed vessel can have other
-- small chests and only the recorded persistent ID may be opened.
local function yes() return true end
local function no() return false end
local function noop() end
local b={IsValid=yes,IsActorBeingDestroyed=no,RootComponent={},
    GetTransform=noop,K2_GetActorRotation=noop,GetWorld=noop}
local empty={IsValid=no}
local function box(id,parent)
    local inventory={limit=50,count=0,weight=0}
    function inventory:GetCurrentMaxWeightLimit() return self.limit end
    function inventory:SetMaxWeightLimit(n) if not self.failed then self.limit=n end end
    function inventory:GetTotalNumItems() return self.count end
    function inventory:GetTotalWeight() return self.weight end
    function inventory:SetInventoryName(name) self.name=name end
    function inventory:SetAllowNearbyQueries(on) self.nearby=on end
    function inventory:AllowNearbyQueries() return self.nearby end
    local a={VoyagePersistentActor={PersistentUniqueId=id},VoyageInventoryWeightLimited=inventory,
        IsClosed=true,InteractEnabled=true,InteractiveObject={},parent=parent,
        VoyageDestructibleObject={},VoyageDynamicCollision={IsValid=yes,Deactivate=noop,SetComponentTickEnabled=noop},
        RootComponent={SetSimulatePhysics=noop,SetCollisionEnabled=noop},collision=true,
        BP_BuoyancyComponent=empty,BP_DynamicWavesComponent=empty,IsValid=yes}
    function a:GetClass() return self end
    function a:GetFName() return self end
    function a:ToString() return "BP_Inventory_PlayerBox_Small_C" end
    function a:IsActorBeingDestroyed() return self.gone end
    function a:K2_DestroyActor() self.gone=true end
    function a:SetActorEnableCollision(active) self.collision=active end
    function a:SetActorHiddenInGame(hidden) self.hidden=hidden end
    function a:GetAttachParentActor() return self.parent end
    function a:K2_AttachToComponent(root)
        assert(root==b.RootComponent and not self.collision and self.hidden)
        self.parent=b
        return self.attachable
    end
    return a
end

local mark,vars=0,{}
local nextBox,deck=box(101),box(100,b)
local boxes={deck}
local lib={IsValid=yes,Conv_RotatorToQuaternion=noop,Conv_ObjectToSoftObjectReference=noop,TransformLocation=noop}
function lib:SpawnActorForItem()
    boxes[#boxes+1]=nextBox
    return {{get=function() return nextBox end}}
end
local port,shown
local modules={
    sy_state={read=function(k)return vars[k] or 0 end,hull=function(ship,k)
        assert(ship==b and k=="Cargo") return "hold" end,check=yes},
    sy_cargo_order={mark=function()return mark end,capacity=function(i)return ({100,250,400,600,800,1200})[i] end},
    sy_cargo_ports={ready=yes,sync=function(ship,_,limit) shown=ship and limit end,focus=function()return port end}
}
local env=setmetatable({FName=tostring,FText=tostring,StaticFindObject=function()return lib end,
    FindAllOf=function()return boxes end,require=function(k)return assert(modules[k])end},{__index=_G})
local function loadHold() return assert(loadfile("src/ShipYard/Scripts/sy_cargo.lua","t",env))() end
local C=loadHold()
local function record(k,v) vars[k]=v end
assert(C.supported(b,1) and not C.supported(b,2))
local apply,undo=C.install(b,1)
assert(not pcall(apply,record) and undo() and nextBox.gone and not next(vars))
nextBox=box(102)
nextBox.attachable=true
apply,undo=C.install(b,1)
assert(apply(record))
mark=1
local inv=nextBox.VoyageInventoryWeightLimited
assert(C.sync(b) and shown=="100 kg" and inv.limit==100 and inv.name=="Cargo hold")
assert(inv:AllowNearbyQueries() and not deck.VoyageInventoryWeightLimited:AllowNearbyQueries())
inv:SetAllowNearbyQueries(false)
inv.count,inv.weight=31,24.9
apply,undo=C.install(b,2)
assert(apply(record) and inv.limit==250 and undo() and inv.limit==100)
assert(apply(record) and inv.count==31 and inv.weight==24.9)
mark=2
assert(C.sync(b) and shown=="250 kg" and not C.supported(b,2) and not inv:AllowNearbyQueries())
local opens=0
local pc={key="E"}
function pc:WasInputKeyJustPressed(k) return k.KeyName==self.key end
function pc:OnPlayerInteraction(a,o)
    assert(a==nextBox and o==nextBox.InteractiveObject)
    opens=opens+1
end
port=1
local message=C.frame(pc,{},false,1)
assert(message:find("24.9 / 250 kg",1,true) and message:find("Crafting: Off",1,true) and opens==1)
inv:SetAllowNearbyQueries(true)
pc.bShowMouseCursor=true
assert(not C.frame(pc,{},false,2))
pc.bShowMouseCursor=false
C.frame(pc,{},false,2.1)
assert(opens==1,"closing input reopened the hatch")
port,pc.key=2,"Gamepad_FaceButton_Left"
assert(C.frame(pc,{},false,3):find("Crafting: On",1,true))
assert(opens==2)
C.sync(nil)
assert(not shown)
C=loadHold()
boxes={deck,box(102,{})}
assert(not C.sync(b) and not shown and not C.supported(b,3))
assert(not C.frame(pc,{},false,4))
nextBox=box(102,b)
inv=nextBox.VoyageInventoryWeightLimited
inv.count,inv.weight,inv.failed=70,86,true
boxes[3]=nextBox
assert(not C.sync(b) and not shown and not C.frame(pc,{},false,5))
inv.failed=false
assert(C.sync(b) and shown=="250 kg" and inv.weight==86 and inv.count==70 and not inv:AllowNearbyQueries())
C.frame(pc,{},false,6)
assert(opens==3 and deck.collision and deck.VoyageInventoryWeightLimited.limit==50)
print("Checked native hold identity, failed fit, rollback, transfers through both hatches and reload")

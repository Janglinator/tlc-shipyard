-- Use the real fixed bank code against a battery with one factory outlet.
local battery={id="Battery",stock=6000}
local boat={}
local nextID=0
local source={Port={ResourceType=0},DataAsset={}}
function source:GetClass() return "electric" end
local c={Sockets={source}}
function c:GetPrimaryResourceType() return 0 end
function c:GetAddress() return 1 end
function c:AddExternalSocket(v)
    assert(not self.external)
    self.external=v
end
function c:RemoveExternalSocket(v)
    assert(v==self.external)
    self.external=nil
end
function c:GetSocketWithID(id)
    if self.external and self.external.SocketId==id then return self.external end
end
local function valid(self) return not self.destroyed end
local function component(mode)
    local v={mode=mode,IsValid=valid}
    function v:K2_DestroyComponent() self.destroyed=true end
    function v:GetCollisionEnabled() return self.mode end
    function v:SetCollisionEnabled(n) self.mode=n end
    return v
end
local a={ModuleComponent=c,IsValid=valid}
function a:AddComponentByClass(cls)
    assert(cls=="electric")
    nextID=nextID+1
    local v=component(1)
    v.mesh=component(2)
    v.Port={AdditionalAcceptedResourceTypes={},Bandwidth={}}
    v.id=nextID
    function v:GetModule() return c end
    function v:GetAddress() return self.id end
    function v:GetOwner() return a end
    function v:GetSocketBandwidth(t) assert(t==0) return self.Port.Bandwidth end
    function v:SetSocketID(id) self.SocketId=id end
    function v:K2_SetWorldLocationAndRotation(loc) self.pos=loc end
    function v:SetHiddenInGame(hidden) self.hidden=hidden end
    function v:IsSocketConnectedOrHasCable() return self.hasLead==true end
    return v
end
function a:FinishAddComponent(v) assert(v.DataAsset==source.DataAsset) end
local lib={}
function lib:GreaterGreater_VectorRotator() return {X=-5,Y=0,Z=0} end
function lib:ComposeRotators() return {} end
local installed
local imports={sy_catalog={list={{},battery}},sy_state={},sy_mount={},sy_boat={},sy_reel={},
    sy_moon_shaft={x=-1745,y=336,rx=164,ry=168,level=-415},
    sy_storage={resolve=function(b,r)
        assert(b==boat and r==battery)
        if installed then return a end
    end}}
function imports.sy_mount.pose(b,m)
    assert(b==boat and m.yaw==180 and m.pitch==0)
    return {X=m.x-2,Y=m.y,Z=m.z},{}
end
local env=setmetatable({
    require=function(id) return assert(imports[id]) end,
    FName=function(id) return id end,
    StaticFindObject=function() return lib end
},{__index=_G})
imports.sy_flow=assert(loadfile("src/ShipYard/Scripts/sy_flow.lua","t",env))()
local power=assert(loadfile("src/ShipYard/Scripts/sy_moon_power.lua","t",env))()
local function room()
    local pool={boat=boat,shell={IsValid=valid},sealed=false}
    power.build(pool,function() return component(0) end)
    return pool
end
local p=room()
assert(not power.ready(nil) and not power.ready(p))
assert(not power.sync(boat,true,nil))
installed=true
assert(power.sync(boat,false,p) and nextID==0 and not p.powerParts)
assert(power.ready(p) and power.install(p))
local first=p.power.socket
local plate=p.powerParts[1]
assert(not first.hidden and not power.connected(p))
assert(power.rollback(p) and first.destroyed and plate.destroyed and not c.external)
assert(power.rollback(p))

-- Restore before the room, then rebuild the shell around a connected lead.
assert(power.sync(boat,true,nil))
local v=c:GetSocketWithID("ShipYardBankMoonpoolBattery")
assert(v and v.hidden and v.mode==0 and v.mesh.mode==0)
assert(v.pos.X==-1594 and v.pos.Y==285 and v.pos.Z==-560)
assert(v.Port.Bandwidth.Output==500000 and not v.Port.bIgnoreCableBandwidth)
assert(power.sync(boat,true,p))
assert(not v.hidden and v.mode==1 and v.mesh.mode==2)
p.sealed=true
power.update(p)
assert(v.hidden and v.mode==0 and v.mesh.mode==0)
p.sealed=false
power.update(p)
v.hasLead=true
assert(power.connected(p) and not v.hidden)
local fresh=room()
power.sync(boat,true,nil)
power.sync(boat,true,fresh)
assert(power.connected(fresh) and fresh.power.socket==v and nextID==2)
assert(fresh.powerParts~=p.powerParts and c.Sockets[1]==source)
assert(not v.hidden and v.mode==1 and v.mesh.mode==2)
-- Simulate a pointer starting inside the uncut Vehicle collision.
local obstruction=boat
local hit={IsValid=valid,GetOwner=function()return obstruction end}
local eye={X=-1700,Y=285,Z=-560}
local detector={IsValid=valid,bAllowInteract=true,GetHoverResult=function()
    return {Component={get=function()return hit end}}
end}
local pawn={InteractiveDetectorPointerComponent=detector,IsGrabbingObject=function()return false end}
local pc={PlayerCameraManager={IsValid=valid,GetCameraLocation=function()return eye end,
    GetCameraRotation=function()return {} end},WasInputKeyJustPressed=function()return false end}
function boat:GetTransform()return {} end
fresh.pass={wet=true,pawn=pawn}
fresh.math={GetForwardVector=function()return {} end,InverseTransformLocation=function()return eye end,
    InverseTransformDirection=function()return {X=1,Y=0,Z=0} end}
function v:ConnectCableToSocket(who) assert(who==pawn) self.hasLead=true return 0 end
function v:ReleaseSocketCable(who) assert(who==pawn) self.hasLead=false end
local function aim(pressed,t) return power.control(fresh,pc,pawn,pressed,t) end
obstruction=a
assert(not aim(true,0) and v.hasLead)
obstruction=boat
eye.Y=322
assert(not aim(true,0))
eye.Y=285
assert(aim(false,0):find("Disconnect"))
assert(aim(true,1) and not v.hasLead)
assert(aim(true,1.1) and not v.hasLead)
assert(aim(false,2):find("Connect"))
assert(aim(true,2) and v.hasLead)
fresh.sealed=true
power.update(fresh)
assert(not aim(true,3) and v.hasLead)
print("Moonpool battery endpoint, gate access, rollback and restored cable identity passed")

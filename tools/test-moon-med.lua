-- Native health lead and charge belong to the saved actor. A room refresh
-- must not spawn a new station, reset the charge or adopt another player's.
local b={RootComponent={}}
local other={RootComponent={}}
local trim={medX=-1999,medY=16}
local writes,actors={},{}
local S={hull=function(boat,id) assert(boat==b and id=="Moonpool.Med") return "Med" end}
function S.read(k) return writes[k] or 0 end
local function record(k,v) writes[k]=v end
local function valid() return true end
local function actor(id)
    local root={}
    function root:SetSimulatePhysics(value) assert(not value) end
    function root:SetCollisionEnabled(mode) self.collision=mode end
    function root:SetRelativeScale3D(scale) self.scale=scale end
    function root:K2_SetRelativeLocationAndRotation(p,r) self.pos,self.rot=p,r end
    local a={RootComponent=root,Charge=100,IsValid=valid,bCollectable=true,
        DestructibleObjectComponent={bIsDestructible=true},
        PersistentComponent={PersistentUniqueId=id},
        ModuleComponent={GetNumSockets=function() return 1 end,Sockets={{Port={ResourceType=6}}}}}
    function a:IsActorBeingDestroyed() return self.dead end
    function a:K2_DestroyActor() self.dead=true end
    function a:GetClass() return {GetFName=function() return {ToString=function() return "BP_Module_BotHealStation_C" end} end} end
    function a:K2_AttachToComponent(c)
        assert(c==b.RootComponent and self.RootComponent.collision==0)
        self.boat=b
        return true
    end
    function a:GetAttachParentActor() return self.boat end
    actors[#actors+1]=a
    return a
end
local unrelated=actor(4)
unrelated.boat=b
local nearby=actor(6)
nearby.boat=other
record("Med.Unit.0000000000000006",1)
local asset={IsValid=valid}
function b:GetWorld() return self end
function b:GetTransform() return 1 end
function b:K2_GetActorRotation() return 1 end
function asset:Conv_ObjectToSoftObjectReference(a) return a end
function asset:Conv_RotatorToQuaternion() return {} end
function asset:TransformLocation(t,p) return p end
local id=-123
function asset:SpawnActorForItem(world,data,t,_,options)
    assert(world==b and data==asset and not options.bSimulatePhysics and not options.bResolveOverlaps)
    assert(t.Translation.X==trim.medX+22 and t.Translation.Y==trim.medY)
    local a=actor(id)
    return {{get=function() return a end}}
end
local env=setmetatable({
    StaticFindObject=function() return asset end,
    FindAllOf=function(s) assert(s=="BP_Module_BotHealStation_C") return actors end,
    FName=function(v) return v end,
    require=function(k)
        if k=="sy_audio" then return function() return {play=function() end} end end
        if k=="sy_state" then return S end
        assert(k=="sy_moon_trim")
        return trim
    end
},{__index=_G})
local med=assert(loadfile("src/ShipYard/Scripts/sy_moon_med.lua","t",env))()
local apply,undo=med.install(b)
assert(apply(record))
local a=actors[3]
assert(writes["Med.Unit.ffffffffffffff85"]==1)
assert(a.boat==b and not a.bCollectable and not a.DestructibleObjectComponent.bIsDestructible)
local root=a.RootComponent
assert(root.collision==1 and root.pos.X==trim.medX+22 and root.rot.Yaw==-90)
assert(root.scale.Z*240<=210 and root.scale.Y*70<=45)
a.Charge=37
root.pos=nil
local pool={boat=b,med=true}
a.boat=nil
med.build(pool,nil,function() end,nil,trim.medX,trim.medY)
assert(not root.pos and #actors==3)
a.boat=b
med.sync(pool)
assert(root.pos.Y==trim.medY and a.Charge==37 and #actors==3)
assert(not unrelated.RootComponent.pos and not nearby.RootComponent.pos)
local duplicate=med.install(b)
assert(not pcall(duplicate,record) and #actors==3)

-- Connect the integrated lead. Only Voyage, via the actual sockets, can
-- deliver health or debit charge. Neither action is mocked on the pawn.
local pos={X=-1850,Y=16,Z=-294}
local function socket(address,p)
    local v={IsValid=valid,ConnectionCable={}}
    function v:GetAddress() return address end
    function v.ConnectionCable:get() return v.lead end
    function v:IsSocketConnectedOrHasCable() return self.lead~=nil end
    function v:K2_GetComponentLocation() return p end
    function v:K2_GetComponentRotation() return {} end
    return v
end
local v=socket(42,{X=-1961,Y=16,Z=-237})
local s=socket(43,pos)
v.IntegratedCableLength=150
v.IntegratedCable={IsValid=valid,CableClass={IsValid=valid}}
function v:IsValidConnection(other) return other==s end
a.VoyageModuleSocketView=v
a.ConsumePerTick=1.5
local detector={IsValid=valid,bAllowInteract=true}
local pawn={InteractiveDetectorPointerComponent=detector,IsValid=valid,ElectricSocket=s}
function pawn:IsActorBeingDestroyed() return false end
function pawn:IsGrabbingObject() return self.busy end
local hp=193
function pawn:GetHealth(now,max) now.Health,max.MaxHealth=hp,200 return true end
pool.pass={pawn=pawn}
local function identity(_,_,p) return p end
local function forward() return {X=-1,Y=0,Z=0} end
pool.math={InverseTransformLocation=identity,InverseTransformDirection=identity,GetForwardVector=forward,
    MakeTransform=function(_,p) return p end}
local cam={IsValid=valid,GetCameraRotation=forward}
function cam:GetCameraLocation() return {X=-1880,Y=16,Z=-205} end
local pc={PlayerCameraManager=cam}
function pc:WasInputKeyJustPressed(k) return self.key==k.KeyName end

pool.clock=asset
local count,live=0,0
function asset:BeginDeferredActorSpawnFromClass(ctx,cls,t)
    assert(ctx==a and cls==v.IntegratedCable.CableClass and t==v:K2_GetComponentLocation())
    count,live=count+1,live+1
    local c={IsValid=valid}
    function c:GetAddress() return 44 end
    function c:IsActorBeingDestroyed() return self.dead end
    function c:K2_DestroyActor() assert(not self.dead) self.dead=true live=live-1 end
    function c:IsConnected() return v.lead==self and s.lead==self end
    return c
end
function asset:FinishSpawningActor(c)
    assert(c.bIntegratedCable and c.ItemsConsumed==0 and c.MaxLength==150 and c.MaxLengthBase==150)
    c.ready=true
end
function asset:ConnectCable(c,from,to)
    assert(c.ready and from==v and to==s and not s.lead and not v.lead)
    v.lead=c
    if not self.fail then s.lead=c end
end
function asset:DisconnectCable(c,destroy)
    assert(destroy)
    if v.lead==c then v.lead=nil end
    if s.lead==c then s.lead=nil end
end

assert(med.control(pool,pc,pawn,true,1)=="Connected")
pc.key="E"
med.frame(pool,pawn)
assert(med.control(pool,pc,pawn,false,1.01):find("Disconnect"))
assert(live==1 and count==1 and s.lead==v.lead and hp==193 and a.Charge==37)
assert(med.control(pool,pc,pawn,false,1.5)=="Disconnected")
assert(not v.lead and not s.lead and live==0)
pc.key="Gamepad_FaceButton_Left"
assert(med.control(pool,pc,pawn,false,2)=="Connected")
pos.X=-1660
med.frame(pool,pawn)
assert(not v.lead and not s.lead and live==0)
assert(med.control(pool,pc,pawn,true,3):find("Move closer"))
pos.X=-1850
s.lead={}
assert(med.control(pool,pc,pawn,true,4):find("Free chest"))
s.lead=nil
pawn.busy=true
assert(med.control(pool,pc,pawn,true,4):find("Free chest"))
pawn.busy=false
v.lead={}
assert(not med.control(pool,pc,pawn,true,4))
v.lead=nil
hp=200
assert(med.control(pool,pc,pawn,true,4)=="Health full")
hp=160
a.Charge=0
assert(med.control(pool,pc,pawn,true,4):find("Recharging") and count==2)
a.Charge=20
asset.fail=true
assert(med.control(pool,pc,pawn,true,5)=="Check heal cable")
assert(not v.lead and live==0)
asset.fail=false
assert(med.control(pool,pc,pawn,true,6)=="Connected")
med.remove(pool)
assert(not s.lead and not v.lead and live==0)
assert(undo() and a.dead)
id=0
apply,undo=med.install(b)
assert(not pcall(apply,record))
assert(undo() and actors[4].dead and not unrelated.dead and not nearby.dead)
print("Moonpool native station mount, ownership, charge and rollback passed")

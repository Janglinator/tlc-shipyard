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

-- Aim at the housing to run a short treatment. Keep the real plug clear
-- for native interaction and do not allow simultaneous cable treatment.
local v={IntegratedCableLength=150,IsValid=valid}
function v:GetAddress() return 42 end
function v:IsSocketConnectedOrHasCable() return self.busy end
a.VoyageModuleSocketView=v
a.PercentageChange,a.ConsumePerTick,a.IntervalTime,a.Attribute=.015,1.5,.15,8
function a:SetCharge(n) assert(n>=0) self.Charge=n end
function a:BeginTick() self.recharging=true end
function a:K2_GetActorLocation() return {} end
local detector={IsValid=valid,bAllowInteract=true}
function detector:GetHoverReference() return self.hit end
local pawn={InteractiveDetectorPointerComponent=detector,IsValid=valid,SurvivalComponent={}}
function pawn:IsActorBeingDestroyed() return false end
local pos={X=-1850,Y=16,Z=-294}
function pawn:K2_GetActorLocation() return pos end
local hp=193
function pawn:GetHealth(now,max) now.Health,max.MaxHealth=hp,200 return true end
function pawn.SurvivalComponent:ChangeAttributeValue(t,n)
    assert(t==8 and n<=3 and hp+n<=200)
    if self.blocked then return false end
    hp=hp+n
    return true
end
pool.pass={pawn=pawn}
local function identity(_,_,p) return p end
local function forward() return {X=-1,Y=0,Z=0} end
pool.math={InverseTransformLocation=identity,InverseTransformDirection=identity,GetForwardVector=forward}
local cam={IsValid=valid,GetCameraRotation=forward}
function cam:GetCameraLocation() return {X=-1880,Y=16,Z=-205} end
local pc={PlayerCameraManager=cam,WasInputKeyJustPressed=function()return false end}
detector.hit=v
assert(not med.control(pool,pc,pawn,true,1))
detector.hit=nil
assert(med.control(pool,pc,pawn,true,1)=="Healing")
assert(hp==196 and a.Charge==35.5 and a.recharging)
med.frame(pool,pawn,1.05)
assert(hp==196)
med.frame(pool,pawn,1.16)
med.frame(pool,pawn,1.32)
assert(hp==200 and a.Charge==32.5 and med.control(pool,pc,pawn,true,2)=="Health full")
hp=160
med.control(pool,pc,pawn,true,3)
pos.X=-1660
med.frame(pool,pawn,3.2)
pos.X=-1850
med.frame(pool,pawn,3.4)
assert(hp==163 and a.Charge==31)
med.control(pool,pc,pawn,true,4)
v.busy=true
med.frame(pool,pawn,4.2)
assert(not med.control(pool,pc,pawn,true,4.5))
v.busy=false
assert(hp==166 and a.Charge==29.5)
pawn.SurvivalComponent.blocked=true
med.control(pool,pc,pawn,true,5)
assert(hp==166 and a.Charge==29.5)
pawn.SurvivalComponent.blocked=false
a.Charge=1.5
med.control(pool,pc,pawn,true,6)
med.frame(pool,pawn,6.2)
assert(hp==169 and a.Charge==0)
assert(undo() and a.dead)
id=0
apply,undo=med.install(b)
assert(not pcall(apply,record))
assert(undo() and actors[4].dead and not unrelated.dead and not nearby.dead)
print("Moonpool native station mount, ownership, charge and rollback passed")

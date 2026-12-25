local valid=function() return true end
local h={IsValid=valid,Health=9720,bInitialized=true,OverrideHealth=function(s,n)s.Health=n end,
    DestructibleObjectProperties={Health=10000,DirectDamageMultiplier=1,CollisionDamageMultiplier=.01}}
local p=h.DestructibleObjectProperties
local calls=0
local m={IsValid=valid,GetPhysicsAngularVelocityInRadians=function()return {X=.1,Y=-.2,Z=.3}end,
    AddTorqueInRadians=function(_,v,_,accel)
        assert(accel and v.X==-.2 and v.Y==.4 and v.Z==0)
        calls=calls+1
    end}
local b={DestructibleObjectComponent=h,VoyageModule={GetMaxDurability=function() return p.Health end},
    BuoyancyComponent={IsValid=valid,SimulatingComponent=m}}
local on,watts=true,8000
local a={IsValid=valid,IsActorBeingDestroyed=function()return false end,
    GetAttachParentActor=function(self)return self.boat end,boat=b,
    ModuleComponent={IsValid=valid,IsWorking=function()return on end,IsBroken=function()return false end,
        GetResourceConsumption=function()return watts end}}
local flags={}
local u=assert(loadfile("src/ShipYard/Scripts/sy_hull.lua","t",setmetatable({
    FName=function(s)return s end,FindAllOf=function()return {a}end,
    require=function(k)assert(k=="sy_handling")return {mark=function(_,id)return flags[id] or 0 end}end
},{__index=_G})))()
u.sync(b)
assert(h.Health==9720 and p.Health==10000 and u.supported(b,"Hull"))
local apply,undo=u.reinforce(b)
assert(apply() and h.Health==12220 and p.Health==12500)
assert(undo() and h.Health==9720 and p.Health==10000)
assert(apply())
flags.Hull=1
flags.Armor=1
flags.Stabilizer=1
h.Health=7500
p.Health=10000
u.sync(b)
u.sync(b)
assert(h.Health==7500 and p.Health==12500 and not u.supported(b,"Hull"))
assert(p.DirectDamageMultiplier==.6 and p.CollisionDamageMultiplier==.008)
u.frame(b)
assert(calls==1)
watts=0
u.frame(b)
watts,on=8000,false
u.frame(b)
on,a.boat=true,{}
u.frame(b)
assert(not u.supported(b,"Stabilizer"))
u.sync(nil)
u.frame(b)
assert(calls==1)
print("Checked hull deficit, rollback, reload, non-stacking armor, unpowered and detached stabilizer")

-- A mock walk, submerged exit, return and lost pawn. No movement setters.
package.path="src/ShipYard/Scripts/?.lua;"..package.path
local function alive() return true end
local function capsule(name,response)
    local c={response=response,h=100,IsValid=alive}
    function c:GetFName() return {ToString=function() return name end} end
    function c:GetCollisionResponseToChannel(channel) assert(channel==6) return self.response end
    function c:SetCollisionResponseToChannel(channel,r) assert(channel==6) self.response=r end
    function c:GetUnscaledCapsuleHalfHeight() return self.h end
    function c:SetCapsuleHalfHeight(h) self.h=h end
    return c
end
local env=setmetatable({StaticFindObject=function(path) return path end},{__index=_G})
local P=assert(loadfile("src/ShipYard/Scripts/sy_moon_passage.lua","t",env))()
local a,b=capsule("CollisionCylinder",2),capsule("CollisionCylinderPhysical",1)
local cm={height=70,IsValid=alive}
function cm:GetCrouchedHalfHeight() return self.height end
function cm:SetCrouchedHalfHeight(h) self.height=h end
local pawn={CapsuleComponent=a,CharacterMovement=cm,IsValid=alive}
function pawn:IsUsingLadder() return self.ladder end
function pawn:IsSwimming() return self.swim end
function pawn:K2_GetActorLocation() return self.position end
local suit={IsValid=alive,IsVisible=alive,bOwnerNoSee=false}
function suit:SetOwnerNoSee(value) self.bOwnerNoSee=value end
function pawn:GetAttachedActors() end
function pawn:K2_GetComponentsByClass(path)
    if path=="/Script/Engine.MeshComponent" then return {{get=function()return suit end}} end
    return {{get=function()return a end},{get=function()return b end}}
end
local pool={boat={GetTransform=function()return {X=0,Y=0,Z=0} end,IsValid=alive},
    math={InverseTransformLocation=function(_,_,v)return v end}}
local function step(dx,z,active)
    pawn.position={X=-1800+dx,Y=370,Z=z}
    P.tick(pool,pawn)
    assert((pool.pass~=nil)==active)
    assert(a.response==(active and 0 or 2) and b.response==(active and 0 or 1))
end
step(160,34,false)
step(60,34,true)
step(35,-140,true)
assert(cm.height==100)
pawn.swim,pawn.bIsCrouched=true,true
step(0,-355,true)
step(0,-505,true)
assert(a.h==100 and cm.height==100)
step(0,-635,true)
assert(a.h<100 and a.h>70)
step(0,-712,true)
assert(a.h==70 and cm.height==70)
step(0,-820,false)
step(49,-720,false)
step(15,-727,true)
step(10,-450,true)
step(10,-376,true)
assert(a.h==100 and cm.height==100)
pawn.swim,pawn.bIsCrouched,pawn.ladder=false,false,true
step(0,-192,true)
assert(cm.height==70)
step(140,34,false)
step(0,-250,true)
P.tick(pool,nil)
assert(not pool.pass and a.response==2 and b.response==1)
pawn.ladder=false
step(0,-213,true)
assert(cm.height==100)
P.tick(pool,pool.boat)
assert(cm.height==70 and a.response==2 and b.response==1)
-- The stock head socket reaches past the wall on a dive. Preserve the
-- camera's own initial offset and ease out of the correction at the keel.
local parent={IsValid=alive}
local camera={IsValid=alive,IsActive=alive,RelativeLocation={X=2,Y=1,Z=5}}
function camera:GetAttachParent() return parent end
function camera:GetAttachSocketName() return "headSocket" end
function parent:GetSocketTransform(name)
    assert(name=="headSocket")
    return {X=-1957,Y=370,Z=pawn.position.Z}
end
function camera:K2_SetRelativeLocation(p) self.RelativeLocation=p end
function pool.math:TransformLocation(t,p)
    if not t then return p end
    return {X=t.X+p.X,Y=t.Y+p.Y,Z=t.Z+p.Z}
end
function pool.math:InverseTransformLocation(t,p)
    if not t then return p end
    return {X=p.X-t.X,Y=p.Y-t.Y,Z=p.Z-t.Z}
end
pawn.FirstPersonCameraComponent=camera
step(0,-610,true)
step(0,-530,true)
local x=camera.RelativeLocation.X
assert(x>115 and x<157 and camera.RelativeLocation.Z==5)
step(0,-530,true)
assert(camera.RelativeLocation.X==x and suit.bOwnerNoSee)
step(0,-780,true)
assert(camera.RelativeLocation.X==2 and not suit.bOwnerNoSee)
step(0,-430,true)
P.tick(pool,nil)
assert(camera.RelativeLocation.X==2 and camera.RelativeLocation.Y==1 and not suit.bOwnerNoSee)
print("Moonpool boundaries, native swim transitions and cleanup passed")

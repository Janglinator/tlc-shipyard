-- A mock walk, submerged exit, return and lost pawn. No movement setters.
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
local env=setmetatable({StaticFindObject=function() return {} end},{__index=_G})
local P=assert(loadfile("src/ShipYard/Scripts/sy_moon_passage.lua","t",env))()
local a,b=capsule("CollisionCylinder",2),capsule("CollisionCylinderPhysical",1)
local cm={height=70,IsValid=alive}
function cm:GetCrouchedHalfHeight() return self.height end
function cm:SetCrouchedHalfHeight(h) self.height=h end
local pawn={CapsuleComponent=a,CharacterMovement=cm,IsValid=alive}
function pawn:IsUsingLadder() return self.ladder end
function pawn:IsSwimming() return self.swim end
function pawn:K2_GetActorLocation() return self.position end
function pawn:K2_GetComponentsByClass()
    return {{get=function()return a end},{get=function()return b end}}
end
local pool={boat={GetTransform=function()return {} end,IsValid=alive},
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
assert(a.h<100 and a.h>70)
step(0,-634,true)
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
print("Moonpool boundaries, native swim transitions and cleanup passed")

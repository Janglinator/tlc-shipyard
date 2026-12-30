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
local env=setmetatable({FName=function(n)return n end,StaticFindObject=function(path) return path end},{__index=_G})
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
local smoother={IsValid=alive}
function smoother:GetAddress()return 1 end
function a:GetAddress()return 2 end
local mesh={parent=smoother,IsValid=alive}
function mesh:GetAttachParent()return self.parent end
function mesh:K2_AttachToComponent(next,_,l,r,s,weld)
    assert(l==0 and r==0 and s==0 and not weld)
    self.parent=next
    return true
end
pawn.Mesh,pawn.MeshSmoother=mesh,smoother
local pool={boat={GetTransform=function()return {X=0,Y=0,Z=0} end,IsValid=alive},
    math={InverseTransformLocation=function(_,_,v)return v end}}
local function step(x,y,z,active,wet)
    pawn.position={X=x,Y=y,Z=z}
    P.tick(pool,pawn)
    assert((pool.pass~=nil)==active and (not active or pool.pass.wet==wet))
    assert(mesh.parent==(active and a or smoother))
    assert(a.response==(active and 0 or 2) and b.response==(active and 0 or 1))
end
local function dive(z,active)
    step(-1766,320,z,active,true)
end
-- The lid remains walkable when shut, with no path in from the sea.
pool.sealed=true
step(-1766,336,-700,false)
cm.MovementMode=1
step(-1766,320,-324,true,false)
assert(cm.height==70)
step(-993,-236,-226,false)
pool.sealed=false
step(-1766,175,-324,true,false)
step(-993,-236,-226,false)
cm.MovementMode=nil
-- Neither the uncut rear deck nor the hull beside the new doorway opens.
step(-1800,370,34,false)
step(-1120,0,-226,false)
step(-1120,-130,-226,false)
step(-993,-236,-226,false)
step(-1120,-236,-226,true,false)
step(-1350,-236,-263,true,false)
step(-1540,-236,-294,true,false)
step(-1766,-236,-294,true,false)
-- Follow the dry rail past the open well to both new side bays.
step(-1954,336,-294,true,false)
step(-1954,540,-294,true,false)
step(-1260,430,-294,true,false)
step(-1260,-488,-294,true,false)
step(-1260,-488,-85,false)
step(-1260,-339,-294,false)
step(-1260,263,-294,false)
step(-1250,-236,-260,true,false)
step(-1766,135,-294,true,false)
assert(cm.height==70)
dive(-355,true)
assert(cm.height==100)
pawn.swim,pawn.bIsCrouched=true,true
dive(-440,true)
dive(-505,true)
assert(a.h==100 and cm.height==100)
dive(-635,true)
assert(a.h<100 and a.h>70)
dive(-740,true)
assert(a.h==70 and cm.height==70)
dive(-800,false)
-- On return the whole capsule must fit through the rectangular opening.
-- Crossing either side before entering leaves normal hull collision on.
step(-1606,320,-725,false)
step(-1766,480,-725,false)
step(-1676,430,-725,true,true)
step(-1606,480,-710,true,true)
dive(-450,true)
dive(-376,true)
assert(a.h==100 and cm.height==100)
pawn.swim,pawn.bIsCrouched,pawn.ladder=false,false,true
dive(-355,true)
assert(cm.height==70)
pawn.ladder=false
step(-1766,115,-294,true,false)
step(-1766,-236,-294,true,false)
step(-1120,-236,-226,true,false)
step(-993,-236,-226,false)
dive(-440,true)
P.tick(pool,nil)
assert(not pool.pass and cm.height==70 and a.response==2 and b.response==1)
dive(-440,true)
assert(cm.height==100)
P.tick(pool,pool.boat)
assert(cm.height==70 and a.response==2 and b.response==1)
-- The stock head socket reaches past the wall on a dive. Preserve the
-- camera's own initial offset and ease out of the correction at the keel.
local parent={IsValid=alive}
local camera={IsValid=alive,IsActive=alive,RelativeLocation={X=2,Y=1,Z=5}}
function camera:GetAddress() return 12 end
function camera:GetAttachParent() return parent end
function camera:GetAttachSocketName() return "headSocket" end
function parent:GetSocketTransform(name)
    assert(name=="headSocket")
    return {X=-1970,Y=515,Z=pawn.position.Z}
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
local function visible()
    local v=camera.RelativeLocation
    assert(v.X==2 and v.Y==1 and v.Z==5 and not suit.bOwnerNoSee)
end
step(-1766,-236,-294,true,false)
step(-1766,115,-294,true,false)
visible()
dive(-530,true)
local x,y=camera.RelativeLocation.X,camera.RelativeLocation.Y
local head=parent:GetSocketTransform("headSocket")
local eyeX,eyeY=head.X+x,head.Y+y
assert(eyeX> -1745-164 and eyeX< -1766 and eyeY<320+184 and eyeY>320)
assert(camera.RelativeLocation.Z==5)
dive(-530,true)
assert(camera.RelativeLocation.X==x and camera.RelativeLocation.Y==y and suit.bOwnerNoSee)
dive(-780,true)
visible()
dive(-430,true)
step(-1766,115,-294,true,false)
visible()
assert(pool.pass and cm.height==70)
dive(-430,true)
assert(suit.bOwnerNoSee)
P.tick(pool,nil)
visible()
local handoff={}
local body={X=-1766,Y=252,Z=-408}
local eye={Z=-370,Y=215}
P.board(handoff,body,eye,0,false)
eye.Z=-376
P.board(handoff,body,eye,.02,true)
assert(eye.Z==-370)
eye.Z=-358
P.board(handoff,body,eye,.04,true)
assert(eye.Z==-358)
body.Y=324
P.board(handoff,body,eye,.06,false)
assert(not handoff.climb)

-- A diving eye can reach into the side of a fitting even when the
-- character's own capsule stops short.
pool.guards={{x=-1968,y=510,z=-289,a=35,b=75,c=112}}
cm.MovementMode=1
step(-1880,512,-294,true,false)
step(-1880,512,-294,true,false)
assert(camera.RelativeLocation.X==37)
assert(suit.bOwnerNoSee,"Don't show the inside of the helmet against a dry fitting")
-- The eye has crossed both faces of the narrow rail. Keep it on
-- the approach side, without changing the swept capsule.
pool.guards={{x=-1920,y=510,z=-289,a=15,b=75,c=112}}
step(-1880,512,-294,true,false)
assert(camera.RelativeLocation.X==65 and suit.bOwnerNoSee)
pool.guards={}
step(-1880,512,-294,true,false)
visible()
-- Avoid undoing another system's decision to hide a mesh.
suit.bOwnerNoSee=true
pool.guards={{x=-1968,y=510,z=-289,a=35,b=75,c=112}}
step(-1880,512,-294,true,false)
step(-961,-236,-225,false,false)
assert(suit.bOwnerNoSee)
suit.bOwnerNoSee=false
visible()
print("Moonpool boundaries, native swim transitions and cleanup passed")

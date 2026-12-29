-- The anchor is the only source of truth. Exercise both command directions,
-- delayed opening, emergency stops, a missing helm and reversal in motion.
local hull,stops={},0
local env=setmetatable({
    require=function(name)
        if name=="sy_moon_stop" then
            return {engage=function(b,force)
                assert(force)
                stops=stops+1
                b.AnchorsDropped=true
            end}
        elseif name=="sy_moon_surface" then
            return {setOpen=function(_,v) hull[#hull+1]=v end}
        else return require(name) end
    end,
    FText=function(t) return t end,FName=function(n) return n end,
    FindAllOf=function() return {} end
},{__index=_G})
package.path="src/ShipYard/Scripts/?.lua;"..package.path
local gate=assert(loadfile("src/ShipYard/Scripts/sy_moon_gate.lua","t",env))()
local function valid() return true end
local function identity(_,_,p) return p end
local boat={IsValid=valid,AnchorsDropped=false,GetTransform=function() return {} end}
function boat:LiftAnchors() self.AnchorsDropped=false end
local button={IsValid=valid,down=false,commands=0}
function button:IsOnWithThreshold() return self.down end
function button:SetValue(v,silent)
    self.down=v==1
    if not silent then boat.AnchorsDropped=self.down self.commands=self.commands+1 end
end
local g={button=button,cover={},rail={},sign={},handle={},floor={}}
function g.sign:K2_SetText(t) self.text=t end
function g.sign:SetTextRenderColor() end
function g.handle:K2_SetRelativeRotation(r) self.roll=r.Roll end
function g.floor:SetCollisionEnabled(c) self.c=c end
local pawn={IsValid=valid,InteractiveDetectorPointerComponent={IsValid=valid,bAllowInteract=true}}
local p={X=-1761,Y=-202,Z=-294}
function pawn:K2_GetActorLocation() return p end
function pawn:IsSwimming() return self.swim end
function pawn:IsUsingLadder() return self.ladder end
local pool={boat=boat,pass={pawn=pawn},gate=g,ladder={},math={
    InverseTransformLocation=identity,InverseTransformDirection=identity,
    GetForwardVector=function() return {X=-1,Y=0,Z=0} end}}
function pool.ladder:SetActorEnableCollision(open) self.active=open end
local camera={IsValid=valid,GetCameraRotation=function() return {} end}
function camera:GetCameraLocation() return {X=p.X,Y=p.Y,Z=-253} end
local pcKey
local pc={PlayerCameraManager=camera,WasInputKeyJustPressed=function(_,k) return pcKey==k.KeyName end}
local now=0
local function tick(n)
    for i=1,n do
        now=now+.05
        gate.update(pool,pawn,now)
        assert(pool.sealed==(g.floor.c==3) and pool.sealed~=pool.ladder.active)
        if not pool.sealed then assert(hull[#hull]==1) end
    end
end
local function pull() return gate.control(pool,pc,pawn,true,now) end
tick(1)
assert(pool.sealed and g.status=="SEALED" and hull[1]==0)
pc.bShowMouseCursor=true
assert(not pull())
pc.bShowMouseCursor=false
p.Y=99
assert(not pull())
p.Y=-202
pcKey="Gamepad_FaceButton_Left"
assert(gate.control(pool,pc,pawn,false,now):find("Raise anchor"))
pcKey=nil
pull()
assert(boat.AnchorsDropped and button.down and button.commands==1 and stops==1)
tick(24)
assert(hull[#hull]==1 and pool.sealed)
tick(30)
assert(stops==1 and g.status=="POOL OPEN" and g.handle.roll==-180)
p.Y,p.Z=320,-525
button:SetValue(0,false)
tick(1)
assert(boat.AnchorsDropped and button.down and not pool.sealed and stops==2)
p.Y,p.Z=-202,-294
button:SetValue(0,false)
tick(22)
assert(pool.sealed and hull[#hull]==1 and g.handle.roll==0)
tick(30)
assert(g.status=="SEALED" and hull[#hull]==0)
p.Y=320
button:SetValue(1,false)
tick(65)
assert(g.status=="STEP CLEAR" and g.travel==0 and stops==3)
p.Y=-202
tick(32)
assert(g.travel>.46 and g.travel<1 and pool.sealed)
p.Y=320
tick(50)
assert(g.travel==0)
-- A swimmer outside the shut hull must be able to return once anchored.
p.Z=-684
tick(60)
assert(not pool.sealed and stops==3)
p.Y,p.Z=-202,-294
g.button=nil
assert(pull():find("Drop anchor"))
tick(55)
assert(pool.sealed and not boat.AnchorsDropped)
assert(pull():find("Raise anchor"))
tick(55)
assert(not pool.sealed and boat.AnchorsDropped and stops==4)
local connected=true
pool.power={socket={IsValid=valid,IsSocketConnectedOrHasCable=function()return connected end}}
assert(pull()=="Disconnect dive power" and boat.AnchorsDropped)
button:SetValue(0,false)
tick(2)
assert(boat.AnchorsDropped and not pool.sealed and stops==5)
connected=false
button:SetValue(0,false)
tick(52)
assert(pool.sealed and not boat.AnchorsDropped)
p.Y=320
connected=true
tick(55)
assert(stops==6 and boat.AnchorsDropped and g.status=="STEP CLEAR")
p.Y=-202
tick(55)
assert(not pool.sealed and stops==6)
-- Cold starts use the current occupant while the transient doors are rebuilt.
local function reload(y,z,down,swim,ladder)
    p.Y,p.Z=y,z
    pawn.swim,pawn.ladder=swim,ladder
    g.button=button
    button:SetValue(down and 1 or 0,false)
    g.travel,g.throw,g.last,g.time,g.down,pool.sealed=nil,nil,nil,nil,nil,nil
    tick(1)
end
connected=false
reload(330,-294,true)
tick(55)
assert(pool.sealed and g.status=="STEP CLEAR" and g.travel==0)
p.Y=-202
tick(55)
assert(not pool.sealed and g.status=="POOL OPEN")
reload(330,-327,true)
assert(pool.sealed and g.status=="STEP CLEAR")
reload(330,-391,true,true)
assert(not pool.sealed)
reload(200,-341,true,false,true)
assert(not pool.sealed)
reload(330,-560,false,true)
assert(not pool.sealed and boat.AnchorsDropped and button.down and stops==7)
reload(330,-920,false,true)
assert(pool.sealed and not boat.AnchorsDropped and stops==7)
reload(-202,-294,true)
assert(not pool.sealed and stops==7)
print("Moonpool deck and hull sequencing, lever, helm and occupancy passed")

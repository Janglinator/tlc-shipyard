-- Exercise the real berth, crane planner, stroke controllers and rig.
-- Use a moving pair of hull planes in place of Unreal collision and
-- capture the rendered tips at the effect boundary.
local b={x=0,y=0,z=285,yaw=0,AnchorsDropped=true,speed=0}
local function at(x,y,z)return {X=470000+x,Y=86000+y,Z=z}end
function b:K2_GetActorLocation() return at(self.x,self.y,self.z) end
function b:K2_GetActorRotation() return {Yaw=self.yaw} end
function b:GetActorUpVector() return {X=0,Y=0,Z=1} end
function b:GetVelocity() return {X=self.speed,Y=0} end
function b:IsValid()return true end
function b:IsActorBeingDestroyed()return false end
function b:GetAddress()return 17 end
local anchor={AnchorDropped=true,GetOwner=function()return b end}
function b:GetAttachParentActor()return b end
local main=b
local deps={sy_boat=function()return main end}
local api={}
local env=setmetatable({
    StaticFindObject=function()return api end,FName=function(n)return n end,
    FindAllOf=function(n)if n=="VoyageAnchorComponent" then return {anchor,anchor} end end
},{__index=_G})
function env.require(n)
    if deps[n] then return deps[n] end
    deps[n]=assert(loadfile("src/ShipYard/Scripts/"..n..".lua","t",env))()
    return deps[n]
end
deps.sy_geometry={at=at,rot=function(y,p,r)return {Yaw=y or 0,Pitch=p or 0,Roll=r or 0}end}
deps.sy_hangar,deps.sy_gates,deps.sy_salvage={},{},{}
local Y=env.require("sy_yard")
local function park(x,y,yaw,want)
    b.x,b.y,b.yaw=x,y,yaw
    local status,ready,r=Y.berth()
    assert(status==want,("%s at %d,%d,%d instead of %s"):format(status,x,y,yaw,want))
    assert(ready==(want=="READY" and b or nil))
    if main then
        assert(r.x==x and r.y==y and r.yaw==yaw)
        assert((r.gate<0 or r.quay<0)==(r.outside~=nil))
        assert(not r.outside or r.outside==status)
    else assert(not r) end
    return r
end
main=nil
park(0,0,0,"MAIN SHIP REQUIRED")
main=b
b.AnchorsDropped=false
park(0,0,0,"LOWER ANCHORS")
b.AnchorsDropped=true
anchor.AnchorDropped=false
park(0,0,0,"WAIT FOR ANCHORS")
anchor.AnchorDropped=true
b.speed=46
park(0,0,0,"WAIT FOR SHIP")
b.speed=0
for _,dir in ipairs({1,-1}) do
    local yaw=dir==1 and 0 or 180
    assert(math.abs(park(dir*2775,0,yaw,"READY").gate)<.001)
    assert(math.abs(park(0,dir*1270,yaw,"READY").quay)<.001)
    park(dir*2776,0,yaw,"BOW OUTSIDE BAY")
    park(-dir*2659,0,yaw,"STERN OUTSIDE BAY")
    park(0,dir*1271,yaw,"STERN OUTSIDE BAY")
    park(0,0,dir*90,"STERN OUTSIDE BAY")
    park(0,dir*50,dir*45,"READY")
    park(dir*2720,dir*400,yaw+20,"READY") -- tapered bow fits, rectangular bound would not
    park(0,dir*1210,yaw,"READY")
end

local component={get=function()return b end}
function b:GetOwner()return b end
local function axes()
    local a=math.rad(b.yaw)
    return math.cos(a),math.sin(a)
end
function api:LineTraceSingleByProfile(_,a,z,_,_,_,_,hit)
    local c,s=axes()
    local side=(a.Y<z.Y)==(c>0) and -1 or 1
    local x=a.X-470000-b.x
    local y=(side*749+x*s)/c
    if math.abs(y+b.y)>2040 or math.abs(x*c+y*s)>2172 then return false end
    hit.Component=component
    hit.ImpactPoint=at(x+b.x,y+b.y,a.Z)
    hit.ImpactNormal={X=-s*side,Y=c*side}
    return true
end
function api:SphereTraceSingleByProfile()return self.blocked end
local piece={}
setmetatable(piece,{__index=function()return function()return piece end end})
local function noop()end
local poses={}
deps.sy_rivetfx=function(_,_,i)
    return {stop=noop,update=function(_,_,h,tip)poses[i or 3]={h=h,tip=tip}end}
end
local rivet=env.require("sy_rivet")
local function run(x,y,yaw)
    park(x,y,yaw,"READY")
    local site={rig=function()return piece end,light=function()return piece end,
        moving=function()return piece,noop end}
    rivet.build(site)
    site.motion:resume()
    site.animate(0,b,b)
    local lead=site.motion
    assert(lead.goal,"No lead seam")
    local c,s=axes()
    local contacts={}
    for step=0,240 do
        local t=step/10
        b.z=285+21*math.sin(t)
        site.frame(t,b,b)
        if lead.phase=="idle" then break end
        for i=1,12 do
            local p=poses[i]
            local d,tip=p.h,p.tip
            assert(math.abs(d.x)<4500)
            if i~=1 and i~=7 then
                assert(d.x-poses[i-1].h.x>580,"Carriages crossed")
            end
            if d.arc or d.stage=="impact" or d.stage=="hammer" then
                local dx,dy=tip.x-x,tip.y-y
                local side=(i<=6)==(c>0) and -1 or 1
                local gap=side*(dy*c-dx*s)-749
                local ex,ey=d.x+d.ex-x,d.y+d.ey-y
                assert(side*(ey*c-ex*s)-749>144,"Elbow crossed the side plate")
                assert(gap>-.001 and gap<126.001,"Tool penetrated hull or missed seam")
                assert(math.abs(tip.z-b.z+83)<8.001,"Tool lost heave")
                if gap<.01 then contacts[i]=true end
            end
        end
    end
    assert(lead.phase=="idle")
    for i=1,12 do assert(contacts[i],"No contact on tool "..i) end
end
for _,dir in ipairs({1,-1}) do
    local yaw=dir==1 and 0 or 180
    run(dir*2760,dir*1230,yaw)
    run(-dir*2650,-dir*1240,yaw)
    run(dir*2360,dir*450,yaw+25)
    run(-dir*2100,dir*170,yaw+55)
    run(-dir*2950,-dir*200,yaw-56)
end
print("Checked full-hull berth limits and all twelve tool contacts on offset, angled and reversed hulls")

-- A save switch may recycle native addresses, including the world and
-- components on the old Rivet rig. No cleanup calls may cross worlds.
main=nil
function api:BoxTraceSingleByProfile() return false end
local world={IsValid=function()return true end,GetAddress=function()return 99 end}
local player={pos=at(0,0,0),GetWorld=function()return world end,
    K2_GetActorLocation=function(self)return self.pos end}
local count,stops=0,0
function deps.sy_geometry.new(w)
    count=count+1
    local root={name="StaticMeshActor_"..count}
    function root:IsValid()return not self.dead end
    function root:GetFName()return self end
    function root:ToString()return self.name end
    local site={world=w,ready=true,actors={root},beacons={}}
    function site.stopAnimation() stops=stops+1 end
    function site.remove() site.stopAnimation() end
    return site
end
local first=Y.update("one",player)
assert(Y.update("one",player)==first)
local second=Y.update("two",player)
assert(second~=first and stops==0,"Touched a previous world's lights on travel")
second.actors[1].name="UnrelatedActor"
local third=Y.update("two",player)
assert(third~=second and stops==0,"Reused a stale yard")
third.actors[1].dead=true
assert(Y.update("two",player)~=third and stops==0,"Tore down an expired world")
player.pos=at(160000,0,0)
assert(not Y.update("two",player) and stops==1,"Must stop live effects on distance stream-out")

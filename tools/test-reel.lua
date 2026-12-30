local paid=false
local b={}
local function yes()return true end
local line={IsValid=yes,IsA=yes,bIntegratedCable=true,IsConnected=function() return false end,
    GetAddress=function()return 17 end}
local valid={IsValid=yes}
local v={IsValid=yes,IntegratedCable=valid,IsSocketConnectedOrHasCable=function()return false end,
    ConnectionCable={get=function()return line end},K2_GetComponentLocation=function()return {X=0,Y=0,Z=0}end}
local clear,legacy=true,nil
local deps={sy_service={time=function()return 40 end},sy_state={read=function()return 4 end,hull=function()return "Oil" end,
    buy=function(_,_,check,apply) assert(check()) paid=apply() return paid end},
    sy_storage={resolve=function()return {}end},sy_boat=function()return b end,
    sy_yard={berth=function()return "Ready",b end},sy_mount={free=function()return clear end},
    sy_flow={owned=yes,
        tap=function(_,_,i)
            if i==1 then return v,{} end
            if legacy then return legacy,{} end
        end}}
local env=setmetatable({require=function(n)return deps[n]end,StaticFindObject=function()return valid end},{__index=_G})
local R=loadfile("src/ShipYard/Scripts/sy_reel.lua","t",env)()
local r={id="Oil"}
clear=false
local ok,why=R.allowed(b,r)
assert(not ok and why=="Clear wall socket")
clear=true
-- Both mounts on an older save must be disconnected before the upgrade.
legacy={IsSocketConnectedOrHasCable=yes,IntegratedCable=valid}
ok,why=R.allowed(b,r)
assert(not ok and why=="Disconnect wall socket")
legacy.IsSocketConnectedOrHasCable=function()return false end
R.buy(b,r,yes,{animate=function()end},0)
assert(paid and v.IntegratedCableLength==2000 and not v.bAllowMountedCable)
assert(legacy.IntegratedCableLength==2000 and not legacy.bAllowMountedCable)
local distance,drops=2000,0
local plug={GetOwner=function()return line end,IsValid=yes,
    K2_GetComponentLocation=function()return {X=distance,Y=0,Z=0}end}
local pl={IsA=yes,IsGrabbingObject=yes,GetGrabbedObject=function()return plug end,
    PhysicsGrabber={ReleaseObject=function(_,connect)assert(not connect) drops=drops+1 end}}
R.check(pl,{v})
assert(drops==0)
distance=2001
R.check(pl,{v})
assert(drops==1)
line.bIntegratedCable=false
R.check(pl,{v})
line.bIntegratedCable=true
line.IsConnected=yes
R.check(pl,{v})
R.check(pl,{})
assert(drops==1)
print("Reel mounting, 20 m boundary and foreign cable checks passed")

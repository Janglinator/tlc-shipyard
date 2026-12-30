-- Universal node. Exercise the real mount traces, slot projection,
-- socket registration, relocation and journal with a fake hull.
local function yes() return true end
local function no() return false end
local function noop() end
local function identity(v) return v end
local function vec(x,y,z) return {X=x,Y=y,Z=z} end
local function ref(o) return {get=function()return o end} end
local base="src/ShipYard/Scripts/"
local b={K2_GetActorRotation=noop,GetTransform=noop,K2_GetActorLocation=function()return vec(0,0,0)end}
local pc={PlayerCameraManager={IsValid=yes,GetCameraLocation=function()return vec(0,0,0)end,
    GetCameraRotation=function()return {Yaw=0,Pitch=0}end}}
function pc:K2_GetPawn() return {IsValid=yes} end
local vars={Level=5,["Trunk.Route"]=11}
local saving,age=false,45
local S={check=yes,hull=function(h,id)assert(h==b)return id end,
    read=function(k)return vars[k] or 0 end}
local refuse
function S.set(k,v)
    if k==refuse then refuse=nil error("Failed write") end
    vars[k]=v
end
local camera,wall,obstructed,miss,hatch,tx,feet
local stores={}
local game={HasPendingSaveGame=function()return saving end}
local mathlib={TransformLocation=function(_,_,v)return v end,InverseTransformLocation=function(_,_,v)return v end,
    ComposeRotators=function(_,r)return r end}
function mathlib:GreaterGreater_VectorRotator(d,r)
    local yaw,pitch=math.rad(r.Yaw),math.rad(r.Pitch)
    return vec(d.X*math.cos(pitch)*math.cos(yaw),d.X*math.cos(pitch)*math.sin(yaw),d.X*math.sin(pitch))
end
local k={}
function k:LineTraceSingleByProfile(_,a,z,_,_,_,_,hit,look)
    hit.Component=ref({GetOwner=function()return wall end})
    if look then
        hit.ImpactPoint=vec(camera.x,camera.y,camera.z)
        hit.ImpactNormal=mathlib:GreaterGreater_VectorRotator(vec(1,0,0),{Yaw=camera.yaw,Pitch=camera.pitch})
    else
        feet=feet+1
        if feet==miss then return false end
        hit.ImpactPoint=vec((a.X+z.X)*.5,(a.Y+z.Y)*.5,(a.Z+z.Z)*.5)
    end
    return true
end
function k:BoxTraceSingleByProfile(_,_,_,box)
    assert(box.X==19 and box.Y==56 and box.Z==69)
    return obstructed
end
local modules={sy_state=S,sy_boat=function()return b end,sy_kit={},sy_reel={},
    sy_gauges={reserved=no},
    sy_wireless={mount=function()return tx end},sy_service={time=function()return age end},
    sy_cargo_ports={site=function(_,n)if n==1 then return hatch end end},sy_cabinet={site=noop}}
local env=setmetatable({require=function(n)return assert(modules[n],n)end,FName=tostring,
    StaticFindObject=function(p)return p:find("Math") and mathlib or k end,
    FindFirstOf=function(id)return id=="PlayerController" and pc or game end,
    FindAllOf=function()return {} end},{__index=_G})
local function loadMod(id)
    modules[id]=assert(loadfile(base..id..".lua","t",env))()
    return modules[id]
end
local fit,K=loadMod("sy_fit"),loadMod("sy_catalog")
local M,F=loadMod("sy_mount"),loadMod("sy_trunk_fit")
local lanes={}
for i,r in ipairs(K.list) do lanes[r]=i end
modules.sy_storage={mark=function(_,r)return stores[lanes[r]] and 1 or 0 end,
    resolve=function(_,r)return stores[lanes[r]] end}
local P,N=loadMod("sy_flow"),loadMod("sy_node")
local art
function F.syncNode(_,m) art=m end
local function store(i,t)
    local c={Sockets={},GetAddress=identity,GetNumSockets=function(o)return #o.Sockets end,
        GetPrimaryResourceType=function()return t end}
    local a={IsValid=yes,ModuleComponent=c,FinishAddComponent=noop}
    function a:AddComponentByClass()
        local v={IsValid=yes,GetClass=identity,GetOwner=function()return a end,
            GetModule=function()return c end,GetAddress=identity,SetSocketID=function(o,id)o.SocketId=id end,
            Port={ResourceType=t,AdditionalAcceptedResourceTypes={},Bandwidth={}},
            GetSocketBandwidth=function(o)return o.Port.Bandwidth end,
            IsSocketConnectedOrHasCable=function(o)return o.busy end,
            K2_SetWorldLocationAndRotation=function(o,p)o.p=p end,K2_DestroyComponent=noop}
        return v
    end
    function c:AddExternalSocket(v)self.Sockets[#self.Sockets+1]=v end
    function c:GetSocketWithID(id)
        for _,v in ipairs(self.Sockets)do if v.SocketId==id then return v end end
    end
    function c:RemoveExternalSocket(v)assert(table.remove(self.Sockets)==v)end
    c.Sockets[1]=a:AddComponentByClass()
    stores[i]=a
end
store(1,16)
store(2,0)
local m={x=500,y=120,z=60,pitch=0,yaw=90}
camera,wall,feet=m,b,0
assert(not N.owned(b) and not N.place(b,m))
vars.Trunk=1
vars.Level=4
assert(not N.owned(b))
vars.Level=5
assert(N.owned(b) and not N.place({},m))
wall={}
assert(not N.place(b,m))
wall=b
miss=9
assert(not N.check(b,m))
miss=nil
obstructed=true
assert(not N.place(b,m))
obstructed=false
assert(not N.check(b,{x=-345,y=-135,z=260,yaw=0,pitch=0}))
hatch=m
assert(not N.check(b,m))
hatch=nil
tx=m
assert(not N.check(b,m))
tx=nil
vars["Diesel.Flow"]=1
M.write(S.set,"Diesel.Flow.1",m)
assert(not N.check(b,m))
vars["Diesel.Flow.1.x"]=0
refuse="Trunk.Node.y"
assert(not N.place(b,m) and not N.mount(b) and not art)
assert(#stores[1].ModuleComponent.Sockets==1 and #stores[2].ModuleComponent.Sockets==1)
assert(N.place(b,m))
assert(N.reserved(b,m) and art==m)
assert(not N.reserved(b,{x=500,y=90,z=60}))
local v=stores[1].ModuleComponent.Sockets[2]
assert(v.SocketId=="ShipYardBankNodeDiesel" and v.p.X==466 and v.p.Y==134 and v.p.Z==94)
store(4,4)
N.sync(b,stores)
N.sync(b,stores)
assert(#stores[1].ModuleComponent.Sockets==2 and P.valid(stores[4],K.list[4]))
local nextPos={x=420,y=120,z=100,pitch=90,yaw=0}
assert(not N.place(b,nextPos)) -- aim changed
camera=nextPos
saving=true
assert(not N.place(b,nextPos))
saving=false
age=2
assert(not N.place(b,nextPos))
age=31
v.busy=true
assert(not N.place(b,nextPos))
v.busy=false
refuse="Trunk.Node.yaw"
assert(not N.place(b,nextPos) and N.mount(b).x==m.x and v.p.Y==134)
assert(N.place(b,nextPos) and v.p.Z==114 and v.p.X==386 and v.p.Y==154)
N.sync(nil)
assert(not art)
store(1,16)
store(2,0)
store(4,4)
P,N=loadMod("sy_flow"),loadMod("sy_node")
N.sync(b,stores)
local restored=stores[1].ModuleComponent.Sockets[2]
assert(restored.SocketId==v.SocketId and restored.p.Z==114 and art.pitch==90)
print("Universal node fits, entitlement, occupancy, 9 support checks, relocation, rollback and reload passed")

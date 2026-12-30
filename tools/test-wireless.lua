-- T10. Real budget, reserve and cycle code against native-shaped inputs.
local function yes() return true end
local function no() return false end
local b={id="boat",GetTransform=function()return {}end}
local shore={id="shore"}
local data={Level=5}
local S={hull=function(h,k)return h.id.."."..k end,check=yes,
    set=function(k,v)data[k]=v end,read=function(k)return data[k] or 0 end}
local game={IsValid=yes,HasPendingSaveGame=function(self)return self.saving end}
local lib={TransformLocation=function(_,_,p)return p end}
local function cell(n)
    local c={IsValid=yes,amount=n,max=100}
    function c:GetPrimaryResourceType()return 0 end
    function c:GetResourceAmount(t)assert(t==0) return self.amount end
    function c:GetMaxResourceAmount(t)assert(t==0) return self.max end
    function c:RemoveResource(t,n,mode)
        assert(t==0 and n>0 and mode==2)
        self.amount=self.amount-n
    end
    function c:ForceAddResource(t,n)
        assert(t==0 and n>0)
        self.amount=self.amount+n
    end
    return c
end
local source=cell(100)
local deps={sy_state=S,sy_boat=function()return b end,
    sy_storage={resolve=function(h,r)
        assert(h==b and r.id=="Battery")
        return {ModuleComponent=source}
    end}}
local env=setmetatable({require=function(k)return assert(deps[k],k)end,
    StaticFindObject=function()return lib end,
    FindFirstOf=function(s)assert(s=="VoyageGameStateSubsystem")return game end},{__index=_G})
local function load(k)
    deps[k]=assert(loadfile("src/ShipYard/Scripts/"..k..".lua","t",env))()
    return deps[k]
end
local K=load("sy_catalog")
local reserve=load("sy_reserve")
load("sy_cycle")
local W=load("sy_wireless")
local actors={}
function b:GetAttachedActors(out)
    for i,a in ipairs(actors) do out[i]={get=function()return a end} end
end
local function port(kind,resource)
    return {IsValid=yes,Port={ResourceType=resource or 0,Type=kind or 1},
        IsSocketConnectedOrHasCable=function(self)return self.wired end}
end
local function add(label,distance)
    local c=cell(0)
    local a={ModuleComponent=c,parent=b,IsActorBeingDestroyed=no,IsValid=yes,IsA=yes}
    c.Sockets={port(),port(0,4)}
    c.distance=distance or 0
    c.actor=a
    function c:GetNumSockets()return #self.Sockets end
    function c:GetDesiredModuleState()return self.off and 0 or 2 end
    function c:GetItemData()return {IsValid=yes,Name={ToString=function()return label end}}end
    function a:GetAttachParentActor()return self.parent end
    function a:K2_GetActorLocation()return {X=-345,Y=0,Z=260+c.distance} end
    actors[#actors+1]=a
    return c
end
local a=add("A",1200)
local other=add("Other")
other.actor.parent=shore
add("Virtual").Sockets[1].bIsVirtual=true
add("Output").Sockets[1]=port(2)
add("Battery").Sockets[1]=port(0)
add("Mixed").Sockets[2]=port(2)
add("Water").Sockets[1]=port(1,4)
local r=W.list[1]
local q=W.quote(r,1)
assert(q.rate:find("12 kW shared") and q.hint:find("unwired gear"))
assert(r.installed:find("Build > Shipyard") and r.hint:find("PECO"))
assert(not W.allowed(b,r,q) and not W.quote(r,2))
data.Level=6
assert(W.allowed(b,r,q))
W.preview(b)
W.sync(b,0)
local preview=W.preview(b)
assert(#preview==1 and preview[1].metres==12 and not preview[1].reason)
W.toggle(b)
assert(not W.on(b))
data["boat.Wireless"]=1
assert(not W.allowed(b,r,q))
W.toggle(b)
assert(W.on(b) and not W.on(shore))
W.sync(b,0)
local function close(x,y)assert(math.abs(x-y)<1e-7,x.." vs "..y)end
W.frame(b,0)
W.frame(b,.05)
assert(source.amount==100)
W.frame(b,.3)
close(a.amount,1)
close(source.amount,98.75)
-- All three checks must apply between the slower preview refreshes.
a.distance=1201
W.frame(b,.6)
a.distance=1199
a.actor.parent=shore
W.frame(b,.9)
a.actor.parent=b
a.Sockets[1].wired=true
W.frame(b,1.2)
close(source.amount,98.75)
W.sync(b,3)
assert(W.preview(b)[1].reason=="Wired")
a.Sockets[1].wired=false
a.distance=1201
W.sync(b,6)
assert(W.preview(b)[1].reason=="Out of range")
a.distance=100
local d=add("B",1000)
W.sync(nil)
W.preview(b)
W.sync(b,10)
assert(W.on(b))
W.frame(b,10)
W.frame(b,10.3)
W.frame(b,10.6)
close(a.amount,2)
close(d.amount,1)
close(source.amount,96.25)
close(other.amount,0)
assert(reserve.set(b,K.list[2],96))
W.frame(b,10.9)
close(source.amount,96.25)
assert(reserve.set(b,K.list[2],0))
game.saving=true
W.frame(b,11.2)
game.saving=false
W.frame(b,80)
close(source.amount,96.25)
W.frame(b,80.3)
close(source.amount,95)
close(a.amount+d.amount,4)
W.toggle(b)
W.frame(b,80.6)
close(source.amount,95)

-- Old orders have no Build flag and keep the original cabin origin. A
-- new order needs a physical fitting before it can send any energy.
assert(W.ready(b) and not W.mount(b))
W.sync(nil)
data["boat.Wireless"]=nil
local near={x=-345,y=0,z=260,pitch=90,yaw=0}
local far={x=1500,y=0,z=260,pitch=0,yaw=0}
assert(not W.place(b,near))
deps.sy_yard={berth=function()return "READY",b end}
function S.buy(key,cost,verify,apply)
    assert(key=="boat.Wireless" and #cost==6 and verify() and apply(S.set))
    S.set(key,1)
    return true
end
assert(W.buy(b,r,yes,{animate=yes},0,q):find("Build"))
assert(not W.ready(b))
W.toggle(b)
W.sync(b,100)
assert(not W.on(b) and #W.preview(b)==0)
assert(not W.place(shore,near))
game.saving=true
assert(not W.place(b,near))
game.saving=false
data.Level=5
assert(not W.place(b,near))
data.Level=6

-- Exercise the actual mount journal and non-colliding case assembly.
local clear,trunk,node,aim=false,false,false,near
deps.sy_fit={}
local M=load("sy_mount")
function M.clear(h,m)
    assert(h==b and m)
    if m~=aim then return false,"Aim at the preview again" end
    return clear,"Occupied"
end
deps.sy_node={reserved=function()return node end}
deps.sy_trunk_fit={reserved=function()return trunk end}
deps.sy_cargo_ports={site=function()end}
deps.sy_cabinet={site=function()end}
deps.sy_gauges={reserved=no}
deps.sy_flow={owned=no}
load("sy_kit")
assert(not W.place(b,near))
clear,trunk=true,true
assert(not W.place(b,near))
trunk,node=false,true
assert(not W.place(b,near))
node=false
assert(not W.place(b,far))
aim=far
env.FName=tostring
b.K2_GetActorRotation=yes
lib.ComposeRotators,lib.Conv_RotatorToQuaternion,lib.IsValid=yes,yes,yes
function lib:GetBoundingBox()
    return {Min={X=-1,Y=-1,Z=-1},Max={X=1,Y=1,Z=1}}
end
local count,live,components,color=0,0,0
local function collision(_,n)assert(n==0)end
function b:GetWorld()return self end
function b:SpawnActor(_,pos)
    count,live=count+1,live+1
    local actor={StaticMeshComponent={SetMobility=yes,SetCollisionEnabled=collision},
        IsValid=function(self)return not self.gone end,GetAttachParentActor=function()return b end,
        K2_AttachToComponent=yes,SetActorEnableCollision=function(_,on)assert(not on) end}
    function actor:AddComponentByClass()
        components=components+1
        return {SetCollisionEnabled=collision,SetStaticMesh=yes,SetMobility=yes,SetMaterial=yes,
            CreateDynamicMaterialInstance=function()
                return {SetVectorParameterValue=function(_,_,c)color=c end}
            end}
    end
    function actor:K2_DestroyActor() assert(not self.gone) self.gone=true live=live-1 end
    return actor
end
assert(W.place(b,far))
assert(live==1 and count==1 and components>=10 and color.R>color.B)
assert(W.ready(b) and not W.on(b) and W.mount(b).x==far.x)
assert(W.reserved(b,far) and not W.reserved(b,near))
W.toggle(b)
W.sync(b,101)
assert(color.B>color.R and W.preview(b)[1].reason=="Out of range")
W.frame(b,101)
W.frame(b,101.3)
close(source.amount,95)
local write=S.set
aim=near
function S.set(k,v)
    if k=="boat.Wireless.Mount.z" then S.set=write error("write interrupted") end
    write(k,v)
end
assert(not W.place(b,near) and live==1 and W.mount(b).x==far.x and W.on(b))
assert(W.place(b,near) and live==1 and W.reserved(b,near))
W.sync(b,102)
assert(not W.preview(b)[1].reason)
W.frame(b,102)
W.frame(b,102.3)
close(source.amount,93.75)
W.sync(nil)
assert(live==0)
W=load("sy_wireless")
W.sync(b,103)
W.sync(b,104)
assert(live==1 and W.mount(b).pitch==90 and W.on(b) and not W.preview(b)[1].reason)
W.sync(nil)
assert(live==0)
print("Wireless Build placement, legacy origin, eligibility, live range, cable priority, reserve and reload passed")

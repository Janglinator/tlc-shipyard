-- Run from the repository root with Lua 5.4. Rotate the hull so every
-- local axis differs from its world axis and move it away from the origin.
local base="src/ShipYard/Scripts/"
local function yes() return true end
local function no() return false end
local function ref(x) return {get=function() return x end} end
local function vec(x,y,z) return {X=x,Y=y,Z=z} end
local function near(a,b)
    assert(math.abs(a.X-b.X)+math.abs(a.Y-b.Y)+math.abs(a.Z-b.Z)<.001)
end
local function add(p,n,d) return vec(p.X+n.X*d,p.Y+n.Y*d,p.Z+n.Z*d) end
local function world(p) return vec(11000+p.Z,-19000+p.X,700+p.Y) end
local function direction(n) return vec(n.Z,n.X,n.Y) end
local tf,rot={},{}
local hull={IsValid=yes,IsActorBeingDestroyed=no,GetTransform=function() return tf end,
    K2_GetActorRotation=function() return rot end,K2_GetActorLocation=function() return world(vec(0,0,0)) end}
local mathlib={}
function mathlib:TransformLocation(t,p) assert(t==tf) return world(p) end
function mathlib:InverseTransformLocation(t,p)
    assert(t==tf)
    return vec(p.Y+19000,p.Z-700,p.X-11000)
end
function mathlib:GreaterGreater_VectorRotator(d,r) return add(vec(0,0,0),r,d.X) end
function mathlib:ComposeRotators(r,h)
    assert(h==rot and r.Roll==0)
    local pitch,yaw=math.rad(r.Pitch),math.rad(r.Yaw)
    return direction(vec(math.cos(pitch)*math.cos(yaw),math.cos(pitch)*math.sin(yaw),math.sin(pitch)))
end
local p,n,dist,owner,cables=vec(0,-413,-211),vec(0,0,1),180,hull,{}
local pawn={IsValid=yes}
local camera={IsValid=yes,GetCameraLocation=function() return world(add(p,n,dist)) end,
    GetCameraRotation=function() return direction(add(vec(0,0,0),n,-1)) end}
local pc={K2_GetPawn=function() return pawn end,PlayerCameraManager=camera}
local missing,uneven,blocked,count,ignored=nil,false,false,0
local k={}
function k:LineTraceSingleByProfile(ctx,a,b,name,complex,ignore,debug,hit,skip)
    assert(name=="BlockAll")
    hit.Component=ref({GetOwner=function() return owner end})
    if skip then
        assert(ctx==pawn)
        near(b,world(add(p,n,dist-300)))
        if dist>300 then return false end
        hit.ImpactPoint,hit.ImpactNormal=world(p),direction(n)
    else
        count=count+1
        if count==missing then return false end
        hit.ImpactPoint=vec((a.X+b.X)/2,(a.Y+b.Y)/2,(a.Z+b.Z)/2)
        if uneven then hit.ImpactPoint=add(hit.ImpactPoint,direction(n),3) end
    end
    return true
end
function k:BoxTraceSingleByProfile(ctx,a,b,size,r,name,complex,ignore)
    near(a,world(add(p,n,16)))
    near(r,direction(n))
    near(size,vec(14,14,14))
    ignored=ignore
    return blocked
end
local env=setmetatable({
    FindFirstOf=function(name) assert(name=="PlayerController") return pc end,
    FindAllOf=function(name) assert(name=="VoyageCableComponent") return cables end,
    FName=tostring,StaticFindObject=function(path) return path:find("Math") and mathlib or k end
},{__index=_G})
local fit=assert(loadfile(base.."sy_fit.lua","t",env))()
env.require=function(id) assert(id=="sy_fit") return fit end
local M=assert(loadfile(base.."sy_mount.lua","t",env))()
local state={}
local function record(key,v) assert(v>0 and math.type(v)=="integer") state[key]=v end
local function read(key) return state[key] or 0 end
local function check(normal,pitch,yaw)
    n=normal
    count=0
    local m=assert(M.aim(hull,pc))
    assert(count==5 and m.pitch==pitch and m.yaw==yaw)
    assert(m.x==p.X and m.y==p.Y and m.z==p.Z)
    M.write(record,"Fresh",m)
    local loaded=assert(M.read(read,"Fresh"))
    assert(not M.read(read,"Salt"))
    local at,r=M.pose(hull,loaded)
    near(at,world(add(p,n,2)))
    near(r,direction(n))
    assert(M.clear(hull,loaded))
    return loaded
end
check(vec(0,0,1),90,0)
check(vec(0,0,-1),-90,0)
check(vec(1,0,0),0,0)
check(vec(0,1,0),0,90)
check(vec(0,-1,0),0,-90)
check(vec(-1,0,0),0,180)
local s=math.sqrt(.5)
local m=check(vec(s,-s,0),0,-45)
local fixture={IsValid=yes}
assert(M.clear(hull,m,fixture) and #ignored==1 and ignored[1]==fixture)
assert(M.free(hull,m,{fixture}) and ignored[1]==fixture)
owner=fixture
assert(not M.aim(hull,pc))
owner=hull
dist=301
assert(not M.aim(hull,pc) and not M.clear(hull,m) and M.free(hull,m))
dist=180
p.X=5
assert(not M.clear(hull,m),"Confirmation must not follow a changed target")
p.X=0
count,missing=0,4
assert(not M.aim(hull,pc),"Missing corner support")
missing,uneven=nil,true
assert(not M.clear(hull,m))
uneven,blocked=false,true
assert(not M.clear(hull,m),"New object after preview")
blocked=false
local offset=16
cables={{IsValid=function()return true end,GetOwner=function() return hull end,GetCableParticleLocations=function(_,out)
    local center=add(p,n,offset)
    out[1],out[2]=ref(world(add(center,vec(0,0,1),-50))),ref(world(add(center,vec(0,0,1),50)))
end}}
local ok,reason=M.clear(hull,m,fixture)
assert(not ok and reason=="Crossing cable")
offset=38
assert(M.clear(hull,m))
state["Fresh.yaw"]=400
assert(not M.read(read,"Fresh"))
state["Fresh.yaw"]=nil
assert(not M.read(read,"Fresh"))

-- Fittings with no collision, and saved taps still awaiting a socket.
local tap,tx,hatch,controls,trunk,node,display
local modules={
    sy_state={read=read,hull=function(b,id)assert(b==hull) return id end},
    sy_trunk_fit={reserved=function(route)assert(route==12) return trunk end},
    sy_node={reserved=function()return node end},
    sy_catalog={list={{},{}}},
    sy_cargo_ports={site=function(_,i)if i==2 then return hatch end end},
    sy_cabinet={site=function()return controls end},
    sy_gauges={reserved=function(_,m,w,h)return M.panelOverlap(m,w,h,display,45,9,38)end},
    sy_wireless={reserved=function(_,m)return M.panelOverlap(tx,27,27,m,0,0,0)end},
    sy_flow={owned=yes,tap=function(_,_,i)if i==2 then return nil,tap end end}
}
env.require=function(id)return assert(modules[id],id)end
local pos={x=200,y=100,z=-111,pitch=0,yaw=180}
local edge={x=200,y=125,z=-111,pitch=0,yaw=180}
local other={x=240,y=125,z=-111,pitch=0,yaw=0}
state["Trunk.Route"]=12
trunk=true
assert(M.fittingBlocked(hull,pos,"tap")=="Keep trunk clear")
trunk,node=false,true
assert(M.fittingBlocked(hull,pos,"wireless")=="Keep node clear")
node,hatch=false,edge
assert(M.fittingBlocked(hull,pos,"wireless")=="Keep cargo hatch clear")
assert(not M.fittingBlocked(hull,other,"tap"))
hatch,controls=nil,edge
assert(M.fittingBlocked(hull,pos,"tap")=="Keep controls clear")
controls,display=nil,pos
assert(M.fittingBlocked(hull,pos,"wireless")=="Keep storage display clear")
assert(M.fittingBlocked(hull,pos,"tap")=="Keep storage display clear")
display,tx=nil,edge
assert(M.fittingBlocked(hull,pos,"tap")=="Keep transmitter clear")
assert(not M.fittingBlocked(hull,pos,"wireless"))
tx,tap=nil,edge
assert(M.fixtureBlocked(hull,pos,40,19,45))
assert(not M.fixtureBlocked(hull,other,32,42))
assert(M.fittingBlocked(hull,pos,"wireless")=="Keep wall sockets clear")
assert(M.fittingBlocked(hull,pos,"tap",other)=="Keep wall sockets clear")
assert(not M.fittingBlocked(hull,pos,"tap",{x=200,y=125,z=-111}))
assert(not M.fittingBlocked(hull,other,"tap"))
assert(M.panelOverlap(pos,13,13,edge,8,32,42))
assert(not M.panelOverlap(pos,56,69,other,8,68,57))
print("Checked hull-only aim, six mounting faces, angled walls, saved pose, clearance and retries")

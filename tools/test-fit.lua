-- Run from the repository root using Lua 5.4.
local F=assert(loadfile("src/ShipYard/Scripts/sy_fit.lua"))()
local f=F.station(1)
local function point(x,y,z) return {X=f.x+x,Y=f.y+y,Z=f.z+z} end
local function crosses(a,b) return F.crosses(a,b,f,48,48,118,70) end
assert(crosses(point(-550,0,0),point(700,0,0)))
assert(crosses(point(50,50,55),point(20,45,55)))
assert(crosses(point(-40,-25,-300),point(-40,-25,300)))
assert(not crosses(point(-550,50,0),point(700,50,0)))
assert(not crosses(point(-100,-300,0),point(-49,250,0)))
for i=1,22 do
    local a=F.station(i)
    assert(a.x>100 and a.z==111 and a.index==i)
    for j=1,i-1 do
        local b=F.station(j)
        assert(math.abs(a.x-b.x)>=120 or math.abs(a.y-b.y)>=120)
    end
end
local current={index=1,compact=false,name=f.name}
F.scan=function(_,index) assert(index==1) return current end
assert(F.confirm({},f))
current.compact=true
assert(not F.confirm({},f))
f.compact=true
assert(F.confirm({},f))
current.blocked="Cable"
assert(not F.confirm({},f))

-- One rotated, translated hull, a roof line and a cable under the cargo deck.
local function pos(x,y,z) return {X=x,Y=y,Z=z} end
local function ref(v) return {get=function() return v end} end
local transform,rotation,player={},{Yaw=90},{}
local hull={GetTransform=function() return transform end,K2_GetActorRotation=function() return rotation end,
    K2_GetActorLocation=function() return pos(9000,-3000,250) end,
    IsValid=function() return true end,IsActorBeingDestroyed=function() return false end}
local mathlib={
    TransformLocation=function(_,tf,p)
        assert(tf==transform)
        return pos(9000-p.Y,-3000+p.X,250+p.Z)
    end,
    InverseTransformLocation=function(_,tf,p)
        assert(tf==transform)
        return pos(p.Y+3000,9000-p.X,p.Z-250)
    end
}
local reads=0
local function cable(z)
    return {GetOwner=function() return hull end,GetCableParticleLocations=function(_,out)
        reads=reads+1
        out[1],out[2]=ref(pos(8990,-3200,z+250)),ref(pos(8990,-2800,z+250))
    end}
end
local gear={}
function gear:GetClass() return self end
function gear:GetFName() return self end
function gear:ToString() return "BP_Module_Water_Pump_C" end
local obstacle,ignored
local k={BoxTraceSingleByProfile=function(_,pc,a,last,size,r,name,complex,ignore,debug,hit,skip)
    assert(pc==player and r==rotation and a.X==8990 and a.Y==-2980 and a.Z==250+f.z+7)
    assert(size.X==10 and size.Y==11 and size.Z==12 and name=="BlockAll" and not skip)
    ignored=ignore
    for _,actor in ipairs(ignore) do if actor==obstacle then return false end end
    if not obstacle then return false end
    hit.Component=ref({GetOwner=function() return obstacle end})
    return true
end}
local env=setmetatable({
    FName=tostring,FindFirstOf=function() return player end,
    StaticFindObject=function(path) return path:match("KismetMath") and mathlib or k end,
    FindAllOf=function() return {cable(-260),cable(610)} end
},{__index=_G})
local fit=assert(loadfile("src/ShipYard/Scripts/sy_fit.lua","t",env))()
local ctx=fit.space(hull)
f={x=20,y=10,z=-267}
local function query(ignore) return fit.obstruction(ctx,f,10,11,12,7,ignore) end
assert(query()=="Crossing cable" and #ignored==1 and ignored[1]==hull)
f.z=603
assert(query()=="Crossing cable")
f.z=110
assert(not query(),"Distinct cables must never be joined")
obstacle=gear
assert(query()=="Water Pump" and not query({hull,gear}))
obstacle=hull
assert(not query() and query({})=="Ship structure")
assert(reads==2,"Multiple queries must reuse one snapshot")
print("Checked 22 mounts, changed clearance, hull transforms, cable spans and actor exclusions")

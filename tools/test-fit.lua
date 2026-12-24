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
print("Checked segments, 22 mount positions and changed clearance")

-- Synthetic stern with a ridge between two material islands.
package.path="src/ShipYard/Scripts/?.lua;"..package.path
local clip=require("sy_moon_clip")
local keel=require("sy_moon_keel")
local surface=require("sy_moon_surface")
local shaft=require("sy_moon_shaft")
local function near(a,b) assert(math.abs(a-b)<1e-6,("%g ~= %g"):format(a,b)) end
local function bottom(x,y)
    return -200+math.max(-x,0)*.6+math.max(x,0)*.1+y*.1
end
local function section(x0,x1)
    local s={vertices={},indices={0,1,2,2,3,0},uv={}}
    for i,x in ipairs({x0,x1,x1,x0}) do
        local y=i<=2 and -150 or 150
        s.vertices[i]={X=x,Y=y,Z=bottom(x,y)}
        s.uv[i]={X=(x-x0)/(x1-x0),Y=y/300+.5}
    end
    return s
end
local function area(s)
    local result=0
    for i=1,#s.indices,3 do
        local a,b,c=s.vertices[s.indices[i]+1],s.vertices[s.indices[i+1]+1],s.vertices[s.indices[i+2]+1]
        result=result+((b.X-a.X)*(c.Y-a.Y)-(b.Y-a.Y)*(c.X-a.X))*.5
    end
    return result
end
local cut={-90,90,-75,75,-300,-80,true}
local parts={}
for i,s in ipairs({section(-150,0),section(0,150)}) do
    local skin,door=clip.cut(s,table.unpack(cut))
    near(area(skin)+area(door),area(s))
    near(area(door),90*150)
    for j,p in ipairs(door.vertices) do
        near(p.Z,bottom(p.X,p.Y))
        near(door.uv[j].X,(p.X-s.vertices[1].X)/150)
    end
    parts[i]=door
end
local rails,sides=keel.build(parts,cut,-75)
local perimeter=0
local function atSeam(p)
    return math.abs(p.Z-bottom(p.X,p.Y))<1e-6
end
for i=1,#rails.steel.vertices,3 do
    local p,q=rails.steel.vertices[i],rails.steel.vertices[i+1]
    if atSeam(p) and atSeam(q) then
        perimeter=perimeter+math.abs(q.X-p.X)+math.abs(q.Y-p.Y)
    end
end
near(perimeter,2*(180+150))
near(area(rails.inside),-180*150)
for _,s in pairs(rails) do
    for i,p in ipairs(s.vertices) do
        assert(p.Z>=bottom(p.X,p.Y)-1e-6 and p.Z<=-75)
        local n=s.normals[i]
        near(n.X*n.X+n.Y*n.Y+n.Z*n.Z,1)
    end
end
assert(not pcall(keel.build,{parts[1]},cut,-75))

-- Non-zero mesh pivot. Sample every face across every subdivision, including
-- the sloped transition at the join of the two original sections.
local boxes=keel.blockers(sides,11,-7,-350,-396)
local coverage={0,0,0,0}
for _,b in ipairs(boxes) do
    near(b.z+b.h/2,-396)
    assert(b.h>0 and b.w>0 and b.d>0)
    local x,y=b.x-11,b.y+7
    local alongX=math.abs(y)>75
    local side=alongX and (y<0 and 1 or 3) or (x<0 and 4 or 2)
    coverage[side]=coverage[side]+(alongX and b.w or b.d)
    near(alongX and b.d or b.w,6)
    near(alongX and math.abs(y) or math.abs(x),alongX and 78 or 93)
    for n=0,20 do
        local u=alongX and x+b.w*(n/20-.5) or (x<0 and -90 or 90)
        local v=alongX and (y<0 and -75 or 75) or y+b.d*(n/20-.5)
        local clearance=b.z-b.h/2-(bottom(u,v)-350)
        assert(clearance>=10-1e-6 and clearance<=18+1e-6)
    end
end
for i,size in ipairs({180,150,180,150}) do near(coverage[i],size) end
assert(#boxes>4 and #boxes<32)

-- Check the native skin handoff, intermediate stroke and mid-stroke reversal.
local function component()
    return {
        SetVisibility=function(self,value) self.visible=value end,
        SetMeshSectionVisible=function(self,i,value) self[i]=value end,
        K2_SetRelativeLocation=function(self,v) self.location=v end
    }
end
local hull,skin,door=component(),component(),component()
local guide=component()
local pool={wetParts={guide},originals={Hull_Hull_Geo=hull},keel={skin=skin,door=door,x=5,y=10,z=-2}}
surface.setOpen(pool,0)
assert(hull.visible and not skin.visible and not door.visible and not guide.visible)
near(door.location.X,5)
surface.setOpen(pool,.5)
assert(not hull.visible and skin.visible and door.visible and guide.visible)
local half=door.location
assert(half.X>5 and half.X<5+2*shaft.rx and half.Y==10 and half.Z>-2)
surface.setOpen(pool,.5)
assert(door.location==half)
surface.setOpen(pool,.4)
assert(door.location.X<half.X)
surface.setOpen(pool,1)
assert(not hull.visible and skin.visible and not door.visible)
surface.setOpen(pool,0)
assert(hull.visible and not skin.visible and not door.visible and not guide.visible)
near(door.location.Z,-2)
print("Curved keel, exact offcut, inner reveal and travel panel handoff passed")

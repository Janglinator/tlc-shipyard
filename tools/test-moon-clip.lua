-- Run from the repository root with Lua 5.4.
local clip=assert(loadfile("src/ShipYard/Scripts/sy_moon_clip.lua"))()
local function point(x,y,z) return {X=x,Y=y,Z=z} end
local function near(a,b) assert(math.abs(a-b)<1e-7,("%g ~= %g"):format(a,b)) end
local function cut(s) return clip.cut(s,-70,70,-70,70,-10,10) end
local function triangle(a,b,c) return {vertices={a,b,c},indices={0,1,2}} end
local function plate(z)
    return {vertices={point(-120,-120,z),point(120,-120,z),point(120,120,z),point(-120,120,z)},
        indices={0,1,2,2,3,0},normals={},uv={},tangents={},material=7}
end
local function area(s,u,v,sign)
    local sum=0
    for i=1,#s.indices,3 do
        local a=s.vertices[s.indices[i]+1]
        local b=s.vertices[s.indices[i+1]+1]
        local c=s.vertices[s.indices[i+2]+1]
        local signed=(b[u]-a[u])*(c[v]-a[v])-(c[u]-a[u])*(b[v]-a[v])
        assert(signed*sign>0,"Degenerate face or reversed winding")
        sum=sum+signed*sign/2
    end
    return sum
end

-- No copy on a miss, even when the triangle's bounding box overlaps the hole.
for _,s in ipairs({plate(-10),plate(10),plate(200),
    triangle(point(35,120,0),point(120,35,0),point(120,120,0)),
    triangle(point(20,120,0),point(120,20,0),point(120,120,0))}) do
    assert(cut(s)==s)
end
local gone=cut(triangle(point(-70,-70,0),point(70,-70,0),point(70,70,0)))
assert(#gone.vertices==0 and #gone.indices==0)

-- The new deck edges share the same vertices, with per-corner shading and UVs.
local deck=plate(0)
for i,v in ipairs(deck.vertices) do
    deck.normals[i]=point(v.X/200,0,.8)
    deck.uv[i]={X=v.X/240+.5,Y=v.Y/240+.5}
    deck.tangents[i]={TangentX=point(.8,0,-v.X/200),bFlipTangentY=true}
end
local trimmed=cut(deck)
near(area(trimmed,"X","Y",1),240*240-140*140)
assert(trimmed.material==7 and #deck.indices==6 and #deck.vertices==4)
assert(cut(trimmed)==trimmed)
local corners={}
for i,v in ipairs(trimmed.vertices) do
    assert(math.abs(v.X)>=70 or math.abs(v.Y)>=70)
    near(trimmed.uv[i].X,v.X/240+.5)
    near(trimmed.uv[i].Y,v.Y/240+.5)
    local n=trimmed.normals[i]
    local t=trimmed.tangents[i]
    assert(t.bFlipTangentY)
    near(n.X/n.Z,v.X/160)
    near(n.X^2+n.Z^2,1)
    near(t.TangentX.Z,-n.X)
    near(t.TangentX.X,n.Z)
    if math.abs(v.X)==70 and math.abs(v.Y)==70 then
        local key=2*v.X+v.Y
        assert(not corners[key],"Shared deck edge was split twice")
        corners[key]=true
    end
end
for _,key in ipairs({-210,-70,70,210}) do assert(corners[key]) end

-- Preserve a real texture seam, even when the two UV islands share positions.
deck.vertices[5],deck.vertices[6]=deck.vertices[3],deck.vertices[1]
deck.normals,deck.tangents={},{}
deck.uv[4],deck.uv[5],deck.uv[6]={X=3,Y=1},{X=4,Y=1},{X=3,Y=0}
deck.indices={0,1,2,4,3,5}
local seam=cut(deck)
local sides={}
for i,v in ipairs(seam.vertices) do
    if v.X==70 and v.Y==70 then sides[#sides+1]=seam.uv[i].X end
end
assert(#sides==2)
near(math.abs(sides[1]-sides[2]),3)

-- A vertical surface crossing both Z limits keeps the portions above and below.
local wall=plate(0)
for _,v in ipairs(wall.vertices) do v.Z,v.Y=v.Y,0 end
wall.indices={2,1,0,0,3,2}
local rem=cut(wall)
near(area(rem,"X","Z",-1),240*240-140*20)
assert(#rem.normals==0 and #rem.uv==0 and #rem.tangents==0)
assert(cut(rem)==rem)

-- Preserve unrelated faces both before and after the first clipped face.
local layers=plate(-68.41)
for _,v in ipairs(layers.vertices) do v.X,v.Y=v.X-1800,v.Y+370 end
for _,z in ipairs({-631.2,200}) do
    for i=1,3 do local v=layers.vertices[i] layers.vertices[#layers.vertices+1]=point(v.X,v.Y,z) end
end
layers.indices={4,5,6,0,1,2,2,3,0,7,8,9}
local aft=clip.cut(layers,-1870,-1730,300,440,-90,-60)
near(area(aft,"X","Y",1),2*240*240-140*140)
assert(aft.vertices[aft.indices[1]+1].Z==-631.2 and aft.vertices[aft.indices[#aft.indices]+1].Z==200)
print("Moonpool aperture, winding, seam, shading and deck limits passed")

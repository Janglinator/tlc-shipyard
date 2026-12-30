-- Run with Lua 5.4 from the repository root. Check the layout without
-- loading game assets. Bounds can catch gaps but cannot see holes in a mesh.
package.path = "src/ShipYard/Scripts/?.lua;" .. package.path
FName = FName or tostring
local G = require("sy_geometry")
local abs = math.abs
local function dot(a,b)
    return a[1]*b[1]+a[2]*b[2]+a[3]*b[3]
end

local function cross(a,b)
    return {a[2]*b[3]-a[3]*b[2],a[3]*b[1]-a[1]*b[3],a[1]*b[2]-a[2]*b[1]}
end

local function extent(box,axis)
    local u = box.axes
    return abs(dot(u[1],axis))*box.a + abs(dot(u[2],axis))*box.b + abs(dot(u[3],axis))*box.c
end

local function bounds(id,x,y,z,l,w,h,r)
    assert(l>0 and w>0 and h>0,id)
    r = type(r)=="table" and r or G.rot(r)
    local yaw,pitch,roll = math.rad(r.Yaw),math.rad(r.Pitch),math.rad(r.Roll)
    local cy,cp,cr = math.cos(yaw),math.cos(pitch),math.cos(roll)
    local sy,sp,sr = math.sin(yaw),math.sin(pitch),math.sin(roll)
    -- Unreal rotates local X forward, Y right and Z up.
    local axes = {
        {cp*cy,cp*sy,sp},
        {sr*sp*cy-cr*sy,sr*sp*sy+cr*cy,-sr*cp},
        {-cr*sp*cy-sr*sy,sr*cy-cr*sp*sy,cr*cp}
    }
    local box = {id=id,x=x,y=y,z=z,a=l/2,b=w/2,c=h/2,axes=axes,rot=r,links={}}
    box.dx = extent(box,{1,0,0})
    box.dy = extent(box,{0,1,0})
    box.dz = extent(box,{0,0,1})
    return box
end

-- Separating axis test. Cull distant pieces before testing the 15 axes.
local function touches(a,b)
    if abs(a.x-b.x)>a.dx+b.dx+.001 or abs(a.y-b.y)>a.dy+b.dy+.001
        or abs(a.z-b.z)>a.dz+b.dz+.001 then return false end
    local delta = {a.x-b.x,a.y-b.y,a.z-b.z}
    local function gap(axis)
        return abs(dot(delta,axis)) > extent(a,axis)+extent(b,axis)+.001
    end
    for i=1,3 do
        if gap(a.axes[i]) or gap(b.axes[i]) then return false end
        for j=1,3 do
            if gap(cross(a.axes[i],b.axes[j])) then return false end
        end
    end
    return true
end

local boxes,seals = {},{}
local function noop() end
local stub = {SetSpecularScale=noop,SetLightColor=noop,SetIntensity=noop,GetMaterial=noop,SetActorHiddenInGame=noop}
function stub:CreateDynamicMaterialInstance() return {IsValid=function() return false end} end
local function fixture() return stub,noop end
local s = {beacons={},label=fixture,pad=fixture,light=fixture,model=fixture,moving=fixture,solid=noop}
local dry={}
function s.dry(x,y,z,l,w,h)
    assert(x==0 and abs(y)==3400 and not dry[y])
    assert(l/2<4800 and l/2>=4795,"Water exclusion reaches a ramp or misses deck")
    assert(abs(y)-w/2>2000 and abs(y)+w/2>=4795,"Water exclusion in lane or misses deck")
    assert(z-h/2<0 and z+h/2>400,"Exclusion must span waves above the floor")
    dry[y]=true
end
local seated={[100]=0,[785]=0,[3525]=0}
local stairWall,rail
function s.mesh(id,x,y,z,l,w,h,r)
    local center,height=G.seatPanel(id,z,h,r)
    local b=bounds(id,x,y,center,l,w,height,r)
    boxes[#boxes+1] = b
    if id=="wall" or id=="liner" or id=="steel" then
        local deck=math.floor(z-h/2+.5)
        if seated[deck] and b.dz==height/2 then
            -- Simple bounds contact at the crest of a tread is insufficient.
            -- Require an overlap inside even the thinnest deck, not below it.
            local depth=deck-(b.z-b.dz)
            assert(depth>=16 and depth<36,"Unseated panel at "..x..", "..y)
            assert(b.z+b.dz==z+h/2,"Shifted top edge")
            seated[deck]=seated[deck]+1
            b.floor=deck
        else
            assert(center==z and height==h,"Shifted header or wall-mounted panel")
        end
    end
    if x==-2740 and y==-3500 then
        if id=="steel" then stairWall=b elseif id=="girder" then rail=b end
    end
    return stub
end

function s.part(x,y,z,l,w,h,color,solid)
    if not solid then return stub end -- sign plates
    local seal = {x=x,y=y,SetActorHiddenInGame=noop}
    function seal:SetActorEnableCollision(enabled) self.closed=enabled end
    seals[#seals+1] = seal
    return seal
end

local function assemble()
    require("sy_salvage").plan(s)
    require("sy_gates")(s)
    require("sy_hangar").build(s)
    require("sy_powerhall").build(s)
    require("sy_restoration")(s)
    for level=1,6 do
        local start=#boxes
        s.restore(level)
        if level>1 then assert(#boxes>start) end
        for i=start+1,#boxes do
            local b=boxes[i]
            assert(abs(b.y)-b.dy>=2000,b.id.." in lane")
        end
        local count=#boxes
        s.restore(level)
        assert(#boxes==count,"Duplicate restoration")
    end
end
assemble()
assert(dry[-3400] and dry[3400],"Both lower wings must be dry")
for deck,n in pairs(seated) do assert(n>0,"No grounded partitions at "..deck) end
assert(stairWall and rail and touches(stairWall,rail) and rail.dx>=stairWall.dx
    and rail.z-rail.dz<100 and rail.z+rail.dz>100,"Missing west stair kick rail")

local function location(p)
    return ("%s at %.2f, %.2f, %.2f"):format(p.id,p.x,p.y,p.z)
end

local foundation
for i,a in ipairs(boxes) do
    if not foundation or a.z<foundation.z then foundation=a end
    for j=1,i-1 do
        local b=boxes[j]
        if touches(a,b) then
            a.links[#a.links+1]=b
            b.links[#b.links+1]=a
        end
    end
end

local todo={foundation}
while #todo>0 do
    local a=table.remove(todo)
    a.supported=true
    for _,b in ipairs(a.links) do
        if not b.supported then
            b.supported=true
            todo[#todo+1]=b
        end
    end
end

local pipes,contacts=0,0
for _,a in ipairs(boxes) do
    assert(a.supported,"Detached "..location(a))
    if a.floor then
        -- An overhead connection can pass the generic support test even
        -- when the deck is missing. Sample both ends and the midpoint.
        local axis=a.axes[1]
        for _,offset in ipairs({1-a.a,0,a.a-1}) do
            local x,y=a.x+offset*axis[1],a.y+offset*axis[2]
            local seatedHere=false
            for _,d in ipairs(a.links) do
                if (d.id=="deck" or d.id=="floor") and d.z+d.dz==a.floor
                    and abs(x-d.x)<=d.dx and abs(y-d.y)<=d.dy and a.z-a.dz>=d.z-d.dz then
                    seatedHere=true
                    break
                end
            end
            assert(seatedHere,"Unsupported foot of "..location(a))
            contacts=contacts+1
        end
    end
    if a.id=="pipe" then
        pipes=pipes+1
        local axis=a.axes[1]
        for _,sign in ipairs({-1,1}) do
            local d=sign*a.a
            local face=bounds("end",a.x+d*axis[1],a.y+d*axis[2],a.z+d*axis[3],1,2*a.b,2*a.c,a.rot)
            local joined=false
            for _,b in ipairs(a.links) do
                if touches(face,b) then joined=true break end
            end
            assert(joined,"Exposed end "..sign.." of "..location(a))
        end
    end
end

local recovery={}
for _,row in ipairs(s.finds) do
    local id,kind,x,y,z=table.unpack(row)
    assert(math.abs(y)>2500 or (z>=3525 and math.abs(x)>2250),id.." in lane or building square")
    if kind=="checkpoint" or kind=="heal" then
        assert(x>-870 and x<40 and y>-4025 and y< -3115 and z==785,id.." outside recovery room")
        recovery[kind]=true
    end
end
assert(recovery.checkpoint and recovery.heal)
assert(#seals==6)
local function playerAt(x,y,z)
    return {K2_GetActorLocation=function() return G.at(x,y,z) end}
end
local outside=playerAt(-1800,-2370,202)
s.shutters(false,outside)
for _,seal in ipairs(seals) do assert(seal.closed) end
s.shutters(true,outside)
for _,seal in ipairs(seals) do assert(seal.closed==false) end
-- Simulate loading an unpowered save inside the old gallery.
s.shutters(false,playerAt(-435,-3600,887))
for _,seal in ipairs(seals) do assert(seal.closed==(seal.x~=-435 or seal.y~=-4025)) end
print(("Checked %d static pieces, %d floor contacts, %d pipes, %d placements and %d shutters"):format(
    #boxes,contacts,pipes,#s.finds,#seals))

-- Mesh-local cm. The stern curves up both aft and outboard. Each side of
-- the well follows the actual cut vertices, including intermediate creases.
local K={}

local function section()
    return {vertices={},indices={},normals={},uv={},tangents={}}
end

local function direction(x,y,z)
    local l=math.sqrt(x*x+y*y+z*z)
    return {X=x/l,Y=y/l,Z=z/l}
end

-- Clockwise faces in Unreal. Face normals preserve the sharp bends in
-- the rolled edge. The stock skin and outside of the panel keep their UVs.
local function face(s,a,b,c)
    local x,y,z=b.X-a.X,b.Y-a.Y,b.Z-a.Z
    local u,v,w=c.X-a.X,c.Y-a.Y,c.Z-a.Z
    local normal=direction(v*z-w*y,w*x-u*z,u*y-v*x)
    local tangent={TangentX=direction(x,y,z),bFlipTangentY=false}
    for _,p in ipairs({a,b,c}) do
        local i=#s.vertices+1
        s.indices[i],s.vertices[i],s.normals[i],s.tangents[i]=i-1,p,normal,tangent
        s.uv[i]={X=(p.X+p.Y)/100,Y=p.Z/100}
    end
end

local function lift(p)
    return {X=p.X,Y=p.Y,Z=p.Z+5}
end

-- Trace the four seams counterclockwise in XY. Distinct material and UV
-- islands can contribute the same seam position more than once.
function K.build(panels,cut,top)
    local x0,x1,y0,y1=table.unpack(cut,1,4)
    local result={steel=section(),enamel=section(),guide=section(),inside=section()}
    local sides={{},{},{},{}}
    local covered=0
    for _,panel in ipairs(panels) do
        local v=panel.vertices
        for _,p in ipairs(v) do
            if p.Y==y0 then table.insert(sides[1],p) end
            if p.X==x1 then table.insert(sides[2],p) end
            if p.Y==y1 then table.insert(sides[3],p) end
            if p.X==x0 then table.insert(sides[4],p) end
        end
        -- A steel backing faces into the well even on a single-sided hull.
        local ix=panel.indices
        for i=1,#ix,3 do
            local a,b,c=v[ix[i]+1],v[ix[i+1]+1],v[ix[i+2]+1]
            local area=((b.X-a.X)*(c.Y-a.Y)-(b.Y-a.Y)*(c.X-a.X))*.5
            assert(area>0,"Unexpected keel winding")
            covered=covered+area
            face(result.inside,lift(a),lift(c),lift(b))
        end
    end
    -- Refuse a partial cut (e.g. a changed stern or a detached second skin).
    assert(math.abs(covered-(x1-x0)*(y1-y0))<.1,"Incomplete keel panel")
    local function rail(p)
        -- Inset each ring on both axes so adjacent sides meet at the
        -- corners. The visible reveal always lies above the keel surface.
        local function at(inset,z)
            return {X=p.X+inset*(x1+x0-2*p.X)/(x1-x0),
                Y=p.Y+inset*(y1+y0-2*p.Y)/(y1-y0),Z=z}
        end
        assert(p.Z+22<top,"Insufficient keel clearance")
        return {p,at(4,p.Z+5),at(5,p.Z+10),at(5,p.Z+13),at(5,p.Z+16),
            at(2,p.Z+20),at(2,top)}
    end
    for i,side in ipairs(sides) do
        local axis=i%2==1 and "X" or "Y"
        local width=axis=="X" and x1-x0 or y1-y0
        table.sort(side,function(a,b) return (a[axis]-b[axis])*(i<3 and 1 or -1)<0 end)
        assert(#side>=2 and math.abs(side[1][axis]-side[#side][axis])>=width-.001,
            "Incomplete keel edge")
        local a=rail(side[1])
        for j=2,#side do
            local p=side[j]
            if math.abs(a[1][axis]-p[axis])>.0001 then
                local b=rail(p)
                for n=1,#a-1 do
                    local s=n==3 and result.guide or n==6 and result.enamel or result.steel
                    face(s,a[n],b[n],b[n+1])
                    face(s,a[n],b[n+1],a[n+1])
                end
                -- Close the moving panel's five-centimetre edge.
                face(result.inside,a[1],lift(a[1]),lift(p))
                face(result.inside,a[1],lift(p),p)
                a=b
            end
        end
    end
    return result,sides
end

-- Follow the same seam as the render mesh. The inner face is flush with
-- the opening, and the bottom of each sweep blocker clears the changing
-- hull by 10–18 cm. Combine adjacent slices across flat triangle seams.
function K.blockers(sides,x,y,z,floor)
    local boxes={}
    for i,side in ipairs(sides) do
        local alongX=i%2==1
        local axis=alongX and "X" or "Y"
        local offset=(i==1 or i==4) and -3 or 3
        local start,lo,hi
        local function finish(stop)
            local middle=(start+stop)/2
            local length=math.abs(stop-start)
            local height=floor-(hi+z+10)
            assert(height>0,"Invalid keel blocker")
            boxes[#boxes+1]={
                x=x+(alongX and middle or side[1].X+offset),
                y=y+(alongX and side[1].Y+offset or middle),
                z=floor-height/2,w=alongX and length or 6,d=alongX and 6 or length,h=height}
        end
        local a=side[1]
        for j=2,#side do
            local b=side[j]
            local span,dz=b[axis]-a[axis],b.Z-a.Z
            if math.abs(span)>.0001 then
                local n=math.max(1,math.ceil(math.abs(dz)/8))
                for step=1,n do
                    local at=a[axis]+span*(step-1)/n
                    local u,v=a.Z+dz*(step-1)/n,a.Z+dz*step/n
                    if start and math.max(hi,v)-math.min(lo,v)>8 then
                        finish(at)
                        start=nil
                    end
                    if not start then start,lo,hi=at,u,u end
                    lo,hi=math.min(lo,v),math.max(hi,v)
                end
                a=b
            end
        end
        if start then finish(a[axis]) end
    end
    return boxes
end

return K

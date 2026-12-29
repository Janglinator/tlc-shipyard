-- Subtract an open, ship-local box from a triangle section (centimetres).
-- Section arrays are Lua sequences, but their indices point to vertex 0 first.
-- Keep the original shading and material seams. The shaft supplies its own walls.
local clip={}

local function mix(a,b,t)
    return {X=a.X+(b.X-a.X)*t,Y=a.Y+(b.Y-a.Y)*t,Z=a.Z+(b.Z-a.Z)*t}
end

local function unit(v)
    local d=math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z)
    if d<1e-12 then return v end
    return {X=v.X/d,Y=v.Y/d,Z=v.Z/d}
end

local function area(a,b,c)
    local x,y,z=b.X-a.X,b.Y-a.Y,b.Z-a.Z
    local u,v,w=c.X-a.X,c.Y-a.Y,c.Z-a.Z
    return (y*w-z*v)^2+(z*u-x*w)^2+(x*v-y*u)^2>1e-14
end

-- Optionally keep the offcut as a separate section. Sharing the intersection
-- points makes the travel panel match the exact crease, UVs and normals.
function clip.cut(section,x0,x1,y0,y1,z0,z1,keep)
    if x0>=x1 or y0>=y1 or z0>=z1 then return section end
    local vertices,indices=section.vertices,section.indices
    local count=#vertices
    local planes={{"X",x0,1},{"X",x1,-1},{"Y",y0,1},{"Y",y1,-1},{"Z",z0,1},{"Z",z1,-1}}
    for _,plane in ipairs(planes) do plane.edges={} end
    -- Only intersections need new storage. Interpolate raw directions through
    -- successive cuts and normalize once, so corner values stay barycentric.
    local function channel(data)
        if data and #data>0 then
            assert(#data==count,"Invalid moonpool vertex channel")
            return setmetatable({},{__index=data})
        end
    end
    local points=setmetatable({},{__index=vertices})
    local normals,uv,tangents=channel(section.normals),channel(section.uv),channel(section.tangents)
    local last=count
    local function crossing(plane,i,j)
        local axis,value=plane[1],plane[2]
        local a,b=points[i],points[j]
        -- Canonical order also produces identical positions at duplicated UV seams.
        if a[axis]>b[axis] then i,j,a,b=j,i,b,a end
        local byStart=plane.edges[i]
        if not byStart then byStart={} plane.edges[i]=byStart end
        if byStart[j] then return byStart[j] end
        local t=(value-a[axis])/(b[axis]-a[axis])
        local p=mix(a,b,t)
        p[axis]=value
        last=last+1
        points[last]=p
        byStart[j]=last
        if normals then normals[last]=mix(normals[i],normals[j],t) end
        if uv then
            local u,v=uv[i],uv[j]
            uv[last]={X=u.X+(v.X-u.X)*t,Y=u.Y+(v.Y-u.Y)*t}
        end
        if tangents then
            local u,v=tangents[i],tangents[j]
            tangents[last]={TangentX=mix(u.TangentX,v.TangentX,t),
                bFlipTangentY=tangents[t<.5 and i or j].bFlipTangentY}
        end
        return last
    end

    -- Peel off the outside of each half-space. Only the still-inside
    -- polygon continues to the next plane. Both halves retain winding.
    local function subtract(i,j,k)
        local poly,pieces={i,j,k},{}
        for _,plane in ipairs(planes) do
            local axis,value,sign=table.unpack(plane,1,3)
            local front,back={},{}
            local prev=poly[#poly]
            local d=(points[prev][axis]-value)*sign
            local inside=false
            for _,id in ipairs(poly) do
                local e=(points[id][axis]-value)*sign
                if d*e<0 then
                    local cut=crossing(plane,prev,id)
                    front[#front+1],back[#back+1]=cut,cut
                end
                if e>=0 then front[#front+1]=id end
                if e<=0 then back[#back+1]=id end
                if e>0 then inside=true end
                prev,d=id,e
            end
            if not inside or #front<3 then return nil end
            if #back>=3 then pieces[#pieces+1]=back end
            poly=front
        end
        -- An overlapping bounding box can still miss the actual triangle.
        for n=3,#poly do
            if area(points[poly[1]],points[poly[n-1]],points[poly[n]]) then return pieces,poly end
        end
    end

    local function newSection()
        local out={}
        for key,value in pairs(section) do out[key]=value end
        out.vertices,out.indices,out.normals,out.uv,out.tangents={},{},{},{},{}
        return out,{}
    end
    local function emit(out,remap,i)
        local mapped=remap[i]
        if not mapped then
            mapped=#out.vertices
            remap[i]=mapped
            local slot=mapped+1
            out.vertices[slot]=points[i]
            if uv then out.uv[slot]=uv[i] end
            if normals then out.normals[slot]=i<=count and normals[i] or unit(normals[i]) end
            if tangents then
                local t=tangents[i]
                out.tangents[slot]=i<=count and t or {TangentX=unit(t.TangentX),bFlipTangentY=t.bFlipTangentY}
            end
        end
        out.indices[#out.indices+1]=mapped
    end
    local function fan(out,remap,poly)
        for p=3,#poly do
            local u,v,w=poly[1],poly[p-1],poly[p]
            if area(points[u],points[v],points[w]) then
                emit(out,remap,u) emit(out,remap,v) emit(out,remap,w)
            end
        end
    end

    local out,remap,door,doorMap
    for n=1,#indices,3 do
        local i,j,k=indices[n]+1,indices[n+1]+1,indices[n+2]+1
        local a,b,c=vertices[i],vertices[j],vertices[k]
        local pieces,offcut
        if not ((a.X<=x0 and b.X<=x0 and c.X<=x0) or (a.X>=x1 and b.X>=x1 and c.X>=x1)
            or (a.Y<=y0 and b.Y<=y0 and c.Y<=y0) or (a.Y>=y1 and b.Y>=y1 and c.Y>=y1)
            or (a.Z<=z0 and b.Z<=z0 and c.Z<=z0) or (a.Z>=z1 and b.Z>=z1 and c.Z>=z1)) then
            pieces,offcut=subtract(i,j,k)
        end
        if pieces then
            if not out then
                out,remap=newSection()
                if keep then door,doorMap=newSection() end
                for p=1,n-1 do emit(out,remap,indices[p]+1) end
            end
            for _,part in ipairs(pieces) do fan(out,remap,part) end
            if keep then fan(door,doorMap,offcut) end
        elseif out then emit(out,remap,i) emit(out,remap,j) emit(out,remap,k) end
    end
    return out or section,door
end

return clip

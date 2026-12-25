-- Forward cargo deck stations are in centimetres from
-- VehicleMesh. The gyro extension occupies the stern at X=-2180.
local F={}
local function station(index)
    local side=index>11 and 1 or -1
    local slot=(index-1)%11+1
    return {index=index,x=50+125*slot,y=side*185,z=111,height=132,
        name=(side<0 and "Port " or "Starboard ")..slot}
end
F.station=station

-- Intersect cable segments, including when both particles lie outside the box.
local function crosses(a,b,f,rx,ry,rz,dz)
    local lo,hi=0,1
    local function axis(x,y,c,r)
        if math.abs(y-x)<.0001 then return math.abs(c-x)<=r end
        local l,h=(c-r-x)/(y-x),(c+r-x)/(y-x)
        lo=math.max(lo,math.min(l,h))
        hi=math.min(hi,math.max(l,h))
        return lo<=hi
    end
    return axis(a.X,b.X,f.x,rx) and axis(a.Y,b.Y,f.y,ry) and axis(a.Z,b.Z,f.z+dz,rz)
end
F.crosses=crosses

local function cables(ctx)
    local points={}
    for _,c in ipairs(FindAllOf("VoyageCableComponent") or {}) do
        local a=c:GetOwner()
        if a:IsValid() and not a:IsActorBeingDestroyed() then
            local loc=a:K2_GetActorLocation()
            if math.abs(loc.X-ctx.origin.X)<5000 and math.abs(loc.Y-ctx.origin.Y)<5000 then
                local out,last={}
                c:GetCableParticleLocations(out)
                for _,v in ipairs(out) do
                    local p=ctx.math:InverseTransformLocation(ctx.tf,v:get())
                    if last then points[#points+1]={last,p} end
                    last=p
                end
            end
        end
    end
    return points
end

-- Snapshot once per clearance pass. Keep the full cable run, including
-- sections in the lower deck, on the roof and underneath the vessel.
function F.space(b)
    local ctx={b=b,tf=b:GetTransform(),origin=b:K2_GetActorLocation(),rot=b:K2_GetActorRotation(),
        math=StaticFindObject("/Script/Engine.Default__KismetMathLibrary"),
        k=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary"),pc=FindFirstOf("PlayerController")}
    ctx.cables=cables(ctx)
    return ctx
end

local function position(ctx,x,y,z)
    return ctx.math:TransformLocation(ctx.tf,{X=x,Y=y,Z=z})
end

local function box(ctx,x,y,z,w,d,h,ignore)
    local hit={}
    -- Use the same millimetre trace as the mount check to detect initial overlaps.
    if ctx.k:BoxTraceSingleByProfile(ctx.pc,position(ctx,x,y,z),position(ctx,x,y,z+.1),
        {X=w,Y=d,Z=h},ctx.rot,FName("BlockAll"),false,ignore,0,hit,false,{},{},0) then
        local actor=hit.Component:get():GetOwner()
        if actor==ctx.b then return "Ship structure" end
        local n=actor:GetClass():GetFName():ToString()
        return (n:gsub("^BP_",""):gsub("^Module_",""):gsub("_C$",""):gsub("_"," ")):sub(1,23)
    end
end

-- Supply padded half-extents in hull axes. Ignoring a fixture in the
-- physics trace never skips flexible lines connected to that fixture.
function F.obstruction(ctx,f,rx,ry,rz,dz,ignore)
    local reason=box(ctx,f.x,f.y,f.z+dz,rx,ry,rz,ignore or {ctx.b})
    if reason then return reason end
    for _,seg in ipairs(ctx.cables) do
        if crosses(seg[1],seg[2],f,rx,ry,rz,dz) then return "Crossing cable" end
    end
end

local function check(ctx,f)
    for _,dx in ipairs({-34,34}) do
        for _,dy in ipairs({-34,34}) do
            local hit={}
            if not ctx.k:LineTraceSingleByProfile(ctx.pc,position(ctx,f.x+dx,f.y+dy,f.z+5),
                position(ctx,f.x+dx,f.y+dy,f.z-5),FName("BlockAll"),false,{},0,hit,false,{},{},0)
                or hit.Component:get():GetOwner()~=ctx.b then return "Deck covered" end
        end
    end
    local access=f.y>0 and -1 or 1
    local obstruction=box(ctx,f.x,f.y,f.z+93,43,43,92,{}) or box(ctx,f.x,f.y,f.z-24,44,44,25,{ctx.b})
        or box(ctx,f.x,f.y+access*100,f.z+99,42,54,98,{})
    if obstruction then return obstruction end
    f.compact=box(ctx,f.x,f.y,f.z+76,55,55,75,{})~=nil
    local aisle={x=f.x,y=f.y+access*100,z=f.z}
    for _,seg in ipairs(ctx.cables) do
        local a,b=seg[1],seg[2]
        if crosses(a,b,f,48,48,118,70) or crosses(a,b,aisle,45,55,100,99) then return "Crossing cable" end
        if crosses(a,b,f,59,59,79,74) then f.compact=true end
    end
end

function F.scan(b,only)
    local ctx=F.space(b)
    local best,first
    for i=only or 1,only or 22 do
        local f=station(i)
        f.blocked=check(ctx,f)
        if not first then first=f end
        if not f.blocked then
            if not f.compact then return f end
            best=best or f
        end
    end
    return best or first
end

function F.confirm(b,fit)
    local now=F.scan(b,fit.index)
    if now.blocked then return false,now.name.." / "..now.blocked end
    if now.compact and not fit.compact then return false,"Clearance changed" end
    return true
end
-- The socket keeps its station through every later mark. Encode the
-- trim separately from the index so recovery never searches for a new spot.
function F.encode(f) return f.compact and -f.index or f.index end
function F.decode(code)
    if code==0 or math.abs(code)>22 then return end
    local f=station(math.abs(code))
    f.compact=code<0
    return f
end

function F.preview(site,b,r,only)
    local P=require("sy_preview")
    P.clear(site)
    if r.stock>0 then return {name="Built-in sockets"} end
    local fit=F.scan(b,only)
    P.show(site,b,fit,r.label)
    return fit
end
return F

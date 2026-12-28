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

-- Clip a segment to one slab. Reject distant spans without allocating
-- a closure or dividing by the length of a parallel segment.
local function clip(a,b,c,r,lo,hi)
    local left,right=c-r,c+r
    if (a<left and b<left) or (a>right and b>right) then return end
    if a==b then return lo,hi end
    if a>b then left,right=right,left end
    lo=math.max(lo,(left-a)/(b-a))
    hi=math.min(hi,(right-a)/(b-a))
    if lo<=hi then return lo,hi end
end

-- Intersect cable segments, including when both particles lie outside the box.
local function crosses(a,b,f,rx,ry,rz,dz)
    local lo,hi=clip(a.X,b.X,f.x,rx,0,1)
    if not lo then return false end
    lo,hi=clip(a.Y,b.Y,f.y,ry,lo,hi)
    return lo~=nil and clip(a.Z,b.Z,f.z+dz,rz,lo,hi)~=nil
end
F.crosses=crosses

-- A hull transform is affine, even with pitch, roll and scale. Sample
-- its inverse at four nearby points once, then keep the particle loop
-- in Lua. Copy the basis to numbers rather than holding engine vectors.
local function projector(ctx)
    local x,y,z=ctx.origin.X,ctx.origin.Y,ctx.origin.Z
    local function sample(dx,dy,dz)
        local p=ctx.math:InverseTransformLocation(ctx.tf,{X=x+dx,Y=y+dy,Z=z+dz})
        return p.X,p.Y,p.Z
    end
    local u,v,w=sample(0,0,0)
    local function basis(dx,dy,dz)
        local i,j,k=sample(dx,dy,dz)
        return (i-u)/1024,(j-v)/1024,(k-w)/1024
    end
    local xx,xy,xz=basis(1024,0,0)
    local yx,yy,yz=basis(0,1024,0)
    local zx,zy,zz=basis(0,0,1024)
    return function(p)
        local dx,dy,dz=p.X-x,p.Y-y,p.Z-z
        return {X=u+dx*xx+dy*yx+dz*zx,Y=v+dx*xy+dy*yy+dz*zy,Z=w+dx*xz+dy*yz+dz*zz}
    end
end

local function sample(ctx,points,list,start,stop)
    local convert
    local x,y=ctx.origin.X,ctx.origin.Y
    for i=start,stop do
        local c=list[i]
        local a=c:IsValid() and c:GetOwner()
        if a and a:IsValid() and not a:IsActorBeingDestroyed() then
            local loc=a:K2_GetActorLocation()
            if math.abs(loc.X-x)<5000 and math.abs(loc.Y-y)<5000 then
                convert=convert or projector(ctx)
                local out,last={}
                c:GetCableParticleLocations(out)
                for _,v in ipairs(out) do
                    local p=convert(v:get())
                    if last then points[#points+1]={last,p} end
                    last=p
                end
            end
        end
    end
end

local function cables(ctx)
    local list=FindAllOf("VoyageCableComponent") or {}
    local points={}
    sample(ctx,points,list,1,#list)
    return points
end

-- Only background clearance checks can use a completed survey. New
-- purchases and manual placements always take a synchronous snapshot.
-- Project each slice into the hull's current frame while it is moving.
local survey
function F.advance(b)
    if not survey or not b or survey.b~=b then survey=nil return end
    local list=survey.list
    if not list then return end
    local last=math.min(#list,survey.next+11)
    sample(F.space(b),survey.pending,list,survey.next,last)
    survey.next=last+1
    if last==#list then
        survey.complete=survey.pending
        survey.pending,survey.list=nil,nil
    end
end

local function periodic(ctx)
    if not survey or survey.b~=ctx.b then survey={b=ctx.b} end
    if not survey.complete then
        -- Initial mount needs real data before the first frame can display it.
        survey.complete=cables(ctx)
    elseif not survey.list then
        survey.list=FindAllOf("VoyageCableComponent") or {}
        survey.next,survey.pending=1,{}
    end
    return survey.complete
end

-- The scope never outlives the current sync. Only numeric, hull-local
-- segments are kept in the completed survey.
local scope
local pass={__close=function(self)
    scope=self.parent
    self.ctx=nil
end}
function F.beginSync(background)
    scope=setmetatable({parent=scope,background=background},pass)
    return scope
end
local snapshot={__index=function(ctx,key)
    if key=="cables" then
        ctx.cables=scope and scope.background and periodic(ctx) or cables(ctx)
        return ctx.cables
    end
end}
function F.space(b)
    if scope and scope.ctx and scope.ctx.b==b then return scope.ctx end
    local ctx={b=b,tf=b:GetTransform(),origin=b:K2_GetActorLocation(),rot=b:K2_GetActorRotation(),
        math=StaticFindObject("/Script/Engine.Default__KismetMathLibrary"),
        k=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary"),pc=FindFirstOf("PlayerController")}
    setmetatable(ctx,snapshot)
    if scope then scope.ctx=ctx end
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

return F

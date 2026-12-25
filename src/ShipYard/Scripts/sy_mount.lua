-- Dedicated socket mounts are hull-local, in cm and degrees. Local +X
-- points out of the surface (+90 pitch on floors, -90 on ceilings).
local F=require("sy_fit")
local M={}
local fields={{"x",8192},{"y",8192},{"z",8192},{"pitch",90},{"yaw",180}}
local function valid(m)
    if not m then return false end
    for _,field in ipairs(fields) do
        local n=m[field[1]]
        if type(n)~="number" or not math.tointeger(n) or math.abs(n)>field[2] then return false end
    end
    return true
end

-- Zero is reserved for missing quest variables. Use the caller's journal
-- so a failed placement or move can roll back every field.
function M.write(record,prefix,m)
    assert(valid(m),"Invalid socket mount")
    for _,field in ipairs(fields) do
        record(prefix.."."..field[1],math.tointeger(m[field[1]])+field[2]+1)
    end
    return true
end
function M.read(read,prefix)
    local m={}
    for _,field in ipairs(fields) do
        local n=read(prefix.."."..field[1])
        if type(n)~="number" or n<=0 then return nil end
        m[field[1]]=n-field[2]-1
    end
    if valid(m) then return m end
end

local function axes(m)
    local yaw,pitch=math.rad(m.yaw),math.rad(m.pitch)
    local c,s=math.cos(yaw),math.sin(yaw)
    local h,v=math.cos(pitch),math.sin(pitch)
    return {X=c*h,Y=s*h,Z=v},{X=-s,Y=c,Z=0},{X=-c*v,Y=-s*v,Z=h}
end
local function at(m,n,d)
    return {X=m.x+n.X*d,Y=m.y+n.Y*d,Z=m.z+n.Z*d}
end
local function rotation(lib,m,hull)
    return lib:ComposeRotators({Pitch=m.pitch,Yaw=m.yaw,Roll=0},hull)
end
function M.pose(b,m)
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local n=axes(m)
    return lib:TransformLocation(b:GetTransform(),at(m,n,2)),rotation(lib,m,b:K2_GetActorRotation())
end

local function ignoreList(ignore)
    if not ignore then return {} end
    if type(ignore)=="table" and not ignore.IsValid then return ignore end
    return {ignore}
end
local function round(x) return math.floor(x+.5) end
local function target(b,pc,ignore)
    local camera=pc.PlayerCameraManager
    local pawn=pc:K2_GetPawn()
    if not camera:IsValid() or not pawn:IsValid() or pawn==b then return nil,"Stand aboard the ship" end
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local k=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local a=camera:GetCameraLocation()
    local d=lib:GreaterGreater_VectorRotator({X=300,Y=0,Z=0},camera:GetCameraRotation())
    local hit={}
    if not k:LineTraceSingleByProfile(pawn,a,{X=a.X+d.X,Y=a.Y+d.Y,Z=a.Z+d.Z},FName("BlockAll"),
        false,ignoreList(ignore),0,hit,true,{},{},0) or hit.Component:get():GetOwner()~=b then
        return nil,"Aim at the ship within 3 m"
    end
    local tf=b:GetTransform()
    local p,n=hit.ImpactPoint,hit.ImpactNormal
    local q=lib:InverseTransformLocation(tf,p)
    -- Transform two points to cancel translation and the ship's pitch/roll.
    local r=lib:InverseTransformLocation(tf,{X=p.X+n.X*100,Y=p.Y+n.Y*100,Z=p.Z+n.Z*100})
    local x,y,z=r.X-q.X,r.Y-q.Y,r.Z-q.Z
    local pitch=round(math.deg(math.atan(z,math.sqrt(x*x+y*y))))
    local m={x=round(q.X),y=round(q.Y),z=round(q.Z),pitch=pitch,
        yaw=math.abs(pitch)==90 and 0 or round(math.deg(math.atan(y,x)))}
    if not valid(m) then return nil,"Invalid hull position" end
    return m
end

local function dot(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end
local function diff(a,b) return {X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z} end
local feet={{0,0},{-8,-8},{8,-8},{-8,8},{8,8}}
function M.free(b,m,ignore)
    if not valid(m) then return false,"Invalid socket mount" end
    local ctx=F.space(b)
    local n,right,up=axes(m)
    local skip=ignoreList(ignore)
    local function world(d,u,v)
        local p=at(m,n,d)
        if u then
            p.X=p.X+right.X*u+up.X*v
            p.Y=p.Y+right.Y*u+up.Y*v
            p.Z=p.Z+right.Z*u+up.Z*v
        end
        return ctx.math:TransformLocation(ctx.tf,p)
    end
    -- The whole backing plate must sit on this hull. A rail, free edge or
    -- independently placed module under one corner is not adequate support.
    for _,foot in ipairs(feet) do
        local u,v=foot[1],foot[2]
        local hit={}
        if not ctx.k:LineTraceSingleByProfile(ctx.pc,world(5,u,v),world(-5,u,v),FName("BlockAll"),
            false,skip,0,hit,false,{},{},0) or hit.Component:get():GetOwner()~=b then
            return false,"Need a clear, flat hull surface"
        end
        local delta=diff(hit.ImpactPoint,world(0,u,v))
        if dot(delta,delta)>4 then return false,"Uneven mounting surface" end
    end
    -- Keep the hull in this trace to catch inside corners. Reserve enough
    -- depth for a 15 cm outlet plus working room to insert the plug.
    local hit={}
    if ctx.k:BoxTraceSingleByProfile(ctx.pc,world(16),world(16.1),{X=14,Y=14,Z=14},
        rotation(ctx.math,m,ctx.rot),FName("BlockAll"),false,skip,0,hit,false,{},{},0) then
        return false,"Clear space for the plug"
    end
    -- Test the hose against that same oriented box, including its base.
    local center=at(m,n,16)
    local function relative(p)
        local r=diff(p,center)
        return {X=dot(r,n),Y=dot(r,right),Z=dot(r,up)}
    end
    local origin={x=0,y=0,z=0}
    for _,s in ipairs(ctx.cables) do
        if F.crosses(relative(s[1]),relative(s[2]),origin,18,16,16,0) then
            return false,"Crossing cable"
        end
    end
    return true
end

function M.aim(b,pc)
    local m,why=target(b,pc)
    if not m then return nil,why end
    local ok,reason=M.free(b,m)
    if ok then return m end
    return nil,reason
end
function M.clear(b,m,ignore)
    local now,why=target(b,FindFirstOf("PlayerController"),ignore)
    if not now then return false,why end
    if not valid(m) or (now.x-m.x)^2+(now.y-m.y)^2+(now.z-m.z)^2>16
        or dot(axes(now),axes(m))<.995 then return false,"Aim at the preview again" end
    return M.free(b,m,ignore)
end
return M

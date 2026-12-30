-- Build the actual shell against a component recorder. Sweep a standing
-- capsule along both dry routes while the gate is open.
package.path="src/ShipYard/Scripts/?.lua;"..package.path
local surface=require("sy_moon_surface")
local function noop() end
local function yes() return true end
local function trial(upgraded)
    local solids,called,fixtures={},{},{}
    local shell={}
    local methods={__index=function() return noop end}
    function shell:AddComponentByClass(_,_,t)
        local v=setmetatable({SetStaticMesh=yes},methods)
        function v:CreateDynamicMaterialInstance() return v end
        function v:SetCollisionEnabled(mode)
            if mode~=3 then return end
            local size=t.Scale3D
            assert(size.X>0 and size.Y>0 and size.Z>0)
            solids[#solids+1]={p=t.Translation,x=size.X*50,y=size.Y*50,z=size.Z*50}
        end
        return v
    end
    local pool={shell=shell,keel={blockers={}},med=upgraded,sonar=upgraded and 1 or 0}
    local function part(id,x,y,z,w,d,h,yaw,pitch)
        if id=="vent" and x< -1900 then called.vent=true end
        if not called.trim or id=="strip" or id=="light" then return end
        if pitch==90 then w,h=h,w end
        if math.abs(yaw or 0)==90 then w,d=d,w end
        fixtures[#fixtures+1]={id=id,x=x,y=y,z=z,w=w,d=d,h=h}
    end
    local env
    env=setmetatable({
        StaticFindObject=function() return {IsValid=yes} end,FName=noop,
        require=function(id)
            if id=="sy_moon_trim" then
                local trim=assert(loadfile("src/ShipYard/Scripts/sy_moon_trim.lua","t",env))()
                local build=trim.build
                trim.build=function(...)
                    called.trim=true
                    build(...)
                    called.trim=false
                end
                return trim
            end
            if id=="sy_moon_parts" then return function() return part end end
            return {build=function(p)
                assert(p==pool)
                called[id]=true
            end}
        end
    },{__index=_G})
    local shaft=assert(loadfile("src/ShipYard/Scripts/sy_moon_shaft.lua","t",env))()
    shaft.build(pool)
    assert((called.vent or false)==not upgraded)
    assert((called.sy_moon_med or false)==upgraded and (called.sy_moon_scope or false)==upgraded)
    assert(called.sy_moon_gate and called.sy_moon_power)
    -- Match the native green plate's Z, top winding and unmarked UV island.
    local deck=surface.landing({-1550,-1095,shaft.entry-shaft.half,shaft.entry+shaft.half},shaft.landing)
    for i,p in ipairs(deck.vertices) do
        assert(math.abs(p.Z+69.32)<.01)
        local uv=deck.uv[i]
        assert(uv.X>=2.2 and uv.X<2.49 and uv.Y>.4 and uv.Y<.87)
        local supported=false
        for _,b in ipairs(solids) do
            if math.abs(b.p.X-p.X)<=b.x and math.abs(b.p.Y-p.Y)<=b.y and math.abs(b.p.Z+b.z-p.Z)<.01 then
                supported=true break
            end
        end
        assert(supported,"unprotected upper landing")
    end
    for i=1,#deck.indices,3 do
        local a,b,c=table.unpack(deck.indices,i,i+2)
        local p,q,r=deck.vertices[a+1],deck.vertices[b+1],deck.vertices[c+1]
        assert((q.X-p.X)*(r.Y-p.Y)<(r.X-p.X)*(q.Y-p.Y))
    end
    -- Every wall fitting, including pipe collars, must sit inside a blocker.
    assert(#fixtures>0)
    for _,f in ipairs(fixtures) do
        local covered=false
        for _,b in ipairs(solids) do
            if math.abs(f.x-b.p.X)+f.w/2<=b.x+.01 and math.abs(f.y-b.p.Y)+f.d/2<=b.y+.01
                and math.abs(f.z-b.p.Z)+f.h/2<=b.z+.01 then covered=true break end
        end
        assert(covered,"exposed "..f.id.." at "..f.x..", "..f.y..", "..f.z)
    end
    local function walk(x,y)
        local floor=false
        for _,b in ipairs(solids) do
            local dx,dy=math.max(0,math.abs(b.p.X-x)-b.x),math.max(0,math.abs(b.p.Y-y)-b.y)
            if dx<.001 and dy<.001 and math.abs(b.p.Z+b.z+396)<.001 then floor=true end
            local dz=math.max(0,math.abs(b.p.Z+294)-b.z-70)
            assert(dx*dx+dy*dy+dz*dz>=30*30,"blocked at "..x..", "..y)
        end
        assert(floor,"missing floor at "..x..", "..y)
    end
    for y=-480,100,5 do walk(-1800,y) end
    for x=-1800,-1210,5 do walk(x,-480) end
    for x=-1948,-1800,4 do walk(x,100) end
    for y=100,540,5 do walk(-1948,y) end
    for x=-1948,-1300,4 do walk(x,540) end
    for y=450,540,5 do walk(-1300,y) end
end
trial(false)
trial(true)
print("Moonpool dry routes, side bays and optional mounts passed")

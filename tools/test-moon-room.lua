-- Build the actual shell against a component recorder. Sweep a standing
-- capsule along both dry routes while the gate is open.
package.path="src/ShipYard/Scripts/?.lua;"..package.path
local function noop() end
local function yes() return true end
local function trial(upgraded)
    local solids,called={},{}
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
    local function part(id)
        if id=="vent" then called.vent=true end
    end
    local env
    env=setmetatable({
        StaticFindObject=function() return {IsValid=yes} end,FName=noop,
        require=function(id)
            if id=="sy_moon_trim" then
                return assert(loadfile("src/ShipYard/Scripts/sy_moon_trim.lua","t",env))()
            end
            if id=="sy_moon_engine" then return {parts=function() return part end,build=noop} end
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
    for x=-1800,-1300,5 do walk(x,-480) end
    for x=-1948,-1800,4 do walk(x,100) end
    for y=100,540,5 do walk(-1948,y) end
    for x=-1948,-1300,4 do walk(x,540) end
    for y=450,540,5 do walk(-1300,y) end
end
trial(false)
trial(true)
print("Moonpool dry routes, side bays and optional mounts passed")

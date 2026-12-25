-- Simulate a flat cabin roof with one occupied panel position and a
-- crossing cable through the wind turbine sweep.
local b={}
local obstacle,broken,positions={},{},{}
local ctx={b=b,k={},math={}}
function ctx.math:TransformLocation(_,p)return p end
function ctx.math:InverseTransformLocation(_,p)return p end
function ctx.k:LineTraceSingleByProfile(_,start,stop,_,_,_,_,hit)
    assert(start.Z==810 and stop.Z==800)
    if broken[start.X] then return false end
    hit.ImpactPoint={Z=805}
    hit.Component={get=function()return {GetOwner=function()return b end} end}
    return true
end
local F={space=function(hull)assert(hull==b) return ctx end}
function F.obstruction(space,f,rx,ry,rz,dz)
    assert(space==ctx)
    local id=f.y>0 and "Wind" or "Solar"
    positions[id]=f
    if id=="Wind" then assert(ry>=45 and rx>=45 and f.y-ry>=28)
    else assert(rx>=81 and ry>=55 and f.y+ry<=14) end
    if dz>0 then
        assert(dz+rz>=(id=="Wind" and 151 or 7))
        if obstacle[id]=="all" or obstacle[id]==f.x then return "Crossing cable" end
    end
end
local env=setmetatable({
    FName=function(n)return n end,
    require=function(n)if n=="sy_fit" then return F end assert(n=="sy_kit") return {} end
},{__index=_G})
local R=assert(loadfile("src/ShipYard/Scripts/sy_generation_fit.lua","t",env))()
for _,id in ipairs({"Solar","Wind"}) do
    assert(R.fit(b,id,0)==1)
    local f=positions[id]
    broken[f.x+f.rx-4]=true
    assert(not R.fit(b,id,1))
    broken={}
    obstacle[id]=f.x
    assert(not R.fit(b,id,1))
    assert(R.fit(b,id,0)==2)
    obstacle[id]="all"
    assert(not R.fit(b,id,0))
    obstacle[id]=nil
    assert(R.fit(b,id,1)==1)
    assert(not R.fit(b,id,999))
    assert(not R.ready(b,id,1))
end
R.sync(nil)
R.frame(3,1)
print("Roof contact, separate fit strips, swept volume, alternate slots and saved fit passed")

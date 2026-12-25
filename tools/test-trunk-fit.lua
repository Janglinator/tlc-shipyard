local b={}
local occupied,unsupported={},{}
local ctx={b=b,k={},math={}}
function ctx.math:TransformLocation(_,p)return p end
function ctx.math:InverseTransformLocation(_,p)return p end
function ctx.k:LineTraceSingleByProfile(_,p,_,_,_,_,_,hit)
    if unsupported[p.Y] then return false end
    hit.ImpactPoint={X=p.X-12}
    hit.Component={get=function()return {GetOwner=function()return b end}end}
    return true
end
local fit={space=function()return ctx end,
    obstruction=function(_,f)return occupied[f.y] end}
local env=setmetatable({require=function(n)if n=="sy_fit" then return fit end return {} end,
    FName=function(n)return n end},{__index=_G})
local F=assert(loadfile("src/ShipYard/Scripts/sy_trunk_fit.lua","t",env))()
assert(F.fit(b)==11)
local old=F.slot(30109,4,2)
assert(old.x==1141 and old.y==-96 and old.z==215)
for i=1,9 do
    local a,d=F.slot(11,i,1),F.slot(11,i,2)
    assert(a.yaw==0 and a.x==-338 and d.yaw==0 and d.x==-244)
    assert(a.z>140 and d.z<0)
end
occupied[-236]="hose"
assert(F.fit(b)==12)
unsupported[-278]=true
assert(F.fit(b)==22)
occupied[-251]="crate"
assert(not F.fit(b))
print("Checked cabin and workshop wall contacts, alternate route, access and no deck fallback")

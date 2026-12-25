local base="src/ShipYard/Scripts/"
local prefs={}
local s={hull=function(b,r) return b..r end, read=function(k) return prefs[k] or 0 end,
    set=function(k,v) prefs[k]=v end}
local fit=loadfile(base.."sy_fit.lua")()
local obstacle
fit.space=function() return {} end
fit.obstruction=function(ctx,f) if f.index==1 then return obstacle end end
local deps={sy_state=s,sy_fit=fit,sy_kit={deck="x",beam="x",yellow="x"}}
local function yes() return true end
local mesh={IsValid=yes,GetBoundingBox=function()
    return {Min={X=0,Y=0,Z=0},Max={X=1,Y=1,Z=1}}
end}
local env=setmetatable({require=function(n)return deps[n] end,StaticFindObject=function()return mesh end},{__index=_G})
local function load() return loadfile(base.."sy_cradle.lua","t",env)() end
local c=load()
local a={IsValid=yes}
local parts={}
function a:AddComponentByClass()
    local p={SetMobility=yes,SetCollisionEnabled=function(_,v) assert(v==0) end,SetStaticMesh=yes,
        SetVisibility=function(self,v) self.visible=v end}
    parts[#parts+1]=p
    return p
end
local lines={{id="Oil",label="Crude oil"},{id="Salt",label="Salt water"}}
local function apply(i)
    return c.page("A",{trim=i},"apply",lines,{resolve=function()return a end})
end
prefs["AOil.Mount"],prefs["ASalt.Mount"]=1,2
apply(4)
assert(#parts==10 and parts[1].visible and parts[10].visible)
apply(1)
assert(not parts[1].visible and parts[10].visible)
assert(not c.hidden("B",lines[1]))
obstacle="Tank"
assert(apply(1):find("Port 1 / Tank") and c.hidden("A",lines[1]))
obstacle=nil
apply(4)
assert(#parts==10 and parts[1].visible)
apply(3)
for _,p in ipairs(parts) do assert(not p.visible) end
c=load()
assert(c.hidden("A",lines[1]) and c.hidden("A",lines[2]))
print("Collar visibility, collision, obstruction, hull and reload checks passed")

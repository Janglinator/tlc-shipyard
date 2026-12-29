local base="src/ShipYard/Scripts/"
local prefs={}
local s={hull=function(b,r) return b..r end, read=function(k) return prefs[k] or 0 end,
    set=function(k,v) prefs[k]=v end}
local fit=loadfile(base.."sy_fit.lua")()
local deps={sy_state=s,sy_fit=fit,sy_kit={deck="x",beam="x"},
    sy_trunk_fit={workshop=function() error("Installed workshop must not be surveyed again") end}}
local function yes()return true end
local mesh={IsValid=yes,GetBoundingBox=function()
    return {Min={X=0,Y=0,Z=0},Max={X=1,Y=1,Z=1}}
end}
local env=setmetatable({require=function(n)return deps[n] end,StaticFindObject=function()return mesh end},{__index=_G})
local function load() return loadfile(base.."sy_cradle.lua","t",env)() end
local c=load()
local routes=assert(loadfile(base.."sy_preview.lua","t",env))()
local a={IsValid=yes}
local parts={}
function a:AddComponentByClass()
    local p={SetMobility=yes,SetCollisionEnabled=function(_,v) assert(v==0) end,SetStaticMesh=yes,
        SetVisibility=function(self,v) self.visible=v end}
    parts[#parts+1]=p
    return p
end
local function move(self,v,rot)self.p=v self.RelativeLocation=v self.direction=rot.Pitch end
local socket={K2_SetRelativeLocationAndRotation=move,mesh={StaticMesh=mesh,GetNumMaterials=function()return 0 end}}
a.ModuleComponent={Sockets={socket}}
a.RootComponent={StaticMesh=mesh,K2_SetRelativeLocationAndRotation=move,GetCollisionEnabled=function()return 0 end,
    SetVisibility=function(self,on,children) assert(not children) self.on=on end}
local lines={}
local mounts={}
for i,id in ipairs({"Petrol","Fresh","Salt","Oil","Oxygen","Methane","CO2"}) do
    local r={id=id,label=id}
    local f=routes.layout(r)
    assert(f.index>22 and not f.port and not routes.layout(r,0) and not routes.layout(r,23))
    for _,prior in ipairs(mounts) do
        assert(math.abs(prior.x-f.x)>80 or math.abs(prior.y-f.y)>80)
    end
    mounts[i]=f
    for index=-22,22 do
        if index~=0 then
            local old=routes.layout(r,index)
            assert(old.legacy and old.x==f.x and old.y==f.y and old.z==f.z and not old.port)
        end
    end
    assert(routes.layout(r,f.index) and not routes.layout(r,f.index+1))
    prefs["A"..id..".Mount"]=i==1 and -1 or f.index
    lines[i]=r
end
local r,f=lines[1],mounts[1]
for _,route in ipairs({1,2,11,22,30109}) do
    prefs["ATrunk.Route"]=route
    local ok,_,position=routes.check("A",r)
    assert(ok and position.index==f.index and position.route==route and not position.port)
end
c.mount("A",r,a,f)
assert(c.ready(a,r) and #parts==4 and a.RootComponent.on)
a.RootComponent.p.X=f.x+2
assert(not c.ready(a,r))
c.mount("A",r,a,f)
assert(c.ready(a,r) and #parts==4)
assert(a.RootComponent.p.Z+85 < -328 and not socket.p,"Tank trim must not move the primary socket")
local function apply(i)
    return c.page("A",{trim=i},"apply",{r},{resolve=function()return a end})
end
apply(1)
assert(not a.RootComponent.on and not c.hidden("B",r))
for _,part in ipairs(parts) do assert(part.visible==false) end
c=load()
c.mount("A",r,a,f)
assert(not a.RootComponent.on)
apply(3)
assert(a.RootComponent.on and #parts==8 and not socket.p)
print("Seven underfloor tanks, existing workshop, legacy bindings and cosmetic isolation passed")

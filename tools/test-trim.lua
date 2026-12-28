local base="src/ShipYard/Scripts/"
local prefs={}
local s={hull=function(b,r) return b..r end, read=function(k) return prefs[k] or 0 end,
    set=function(k,v) prefs[k]=v end}
local fit=loadfile(base.."sy_fit.lua")()
local deps={sy_state=s,sy_fit=fit,sy_kit={deck="x",steel="x",beam="x",yellow="x"}}
local function yes()return true end
local mesh={IsValid=yes,ComposeRotators=function(_,r,v)assert(r.Yaw==-90)return v end,GetBoundingBox=function()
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
    assert(f.index>22 and not routes.layout(r,0) and not routes.layout(r,23))
    for _,prior in ipairs(mounts) do
        assert(math.abs(prior.x-f.x)>80 or math.abs(prior.y-f.y)>80)
        assert(math.abs(prior.port.y-f.port.y)>=35 or math.abs(prior.port.z-f.port.z)>=35)
    end
    mounts[i]=f
    for index=-22,22 do
        if index~=0 then
            local old=routes.layout(r,index)
            assert(old.legacy and old.x==f.x and old.y==f.y and old.port.z==f.port.z)
        end
    end
    assert(routes.layout(r,f.index) and not routes.layout(r,f.index+1))
    prefs["A"..id..".Mount"]=i==1 and -1 or f.index
    lines[i]=r
end
local r,f=lines[1],mounts[1]
c.mount("A",r,a,f)
assert(c.ready(a,r) and #parts==6 and a.RootComponent.on)
a.RootComponent.p.X=f.x+2
assert(not c.ready(a,r))
c.mount("A",r,a,f)
assert(c.ready(a,r) and #parts==6)
assert(a.RootComponent.p.Z+85 < -328 and socket.direction==90)
assert(socket.p.X+f.x==f.port.x and socket.p.Y+f.y==f.port.y and socket.p.Z+f.z==f.port.z)
local function apply(i)
    return c.page("A",{trim=i},"apply",{r},{resolve=function()return a end})
end
apply(1)
assert(not a.RootComponent.on and not parts[3].visible and not parts[6].visible and not c.hidden("B",r))
assert(parts[1].visible==nil and parts[2].visible==nil,"Hiding tank must leave outlet")
c=load()
c.mount("A",r,a,f)
assert(not a.RootComponent.on)
apply(3)
assert(a.RootComponent.on and #parts==12)
print("Seven underfloor tanks, legacy bindings, outlet spacing and cosmetic isolation passed")

-- Real fitting and reticle code, with two bulkheads in local ship axes.
local base="src/ShipYard/Scripts/"
local function yes() return true end
local function no() return false end
local function noop() end
local function v(x,y,z) return {X=x,Y=y,Z=z} end
local function ref(item) return {get=function()return item end} end
local boat={
    IsValid=yes,IsActorBeingDestroyed=no,RootComponent={},
    GetTransform=function()return {} end,
    K2_GetActorLocation=function()return v(0,0,0) end,
    K2_GetActorRotation=function()return {} end
}
local mathlib={
    ComposeRotators=function(_,r)return r end,
    Conv_RotatorToQuaternion=function(_,q)return q end,
    GreaterGreater_VectorRotator=function(_,_,r)return r end,
    TransformLocation=function(_,t,p)
        if not t.d then return p end
        return v(t.x+t.d*p.Y,t.y-t.d*p.X,t.z+p.Z)
    end,
    InverseTransformLocation=function(_,t,p)
        if not t.d then return p end
        return v(t.d*(t.y-p.Y),t.d*(p.X-t.x),p.Z-t.z)
    end
}
local player={IsValid=yes,InteractiveDetectorPointerComponent={IsValid=yes,bAllowInteract=true}}
local pawn=player
local pc={HasCameraWidgetFocus=no,K2_GetPawn=function()return pawn end}
local route,opaque,upper,lower,foreign=0,false,false,false,false
local cables={}
local system={
    LineTraceSingleByProfile=function(_,caller,a,b,profile,complex,ignore,debug,h,self)
        if self then assert(caller==player) return opaque end
        assert(caller==pc and ignore[1]~=boat)
        local x=a.Z>0 and (a.X>b.X and -344 or -398) or (a.X>b.X and -253 or -293)
        assert((a.X-x)*(b.X-x)<0)
        h.Component=ref({GetOwner=function()return foreign and player or boat end})
        h.ImpactPoint=v(x,a.Y,a.Z)
        return true
    end,
    BoxTraceSingleByProfile=function(_,caller,a,b,size,rot,name,complex,ignore,debug,h)
        assert(caller==pc and (ignore[1]==boat or ignore[1]==player or pawn==boat))
        h.Component=ref({GetOwner=function()return boat end})
        return (a.Z>0 and upper) or (a.Z<0 and lower)
    end
}
local function collision(_,enabled)assert(enabled==false or enabled==0)end
local component={SetCollisionEnabled=collision,SetMobility=noop,SetStaticMesh=yes,
    SetWorldSize=function(t,n)t.size=n end,SetHorizontalAlignment=noop,SetTextRenderColor=noop,
    K2_SetText=function(t,v)t.text=v end}
local world,actors={},{}
function boat:GetWorld()return world end
function world:SpawnActor(class,p,r)
    local a={IsValid=yes,IsActorBeingDestroyed=no,StaticMeshComponent=component,
        SetActorEnableCollision=collision,labels={},tf={x=p.X,y=p.Y,z=p.Z,d=-r.Yaw/90}}
    function a:K2_AttachToComponent(root,_,_,_,_,weld)
        assert(root==boat.RootComponent and not weld)
        self.parent=boat
        return true
    end
    function a:GetTransform()return self.tf end
    function a:GetAttachParentActor()return self.parent end
    function a:K2_DestroyActor()self.IsValid=no end
    function a:AddComponentByClass(kind,_,transform)
        local c=setmetatable({},{__index=component})
        if kind=="/Script/Engine.TextRenderComponent" then self.labels[#self.labels+1]=c end
        return c
    end
    actors[#actors+1]=a
    return a
end
local deps={sy_state={
    read=function(k)assert(k=="Trunk.Route") return route end,
    hull=function(b,key)assert(b==boat) return key end
}}
local mesh={IsValid=yes,GetBoundingBox=function()return {Min=v(0,0,0),Max=v(1,1,1)} end}
local env
env=setmetatable({FName=tostring,FText=tostring,FindFirstOf=function()return pc end,
    FindAllOf=function()return cables end,
    StaticFindObject=function(id)
        if id:match("KismetSystemLibrary") then return system end
        if id:match("KismetMathLibrary") then return mathlib end
        return id:match("^/Script/") and id or mesh
    end,require=function(name)
        return deps[name] or assert(loadfile(base..name..".lua","t",env))()
    end},{__index=_G})
local cargo=env.require("sy_cargo_order")
local P=env.require("sy_cargo_ports")
local function aim(a,x,distance,z)
    local t=a.tf
    local function at(p)return mathlib:TransformLocation(t,p) end
    function player:K2_GetActorLocation()return at(v(x or 0,distance or 150,-53)) end
    pc.PlayerCameraManager={IsValid=yes,GetCameraLocation=function()return at(v(x or 0,distance or 150,z or 0)) end,
        GetCameraRotation=function()return v(-t.d*260,0,0) end}
    return P.focus(pc,player)
end
local function refresh()
    for _=1,8 do P.sync(boat,6,"1200 kg") end
end
assert(P.ready(boat))
P.sync(boat,0)
assert(#actors==0)
P.sync(boat,1,"100 kg")
assert(#actors==2)
local top,below=actors[1],actors[2]
assert(aim(top)==1 and aim(below)==2)
assert(not aim(top,31) and not aim(below,0,285) and not aim(top,0,-10) and not aim(top,0,150,-41))
pc.bShowMouseCursor=true
assert(not aim(top))
pc.bShowMouseCursor=false
opaque=true
assert(not aim(below))
opaque=false
assert(top.labels[2].text:find("100 kg"))
for _,i in ipairs({2,3,4,5,6,7,8,10006,671091}) do
    local capacity=cargo.capacity(i).." kg"
    P.sync(boat,i,capacity)
    for _,a in ipairs({top,below}) do
        local status=a.labels[2]
        assert(status.text==cargo.label(i).." / "..capacity)
        assert(status.size*#status.text<=101,"Capacity must stay within the hatch bezel")
    end
end
pawn=boat
refresh()
pawn=player
assert(#actors==2 and top.labels[2].text=="Mk VI / 1200 kg" and below.labels[2].text==top.labels[2].text)
-- A crossing cable forces the inside fallback. A trunk using its second
-- route reserves the normal workshop position, even without collision.
cables={{GetOwner=function()return boat end,GetCableParticleLocations=function(_,out)
    out[1],out[2]=ref(v(-330,50,260)),ref(v(-330,320,260))
end}}
route=12
assert(P.ready(boat))
refresh()
assert(#actors==4 and not top:IsValid() and not below:IsValid())
assert(actors[3].tf.d==-1 and aim(actors[3])==1)
assert(actors[4].tf.y>300 and aim(actors[4])==2)
upper=true
assert(not P.ready(boat))
refresh()
assert(not actors[3]:IsValid() and aim(actors[4])==2)
upper,lower,cables=false,true,{}
assert(not P.ready(boat))
refresh()
assert(not actors[4]:IsValid() and aim(actors[5])==1)
lower,foreign=false,true
assert(not P.ready(boat))
foreign=false
refresh()
assert(P.ready(boat) and aim(actors[6])==2)
P.sync(nil)
assert(not aim(actors[5]) and not aim(actors[6]))
print("Checked both cargo hatches, access rays, deck clearance, cables, trunk, alternate sites and cleanup")

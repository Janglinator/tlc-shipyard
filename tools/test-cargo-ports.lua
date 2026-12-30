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
    K2_SetText=function(t,v)t.text=v end,SetXScale=function(t,s)t.scale=s end,
    GetTextLocalSize=function(t)return {Y=#t.text*t.size*t.scale*.6} end}
local world,actors={},{}
function boat:GetWorld()return world end
function world:SpawnActor(class,p,r)
    local a={IsValid=yes,IsActorBeingDestroyed=no,StaticMeshComponent=component,
        SetActorEnableCollision=collision,labels={},parts={},tf={x=p.X,y=p.Y,z=p.Z,d=-r.Yaw/90}}
    function a:K2_AttachToComponent(root,_,_,_,_,weld)
        assert(root==boat.RootComponent and not weld)
        self.parent=boat
        return true
    end
    function a:GetTransform()return self.tf end
    function a:GetAttachParentActor()return self.parent end
    function a:K2_DestroyActor()self.IsValid=no end
    function a:AddComponentByClass(kind,_,transform)
        local c=setmetatable({position=transform.Translation},{__index=component})
        if kind=="/Script/Engine.TextRenderComponent" then self.labels[#self.labels+1]=c end
        if kind=="/Script/Engine.StaticMeshComponent" then self.parts[#self.parts+1]=transform end
        return c
    end
    actors[#actors+1]=a
    return a
end
local optional=false
local deps={
    sy_catalog={list={}},sy_flow={},
    sy_wireless={reserved=function(b,f,x,y,z)
        assert(b==boat and x==8 and y==32 and z==42)
        return optional and f.z>0 and f.d==1
    end},
    sy_node={reserved=function(b,f,x,y,z)
        assert(b==boat and x==8 and y==32 and z==42)
        return optional and f.z<0 and f.d==1
    end},
    sy_state={
    read=function(k)assert(k=="Trunk.Route") return route end,
    hull=function(b,key)assert(b==boat) return key end
}}
local mesh={IsValid=yes,GetBoundingBox=function()return {Min=v(0,0,0),Max=v(1,1,1)} end}
local lid={IsValid=yes,GetBoundingBox=function()return {Min=v(-33.1,-2,-3.1),Max=v(33.1,58.1,13.1)} end}
local case={IsValid=yes,GetBoundingBox=function()return {Min=v(-33.8,-30.2,-1.9),Max=v(33.8,30.2,45.3)} end}
local env
env=setmetatable({FName=tostring,FText=tostring,FindFirstOf=function()return pc end,
    FindAllOf=function()return cables end,
    StaticFindObject=function(id)
        if id:match("KismetSystemLibrary") then return system end
        if id:match("KismetMathLibrary") then return mathlib end
        if id:match("PlayerBox_Small_Lid") then return lid end
        if id:match("PlayerBox_Small_Base") then return case end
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
assert(P.lower(boat).y==219)
for _,a in ipairs({top,below}) do
    local frame,door,display=table.unpack(a.parts,2,4)
    assert(frame.Rotation.Roll==90 and door.Rotation.Roll==90)
    assert(frame.Scale3D.X==door.Scale3D.X and frame.Scale3D.Y==door.Scale3D.Y)
    assert(frame.Translation.X==door.Translation.X)
    assert(math.abs(frame.Translation.Z-(door.Translation.Z-28.05*door.Scale3D.Y))<.01)
    local front=door.Translation.Y+door.Scale3D.Z*13.1
    local glass=display.Translation.Y+display.Scale3D.Y*(180.63+26.20)/212.78
    for _,t in ipairs(a.labels) do
        assert(math.abs(front-t.position.Y)<.01 and math.abs(t.position.Y-glass-.15)<.01)
    end
end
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
        assert(status.text==capacity)
        assert(status:GetTextLocalSize().Y<=42.01,"Capacity must stay within the hatch bezel")
    end
end
pawn=boat
refresh()
pawn=player
assert(#actors==2 and top.labels[2].text=="1200 kg" and below.labels[2].text==top.labels[2].text)
-- A crossing cable forces the inside fallback. A trunk using its second
-- route reserves the normal workshop position, even without collision.
cables={{IsValid=function()return true end,GetOwner=function()return boat end,GetCableParticleLocations=function(_,out)
    out[1],out[2]=ref(v(-330,50,260)),ref(v(-330,320,260))
end}}
route=12
assert(P.ready(boat))
refresh()
assert(#actors==4 and not top:IsValid() and not below:IsValid())
assert(actors[3].tf.d==-1 and aim(actors[3])==1)
assert(actors[4].tf.y>300 and P.lower(boat).y==actors[4].tf.y and aim(actors[4])==2)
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
assert(not aim(actors[5]) and not aim(actors[6]) and not P.lower(boat))
optional=true
P.sync(boat,6,"1200 kg")
assert(P.site(boat,1).d==-1 and P.site(boat,2).d==-1,"Optional panels reserve both bulkheads")
P.sync(nil)
print("Checked both cargo hatches, access rays, deck clearance, cables, trunk, alternate sites and cleanup")

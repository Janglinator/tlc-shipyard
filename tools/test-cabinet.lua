-- Offline cabinet checks. All positions in cm. Simulate both aisle faces.
local base="src/ShipYard/Scripts/"
local function yes() return true end
local function no() return false end
local function noop() end
local function pos(x,y,z) return {X=x,Y=y,Z=z} end
local function ref(x) return {get=function() return x end} end
local b={RootComponent={},IsValid=yes,IsActorBeingDestroyed=no,K2_GetActorLocation=function() return pos(0,0,0) end,
    GetTransform=function() return {x=0,y=0,z=0,s=1} end,K2_GetActorRotation=function() return {Yaw=0} end}
local mathlib={
    TransformLocation=function(_,t,q) return pos(t.x+t.s*q.X,t.y+t.s*q.Y,t.z+q.Z) end,
    InverseTransformLocation=function(_,t,q) return pos(t.s*(q.X-t.x),t.s*(q.Y-t.y),q.Z-t.z) end,
    Conv_RotatorToQuaternion=noop,ComposeRotators=function(_,r) return r end,
    GreaterGreater_VectorRotator=function(_,v,r) return r end
}
local blocked,crowded,opaque,cables=false,false,false,{}
local k={
    LineTraceSingleByProfile=function(_,ctx,a,last,name,complex,ignore,debug,hit,skip)
        if skip then return opaque end
        local z=a.Z<0 and -330 or 111
        hit.ImpactPoint=pos(a.X,a.Y,z)
        hit.Component=ref({GetOwner=function() return b end})
        return true
    end,
    BoxTraceSingleByProfile=function(_,ctx,a,last,size,rot,name,complex,ignore,debug,hit)
        hit.Component=ref({GetOwner=function() return b end})
        return blocked or (crowded and a.Z<0)
    end
}
local function collision(_,v) assert(v==0 or v==false) end
local part={SetMobility=noop,SetCollisionEnabled=collision,SetStaticMesh=yes,SetWorldSize=noop,
    SetVisibility=function(self,v) self.visible=v end,
    SetTextRenderColor=noop,SetHorizontalAlignment=noop,K2_SetText=function(self,t) self.text=t end}
local spawned={}
local world={}
function world:SpawnActor(class,p,r)
    local a={tf={x=p.X,y=p.Y,z=p.Z,s=r.Yaw==0 and 1 or -1},labels={},covers={},
        StaticMeshComponent=part,SetActorEnableCollision=collision,IsValid=yes,IsActorBeingDestroyed=no}
    function a:GetTransform() return self.tf end
    function a:K2_AttachToComponent(root,_,_,_,_,weld)
        assert(root==b.RootComponent and not weld)
        self.owner=b
        return true
    end
    function a:GetAttachParentActor() return self.owner end
    function a:K2_DestroyActor() self.IsValid=no end
    function a:AddComponentByClass(c,_,tf)
        local component=setmetatable({},{__index=part})
        if c=="/Script/Engine.TextRenderComponent" then self.labels[#self.labels+1]=component end
        if c=="/Script/Engine.StaticMeshComponent" and tf.Translation.Y>20 then
            self.covers[#self.covers+1]=component
        end
        return component
    end
    spawned[#spawned+1]=a
    return a
end
function b:GetWorld() return world end
local mesh={IsValid=yes,GetBoundingBox=function() return {Min=pos(0,0,0),Max=pos(1,1,1)} end}
local pc={HasCameraWidgetFocus=no}
local player={InteractiveDetectorPointerComponent={IsValid=yes,bAllowInteract=true}}
function pc:K2_GetPawn() return player end
local objects={["/Script/Engine.Default__KismetMathLibrary"]=mathlib,
    ["/Script/Engine.Default__KismetSystemLibrary"]=k}
local lines,toggled={},{}
local machines={
    rows=function(ship) assert(ship==b) return lines end,
    toggle=function(ship,i)
        assert(ship==b and lines[i] and lines[i]~="")
        toggled[#toggled+1]=i
        lines[i]=i==10 and "Resume production" or "Machine "..i.." Mk I Running"
    end
}
local env
env=setmetatable({FName=tostring,FText=tostring,
    require=function(name)
        if name=="sy_machines" then return machines end
        return assert(loadfile(base..name..".lua","t",env))()
    end,
    FindFirstOf=function() return pc end,FindAllOf=function() return cables end,
    StaticFindObject=function(path)
        return objects[path] or path:match("^/Script/") and path or mesh
    end
},{__index=_G})
local C=assert(loadfile(base.."sy_cabinet.lua","t",env))()
local actions={}
local function view(action)
    if action then actions[#actions+1]=action end
    return "Engineering","2 / 4","Storage\n1\n2\n3\n4\n5\n6\n7\n8\n9",.5
end
local function aim(x,r,dist,z)
    local t=spawned[#spawned].tf
    local function absolute(dx,y,z) return mathlib:TransformLocation(t,pos(dx,y,z)) end
    function player:K2_GetActorLocation() return absolute(x,dist or 126,94) end
    pc.PlayerCameraManager={IsValid=yes,GetCameraLocation=function() return absolute(x,126,154) end,
        GetCameraRotation=function() return pos(0,-200*t.s,2*((z or 104)-154)) end}
    return C.frame(pc,player,r,view)
end
local function checkMachines()
    local a=spawned[#spawned]
    local start,buttons=#toggled,#actions
    for i=1,9 do lines[i]="" end
    lines[10]="Pause production"
    C.sync(b,"machines")
    assert(C.ready(b) and spawned[#spawned]==a)
    assert(not aim(0,true,nil,157.9))
    assert(#a.covers==9 and a.labels[1].text=="SHIP MACHINERY")
    for i,c in ipairs(a.covers) do
        assert(c.visible and a.labels[2+i].text=="")
        lines[i]="Machine "..i.." Mk I Off"
    end
    C.sync(b,"machines")
    opaque=true
    assert(not aim(0,true,nil,157.9))
    opaque=false
    assert(not aim(48,true,nil,157.9) and not aim(0,true,nil,104))
    for i=1,10 do
        assert(aim(i%2==1 and -30 or 30,true,nil,163-i*5.1))
        assert(toggled[start+i]==i and a.labels[2+i].text=="> "..lines[i].." <")
        if i<10 then assert(not a.covers[i].visible) end
    end
    assert(#toggled==start+10 and #actions==buttons)
    lines[1]=""
    C.sync(b,"machines")
    assert(not aim(0,true,nil,157.9) and a.covers[1].visible)
    C.sync(b)
    assert(spawned[#spawned]==a and aim(0,false) and not a.covers[1].visible)
end
local function check()
    local start=#actions
    assert(aim(-48,false))
    assert(spawned[#spawned].labels[12].text=="9")
    for _,x in ipairs({-48,-24,0,24,48}) do assert(aim(x,true)) end
    assert(table.concat(actions,",",start+1)=="left,right,up,down,apply")
    assert(not aim(48,true,300) and not aim(72,true))
    opaque=true
    assert(not aim(0,true))
    opaque=false
    pc.bShowMouseCursor=true
    assert(not aim(0,true))
    pc.bShowMouseCursor=false
    pc.HasCameraWidgetFocus=yes
    assert(not aim(0,true))
    pc.HasCameraWidgetFocus=no
    assert(#actions==start+5)
end
C.sync(b)
assert(#spawned==1 and spawned[1].tf.s==1)
checkMachines()
check()
for _=1,12 do C.sync(b) end
assert(#spawned==1)
cables={{GetOwner=function() return b end,GetCableParticleLocations=function(_,out)
    out[1],out[2]=ref(pos(-600,-260,-205)),ref(pos(600,-260,-205))
end}}
for _=1,12 do C.sync(b) end
assert(#spawned==2 and not spawned[1]:IsValid() and spawned[2].tf.s==-1)
checkMachines()
check()
crowded=true
for _=1,12 do C.sync(b) end
assert(#spawned==3 and not spawned[2]:IsValid() and spawned[3].tf.z==111)
check()
blocked=true
assert(not C.ready(b))
for _=1,12 do C.sync(b) end
assert(not spawned[3]:IsValid() and not aim(0,true))
blocked=false
for _=1,12 do C.sync(b) end
assert(#spawned==4)
C.sync(nil)
assert(not C.ready(b) and not spawned[4]:IsValid() and not aim(0,true))
print("Checked cabinet mounts, covers, all machinery controls, fallback, obstruction, aim, focus and release")

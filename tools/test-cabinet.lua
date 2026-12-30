-- Offline cabinet checks. All positions in cm. Simulate both faces of the bulkhead.
local base="src/ShipYard/Scripts/"
local function yes() return true end
local function no() return false end
local function noop() end
local function pos(x,y,z) return {X=x,Y=y,Z=z} end
local function ref(x) return {get=function() return x end} end
local b={RootComponent={},IsValid=yes,IsActorBeingDestroyed=no,K2_GetActorLocation=function() return pos(0,0,0) end,
    GetTransform=function() return {x=0,y=0,z=0,s=1} end,K2_GetActorRotation=function() return {Yaw=0} end}
local mathlib={
    TransformLocation=function(_,t,q)
        if not t.d then return q end
        return pos(t.x+t.d*q.Y,t.y-t.d*q.X,t.z+q.Z)
    end,
    InverseTransformLocation=function(_,t,q)
        if not t.d then return q end
        return pos(t.d*(t.y-q.Y),t.d*(q.X-t.x),q.Z-t.z)
    end,
    Conv_RotatorToQuaternion=noop,ComposeRotators=function(_,r) return r end,
    GreaterGreater_VectorRotator=function(_,v,r) return r end
}
local blocked,crowded,opaque,cables,hatch,missing=false,false,false,{},nil,false
local k={
    LineTraceSingleByProfile=function(_,ctx,a,last,name,complex,ignore,debug,hit,skip)
        if skip then return opaque end
        if missing then return false end
        local x=a.X<last.X and -293 or -253
        assert((a.X-x)*(last.X-x)<0 and a.Z<0)
        hit.ImpactPoint=pos(x,a.Y,a.Z)
        hit.Component=ref({GetOwner=function() return b end})
        return true
    end,
    BoxTraceSingleByProfile=function(_,ctx,a,last,size,rot,name,complex,ignore,debug,hit)
        hit.Component=ref({GetOwner=function() return b end})
        return blocked or (crowded and a.X< -293)
    end
}
local function collision(_,v) assert(v==0 or v==false) end
local part={SetMobility=noop,SetCollisionEnabled=collision,SetStaticMesh=yes,SetWorldSize=noop,
    SetVisibility=function(self,v) self.visible=v end,
    SetTextRenderColor=noop,SetHorizontalAlignment=noop,K2_SetText=function(self,t) self.text=t end}
local spawned={}
local world={}
function world:SpawnActor(class,p,r)
    assert(p.Z<0 and math.abs(r.Yaw)==90)
    local a={tf={x=p.X,y=p.Y,z=p.Z,d=-r.Yaw/90},labels={},covers={},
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
        if c=="/Script/Engine.TextRenderComponent" then
            assert(math.abs(tf.Translation.Y-11.815)<.01 and math.abs(tf.Translation.X)<=40)
            self.labels[#self.labels+1]=component
        end
        if c=="/Script/Engine.StaticMeshComponent" and tf.Translation.Y>10 then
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
local player={IsValid=yes,InteractiveDetectorPointerComponent={IsValid=yes,bAllowInteract=true}}
function pc:K2_GetPawn() return player end
local objects={["/Script/Engine.Default__KismetMathLibrary"]=mathlib,
    ["/Script/Engine.Default__KismetSystemLibrary"]=k}
local lines,ids,toggled={},{},{}
local machines={
    rows=function(ship) assert(ship==b) return lines,ids end,
    toggle=function(ship,i)
        assert(ship==b)
        local line
        for n,id in ipairs(ids) do if i==id then line=n break end end
        assert(line,"Unexpected switch ID")
        toggled[#toggled+1]=i
        lines[line]=i==10 and "Resume production" or "Machine "..i.." Running"
    end
}
local optional=false
local env
env=setmetatable({FName=tostring,FText=tostring,
    require=function(name)
        if name=="sy_catalog" then return {list={}} end
        if name=="sy_flow" then return {} end
        if name=="sy_state" then return {hull=function()return "trunk" end,read=function()return 11 end} end
        if name=="sy_machines" then return machines end
        if name=="sy_wireless" or name=="sy_node" then
            return {reserved=function(ship,f,x,y,z)
                assert(ship==b and x==8 and y==68 and z==57)
                return optional and f.d==-1 and f.y==(name=="sy_wireless" and 346 or 215)
            end}
        end
        if name=="sy_cargo_ports" then return {lower=function(ship)assert(ship==b)return hatch end} end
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
        GetCameraRotation=function() return pos(-224*t.d,0,2*((z or 104)-154)) end}
    return C.frame(pc,player,r,view)
end
local function checkMachines()
    local a=spawned[#spawned]
    local start,buttons=#toggled,#actions
    lines,ids={},{}
    C.sync(b,"machines")
    assert(C.ready(b) and spawned[#spawned]==a)
    for i=1,10 do
        assert(not aim(0,true,nil,163-i*5.1) and a.labels[2+i].text=="")
    end
    assert(#a.covers==0 and a.labels[1].text=="SHIP MACHINERY")
    assert(a.labels[2].text=="No integrated machines" and #toggled==start)
    lines,ids={"Air Off","Wind Off","Pause production"},{3,9,10}
    C.sync(b,"machines")
    assert(aim(0,false,nil,157.9) and a.labels[3].text=="> Air Off <")
    assert(a.labels[2].text=="Aim and press E or pad X" and a.labels[4].text=="Wind Off")
    assert(not aim(0,true,nil,142.6))
    for n,id in ipairs(ids) do
        assert(aim(0,true,nil,163-n*5.1))
        assert(toggled[start+n]==id and a.labels[2+n].text=="> "..lines[n].." <")
    end
    start=start+3
    lines,ids={},{}
    for i=1,9 do lines[i],ids[i]="Machine "..i.." Off",i end
    lines[10],ids[10]="Pause production",10
    C.sync(b,"machines")
    assert(aim(0,true,nil,157.9) and #toggled==start,"Swapped row consumed old press")
    opaque=true
    assert(not aim(0,true,nil,157.9))
    opaque=false
    assert(not aim(48,true,nil,157.9) and not aim(0,true,nil,104))
    for i=1,10 do
        assert(aim(i%2==1 and -30 or 30,true,nil,163-i*5.1))
        assert(toggled[start+i]==i and a.labels[2+i].text=="> "..lines[i].." <")
    end
    assert(#toggled==start+10 and #actions==buttons)
    lines,ids={},{}
    C.sync(b,"machines")
    assert(not aim(0,true,nil,157.9) and a.labels[2].text=="No integrated machines")
    for i=1,10 do assert(a.labels[2+i].text=="") end
    C.sync(b)
    assert(spawned[#spawned]==a and aim(0,false))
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
assert(#spawned==1 and spawned[1].tf.d==-1 and spawned[1].tf.y==346)
checkMachines()
check()
for _=1,12 do C.sync(b) end
assert(#spawned==1)
cables={{IsValid=function()return true end,GetOwner=function() return b end,GetCableParticleLocations=function(_,out)
    out[1],out[2]=ref(pos(-600,345,-205)),ref(pos(-288,345,-205))
end}}
for _=1,12 do C.sync(b) end
assert(#spawned==2 and not spawned[1]:IsValid() and spawned[2].tf.d==-1 and spawned[2].tf.y==215)
checkMachines()
check()
crowded=true
for _=1,12 do C.sync(b) end
assert(#spawned==3 and not spawned[2]:IsValid() and spawned[3].tf.d==1 and spawned[3].tf.y==346)
checkMachines()
check()
-- A nonblocking hatch must also invalidate an otherwise acceptable wall.
hatch={d=1,y=328}
assert(not C.ready(b))
C.sync(b)
assert(not spawned[3]:IsValid() and spawned[4].tf.y==219)
checkMachines()
check()
hatch,blocked=nil,true
for _=1,12 do C.sync(b) end
assert(#spawned==4)
blocked,missing=false,true
for _=1,12 do C.sync(b) end
assert(#spawned==4,"No freestanding display when a wall is unavailable")
missing=false
for _=1,12 do C.sync(b) end
assert(#spawned==5)
C.sync(nil)
assert(not C.ready(b) and not spawned[5]:IsValid() and not aim(0,true))
optional,crowded,cables=true,false,{}
C.sync(b)
assert(C.site(b).d==1,"Avoid transmitter and node on first two sites")
C.sync(nil)
print("Checked cabinet mounts, compact machinery controls, fallback, obstruction, aim, focus and release")

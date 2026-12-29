-- One temporary, non-physical guide attached to the hull. Its local +X
-- is the mounting normal. All bright marks share one material instance.
local mount=require("sy_mount")
local V={}
local current
local ready={R=.012,G=.58,B=.39,A=1}
local blocked={R=.91,G=.085,B=.007,A=1}
local sizes={node={112,138},wireless={25,25},tap={25,25},step={80,90}}

local function alive(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
function V.clear()
    local p=current
    current=nil
    if p and alive(p.actor) then
        p.actor:SetActorHiddenInGame(true)
        p.actor:K2_DestroyActor()
    end
end

local function asset(path)
    local obj=StaticFindObject(path)
    if not obj:IsValid() then obj=LoadAsset(path) end
    if obj and obj:IsValid() then return obj end
end

local function build(p,b,kind)
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),
        b:K2_GetActorLocation(),b:K2_GetActorRotation())
    p.actor=a
    assert(alive(a),"Preview unavailable")
    a:SetActorHiddenInGame(true)
    a:SetActorEnableCollision(false)
    p.root=a.StaticMeshComponent
    p.root:SetMobility(2)
    p.root:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false))
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local class=StaticFindObject("/Script/Engine.StaticMeshComponent")
    local cube=assert(asset("/Engine/BasicShapes/Cube.Cube"))
    local cylinder=kind~="step" and asset("/Engine/BasicShapes/Cylinder.Cylinder") or cube
    local base=asset("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial")
    local glow=asset("/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst") or base
    local function mark(x,y,z,w,h,roll,disc,dark)
        local xf={Translation={X=x,Y=y,Z=z},
            Scale3D=disc and {X=w/100,Y=w/100,Z=.003} or {X=.004,Y=w/100,Z=h/100},
            Rotation=lib:Conv_RotatorToQuaternion({Pitch=disc and 90 or 0,Yaw=0,Roll=roll or 0})}
        local c=a:AddComponentByClass(class,false,xf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        c:SetCastShadow(false)
        assert(c:SetStaticMesh(disc and cylinder or cube))
        if dark then
            if p.dark then c:SetMaterial(0,p.dark) else
                p.dark=c:CreateDynamicMaterialInstance(0,base,FName("None"))
                p.dark:SetVectorParameterValue(FName("Color"),{R=.006,G=.012,B=.018,A=1})
            end
        elseif p.tint then c:SetMaterial(0,p.tint)
        else p.tint=c:CreateDynamicMaterialInstance(0,glow,FName("None")) end
    end

    local w,h=table.unpack(sizes[kind])
    local span,t=w*.21,w<30 and .72 or 1.35
    -- Open corners show the exact footprint without obscuring the surface.
    for _,y in ipairs({-1,1}) do
        for _,z in ipairs({-1,1}) do
            mark(0,y*(w-span)/2,z*(h-t)/2,span,t)
            mark(0,y*(w-t)/2,z*(h-span-t*2)/2,t,span)
        end
    end
    if kind=="step" then
        for z=-24,24,12 do mark(0,0,z,54,1.1) end
    elseif kind=="node" then
        for y=-34,34,34 do
            for z=-46,34,40 do mark(0,y,z,6,nil,nil,true) end
        end
        mark(0,0,62,29,1.6)
    else
        mark(0,0,0,16,nil,nil,true)
        mark(.35,0,0,14,nil,nil,true,true)
        if kind=="tap" then
            for _,y in ipairs({-5,5}) do mark(.7,y,0,2.2,1.2) end
        else
            for _,sign in ipairs({-1,1}) do mark(.7,-sign*.4,sign*2,1,5,35) end
            mark(.8,0,0,3.8,1)
        end
    end
end

function V.show(b,m,kind,ok)
    if not b or not sizes[kind] then return V.clear() end
    local p=current
    if p and (p.b~=b or p.kind~=kind or not alive(p.actor)) then V.clear() p=nil end
    if not m then
        if p and p.visible then p.actor:SetActorHiddenInGame(true) p.visible=false end
        return
    end
    if not p then
        p={b=b,kind=kind}
        current=p
        local built,why=pcall(build,p,b,kind)
        if not built then V.clear() error(why) end
    end
    if p.x~=m.x or p.y~=m.y or p.z~=m.z or p.pitch~=m.pitch or p.yaw~=m.yaw then
        local n=mount.axes(m)
        -- Keep the tread guide visible over the existing step during removal.
        local depth=kind=="step" and 23.5 or 3
        p.root:K2_SetRelativeLocationAndRotation(
            {X=m.x+n.X*depth,Y=m.y+n.Y*depth,Z=m.z+n.Z*depth},
            {Pitch=m.pitch,Yaw=m.yaw,Roll=0},false,{},true)
        p.x,p.y,p.z,p.pitch,p.yaw=m.x,m.y,m.z,m.pitch,m.yaw
    end
    local color=ok and ready or blocked
    if p.color~=color then
        p.tint:SetVectorParameterValue(FName("Color"),color)
        p.color=color
    end
    if not p.visible then p.actor:SetActorHiddenInGame(false) p.visible=true end
end
return V

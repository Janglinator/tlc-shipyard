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

-- Build both housings. Record front faces in local coordinates, so a
-- second prop drawn through the backing fails even with a tilted hull.
local noop=function() end
local function yes()return true end
local lib=ctx.math
lib.ComposeRotators=function(_,r)return r end
lib.Conv_RotatorToQuaternion=lib.ComposeRotators
local rendered={}
local world={}
function b:GetWorld()return world end
b.GetTransform,b.K2_GetActorRotation=noop,noop
local mesh={IsValid=yes,GetBoundingBox=function()
    return {Min={X=-50,Y=-50,Z=-50},Max={X=50,Y=50,Z=50}}
end}
env.StaticFindObject=function(path)
    if path:find("KismetMathLibrary") then return lib end
    return path:match("^/Script/Engine%.(.+)") or mesh
end
env.require=function(n)
    if n=="sy_fit" then return fit end
    if n=="sy_catalog" then return assert(loadfile("src/ShipYard/Scripts/sy_catalog.lua"))() end
    if n=="sy_kit" then return assert(loadfile("src/ShipYard/Scripts/sy_kit.lua"))() end
    error(n)
end
env.FText=tostring
local component={SetMobility=noop,SetCollisionEnabled=noop,SetStaticMesh=yes,
    SetHorizontalAlignment=noop,SetWorldSize=noop,SetTextRenderColor=noop,
    K2_SetText=noop,SetVectorParameterValue=noop,SetCastShadows=noop,SetSpecularScale=noop,
    SetMaxDrawDistance=noop,SetAttenuationRadius=noop,SetOuterConeAngle=noop,
    SetInnerConeAngle=noop,SetLightColor=noop,SetIntensity=noop}
function component:CreateDynamicMaterialInstance()return self end
function world:SpawnActor()
    local a={StaticMeshComponent=component,IsValid=yes,IsActorBeingDestroyed=function()return false end,
        SetActorEnableCollision=noop,K2_AttachToComponent=yes,GetAttachParentActor=function()return b end,
        faces={},labels=0,lights=0}
    function a:AddComponentByClass(kind,_,xf)
        local p,s=xf.Translation,xf.Scale3D
        if kind=="StaticMeshComponent" then
            local face={x=p.X,z=p.Z,w=s.X*100,h=s.Z*100,front=p.Y+50*s.Y}
            for _,f in ipairs(self.faces) do
                if 2*math.abs(p.X-f.x)<face.w+f.w and 2*math.abs(p.Z-f.z)<face.h+f.h then
                    assert(math.abs(face.front-f.front)>.1,"Overlapping trunk faces")
                end
            end
            self.faces[#self.faces+1]=face
        elseif kind=="TextRenderComponent" then
            self.labels=self.labels+1
            assert(p.Y==15)
        elseif kind=="SpotLightComponent" then self.lights=self.lights+1 end
        return component
    end
    function a:K2_DestroyActor() self.removed=true end
    rendered[#rendered+1]=a
    return a
end
F=assert(loadfile("src/ShipYard/Scripts/sy_trunk_fit.lua","t",env))()
F.sync(b,11)
F.sync(b,11)
assert(#rendered==2)
for i,a in ipairs(rendered) do
    local panels=0
    for _,face in ipairs(a.faces) do
        if face.w>90 and face.h>100 then
            panels=panels+1
            assert(face.front==14 and face.x==0)
        end
        if face.w>5 then assert(face.front<15) end
    end
    assert(panels==1 and a.labels==10 and a.lights==(i==1 and 1 or 0))
end
F.sync(nil)
assert(rendered[1].removed and rendered[2].removed)
print("Checked trunk routes, single backing, label clearance and housing lifetime")

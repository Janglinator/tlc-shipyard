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
local saved,hatch,screen={}
local modules={
    sy_fit=fit,
    sy_state={hull=function(ship,id)assert(ship==b) return id end,read=function(k)return saved[k] or 0 end},
    sy_cargo_ports={lower=function()return hatch end},
    sy_cabinet={site=function()return screen end}
}
local env=setmetatable({require=function(n)return assert(modules[n],n) end,
    FName=function(n)return n end},{__index=_G})
for _,n in ipairs({"sy_mount","sy_catalog","sy_kit"}) do
    modules[n]=assert(loadfile("src/ShipYard/Scripts/"..n..".lua","t",env))()
end
local F=assert(loadfile("src/ShipYard/Scripts/sy_trunk_fit.lua","t",env))()
assert(F.workshop(b)==1 and F.fit(b)==11)
local old=F.slot(30109,4,2)
assert(old.x==1141 and old.y==-96 and old.z==215)
for i=1,9 do
    local a,d=F.slot(11,i,1),F.slot(11,i,2)
    assert(a.yaw==0 and a.x==-338 and d.yaw==0 and d.x==-244)
    assert(a.z>140 and d.z<0)
    assert(F.reserved(11,a) and not F.reserved(1,a))
    assert(F.reserved(1,d) and F.reserved(11,d) and not F.reserved(2,d))
end
local tap={x=-251,y=-169,z=-84,yaw=0,pitch=0}
assert(F.reserved(1,tap) and not F.reserved(0,tap) and not F.reserved(30109,tap))
assert(not F.reserved(1,{x=-293,y=-236,z=-164}))
assert(not F.reserved(1,{x=-251,y=-165,z=-164}))
modules.sy_mount.write(function(k,v)saved[k]=v end,"Oil.Flow.2",tap)
assert(F.workshop(b)==1)
saved["Oil.Flow"]=1
assert(F.workshop(b)==2 and F.fit(b)==12)
hatch={x=-253,y=219,z=-168}
assert(not F.workshop(b) and not F.fit(b))
hatch.x=-293
assert(F.workshop(b)==2)
screen={x=-253,y=219,z=-148}
assert(not F.workshop(b))
screen.y=346
assert(F.workshop(b)==2)
modules.sy_mount.write(function(k,v)saved[k]=v end,"Oil.Flow.1",F.slot(11,5,1))
assert(not F.fit(b,2) and F.workshop(b)==2)
saved={}
occupied[-236]="hose"
assert(F.fit(b)==12 and F.fit(b,1)==11)
unsupported[-278]=true
assert(F.fit(b)==22 and F.fit(b,1)==21)
occupied[-251]="crate"
assert(not F.fit(b) and not F.fit(b,2) and F.workshop(b)==2)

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
env.FText=tostring
local component={SetMobility=noop,SetCollisionEnabled=function(_,v)assert(v==0)end,SetStaticMesh=yes,SetMaterial=noop,
    SetHorizontalAlignment=noop,SetWorldSize=noop,SetTextRenderColor=noop,
    K2_SetText=noop,SetVectorParameterValue=noop,SetCastShadows=noop,SetSpecularScale=noop,
    SetMaxDrawDistance=noop,SetAttenuationRadius=noop,SetOuterConeAngle=noop,
    SetInnerConeAngle=noop,SetLightColor=noop,SetIntensity=noop}
function component:CreateDynamicMaterialInstance()return self end
function world:SpawnActor()
    local a={StaticMeshComponent=component,IsValid=yes,IsActorBeingDestroyed=function()return false end,
        SetActorEnableCollision=noop,K2_AttachToComponent=yes,GetAttachParentActor=function()return b end,
        faces={},labels=0,lights=0,caps=0,muted=0}
    function a:AddComponentByClass(kind,_,xf)
        local p,s=xf.Translation,xf.Scale3D
        if kind=="StaticMeshComponent" then
            local face={x=p.X,z=p.Z,w=s.X*100,h=s.Z*100,front=p.Y+50*s.Y}
            if xf.Rotation.Roll==90 then
                if s.X==.24 then self.caps=self.caps+1 end
                face.h,face.front=s.Y*100,p.Y+50*s.Z
                assert(face.front>15 and face.w==face.h and face.w<30)
            end
            for _,f in ipairs(self.faces) do
                if 2*math.abs(p.X-f.x)<face.w+f.w and 2*math.abs(p.Z-f.z)<face.h+f.h then
                    assert(math.abs(face.front-f.front)>.1,"Overlapping trunk faces")
                end
            end
            self.faces[#self.faces+1]=face
        elseif kind=="TextRenderComponent" then
            self.labels=self.labels+1
            assert(p.Y==(p.Z==170 and 14.65 or 14.15))
            local actor=self
            return setmetatable({SetTextRenderColor=function(_,color)
                local layers=0
                for _,f in ipairs(actor.faces) do
                    if f.x==p.X and f.z==p.Z-18 and f.w==f.h then layers=layers+1 end
                end
                if color.R<160 and color.G<160 and color.B<160 then
                    assert(layers==3,"Missing collar, gasket or cap")
                    actor.muted=actor.muted+1
                else assert(layers==0,"Live label over disabled fitting") end
            end},{__index=component})
        elseif kind=="SpotLightComponent" then self.lights=self.lights+1 end
        return component
    end
    function a:K2_DestroyActor() self.removed=true end
    rendered[#rendered+1]=a
    return a
end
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
    assert(panels==1 and a.labels==10 and a.lights==(i==1 and 1 or 0) and a.caps==0)
end
F.sync(nil)
assert(rendered[1].removed and rendered[2].removed)
local installed={true,true,[7]=true}
F.sync(b,2,installed)
F.sync(b,2,installed)
assert(#rendered==3 and rendered[3].lights==0 and rendered[3].caps==6 and rendered[3].muted==6)
F.sync(b,12,installed)
assert(#rendered==4 and not rendered[3].removed and rendered[4].lights==1 and rendered[4].caps==6)
installed[9]=true
F.sync(b,12,installed)
assert(#rendered==6 and rendered[5].caps==5 and rendered[6].caps==5)
F.sync(b,2,installed)
assert(rendered[5].removed and not rendered[6].removed)
F.sync(b,0)
assert(rendered[6].removed)
F.sync(b,30109)
assert(#rendered==8 and rendered[7].labels==10 and rendered[8].labels==10)
F.sync(nil)
F.sync(b,11,{})
for i=9,10 do
    local a=rendered[i]
    assert(a.labels==10 and a.caps==9 and a.muted==9)
end
F.sync(nil)
print("Checked trunk clearance, taps, workshop and cabin routes, blanking caps and housing lifetime")

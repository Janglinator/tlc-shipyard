-- Dimensions are in hull-local cm. The visible 130 cm opening sits inside
-- a 140 cm flange. A short extension follows the low side of the sloping keel.
local shaft={level=-415}
local function asset(path)
    local v=StaticFindObject(path)
    if not v:IsValid() then v=LoadAsset(path) end
    assert(v and v:IsValid(),"Missing moonpool part")
    return v
end

-- Keep the air pocket in ship space. The sea below the lip still supplies
-- swimming. A second WaterBody also captures the boat's buoyancy probes.
function shaft.water(pool)
    local top,level=-110,shaft.level
    local volume=asset("/Game/Blueprints/BP_WaterBodyExclusionVolumeDynamicVoyage.BP_WaterBodyExclusionVolumeDynamicVoyage_C")
    local b,m=pool.boat,pool.math
    local g=asset("/Script/Engine.Default__GameplayStatics")
    local center=m:TransformLocation(b:GetTransform(),{X=-1800,Y=370,Z=(top+level)/2})
    local t=m:MakeTransform(center,b:K2_GetActorRotation(),{X=1,Y=1,Z=1})
    local dry=g:BeginDeferredActorSpawnFromClass(b,volume,t,1,nil,0)
    pool.dry=dry
    assert(dry and dry:IsValid(),"Air pocket unavailable")
    dry.bHideWater=true
    g:FinishSpawningActor(dry,t,0)
    dry.RootComponent:SetMobility(2)
    assert(dry:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Air pocket attachment failed")
    dry:SetActorScale3D({X=1.48,Y=1.48,Z=(top-level)/100})

    -- The mask also hides the ocean mesh. Draw the calm interior surface at
    -- the bottom of the exclusion with no extra overlap or collision.
    local plane=pool.shell:AddComponentByClass(asset("/Script/Engine.StaticMeshComponent"),false,{
        Translation={X=-1800,Y=370,Z=level},Rotation={X=0,Y=0,Z=0,W=1},
        Scale3D={X=1.3,Y=1.3,Z=1}},false)
    plane:SetMobility(2)
    plane:SetCollisionEnabled(0)
    plane:SetGenerateOverlapEvents(false)
    assert(plane:SetStaticMesh(asset("/Game/Meshes/WaterPlaneNew.WaterPlaneNew")))
    plane:SetCastShadow(false)
    local mat="M_WaterMaterialVoyageOcean_NoExclusion_Less_Reflection"
    plane:SetMaterial(0,asset("/Game/Materials/Water/"..mat.."."..mat))
    plane:SetEvaluateWorldPositionOffset(false)
end

function shaft.build(shell)
    local cls=asset("/Script/Engine.StaticMeshComponent")
    local cube=asset("/Engine/BasicShapes/Cube.Cube")
    local base=asset("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial")
    local glow=asset("/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst")
    local palette={rubber={.019,.029,.032}, steel={.14,.19,.21}, enamel={.04,.10,.12},
        yellow={.89,.40,.016}, guide={.04,2.9,3.2}, white={.68,.74,.71}}
    local materials={}
    local function transform(x,y,z,w,d,h)
        return {Translation={X=x-1800,Y=y+370,Z=z},Rotation={X=0,Y=0,Z=0,W=1},
            Scale3D={X=w/100,Y=d/100,Z=h/100}}
    end
    local function bar(x,y,z,w,d,h,color)
        local v=shell:AddComponentByClass(cls,false,transform(x,y,z,w,d,h),false)
        v:SetMobility(2)
        v:SetCollisionEnabled(0)
        v:SetGenerateOverlapEvents(false)
        assert(v:SetStaticMesh(cube))
        if not color then
            -- Guard the annulus independently of the boat's Vehicle channel.
            v:SetVisibility(false,false)
            v:SetCastShadow(false)
            v:SetCollisionObjectType(1)
            v:SetCollisionResponseToAllChannels(0)
            v:SetCollisionResponseToChannel(2,2)
            v:SetCollisionEnabled(3)
        else
            if not materials[color] then
                local c=palette[color]
                local mat=v:CreateDynamicMaterialInstance(0,color=="guide" and glow or base,FName("None"))
                mat:SetVectorParameterValue(FName("Color"),{R=c[1],G=c[2],B=c[3],A=1})
                materials[color]=mat
            end
            v:SetMaterial(0,materials[color])
        end
    end
    for side=-1,1,2 do
        for axis=1,2 do
            local function rail(offset,z,width,len,h,color)
                if axis==1 then bar(side*offset,0,z,width,len,h,color)
                else bar(0,side*offset,z,len,width,h,color) end
            end
            -- Shaft walls and broad, flush safety ledges, above and below.
            rail(72,-357.2,16,156,577.6)
            rail(127,-74.4,126,380,12)
            rail(103,-640,78,260,12)
            rail(67,-358,6,axis==1 and 140 or 128,580,"enamel")
            rail(65,-68,10,axis==1 and 140 or 120,5,"steel")
            rail(64,-65.2,4,116,.8,"yellow")
            rail(61,-76,3,118,14,"rubber")
            rail(60,-76,2,54,3,"guide")
            for _,z in ipairs({-160,-325,-490,-640}) do
                rail(63,z,4,axis==1 and 130 or 121,10,"steel")
                if z~=-160 then rail(60.5,z,1.5,34,3,"guide") end
            end
            rail(67,-648,14,axis==1 and 148 or 120,5,"steel")
            rail(67,-651,5,94,1.5,"guide")
        end
        for sy=-1,1,2 do
            bar(side*59,sy*59,-358,8,8,580,"steel")
            bar(side*59,sy*59,-65,7,7,2,"rubber")
            bar(side*59,sy*59,-63.5,3,3,1,"white")
        end
        bar(55,side*24,-272,5,5,484,"yellow")
        bar(55,side*24,-33,5.6,5.6,20,"rubber")
    end
    for z=-73,-510,-28 do bar(54,0,z,5,46,4,"steel") end
    for _,z in ipairs({-109,-575}) do
        local p=shell:AddComponentByClass(asset("/Script/Engine.PointLightComponent"),false,transform(-45,0,z,100,100,100),false)
        p:SetMobility(2)
        p:SetCastShadows(false)
        p:SetAttenuationRadius(226)
        p:SetMaxDrawDistance(5500)
        p:SetLightColor({R=.19,G=.83,B=1,A=1},false)
        p:SetIntensity(320)
    end
end
return shaft

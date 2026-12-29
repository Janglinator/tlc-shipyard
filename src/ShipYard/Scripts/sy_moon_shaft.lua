-- Dimensions in the barge's local frame, in cm. The exclusion, swim gate,
-- skin cut and visual coaming share the same well.
local shaft={level=-415,x=-1766,y=336,rx=185,ry=168,entry=-236,half=90}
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
    local center=m:TransformLocation(b:GetTransform(),{X=-1560,Y=0,Z=(top+level)/2})
    local t=m:MakeTransform(center,b:K2_GetActorRotation(),{X=1,Y=1,Z=1})
    local dry=g:BeginDeferredActorSpawnFromClass(b,volume,t,1,nil,0)
    pool.dry=dry
    assert(dry and dry:IsValid(),"Air pocket unavailable")
    dry.bHideWater=true
    g:FinishSpawningActor(dry,t,0)
    dry.RootComponent:SetMobility(2)
    assert(dry:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Air pocket attachment failed")
    dry:SetActorScale3D({X=8.7,Y=11.3,Z=(top-level)/100})

    -- The mask also hides the ocean mesh. Draw the calm interior surface at
    -- the bottom of the exclusion with no extra overlap or collision.
    local plane=pool.shell:AddComponentByClass(asset("/Script/Engine.StaticMeshComponent"),false,{
        Translation={X=shaft.x,Y=shaft.y,Z=level},Rotation={X=0,Y=0,Z=0,W=1},
        Scale3D={X=shaft.rx/50,Y=shaft.ry/50,Z=1}},false)
    pool.water=plane
    plane:SetMobility(2)
    plane:SetCollisionEnabled(0)
    plane:SetGenerateOverlapEvents(false)
    assert(plane:SetStaticMesh(asset("/Game/Meshes/WaterPlaneNew.WaterPlaneNew")))
    plane:SetCastShadow(false)
    local mat="M_WaterMaterialVoyageOcean_NoExclusion"
    plane:SetMaterial(0,asset("/Game/Materials/Water/"..mat.."."..mat))
    plane:SetEvaluateWorldPositionOffset(false)
end

function shaft.build(pool)
    local shell=pool.shell
    local trim=require("sy_moon_trim")
    local cls=asset("/Script/Engine.StaticMeshComponent")
    local cube=asset("/Engine/BasicShapes/Cube.Cube")
    local base=asset("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial")
    local glow=asset("/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst")
    local palette={porcelain={.43,.46,.44},mist={.375,.41,.41},rubber={.019,.029,.032}, steel={.14,.19,.21}, enamel={.04,.10,.12},
        yellow={.89,.40,.016}, guide={.04,2.9,3.2}}
    local materials={}
    local function transform(x,y,z,w,d,h)
        return {Translation={X=x,Y=y,Z=z},Rotation={X=0,Y=0,Z=0,W=1},
            Scale3D={X=w/100,Y=d/100,Z=h/100}}
    end
    pool.guards={}
    local function bar(x,y,z,w,d,h,color)
        local v=shell:AddComponentByClass(cls,false,transform(x,y,z,w,d,h),false)
        v:SetMobility(2)
        v:SetCollisionEnabled(0)
        v:SetGenerateOverlapEvents(false)
        assert(v:SetStaticMesh(cube))
        if not color then
            -- Mirror the dry collision for the head socket, which can extend
            -- beyond the physical capsule during a crouch or a lean.
            if z+h/2> -390 then
                pool.guards[#pool.guards+1]={x=x,y=y,z=z,a=w/2+14,b=d/2+14,c=h/2+14}
            end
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
        return v
    end
    local engine=require("sy_moon_engine")
    local part=engine.parts(shell,0,0,0)
    local function light(x,y,z,radius,intensity,r,g,b)
        local p=shell:AddComponentByClass(asset("/Script/Engine.PointLightComponent"),false,transform(x,y,z,100,100,100),false)
        p:SetMobility(2)
        p:SetCastShadows(false)
        p:SetAttenuationRadius(radius)
        p:SetMaxDrawDistance(2500)
        p:SetLightColor({R=r,G=g,B=b,A=1},false)
        p:SetIntensity(intensity)
        return p
    end
    -- The port half of the old stair descends. Leave the starboard flight
    -- and the salt pump landing alone. A partition separates the two flights.
    local lane,half=shaft.entry,shaft.half
    local port,stairs=lane-half,lane+half
    local function floor(x1,x2,y1,y2,z,id)
        local x,y=(x1+x2)/2,(y1+y2)/2
        local w,d=x2-x1,y2-y1
        bar(x,y,z-9,w,d,18)
        bar(x,y,z-10,w,d,10,"rubber")
        part(id or "deck",x,y,z-4,w,d,9)
    end
    -- Outer jamb lines up with the LV3 engine at Y -326. Retain the native
    -- stair flight up to the new divider and cap the exposed upper landing.
    floor(-1550,-1095,port,stairs,-69)
    floor(-1145,-1000,port,stairs,-328)
    for i=1,4 do
        local x,z=-1145-(i-.5)*39,-328-i*17
        bar(x,lane,z-13,39,180,26)
        part("step",x,lane,z-8,180,39,16,90)
        bar(x+17,lane,z,5,164,1,"yellow")
    end
    floor(-1550,-1301,port,stairs,-396,"grate")
    for _,side in ipairs({-1,1}) do
        local y=lane+side*(half-5)
        bar(-1323,y,-234,454,16,333)
        trim.liner(bar,-1323,y,-234,454,10,332,side>0 and 180 or 0)
        part("beam",-1323,y,-312,454,14,10)
        part("pipe",-1323,y,-253,454,16,16)
        bar(-1330,y-side*9,-309,338,2,3,"guide")
    end
    part("beam",-1096,lane,-70,181,14,19,90)
    for _,side in ipairs({-1,1}) do
        local y=lane+side*85
        part("girder",-1095,y,-202,267,14,12,0,90)
        bar(-1087,y,-204,2,4,189,"yellow")
    end
    part("strip",-1360,lane,-87,126,46,9)
    light(-1360,lane,-154,345,450,.78,.9,1)
    -- Watertight liner and door surround. All coordinates are ship-local.
    local function wall(x,y,w,yaw)
        local side=math.abs(yaw)==90
        bar(x,y,-245,side and 14 or w,side and w or 14,310)
        trim.liner(bar,x,y,-245,w,14,310,yaw)
        part("beam",x,y,-383,w,23,22,yaw)
        part("beam",x,y,-114,w,23,24,yaw)
    end
    wall(-1985,0,1120,-90)
    wall(-1544,(port-560)/2,port+560,90)
    wall(-1544,(stairs+560)/2,560-stairs,90)
    for s=-1,1,2 do
        wall(-1765,s*560,453,s==1 and 180 or 0)
        part("girder",-1555,lane+s*half,-245,307,22,18,0,90)
        bar(-1555,lane+s*half,-245,27,23,310)
        bar(-1567,lane+s*half,-247,3,5,202,"yellow")
        part("ceiling",-1765,s*280,-86,446,561,16)
    end
    bar(-1765,0,-96,446,1120,36)
    bar(-1557,lane,-128,26,191,54)
    part("girder",-1557,lane,-128,191,26,54,90)
    part("strip",-1571,lane,-129,84,21,7,90,0,-90)
    for _,y in ipairs({-511,-267,122,518}) do
        part("girder",-1970,y,-245,300,24,23,0,90)
        part("girder",-1765,y,-105,430,24,23)
    end
    floor(-1981,-1550,-555,-140,-396)
    local x,y,w,d=shaft.x,shaft.y,shaft.rx,shaft.ry
    floor(-1981,-1550,-140,y-d,-396,"grate")
    floor(-1981,x-w,y-d,y+d,-396)
    floor(x+w,-1550,y-d,y+d,-396)
    floor(-1981,-1550,y+d,555,-396)
    engine.build(shell,-1766,-398,-93)
    trim.build(part,bar,light)
    -- The slings hang slightly below the engine itself.
    bar(-1766,-398,-139,330,149,94)
    bar(-1920,-398,-127,52,100,68)
    bar(-1766,-398,-117,320,191,56)
    -- Protect both open edges above the passage.
    part("rail",-1325,stairs-6,-19,15,429,100,90)
    part("rail",-1111,lane,-19,15,172,100)
    bar(-1325,stairs-6,-19,429,11,100)
    bar(-1111,lane,-19,11,172,100)
    -- Only the coaming has constant depth. The liner and its supports
    -- terminate at the edge computed from the ship's skin.
    for _,v in ipairs(pool.keel.blockers) do bar(v.x,v.y,v.z,v.w,v.d,v.h) end
    local ladder={}
    for side=-1,1,2 do
        for axis=1,2 do
            local function rail(offset,z,width,h,color)
                if axis==1 then bar(x+side*(w+offset),y,z,width,d*2+18,h,color)
                else bar(x,y+side*(d+offset),z,w*2,width,h,color) end
            end
            rail(4,-396,14,5,"steel")
            rail(8,-393,5,.8,"yellow")
            rail(0,-402,4,10,"rubber")
        end
        ladder[#ladder+1]=bar(x+side*26,y-d+10,-447,5,5,206,"yellow")
        ladder[#ladder+1]=bar(x+side*26,y-d+10,-355,6,6,22,"rubber")
        for _,z in ipairs({-411,-528}) do
            ladder[#ladder+1]=bar(x+side*26,y-d+4,z,9,18,9,"steel")
        end
    end
    for z=-398,-565,-29 do ladder[#ladder+1]=bar(x,y-d+11,z,53,6,5,"steel") end
    pool.wetParts={pool.water,pool.keel.liner,
        light(x,y,-451,310,465,.05,.76,1),light(x,y,-554,265,253,.11,.81,1)}
    require("sy_moon_scope").build(pool,part,bar,asset)
    require("sy_moon_gate").build(pool,part,bar,asset,ladder)
end
return shaft

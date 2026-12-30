-- Dimensions in the barge's local frame, in cm. The exclusion, swim gate,
-- skin cut and visual coaming share the same well.
-- The skin turns inward at the bottom corners. Keep the floor short of
-- X -2014 at Y 630 and the side sills inside Y 646 at Z -411. The 90 cm
-- aft walk and the winch-side return give dry access with the gate open.
local shaft={level=-415,x=-1745,y=336,rx=164,ry=168,entry=-236,half=90,landing=-69.32,
    aft=-2006,side=632,front=-1118}
-- Port leaves a channel outside the passage. Starboard ends at the
-- untouched stair stringer. Exclude wall and ceiling thickness from
-- build/line checks so equipment sitting on the deck above stays valid.
shaft.bays={
    {inner=-350,outer=-shaft.side,x=-1331,y=-491,z=-242,rx=199,ry=127,rz=139},
    {inner=275,outer=shaft.side,x=-1331,y=453.5,z=-242,rx=199,ry=164.5,rz=139}
}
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
    local center=m:TransformLocation(b:GetTransform(),{X=(shaft.aft+shaft.front)/2,Y=0,Z=(top+level)/2})
    local t=m:MakeTransform(center,b:K2_GetActorRotation(),{X=1,Y=1,Z=1})
    local dry=g:BeginDeferredActorSpawnFromClass(b,volume,t,1,nil,0)
    pool.dry=dry
    assert(dry and dry:IsValid(),"Air pocket unavailable")
    dry.bHideWater=true
    g:FinishSpawningActor(dry,t,0)
    dry.RootComponent:SetMobility(2)
    assert(dry:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Air pocket attachment failed")
    dry:SetActorScale3D({X=(shaft.front-shaft.aft)/100,Y=shaft.side/50,Z=(top-level)/100})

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
        oxide={.32,.055,.026},yellow={.89,.40,.016},guide={.04,2.9,3.2}}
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
    local part=require("sy_moon_parts")(shell)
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
    -- The procedural SM_Deck skin supplies the painted top. Keep the
    -- physical tread level with that skin and the backing below it.
    local top=shaft.landing
    bar(-1322.5,lane,top-9,455,2*half,18)
    bar(-1322.5,lane,top-8,455,2*half,15,"enamel")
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
        bar(-1323,y,-236,454,16,332)
        trim.liner(bar,-1323,y,-236,454,10,330,side>0 and 180 or 0)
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
    local aft,side,front=shaft.aft,shaft.side,shaft.front
    local main=(-1544+aft)/2
    local function ceiling(x,y,w,d)
        part("ceiling",x,y,-86,w,d,16)
        bar(x,y,-96,w,d,36)
    end
    wall(aft,0,side*2,-90)
    wall(-1544,(port+shaft.bays[1].inner)/2,port-shaft.bays[1].inner,90)
    wall(-1544,(stairs+shaft.bays[2].inner)/2,shaft.bays[2].inner-stairs,90)
    for s=-1,1,2 do
        wall((aft+front)/2,s*side,front-aft+12,s==1 and 180 or 0)
        part("girder",-1555,lane+s*half,-245,307,22,18,0,90)
        bar(-1555,lane+s*half,-245,27,23,310)
        bar(-1567,lane+s*half,-247,3,5,202,"yellow")
        ceiling(main,s*side/2,-1544-aft,side)
    end
    -- Both formerly closed spaces flank the existing stair flight.
    for _,bay in ipairs(shaft.bays) do
        local depth=math.abs(bay.inner-bay.outer)
        wall(front,bay.y,depth,90)
        wall(bay.x,bay.inner,front+1550,bay.inner<0 and 180 or 0)
        ceiling(bay.x,bay.y,front+1544,depth)
        floor(-1550,front+3,bay.y-depth/2+3,bay.y+depth/2-3,-396)
    end
    bar(-1557,lane,-128,26,191,54)
    part("girder",-1557,lane,-128,191,26,54,90)
    part("strip",-1571,lane,-129,84,21,7,90,0,-90)
    for _,y in ipairs({-575,-267,122,590}) do
        part("girder",aft+15,y,-245,300,24,23,0,90)
        bar(aft+15,y,-245,19,25,300)
        part("girder",main,y,-105,454,24,23)
    end
    local x,y,w,d=shaft.x,shaft.y,shaft.rx,shaft.ry
    floor(aft+4,-1550,5-side,-140,-396)
    floor(aft+4,-1550,-140,y-d,-396,"grate")
    floor(aft+4,x-w,y-d,y+d,-396,"grate")
    floor(x+w,-1550,y-d,y+d,-396)
    floor(aft+4,-1550,y+d,side-5,-396,"grate")
    trim.build(part,bar,light,pool,asset)
    -- Protect both open edges above the passage.
    part("rail",-1325,stairs-6,top+50,15,429,100,90)
    part("rail",-1111,lane,top+50,15,172,100)
    bar(-1325,stairs-6,top+50,429,15,100)
    bar(-1111,lane,top+50,15,172,100)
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
    if pool.sonar>0 then require("sy_moon_scope").build(pool,part,bar,asset) end
    require("sy_moon_gate").build(pool,part,bar,asset,ladder)
    require("sy_moon_power").build(pool,bar)
end
return shaft

-- Dimensions in the barge's local frame, in cm. The exclusion, swim gate,
-- skin cut and visual coaming share the same well.
local shaft={level=-415,x=-1766,y=320,rx=129,ry=153}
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
    plane:SetMobility(2)
    plane:SetCollisionEnabled(0)
    plane:SetGenerateOverlapEvents(false)
    assert(plane:SetStaticMesh(asset("/Game/Meshes/WaterPlaneNew.WaterPlaneNew")))
    plane:SetCastShadow(false)
    local mat="M_WaterMaterialVoyageOcean_NoExclusion"
    plane:SetMaterial(0,asset("/Game/Materials/Water/"..mat.."."..mat))
    plane:SetEvaluateWorldPositionOffset(false)
end

function shaft.build(shell)
    local cls=asset("/Script/Engine.StaticMeshComponent")
    local cube=asset("/Engine/BasicShapes/Cube.Cube")
    local base=asset("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial")
    local glow=asset("/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst")
    local palette={rubber={.019,.029,.032}, steel={.14,.19,.21}, enamel={.04,.10,.12},
        yellow={.89,.40,.016}, guide={.04,2.9,3.2}}
    local materials={}
    local function transform(x,y,z,w,d,h)
        return {Translation={X=x,Y=y,Z=z},Rotation={X=0,Y=0,Z=0,W=1},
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
    end
    -- The port half of the old stair descends. Leave the starboard flight
    -- and the salt pump landing alone. A partition separates the two flights.
    local function floor(x1,x2,y1,y2,z,id)
        local x,y=(x1+x2)/2,(y1+y2)/2
        local w,d=x2-x1,y2-y1
        bar(x,y,z-9,w,d,18)
        bar(x,y,z-10,w,d,10,"rubber")
        part(id or "deck",x,y,z-4,w,d,9)
    end
    floor(-1535,-1140,-230,-50,-69)
    floor(-1145,-1010,-231,-49,-328)
    for i=1,4 do
        local x,z=-1145-(i-.5)*39,-328-i*17
        bar(x,-140,z-13,39,180,26)
        part("step",x,-140,z-8,180,39,16,90)
        bar(x+17,-140,z,5,170,1,"yellow")
    end
    floor(-1550,-1301,-231,-49,-396,"grate")
    for _,y in ipairs({-233,-47}) do
        bar(-1340,y,-234,423,9,333)
        part("liner",-1340,y,-234,422,10,332,y==-47 and 180 or 0)
        part("beam",-1340,y,-312,421,14,10)
        part("pipe",-1340,y,-253,421,16,16)
        bar(-1370,y+(y==-47 and -9 or 9),-309,297,2,3,"guide")
    end
    part("strip",-1360,-140,-89,126,46,9)
    light(-1360,-140,-154,345,450,.78,.9,1)
    -- Watertight liner and door surround. All coordinates are ship-local.
    local function wall(x,y,w,yaw)
        local side=math.abs(yaw)==90
        bar(x,y,-245,side and 14 or w,side and w or 14,310)
        part("liner",x,y,-245,w,14,310,yaw)
        part("beam",x,y,-383,w,23,22,yaw)
        part("beam",x,y,-114,w,23,24,yaw)
    end
    wall(-1985,0,1120,-90)
    wall(-1544,-395,330,90)
    wall(-1544,255,610,90)
    for s=-1,1,2 do
        wall(-1765,s*560,453,s==1 and 180 or 0)
        part("girder",-1555,-140+s*90,-245,307,22,18,0,90)
        bar(-1567,-140+s*90,-247,3,5,202,"yellow")
        part("ceiling",-1765,s*280,-86,446,561,16)
    end
    bar(-1765,0,-86,446,1120,16)
    bar(-1557,-140,-128,26,191,54)
    part("girder",-1557,-140,-128,191,26,54,90)
    part("strip",-1571,-140,-129,84,21,7,90,0,-90)
    for _,y in ipairs({-511,-168,118,518}) do
        part("girder",-1970,y,-245,300,24,23,0,90)
        part("girder",-1765,y,-105,430,24,23)
    end
    floor(-1981,-1550,-555,-140,-396)
    floor(-1981,-1550,-140,167,-396,"grate")
    floor(-1981,-1895,167,473,-396)
    floor(-1637,-1550,167,473,-396)
    floor(-1981,-1550,473,555,-396)
    engine.build(shell,-1766,-355,-93)
    for _,y in ipairs({-435,-275,320}) do
        part("panel",-1966,y,-256,154,24,225,-90)
    end
    for i=0,2 do
        local x=-1890+i*124
        bar(x,-531,-244,38,38,285)
        part("pipe",x,-531,-244,285,38,38,0,90)
        for _,z in ipairs({-350,-160}) do part("coupler",x,-531,z,18,45,45,0,90) end
    end
    part("vent",-1956,-28,-249,26,138,138)
    part("box",-1952,89,-256,43,31,98,-90)
    part("strip",-1766,0,-111,157,55,12)
    part("light",-1766,320,-110,190,70,15)
    light(-1766,-26,-173,435,720,1,.83,.66)
    light(-1766,320,-167,400,610,.69,.9,1)
    light(-1766,-373,-257,330,450,1,.62,.36)
    -- A hose reel and pressure vessels sit above the service ledge.
    part("winch",-1766,532,-232,141,43,74,180)
    part("loop",-1766,511,-289,147,12,66,180)
    part("beam",-1766,536,-339,390,42,10)
    bar(-1766,534,-229,372,41,230)
    for side=-1,1,2 do
        for _,d in ipairs({106,148}) do
            local x=-1766+side*d
            part("tank",x,531,-254,36,36,130)
            part("lid",x,531,-180,36,36,18)
            part("foot",x,531,-327,36,36,16)
            part("pipe",x,531,-142,60,9,9,0,90)
        end
        part("lamp",-1766+side*82,543,-234,18,19,60,-90)
        part("pipe",-1568,320,-135,430,19,19,90)
        part("coupler",-1568,320+side*126,-135,22,27,27,90)
        part("girder",-1565,320+side*160,-248,293,22,24,0,90)
    end
    bar(-1566,320,-242,34,237,119)
    part("gearbox",-1566,320,-242,237,34,119,90)
    part("wiring",-1564,77,-212,69,19,157,90)
    part("box",-1564,80,-299,47,29,66,90)
    part("generator",-1591,-375,-282,174,93,196,90)
    bar(-1591,-375,-282,93,174,196)
    part("hose",-1566,-374,-138,245,35,83,90)
    -- A spar under the engine prevents jumps into the cylinders.
    bar(-1766,-355,-139,290,113,91)
    -- Protect the edge of the landing above the passage.
    part("rail",-1336,-49,-19,15,392,100,90)
    part("rail",-1147,-140,-19,15,178,100)
    bar(-1336,-50,-19,392,11,100)
    bar(-1147,-140,-19,11,181,100)
    -- The coaming surrounds a 258 x 306 cm well. Carry the skirt through
    -- the sloping keel. The stock ladder overlap sits on the inboard edge.
    for side=-1,1,2 do
        for axis=1,2 do
            local function rail(offset,z,width,len,h,color)
                if axis==1 then bar(shaft.x+side*(shaft.rx+offset),shaft.y,z,width,len,h,color)
                else bar(shaft.x,shaft.y+side*(shaft.ry+offset),z,len,width,h,color) end
            end
            local len=axis==1 and 2*shaft.ry+18 or 2*shaft.rx
            rail(8,-522,16,len,252)
            rail(4,-522,8,len,252,"enamel")
            rail(4,-396,14,len,5,"steel")
            rail(8,-393,5,len,.8,"yellow")
            rail(0,-406,3,len,14,"rubber")
            for _,z in ipairs({-406,-515,-647}) do
                rail(0,z,6,len,9,"steel")
                rail(-3,z,2,118,3,"guide")
            end
            rail(4,-651,6,120,2,"guide")
        end
        bar(-1766+side*26,176,-475,5,5,257,"yellow")
        bar(-1766+side*26,176,-355,6,6,22,"rubber")
        for sy=-1,1,2 do
            bar(-1766+side*125,320+sy*149,-522,9,9,258,"steel")
        end
    end
    for z=-398,-610,-29 do bar(-1766,177,z,53,6,5,"steel") end
    light(-1766,320,-451,282,445,.05,.76,1)
    light(-1766,320,-631,239,253,.11,.81,1)
end
return shaft

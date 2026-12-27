-- All positions and dimensions use centimeters relative to the center of the bay.
local G = {}
local palette = {dark={.026,.045,.055}, trim={.92,.42,.035}}

function G.at(x,y,z) return {X=470000+x, Y=86000+y, Z=z} end
function G.rot(yaw,pitch,roll) return {Yaw=yaw or 0, Pitch=pitch or 0, Roll=roll or 0} end

-- Recesses in the modular deck sit below the top of its bounding box.
-- Key upright skins into the slab at quay, gallery and roof level. Keep
-- the top edge fixed so lintels, window cuts and collision stay aligned.
local panels={wall=true,liner=true,steel=true}
local floors={100,785,3525}
function G.seatPanel(id,z,h,r)
    if panels[id] and h and (type(r)~="table" or (r.Pitch==0 and r.Roll==0)) then
        local foot=z-h/2
        for _,deck in ipairs(floors) do
            if math.abs(foot-deck)<=.5 then
                local overlap=foot-(deck-20)
                return z-overlap/2,h+overlap
            end
        end
    end
    return z,h
end

-- Place modules by the center of their bounds. Their original pivots vary
-- between corners, deck surfaces and hinge points. Lengths are local axes.
local kit = require("sy_kit")
local function modular(site,spawn)
    local batches, library = {}, {}
    local mathLib = StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local class = StaticFindObject("/Script/Engine.InstancedStaticMeshComponent")
    local identity = {Translation={X=0,Y=0,Z=0},Rotation={X=0,Y=0,Z=0,W=1},Scale3D={X=1,Y=1,Z=1}}
    local holder = spawn("StaticMeshActor",0,0,0)
    holder.StaticMeshComponent:SetMobility(2)
    holder:SetActorEnableCollision(false)
    local function load(id)
        if library[id] then return library[id] end
        local path = assert(kit[id],id)
        path = "/Game/"..path.."."..path:match("([^/]+)$")
        local m = StaticFindObject(path)
        if not m:IsValid() then m = LoadAsset(path) end
        assert(m and m:IsValid(),"Missing yard module "..id)
        local bounds = m:GetBoundingBox()
        local lo,hi = bounds.Min,bounds.Max
        local data = {mesh=m,x=hi.X-lo.X,y=hi.Y-lo.Y,z=hi.Z-lo.Z,
            cx=(hi.X+lo.X)/2,cy=(hi.Y+lo.Y)/2,cz=(hi.Z+lo.Z)/2}
        library[id] = data
        return data
    end

    local function placement(d,x,y,z,l,w,h,r,pivotOnly)
        r = type(r)=="table" and r or G.rot(r)
        local scale = {X=(l or d.x)/d.x,Y=(w or d.y)/d.y,Z=(h or d.z)/d.z}
        local offset = mathLib:GreaterGreater_VectorRotator(
            {X=d.cx*scale.X,Y=d.cy*scale.Y,Z=d.cz*scale.Z},r)
        if pivotOnly then return {X=x-offset.X,Y=y-offset.Y,Z=z-offset.Z} end
        local q = mathLib:Conv_RotatorToQuaternion(r)
        return {Translation={X=x-offset.X,Y=y-offset.Y,Z=z-offset.Z},
            Rotation={X=q.X,Y=q.Y,Z=q.Z,W=q.W},Scale3D=scale}
    end

    local function batch(id)
        local d = load(id)
        local b = batches[id]
        if not b then
            local c = holder:AddComponentByClass(class,false,identity,false)
            c:SetMobility(2)
            c:SetCollisionEnabled(0)
            assert(c:SetStaticMesh(d.mesh),id)
            -- The spare material slot on the gearbox defaults to a test grid.
            if id=="gearbox" then c:SetMaterial(2,c:GetMaterial(1)) end
            b = {component=c, instances={}}
            batches[id] = b
        end
        return b,d
    end

    -- Hold the loaded meshes on empty components so a collection during
    -- approach cannot drop them. No geometry or physics is active yet.
    local nextId = next(kit)
    function site.prepare()
        for i=1,2 do
            if not nextId then return end
            batch(nextId)
            nextId = next(kit,nextId)
        end
    end

    function site.mesh(id,x,y,z,l,w,h,r)
        local b,d = batch(id)
        z,h=G.seatPanel(id,z,h,r)
        b.instances[#b.instances+1] = placement(d,x,y,z,l,w,h,r)
        return b.component
    end

    -- One instanced mesh per model. Keep gameplay collision on the simple
    -- shapes below so art and service animation cannot snag a vessel.
    function site.model(id) return batches[id].component end
    -- Batch physical proxies independently from art. Matching the visible
    -- footprint matters on both sides of walls and below the waterline.
    local blocks = {}
    local cube = {x=100,y=100,z=100,cx=0,cy=0,cz=0}
    -- The glowing material is not cooked for instancing. Reuse a small pool
    -- of ordinary components on one movable parent, only moving them on arc.
    function site.trails(glow)
        local pool,mat={}
        local mesh=StaticFindObject("/Engine/BasicShapes/Cube.Cube")
        local kind=StaticFindObject("/Script/Engine.StaticMeshComponent")
        local active=false
        return function(list)
            if not list then
                for _,c in ipairs(pool) do if c:IsValid() then c:SetVisibility(false,false) end end
                active=false
                return
            end
            for i,tf in ipairs(list) do
                local c=pool[i]
                if not c then
                    c=holder:AddComponentByClass(kind,false,tf,false)
                    c:SetMobility(2)
                    c:SetCollisionEnabled(0)
                    c:SetCastShadow(false)
                    c:SetStaticMesh(mesh)
                    if not mat then
                        mat=c:CreateDynamicMaterialInstance(0,glow,FName("None"))
                        mat:SetVectorParameterValue(FName("Color"),{R=3.2,G=.22,B=.006,A=1})
                    end
                    c:SetMaterial(0,mat)
                    pool[i]=c
                else
                    c:K2_SetRelativeTransform(tf,false,{},true)
                    if not active then c:SetVisibility(true,false) end
                end
            end
            active=true
        end
    end

    function site.solid(x,y,z,l,w,h,r)
        assert(l>0 and w>0 and h>0,"Empty collision box")
        blocks[#blocks+1]=placement(cube,x,y,z,l,w,h,r)
    end
    function site.flush()
        if #blocks>0 then
            local actor=spawn("StaticMeshActor",0,0,0)
            actor.StaticMeshComponent:SetMobility(2)
            local c=actor:AddComponentByClass(class,false,identity,false)
            c:SetMobility(2)
            assert(c:SetStaticMesh(StaticFindObject("/Engine/BasicShapes/Cube.Cube")))
            c:SetCollisionProfileName(FName("BlockAll"),true)
            c:SetCollisionEnabled(3)
            c:SetCastShadow(false)
            actor:SetActorHiddenInGame(true)
            c:AddInstances(blocks,false,false,false)
            assert(c:GetInstanceCount()==#blocks,"Collision assembly")
            blocks={}
        end
        for id,b in pairs(batches) do
            local count = #b.instances
            if count>0 then
                local before = b.component:GetInstanceCount()
                b.component:AddInstances(b.instances,false,false,false)
                assert(b.component:GetInstanceCount()==before+count,id)
                b.instances = {}
            end
        end
    end

    -- Keep each rigid assembly on a single movable root. Its local
    -- detailing follows the joint without a Lua transform per fastener.
    function site.rig()
        local a=spawn("StaticMeshActor",0,0,0)
        a.StaticMeshComponent:SetMobility(2)
        a:SetActorEnableCollision(false)
        local r={actor=a}
        local colors={}
        function r.add(id,x,y,z,l,w,h,rot)
            local d=load(id)
            local tf=placement(d,x,y,z,l,w,h,rot)
            local c=a:AddComponentByClass(StaticFindObject("/Script/Engine.StaticMeshComponent"),false,tf,false)
            c:SetMobility(2)
            c:SetCollisionEnabled(0)
            assert(c:SetStaticMesh(d.mesh))
            if id=="gearbox" then c:SetMaterial(2,c:GetMaterial(1)) end
            return c
        end
        function r.mark(x,y,z,l,w,h,rot,color)
            local tf=placement(cube,x,y,z,l,w,h,rot)
            local c=a:AddComponentByClass(StaticFindObject("/Script/Engine.StaticMeshComponent"),false,tf,false)
            c:SetMobility(2)
            c:SetCollisionEnabled(0)
            c:SetCastShadow(false)
            assert(c:SetStaticMesh(StaticFindObject("/Engine/BasicShapes/Cube.Cube")))
            if not colors[color] then
                local mat=c:CreateDynamicMaterialInstance(0,
                    StaticFindObject("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"),FName("None"))
                mat:SetVectorParameterValue(FName("Color"),color)
                colors[color]=mat
            end
            c:SetMaterial(0,colors[color])
            return c
        end
        function r.move(x,y,z,rot)
            a:K2_SetActorLocationAndRotation(G.at(x,y,z),rot,false,{},true)
        end
        return r
    end

    function site.moving(id,l,w,h)
        local d = load(id)
        local a = spawn("StaticMeshActor",0,0,0)
        local m = a.StaticMeshComponent
        m:SetMobility(2)
        m:SetCollisionEnabled(0)
        a:SetActorEnableCollision(false)
        assert(m:SetStaticMesh(d.mesh),id)
        local function move(x,y,z,r,length)
            if length and math.abs(length-h)>.02 then
                h=length
                a:SetActorScale3D({X=l/d.x,Y=w/d.y,Z=h/d.z})
            end
            local p = placement(d,x,y,z,l,w,h,r,true)
            a:K2_SetActorLocationAndRotation(G.at(p.X,p.Y,p.Z),r,false,{},true)
        end
        a:SetActorScale3D({X=l/d.x,Y=w/d.y,Z=h/d.z})
        return a,move
    end
end

function G.new(world)
    local site = {world=world, actors={}, colors={}, beacons={}}
    local function spawn(kind,x,y,z,rotation)
        local class = StaticFindObject("/Script/Engine." .. kind)
        local a = world:SpawnActor(class,G.at(x,y,z),rotation or G.rot())
        assert(a:IsValid(), "Failed to place " .. kind)
        site.actors[#site.actors+1] = a
        return a
    end
    function site.remove()
        if site.stopAnimation then site.stopAnimation() end
        for _, a in ipairs(site.actors) do
            if a:IsValid() and not a:IsActorBeingDestroyed() then a:K2_DestroyActor() end
        end
        site.actors = {}
    end
    -- Same dynamic exclusion as Dock 37. Its cube is centred and 1 m
    -- across. Keep the native water-only query profile for swimming and
    -- rendering. Destruction unregisters it when the yard streams out.
    function site.dry(x,y,z,l,w,h)
        local path="/Game/Blueprints/BP_WaterBodyExclusionVolumeDynamicVoyage.BP_WaterBodyExclusionVolumeDynamicVoyage_C"
        local class=StaticFindObject(path)
        if not class:IsValid() then class=LoadAsset(path) end
        assert(class and class:IsValid(),"Water exclusion unavailable")
        local volume=world:SpawnActor(class,G.at(x,y,z),G.rot())
        assert(volume and volume:IsValid(),"Water exclusion placement failed")
        site.actors[#site.actors+1]=volume
        volume.bHideWater=true
        volume:SetActorScale3D({X=l/100,Y=w/100,Z=h/100})
    end
    local base = StaticFindObject("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial")
    function site.part(x,y,z,l,w,h,color,solid,rotation,shape)
        local a = spawn("StaticMeshActor",x,y,z,rotation)
        local m = a.StaticMeshComponent
        m:SetMobility(2)
        shape = shape or "Cube"
        assert(m:SetStaticMesh(StaticFindObject("/Engine/BasicShapes/"..shape.."."..shape)))
        a:SetActorScale3D({X=l/100,Y=w/100,Z=h/100})
        if solid then m:SetCollisionProfileName(FName("BlockAll"),true) end
        m:SetCollisionEnabled(solid and 3 or 0)
        a:SetActorEnableCollision(solid or false)
        if not site.colors[color] then
            local rgb = assert(palette[color])
            local mat = m:CreateDynamicMaterialInstance(0,base,FName("None"))
            mat:SetVectorParameterValue(FName("Color"),{R=rgb[1],G=rgb[2],B=rgb[3],A=1})
            site.colors[color] = mat
        end
        m:SetMaterial(0,site.colors[color])
        return a
    end
    function site.label(x,y,z,yaw,size,text)
        local a = spawn("TextRenderActor",x,y,z,G.rot(yaw))
        local t = a.TextRender
        t:SetMobility(2)
        t:SetHorizontalAlignment(1)
        t:SetWorldSize(size)
        t:SetTextRenderColor({R=255,G=245,B=209,A=255})
        t:K2_SetText(FText(text))
        return t
    end
    function site.light(x,y,z,radius,power,warm)
        local light = spawn("PointLight",x,y,z).LightComponent
        light:SetMobility(2)
        light:SetCastShadows(false)
        -- Local floods and panels fade out well before the navigation lights.
        light:SetMaxDrawDistance(radius<1000 and 11500 or 20000)
        light:SetAttenuationRadius(radius)
        light:SetLightColor(warm and {R=1,G=.46,B=.08,A=1} or {R=.72,G=.92,B=1,A=1},false)
        light:SetIntensity(power)
        if site.circuit and power>0 then site.circuit(light,x,y,z,power) end
        return light
    end
    -- Give rooftop fabrication its own world-static surface. A build
    -- trace must see a real floor even in the middle of the open span.
    function site.pad(x,y,z,l,w,h)
        local a=site.part(x,y,z,l,w,h,"dark",true)
        a:SetActorHiddenInGame(true)
        a.StaticMeshComponent:SetCastShadow(false)
        a.StaticMeshComponent:SetMobility(0)
    end
    modular(site,spawn)
    return site
end
return G

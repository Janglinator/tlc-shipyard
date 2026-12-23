-- All positions and dimensions use centimeters relative to the center of the bay.
local G = {}
local palette = {
    steel={.095,.15,.18}, dark={.026,.045,.055}, deck={.22,.28,.30},
    trim={.92,.42,.035}, ivory={.73,.79,.74}, orange={.82,.18,.024},
    glass={.02,.27,.35}, red={.65,.035,.017}, green={.08,.59,.31},
}

function G.at(x,y,z) return {X=470000+x, Y=86000+y, Z=z} end
function G.rot(yaw,pitch,roll) return {Yaw=yaw or 0, Pitch=pitch or 0, Roll=roll or 0} end

function G.new(world)
    local site = {world=world, actors={}, colors={}, signs={}}
    local function spawn(kind,x,y,z,rotation)
        local class = StaticFindObject("/Script/Engine." .. kind)
        local a = world:SpawnActor(class,G.at(x,y,z),rotation or G.rot())
        assert(a:IsValid(), "Failed to place " .. kind)
        site.actors[#site.actors+1] = a
        return a
    end
    function site.remove()
        for _, a in ipairs(site.actors) do
            if a:IsValid() and not a:IsActorBeingDestroyed() then a:K2_DestroyActor() end
        end
        site.actors = {}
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
        light:SetAttenuationRadius(radius)
        light:SetLightColor(warm and {R=1,G=.46,B=.08,A=1} or {R=.72,G=.92,B=1,A=1},false)
        light:SetIntensity(power)
        return light
    end
    return site
end
return G

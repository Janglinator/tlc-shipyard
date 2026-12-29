-- Disposable visual skin. Do not modify the original mesh, its materials,
-- collision, water mask or physics body. Cooked render buffers are GPU-only.
local glb=require("sy_moon_glb")
local clip=require("sy_moon_clip")
local shaft=require("sy_moon_shaft")
local surface={}
local function object(path)
    local obj=StaticFindObject(path)
    assert(obj and obj:IsValid(),"Unavailable "..path)
    return obj
end

-- The stock GLTF bridge needs a filename. Keep it in the active save sandbox,
-- with no textures or material baking. Unlink before parsing, even on failure.
local function stream(mesh,outer)
    local exporter=object("/Script/GLTFExporter.Default__GLTFExporter")
    local opt=StaticConstructObject(object("/Script/GLTFExporter.GLTFExportOptions"),outer)
    opt.BakeMaterialInputs=0
    opt.TextureImageFormat=0
    opt.bExportSourceModel=false
    opt.bExportVertexColors=false
    opt.bUseMeshQuantization=false
    opt.bExportProxyMaterials=false
    opt.bExportLightmaps=false
    opt.ExportUniformScale=1
    local paths=object("/Script/Engine.Default__BlueprintPathsLibrary")
    local file=paths:CreateTempFilename(paths:ProjectSavedDir():ToString(),"SyPool",".glb"):ToString()
    local ok,result=pcall(function()
        assert(exporter:ExportToGLTF(mesh,file,opt,{},{}),"Hull readback failed")
        local f <close> = assert(io.open(file,"rb"))
        assert(f:seek("end")<8*1024*1024,"Unexpected hull size")
        f:seek("set",0)
        return f:read("a")
    end)
    local removed=os.remove(file)
    assert(ok,result)
    assert(removed,"Hull stream cleanup failed")
    return glb.read(result)
end

-- All three originals are axis aligned. The liner has a different pivot.
local function create(shell,source,cut)
    local m=object("/Script/Engine.Default__KismetMathLibrary")
    local origin=m:InverseTransformLocation(shell:GetTransform(),source:K2_GetComponentLocation())
    local x,y,z=origin.X,origin.Y,origin.Z
    local ident={Translation={X=x,Y=y,Z=z},Rotation={X=0,Y=0,Z=0,W=1},Scale3D={X=1,Y=1,Z=1}}
    local v=shell:AddComponentByClass(object("/Script/ProceduralMeshComponent.ProceduralMeshComponent"),false,ident,false)
    assert(v and v:IsValid(),"No procedural surface")
    v:SetMobility(2)
    v:SetCollisionEnabled(0)
    v:SetGenerateOverlapEvents(false)
    local materials={}
    for j=0,source:GetNumMaterials()-1 do
        local mat=source:GetMaterial(j)
        materials[mat:GetFName():ToString()]=mat
    end
    local changed=false
    for i,s in ipairs(stream(source.StaticMesh,shell)) do
        local part=clip.cut(s,cut[1]-x,cut[2]-x,cut[3]-y,cut[4]-y,cut[5]-z,cut[6]-z)
        if part~=s then changed=true end
        if #part.indices>0 then
            local mat=assert(materials[part.material],"Unknown surface "..part.material)
            v:CreateMeshSection(i-1,part.vertices,part.indices,part.normals,part.uv,{},part.tangents,false)
            v:SetMaterial(i-1,mat)
            assert(v:IsMeshSectionVisible(i-1),"Missing surface section")
        end
    end
    assert(changed,"No intersection with hull")
    return v
end

function surface.prepare(b,shell)
    local found={}
    for _,ref in ipairs(b:K2_GetComponentsByClass(object("/Script/Engine.StaticMeshComponent"))) do
        local v=ref:get()
        local mesh=v.StaticMesh
        if mesh and mesh:IsValid() then
            local id=mesh:GetFName():ToString()
            if id=="SM_Deck" or id=="Hull_Hull_Geo" or id=="SM_EngineRoom" then
                assert(not found[id] and v:IsVisible(),"Unexpected ship skin")
                found[id]=v
            end
        end
    end
    assert(found.SM_Deck and found.Hull_Hull_Geo and found.SM_EngineRoom,"Incompatible ship")
    create(shell,found.Hull_Hull_Geo,{shaft.x-shaft.rx,shaft.x+shaft.rx,
        shaft.y-shaft.ry,shaft.y+shaft.ry,-710,-400})
    create(shell,found.SM_Deck,{-1534,-1140,-230,-50,-354,-71})
    create(shell,found.SM_EngineRoom,{-1565,-1140,-230,-50,-442,-92})
    return found
end
return surface

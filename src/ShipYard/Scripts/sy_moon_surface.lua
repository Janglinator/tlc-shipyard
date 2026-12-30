-- Disposable visual skin. Do not modify the original mesh, its materials,
-- collision, water mask or physics body. Cooked render buffers are GPU-only.
local glb=require("sy_moon_glb")
local clip=require("sy_moon_clip")
local keel=require("sy_moon_keel")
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

local function procedural(shell,ident)
    local v=shell:AddComponentByClass(object("/Script/ProceduralMeshComponent.ProceduralMeshComponent"),false,ident,false)
    assert(v and v:IsValid(),"No procedural surface")
    v:SetMobility(2)
    v:SetCollisionEnabled(0)
    v:SetGenerateOverlapEvents(false)
    return v
end

local function add(v,i,s,mat)
    v:CreateMeshSection(i,s.vertices,s.indices,s.normals,s.uv,{},s.tangents,false)
    v:SetMaterial(i,mat)
    assert(v:IsMeshSectionVisible(i),"Missing surface section")
end

local function lining(mesh,i,s,r,g,b,lit)
    local base=lit and "/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst"
        or "/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial"
    local mat=StaticFindObject(base)
    if not mat:IsValid() then mat=LoadAsset(base) end
    add(mesh,i,s,mat)
    local instance=mesh:CreateDynamicMaterialInstance(i,mat,FName("None"))
    instance:SetVectorParameterValue(FName("Color"),{R=r,G=g,B=b,A=1})
    return instance
end

-- Continue the adjacent green plate across the stair infill. The barge
-- material uses an atlas. Fold U back into the unmarked plating at the
-- port seam, away from the painted lines and trim at the old opening.
function surface.landing(bounds,z)
    local x0,x1,y0,y1=table.unpack(bounds,1,4)
    local deck={vertices={{X=x0,Y=y0,Z=z},{X=x0,Y=y1,Z=z},{X=x1,Y=y1,Z=z},{X=x1,Y=y0,Z=z}},
        indices={0,1,2,0,2,3},normals={},tangents={},
        uv={{X=2.424,Y=.445},{X=2.24,Y=.445},{X=2.24,Y=.853},{X=2.424,Y=.853}}}
    for i=1,4 do
        deck.normals[i]={X=0,Y=0,Z=1}
        deck.tangents[i]={TangentX={X=0,Y=-1,Z=0},bFlipTangentY=false}
    end
    return deck
end

-- All three originals are axis aligned. The liner has a different pivot.
local function create(shell,source,cut,opening,deck)
    local m=object("/Script/Engine.Default__KismetMathLibrary")
    local origin=m:InverseTransformLocation(shell:GetTransform(),source:K2_GetComponentLocation())
    local x,y,z=origin.X,origin.Y,origin.Z
    local ident={Translation={X=x,Y=y,Z=z},Rotation={X=0,Y=0,Z=0,W=1},Scale3D={X=1,Y=1,Z=1}}
    local v=procedural(shell,ident)
    local bounds={cut[1]-x,cut[2]-x,cut[3]-y,cut[4]-y,cut[5]-z,cut[6]-z,opening}
    local pieces={}
    local materials={}
    for j=0,source:GetNumMaterials()-1 do
        local mat=source:GetMaterial(j)
        materials[mat:GetFName():ToString()]=mat
    end
    local changed=false
    local sections=stream(source.StaticMesh,shell)
    for i,s in ipairs(sections) do
        local part,door=clip.cut(s,table.unpack(bounds))
        if deck then
            -- The old raised stair rim and the last tread nose sit above
            -- the deck cut. Stop short of the intact cabin sill at X -1166.
            part=clip.cut(part,bounds[1],-1167-x,bounds[3],bounds[4],bounds[6],-58-z)
        end
        if door then pieces[#pieces+1]=door end
        if part~=s then changed=true end
        if #part.indices>0 then
            local mat=assert(materials[part.material],"Unknown surface "..part.material)
            add(v,i-1,part,mat)
        end
    end
    assert(changed,"No intersection with hull")
    if deck and materials.Upr_Desk_Inst then
        add(v,#sections,surface.landing(bounds,shaft.landing-z),materials.Upr_Desk_Inst)
    end
    if not opening then return end
    local rails,sides=keel.build(pieces,bounds,shaft.level+10-z)
    local well=procedural(shell,ident)
    local steel=lining(well,0,rails.steel,.13,.17,.19)
    lining(well,1,rails.enamel,.04,.10,.12)
    lining(well,2,rails.guide,.04,2.9,3.2,true)
    local door=procedural(shell,ident)
    add(door,0,rails.inside,steel)
    for i,s in ipairs(pieces) do add(door,i,s,assert(materials[s.material])) end
    door:SetVisibility(false,false)
    return {skin=v,door=door,liner=well,x=x,y=y,z=z,
        blockers=keel.blockers(sides,x,y,z,-396)}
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
    local hatch=create(shell,found.Hull_Hull_Geo,{shaft.x-shaft.rx,shaft.x+shaft.rx,
        shaft.y-shaft.ry,shaft.y+shaft.ry,-710,-400},true)
    local port,stairs=shaft.entry-shaft.half,shaft.entry+shaft.half
    create(shell,found.SM_Deck,{-1550,-1095,port,stairs,-354,-68},false,true)
    create(shell,found.SM_EngineRoom,{-1565,-1080,port,stairs,-442,-68})
    return found,hatch
end

-- The panel unseats inboard and retracts forward, into the deeper part of
-- the hull. At the travel stop draw the original skin for a seamless seal.
function surface.setOpen(pool,fraction)
    local h=pool.keel
    local f=math.max(0,math.min(1,fraction))
    if h.f==f then return end
    local closed=f==0
    if h.f==nil or closed~=(h.f==0) then
        pool.originals.Hull_Hull_Geo:SetVisibility(closed,false)
        h.skin:SetVisibility(not closed,false)
        for _,v in ipairs(pool.wetParts) do v:SetVisibility(not closed,false) end
    end
    if f<1 then
        local slide=math.max(0,(f-.07)/.93)
        h.door:K2_SetRelativeLocation({X=h.x+slide*(shaft.rx*2+2),
            Y=h.y,Z=h.z+math.min(1,f/.07)*3},false,{},false)
    end
    local moving=f>0 and f<1
    if h.moving~=moving then
        h.door:SetVisibility(moving,false)
        h.moving=moving
    end
    h.f=f
end
return surface

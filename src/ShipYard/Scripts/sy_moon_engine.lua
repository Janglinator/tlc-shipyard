-- A recessed view of the drive above the pool. Only mesh and light
-- components live on the disposable shell. No engine actor or service ports.
local kit=require("sy_kit")
local E={}
local petrol="ModulesAnimations/PetrolEngine/Meshes/"
local parts={
    block=petrol.."SM_VERTEX_PAINTED_Petrol_Engine",
    drive=petrol.."SM_Petrol_Engine_Output",
    head="AssetSets/LargeBoat/Meshes/NewDIESEL_Engine_LV1",
    elbow="AssetSets/CoreModularPieces/Decorations/Meshes/Interior/SM_Deco_Int_Pipe_Large1_Left1",
}

-- Fit the native mesh to its bounds before rotating around its centre.
function E.parts(shell,x,y,z)
    local mathLib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local cls=StaticFindObject("/Script/Engine.StaticMeshComponent")
    local meshes={}
    local finish=require("sy_moon_finish").new()
    local function part(id,dx,dy,dz,l,w,h,yaw,pitch,roll)
        local mesh=meshes[id]
        if not mesh then
            local path=parts[id] or kit[id]
            path="/Game/"..path.."."..path:match("[^/]+$")
            mesh=StaticFindObject(path)
            if not mesh:IsValid() then mesh=LoadAsset(path) end
            assert(mesh and mesh:IsValid(),"Missing moonpool mesh "..id)
            meshes[id]=mesh
        end
        local box=mesh:GetBoundingBox()
        local a,b=box.Min,box.Max
        local scale={X=l/(b.X-a.X),Y=w/(b.Y-a.Y),Z=h/(b.Z-a.Z)}
        local r={Yaw=yaw or 0,Pitch=pitch or 0,Roll=roll or 0}
        local shift=mathLib:GreaterGreater_VectorRotator({
            X=(a.X+b.X)*scale.X/2,Y=(a.Y+b.Y)*scale.Y/2,Z=(a.Z+b.Z)*scale.Z/2},r)
        local q=mathLib:Conv_RotatorToQuaternion(r)
        local v=shell:AddComponentByClass(cls,false,{
            Translation={X=x+dx-shift.X,Y=y+dy-shift.Y,Z=z+dz-shift.Z},
            Rotation={X=q.X,Y=q.Y,Z=q.Z,W=q.W},Scale3D=scale},false)
        v:SetMobility(2)
        v:SetCollisionEnabled(0)
        v:SetGenerateOverlapEvents(false)
        assert(v:SetStaticMesh(mesh),id)
        finish(v,id)
        return v
    end

    return part
end

-- Origin at the ceiling. The underside extends 93 cm into the room.
function E.build(shell,x,y,z)
    local part=E.parts(shell,x,y,z)
    -- Turn the stock five-cylinder assembly toward the viewer. Retain
    -- the spacing measured on the barge and the aft-facing output flange.
    part("block",0,0,-37,300,120,80,180,0,180)
    for _,dx in ipairs({-83.7,-40.5,1.6,43.7,85.9}) do
        part("head",dx,12.7,-65,36.6,36,52,180,0,180)
    end
    part("drive",-148,0,-34,67,16,67,90)
    part("coupler",-158,0,-34,19,41,41)

    -- A pair of heavy slings returns the weight of the block to the two
    -- athwartship girders. The manifolds rise through the ceiling at both ends.
    for _,s in ipairs({-1,1}) do
        part("girder",s*117,0,-7,224,26,21,90)
        part("beam",s*117,0,-88,135,16,10,90)
        part("beam",0,s*101,-5,316,22,15)
        part("pipe",0,s*76,-29,218,24,24)
        for _,u in ipairs({-1,1}) do
            part("beam",u*117,s*57,-44,90,16,11,0,90)
            part("coupler",u*84,s*76,-29,8,30,30)
            part("elbow",u*124,s*76,-25.5,31,31,24,u>0 and 0 or 180,0,90)
            part("coupler",u*127.5,s*76,-5,16,30,30,0,90)
        end
        part("strip",0,s*101,-16,92,20,8)
        local lamp=shell:AddComponentByClass(StaticFindObject("/Script/Engine.PointLightComponent"),false,{
            Translation={X=x,Y=y+s*100,Z=z-63},Rotation={X=0,Y=0,Z=0,W=1},
            Scale3D={X=1,Y=1,Z=1}},false)
        lamp:SetMobility(2)
        lamp:SetCastShadows(false)
        lamp:SetAttenuationRadius(182)
        lamp:SetMaxDrawDistance(1700)
        lamp:SetLightColor({R=1,G=.59,B=.29,A=1},false)
        lamp:SetIntensity(95)
    end
end
return E

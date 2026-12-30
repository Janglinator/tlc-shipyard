local kit=require("sy_kit")

-- Fit the native mesh to its bounds before rotating around its centre.
return function(shell)
    local mathLib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local cls=StaticFindObject("/Script/Engine.StaticMeshComponent")
    local meshes={}
    local finish=require("sy_moon_finish").new()
    local function part(id,dx,dy,dz,l,w,h,yaw,pitch,roll)
        local mesh=meshes[id]
        if not mesh then
            local path=assert(kit[id],id)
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
            Translation={X=dx-shift.X,Y=dy-shift.Y,Z=dz-shift.Z},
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

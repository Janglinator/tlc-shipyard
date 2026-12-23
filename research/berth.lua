-- Temporary colliders on a disposable copy. Remove before saving.
local M={}
function M.create(world, northSouth, y)
 local cube=StaticFindObject("/Engine/BasicShapes/Cube.Cube")
 local class=StaticFindObject("/Script/Engine.StaticMeshActor")
 assert(cube:IsValid() and class:IsValid())
 local walls={}
 for _,side in ipairs({-1,1}) do
  local wall=world:SpawnActor(class,{X=470000+(northSouth and side*1400 or 0),Y=(y or 86000)+(northSouth and 0 or side*1400),Z=-100},{Yaw=0,Pitch=0,Roll=0})
  assert(wall:IsValid())
  table.insert(walls,wall)
  local m=wall.StaticMeshComponent
  m:SetMobility(2)
  assert(m:SetStaticMesh(cube))
  wall:SetActorScale3D({X=northSouth and 4 or 50,Y=northSouth and 50 or 4,Z=4})
  m:SetCollisionProfileName(FName("BlockAll"),true)
  m:SetCollisionEnabled(3)
  wall:SetActorEnableCollision(true)
 end
 return walls
end
function M.remove(walls)
 for _,w in ipairs(walls)do if w:IsValid() then w:K2_DestroyActor() end end
end
return M

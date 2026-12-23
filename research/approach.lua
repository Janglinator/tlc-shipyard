-- Disposable lab only. No changes to spawners, existing debris or NPCs.
local berth = require("berth")
local M = {}
local x, y = 470000, 86000

function M.addPiles(world, actors)
    local class = StaticFindObject("/Script/Engine.StaticMeshActor")
    local cube = StaticFindObject("/Engine/BasicShapes/Cube.Cube")
    assert(class:IsValid() and cube:IsValid())
    for _, direction in ipairs({-1, 1}) do
        for _, side in ipairs({-1, 1}) do
            for distance = 4800, 14800, 2500 do
                local pos = {X=x+direction*distance, Y=y+side*1450, Z=-500}
                local pile = world:SpawnActor(class, pos, {Yaw=0, Pitch=0, Roll=0})
                assert(pile:IsValid())
                table.insert(actors, pile)
                local mesh = pile.StaticMeshComponent
                mesh:SetMobility(2)
                assert(mesh:SetStaticMesh(cube))
                pile:SetActorScale3D({X=1, Y=1, Z=12})
                mesh:SetCollisionProfileName(FName("BlockAll"), true)
                mesh:SetCollisionEnabled(3)
                pile:SetActorEnableCollision(true)
            end
        end
    end
end

local function sample(source, n)
    local bay, lane, valid = 0, 0, 0
    for i = 1, n do
        local t = {}
        if source:GenerateLocation(t) then
            valid = valid + 1
            local dx = math.abs(t.Translation.X - x)
            if math.abs(t.Translation.Y - y) < 1200 then
                if dx <= 15500 then lane = lane + 1 end
                if dx <= 2500 then bay = bay + 1 end
            end
        end
    end
    return {valid=valid, lane=lane, bay=bay}
end

function M.compare(n)
    assert(n > 0 and n <= 2500 and n % 1 == 0)
    local s = FindFirstOf("BP_OceanTrashSpawner_C")
    local p = s:K2_GetActorLocation()
    assert((p.X-x)^2 + (p.Y-y)^2 < 5000^2, "wait for the spawner near the yard")
    local result = {open=sample(s, n)}
    assert(result.open.lane > 0, "no lane candidates in control, retry later")
    local actors = berth.create(s:GetWorld(), false, y)
    local ok, err = pcall(function()
        result.quays = sample(s, n)
        M.addPiles(s:GetWorld(), actors)
        result.guides = sample(s, n)
    end)
    berth.remove(actors)
    assert(ok, err)
    result.removed = sample(s, n)
    assert(result.removed.lane > 0 and result.guides.valid > 0, "inconclusive controls")
    return result
end

return M

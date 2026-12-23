-- Steam 27464364, UE4SS game thread, disposable profile only.
local M = {}
local diesel = 16
local key = FName("ShipYard.Diesel.M0")

function M.resolve()
    local boats = FindAllOf("BP_Boat_Barge_C") or {}
    assert(#boats == 1, "wait for a unique main hull")
    local internal, external = nil, {}
    for _, actor in ipairs(FindAllOf("BP_Module_Diesel_Container_C") or {}) do
        local m = actor.ModuleComponent
        if actor:GetAttachParentActor() == boats[1] then
            assert(m:GetPrimaryResourceType() == diesel)
            if actor:GetOuter():GetFullName():find("TestBoat_LevelInstance", 1, true) then
                assert(not internal, "ambiguous internal tank")
                internal = m
            else
                table.insert(external, m)
            end
        end
    end
    assert(internal and math.abs(internal:GetMaxResourceAmount(diesel)
        - boats[1]:GetModuleMaxResources(diesel)) < 0.001, "unconfirmed tank")
    return internal, external
end

function M.inventory()
    local player = FindFirstOf("PlayerController"):K2_GetPawn()
    local bag = player.WeightInventory
    local counts = {}
    -- GetTotalNumSlots() is INT_MAX on this inventory.
    local last = bag:GetLastOccupiedSlot()
    assert(last < 10000, "unexpected inventory range")
    for index = 0, last do
        local slot = {}
        if bag:GetSlot(index, slot) then
            local name = slot.AssetName:ToString()
            counts[name] = (counts[name] or 0) + slot.Data.ItemCount
        end
    end
    local skill = StaticFindObject("/Game/Data/Assets/Skill/Modules/DA_Skill_Engineering_SUDiesel_Small.DA_Skill_Engineering_SUDiesel_Small")
    assert(skill:IsValid(), "skill unavailable")
    return FindFirstOf("VoyagePlayerState"):HasSkill(skill), counts
end

-- Caller pauses both flow directions and confirms the engine is off.
function M.setMark(enabled)
    local m = M.resolve()
    local before = m:GetResourceAmount(diesel)
    local capacity = m:GetMaxResourceAmount(diesel)
    if capacity ~= 2000 and capacity ~= 2500 then return false, "unexpected capacity" end
    local target = enabled and 2500 or 2000
    if before > target then return false, before - target end
    if enabled then m:SetExtraCapacity(key, diesel, 500)
    else m:RemoveExtraCapacity(key) end
    assert(m:GetMaxResourceAmount(diesel) == target and m:GetResourceAmount(diesel) == before)
    return true
end

return M

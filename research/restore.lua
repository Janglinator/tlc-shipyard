-- Opt-in M0 lab module. Load before entering a world. Never infer a refit
-- from tank contents, another slot, or the last boat seen by the mod.
local diesel = require("diesel")
local M = {}
local function markKey(boat)
    local id = boat.VoyagePersistentActor.PersistentUniqueId
    assert(math.type(id) == "integer" and id ~= 0, "missing vessel identity")
    return FName(("ShipYard.M0.Diesel.v1.%016x"):format(id))
end

-- Fixture authoring only. Caller must already have applied the test mark.
function M.record()
    local tank = diesel.resolve()
    assert(tank:GetMaxResourceAmount(16) == 2500)
    local key = markKey(tank:GetOwner():GetAttachParentActor())
    local quests = FindFirstOf("VoyageQuestSubsystem")
    assert(quests:GetQuestVariable(key, 0) == 0, "fixture already marked")
    quests:SetQuestVariable(key, 1)
    assert(quests:GetQuestVariable(key, 0) == 1)
end

local function restore(actor)
    -- The locator and barge module registry are incomplete at this point.
    if not actor:GetOuter():GetFullName():find("TestBoat_LevelInstance", 1, true) then return end
    local owner = actor:GetAttachParentActor()
    if not owner:IsValid() or owner:GetClass():GetFName():ToString() ~= "BP_Boat_Barge_C" then return end
    local quests = FindFirstOf("VoyageQuestSubsystem")
    local mark = quests:GetQuestVariable(markKey(owner), 0)
    if mark == 0 then return end
    assert(mark == 1, "unsupported mark")
    local tank = actor.ModuleComponent
    assert(tank:IsValid() and tank:GetPrimaryResourceType() == 16, "wrong module")
    local before = tank:GetResourceAmount(16)
    local max = tank:GetMaxResourceAmount(16)
    assert(max == 2000 or max == 2500, "unexpected capacity")
    if max == 2000 then
        tank:SetExtraCapacity(FName("ShipYard.Diesel.M0"), 16, 500)
    end
    assert(tank:GetMaxResourceAmount(16) == 2500 and tank:GetResourceAmount(16) == before)
    print("[ShipYard diesel] restored Mk I before BeginPlay\n")
end

RegisterBeginPlayPreHook(function(param)
    local actor = param:get()
    if actor:GetClass():GetFName():ToString() == "BP_Module_Diesel_Container_C" then
        local ok, err = pcall(restore, actor)
        if not ok then print("[ShipYard diesel] restoration failed: " .. tostring(err) .. "\n") end
    end
end)

-- Run after streaming to verify the registered main boat and catch a missed hook.
function M.verify()
    local tank, deck = diesel.resolve()
    local key = markKey(tank:GetOwner():GetAttachParentActor())
    local mark = FindFirstOf("VoyageQuestSubsystem"):GetQuestVariable(key, 0)
    assert(mark == 0 or mark == 1, "unsupported mark")
    local max = tank:GetMaxResourceAmount(16)
    assert(max == 2000 + mark * 500, "capacity mismatch")
    local amount = tank:GetResourceAmount(16)
    local total = amount
    for _, ext in ipairs(deck) do total = total + ext:GetResourceAmount(16) end
    return mark, amount, max, #deck, total
end

return M

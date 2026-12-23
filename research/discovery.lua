-- M0 only. Call once the world, local player and save state are ready.
local M = {}
local stateKey = FName("ShipYard.M0.Intro")
local intro = "DA_Quest_ShipYard_M0"
local signals = "DA_Quest_New_Main_Signals_From_Silence"
local candidates = {
    "DA_Quest_CU5_5_WayofFluids", "DA_Quest_CU8_Player_Portal",
    "DA_Quest_CU4_Gyro_Lost_Blueprints", "DA_Quest_CU5_Dumpster",
}
local pin = {
    Name = "ShipYard", Group = "ShipYard", Address = "ShipYard",
    HashKey = "8_SHIPYARD_SHIPYARD_M0", DisplayName = FText("ShipYard"),
    InitialFlags = 1, bUseConfigAsset = false,
    Config = {
        Type = 8, bIsVirtual = true, VirtualLocation = { X = 470000, Y = 86000, Z = 100 },
        VisibilityRange = { X = 0, Y = 2000000 }, ArrivalDistance = 5000,
        ShowInMap = 0, ShowNameInMap = 0, ShowIconInMap = 0,
    },
}

local function activated(loc, q, pc, asset)
    if q:IsQuestsCompletedIdGameProgress(pc, asset) then return true end
    local data = {}
    if q:GetPlayerQuestData(pc, data) then
        for id, record in pairs(data.QuestState) do
            if id:get().PrimaryAssetName:ToString() == signals then
                local done = false
                record:get().TaskProgress:ForEach(function(index, amount)
                    if index:get() == 4 and amount:get() > 0 then done = true end
                end)
                if done then return true end
            end
        end
    end
    for key in pairs(loc:GetLocatorProgress()) do
        local id = key:get():ToString()
        if id:find("5_NAVIGATIONBEACON49_", 1, true) == 1 then
            local p = loc:GetLocatorWorldLocation(id)
            for _, tower in ipairs(FindAllOf("BP_Uplink_Tower_V2_C") or {}) do
                local t = tower:K2_GetActorLocation()
                if (t.X-p.X)^2 + (t.Y-p.Y)^2 < 3000^2 and tower.UplinkActivated then
                    return true
                end
            end
        end
    end
    return false
end

local function create(q, class)
    local obj = StaticConstructObject(class, q, FName(intro))
    obj.Name = FText("Back in Service")
    obj.Description = FText("Find ShipYard and restore the service bay.")
    obj.Type.Name = FName("Quest")
    obj.PrimaryAssetNameOverride = FName(intro)
    obj.QuestType = 2
    obj.bAutoAccept = true
    obj.bAutoCompleteWhenDone = false
    obj.bCanAbandon = true
    obj.bCanShowInHud = true
    obj.bShowTasks = false
    obj.bSetTrackingOnStart = false
    obj.RewardExp = 0
    obj.RewardEnhancerPoints = 0
    return obj
end

-- Count native entries independently of sync. Reading a fixture must not enroll it.
function M.inspect()
    local q = FindFirstOf("VoyageQuestSubsystem")
    local pc = FindFirstOf("PlayerController")
    local loc = FindFirstOf("VoyageLocatorSubsystem")
    local active, quests, markers = {}, 0, 0
    q:GetQuestsByStatus(pc, 4, active)
    for _, entry in pairs(active) do
        if entry:get():GetFName():ToString() == intro then quests = quests + 1 end
    end
    for key in pairs(loc:GetRegisteredVirtualLocators()) do
        if key:get():ToString() == pin.HashKey then markers = markers + 1 end
    end
    return q:GetQuestVariable(stateKey, 0), quests, markers
end

function M.sync()
    local q = FindFirstOf("VoyageQuestSubsystem")
    local pc = FindFirstOf("PlayerController")
    local loc = FindFirstOf("VoyageLocatorSubsystem")
    local assets = {}
    for _, quest in ipairs(FindAllOf("VoyageQuest") or {}) do
        local name = quest:GetFName():ToString()
        if name ~= intro or quest:GetOuter():GetFullName() == q:GetFullName() then
            assets[name] = quest
        end
    end
    local credit = 0
    for _, id in ipairs(candidates) do
        if assets[id] and q:IsQuestsCompletedIdGameProgress(pc, assets[id]) then credit = credit + 1 end
    end
    local stage = q:GetQuestVariable(stateKey, 0)
    if stage == 2 then
        if loc:IsVirtualLocatorRegistered(pin) then loc:UnregisterVirtualLocator(pin) end
        return "complete", credit
    end
    if stage == 0 and not activated(loc, q, pc, assert(assets[signals])) then
        return "waiting", credit
    end
    assert(stage == 0 or stage == 1, "unsupported quest state")
    local obj = assets[intro] or create(q, assets[signals]:GetClass())
    if q:GetQuestStatus(pc, obj) ~= 4 then
        assert(q:StartQuest(pc, obj, {Status = 4}), "quest unavailable")
    end
    if not loc:IsVirtualLocatorRegistered(pin) then
        assert(loc:RegisterVirtualLocator(pin, false), "pin unavailable")
    end
    if stage == 0 then q:SetQuestVariable(stateKey, 1) end
    return "active", credit, obj
end

function M.finish(obj)
    local q = FindFirstOf("VoyageQuestSubsystem")
    local pc = FindFirstOf("PlayerController")
    if not obj or not obj:IsValid() or obj:GetFName():ToString() ~= intro then return false end
    if obj:GetOuter():GetFullName() ~= q:GetFullName() then return false end
    if q:GetQuestVariable(stateKey, 0) ~= 1 or not q:CompleteQuest(pc, obj, false) then return false end
    q:SetQuestVariable(stateKey, 2)
    M.sync()
    return true
end

return M

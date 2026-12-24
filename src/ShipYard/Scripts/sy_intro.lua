local S = require("sy_state")
local M = {}
local intro = "DA_Quest_ShipYard_M1"
local introId = { PrimaryAssetType = {Name = FName("Quest")}, PrimaryAssetName = FName(intro) }
local signals = "DA_Quest_New_Main_Signals_From_Silence"
local pin = {
    Name = "ShipYard", Group = "ShipYard", Address = "ShipYard",
    HashKey = "8_SHIPYARD_SHIPYARD_M1", DisplayName = FText("ShipYard"),
    InitialFlags = 1, bUseConfigAsset = false,
    Config = {
        Type = 8, bIsVirtual = true, VirtualLocation = { X = 470000, Y = 86000, Z = 100 },
        VisibilityRange = { X = 0, Y = 2000000 }, ArrivalDistance = 5000,
        -- Visibility fields are bit masks. Always is bit zero (1), not mask zero.
        ShowInMap = 1, ShowNameInMap = 1, ShowIconInMap = 1,
        ShowDistanceInMap = 1, ShowGroupInMap = 2, ShowInHud = 2,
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
    obj.Description = FText("Sail to ShipYard (47, 8.6). Repair Rivet, Ship Engineering and the power switch with the wrench. Supply 1 kWh, throw the switch and run the ship diagnostic.")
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
    return S.read("Intro"), quests, markers
end

function M.sync()
    local q = FindFirstOf("VoyageQuestSubsystem")
    local pc = FindFirstOf("PlayerController")
    local loc = FindFirstOf("VoyageLocatorSubsystem")
    assert(S.check())
    local function story()
        local id = {PrimaryAssetType={Name=FName("Quest")}, PrimaryAssetName=FName(signals)}
        local asset = q:GetQuestByPrimaryAssetId(id)
        assert(asset:IsValid(), "Waiting for story data")
        return asset
    end
    local stage = S.read("Intro")
    if stage == 2 or stage == 3 then
        if loc:IsVirtualLocatorRegistered(pin) then loc:UnregisterVirtualLocator(pin) end
        return stage == 2 and "complete" or "dismissed"
    end
    if stage == 0 and not activated(loc, q, pc, story()) then
        return "waiting"
    end
    assert(stage == 0 or stage == 1, "unsupported quest state")
    -- An outer alone doesn't keep a transient object alive. Let this world's quest
    -- subsystem own the reference. Never replace a different registered asset.
    local obj = q:GetQuestByPrimaryAssetId(introId)
    if not obj:IsValid() then
        obj = create(q, story():GetClass())
        q.Quests:Add(introId, obj)
    end
    assert(obj:GetOuter():GetFullName() == q:GetFullName() and obj:GetFName():ToString() == intro,
        "quest identifier conflict")
    -- A restored status of 4 can precede enrollment in the runtime active list.
    -- Reattach only the zero-reward intro when the list is missing it.
    local _, active = M.inspect()
    if active == 0 then
        assert(q:StartQuest(pc, obj, {Status = 4}), "quest unavailable")
    end
    local _, count = M.inspect()
    assert(q:GetQuestStatus(pc, obj) == 4 and count == 1, "quest did not start uniquely")
    if not loc:IsVirtualLocatorRegistered(pin) then
        assert(loc:RegisterVirtualLocator(pin, false), "pin unavailable")
    end
    if stage == 0 then S.set("Intro", 1) end
    return "active", obj
end

-- UE4SS 4.0 passes the native result immediately after context in a post-hook.
-- Ignore failed requests and every other quest. Never consume the game's result.
function M.observeAbandonment()
    RegisterHook("/Script/Voyage.VoyageQuestSubsystem:AbandonQuest", function() end,
        function(context, result, controller, quest)
            if not result:get() or not S.check() then return end
            local q, pc, obj = context:get(), controller:get(), quest:get()
            if not obj:IsValid() or obj:GetFName():ToString() ~= intro
                or obj:GetOuter():GetFullName() ~= q:GetFullName()
                or S.read("Intro") ~= 1 or q:GetQuestStatus(pc, obj) == 4 then
                return
            end
            S.set("Intro", 3)
            local loc = FindFirstOf("VoyageLocatorSubsystem")
            if loc:IsValid() and loc:IsVirtualLocatorRegistered(pin) then
                loc:UnregisterVirtualLocator(pin)
            end
        end)
end

-- Called only by explicit reacceptance at Yard Operations.
function M.resume()
    local q = FindFirstOf("VoyageQuestSubsystem")
    if S.read("Intro") ~= 3 then return false end
    S.set("Intro", 1)
    return M.sync()
end

function M.diagnose()
    if S.read("Level") == 0 or S.read("Intro") ~= 1 then return false end
    local _, obj = M.sync()
    local q = FindFirstOf("VoyageQuestSubsystem")
    local pc = FindFirstOf("PlayerController")
    if not obj or not obj:IsValid() or obj:GetFName():ToString() ~= intro then return false end
    if obj:GetOuter():GetFullName() ~= q:GetFullName() then return false end
    if S.read("Intro") ~= 1 or not q:CompleteQuest(pc, obj, false) then return false end
    S.set("Intro", 2)
    M.sync()
    return true
end

return M

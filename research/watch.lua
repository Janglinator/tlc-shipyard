-- Opt in on a disposable profile only. Run once from a UE4SS lab mod.
local discovery = require("discovery")
discovery.observeAbandonment()
local syncedWorld, queued, failed
LoopAsync(500, function()
    if failed then return true end
    if queued then return false end
    queued = true
    ExecuteInGameThread(function()
        local ok, err = pcall(function()
            local instance = FindFirstOf("VoyageGameInstance")
            if not instance:IsValid() or instance:GetCurrentState():ToString() ~= "Playing" then
                syncedWorld = nil
                return
            end
            local q = FindFirstOf("VoyageQuestSubsystem")
            local player = FindFirstOf("PlayerController")
            local loc = FindFirstOf("VoyageLocatorSubsystem")
            if not q:IsValid() or not player:IsValid() or not loc:IsValid() then return end
            if loc.bLoadingInProgress or not player:K2_GetPawn():IsValid() then return end
            if syncedWorld == q:GetFullName() then return end
            local phase, count = discovery.sync()
            if phase ~= "waiting" then
                syncedWorld = q:GetFullName()
                print(("[ShipYard research] %s, %d challenge credits\n"):format(phase, count))
            end
        end)
        queued = false
        if not ok then
            failed = true
            print("[ShipYard research] stopped: " .. tostring(err) .. "\n")
        end
    end)
    return false
end)

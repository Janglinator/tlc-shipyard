local S = require("sy_state")
local yard = require("sy_yard")
local intro = require("sy_intro")
intro.observeAbandonment()

local synced, pending, lastError
local function tick()
    local game = FindFirstOf("VoyageGameInstance")
    if not game:IsValid() or game:GetCurrentState():ToString() ~= "Playing" then
        synced = nil
        return
    end
    local loc = FindFirstOf("VoyageLocatorSubsystem")
    local pc = FindFirstOf("PlayerController")
    if not loc:IsValid() or loc.bLoadingInProgress or not pc:IsValid() or not pc:K2_GetPawn():IsValid() then return end
    local world = loc:GetFullName()
    assert(S.check())
    yard.update(world,pc:K2_GetPawn())
    if synced ~= world and intro.sync() ~= "waiting" then synced = world end
end

LoopAsync(500, function()
    if pending then return false end
    pending = true
    ExecuteInGameThread(function()
        local ok, err = pcall(tick)
        pending = false
        if not ok and err ~= lastError then print("[ShipYard] " .. tostring(err) .. "\n") end
        lastError = err
    end)
    return false
end)
print("[ShipYard] 0.1.0-m1 ready\n")

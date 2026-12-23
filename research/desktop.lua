-- Optional UE4SS lab mod, Steam 27464364. Require once before loading a world.
local engineering = require("engineering")
local diesel = require("diesel")
local M = {}
local heading = "SHIPYARD / ENGINEERING"
local terminalClass = "BP_Module_Terminal_C"
local messageClass = "/Game/Data/Terminal/Apps/BP_Terminal_Message_App.BP_Terminal_Message_App_C"
local actionClass = "/Game/Data/Terminal/Actions/Default/BP_Cmd_App_Launch.BP_Cmd_App_Launch_C"

local function install(t)
    local hull = t:GetAttachParentActor()
    if not hull:IsValid() or hull:GetClass():GetFName():ToString() ~= "BP_Boat_Barge_C"
        or not t:GetOuter():GetFullName():find("TestBoat_LevelInstance", 1, true)
        or #t.TerminalDynamicCommands ~= 0 then return false end

    -- Never edit the shared startup app or replace another extension's commands.
    local launch = StaticFindObject(actionClass)
    local message = StaticFindObject(messageClass)
    if not launch:IsValid() or not message:IsValid() then return false end
    local action = StaticConstructObject(launch, t)
    local app = StaticConstructObject(message, action)
    app.TextLines = {FText(heading), FText("Vessel diagnostics")}
    app.CloseAfterFinished = false
    app["Tick Interval"] = 0.15
    action.AppObject = app
    t.TerminalDynamicCommands = {{
        CommandName = FName("Engineering"), CommandLabel = FText("Engineering"),
        Description = FText("ShipYard vessel status"), Priority = 0, Action = action,
    }}
    return true
end

-- PECO clones the app when it opens. Check that the top dialog belongs to our
-- clone before touching its text. Other apps use this same message class.
function M.refresh()
    local pc = FindFirstOf("PlayerController")
    if not pc:IsValid() or not pc:HasCameraWidgetFocus() then return false end
    local _, w, hull = engineering.host()
    if not w or not w.HasFocus or not w:TerminalHasPower() or not w:HasDialog()
        or w:GetNumAppLayer() ~= 1 then return false end
    local layer = w:GetAppLayer(0)
    if not layer:IsValid() then return false end
    local app = layer:GetAppObject()
    local dialog = w:GetTopDialog()
    if not app:IsValid() or app:GetClass():GetFName():ToString() ~= "BP_Terminal_Message_App_C"
        or #app.TextLines ~= 2 or app.TextLines[1]:ToString() ~= heading
        or not dialog:IsValid() or dialog:GetClass():GetFName():ToString() ~= "WBP_PecoMessageDialog_C"
        or app.CurrentLine < 2 then return false end
    local tank, deck = diesel.resolve()
    local total, capacity = 0, 0
    for _, m in ipairs(deck) do
        total = total + m:GetResourceAmount(16)
        capacity = capacity + m:GetMaxResourceAmount(16)
    end
    local amount, max = tank:GetResourceAmount(16), tank:GetMaxResourceAmount(16)
    if max <= 0 then return false end
    local text = ("INTERNAL DIESEL\nStored     %.1f / %.0f L\nFree       %.1f L\nNet flow   %+.2f L/s")
        :format(amount, max, max - amount, tank:GetResourceDeltaPerSecond(16))
    text = text .. ("\n\nON DECK\nTanks      %d\nDiesel     %.1f / %.0f L\nAnchor     %s")
        :format(#deck, total, capacity, hull.AnchorsDropped and "Down" or "Up")
    dialog.Window:SetTitle(FText("Engineering"))
    dialog.Window:SetStatus(FText(("Diesel %.0f%%"):format(100 * amount / max)))
    dialog.ProgressBar:SetPercent(math.min(1, amount / max))
    dialog.LinesTB:SetText(FText(text))
    return true
end

RegisterBeginPlayPreHook(function(actor)
    local t = actor:get()
    if t:GetClass():GetFName():ToString() == terminalClass then
        local ok, result = pcall(install, t)
        print("[ShipYard PECO] " .. (ok and "installed " or "skipped ") .. tostring(result) .. "\n")
    end
end)

local pending
LoopAsync(500, function()
    if pending then return false end
    pending = true
    ExecuteInGameThread(function()
        -- Ignore unloaded worlds and transiently incomplete module registration.
        pcall(function()
            local loc = FindFirstOf("VoyageLocatorSubsystem")
            if loc:IsValid() and not loc.bLoadingInProgress then M.refresh() end
        end)
        pending = false
    end)
    return false
end)
return M

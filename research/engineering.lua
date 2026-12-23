-- Local PECO feasibility experiment. Never modify shared terminal data.
local mainBoat = require("boat")
local M = {}
local active

function M.host()
    local boat = mainBoat()
    if not boat then return nil end
    local found
    for _, terminal in ipairs(FindAllOf("BP_Module_Terminal_C") or {}) do
        if terminal:GetAttachParentActor() == boat then
            if found then return nil end
            found = terminal
        end
    end
    if not found then return nil end
    local screen = found.VoyageModuleWidget:GetWidget()
    if not screen:IsValid() or screen:GetTerminalSource() ~= found then return nil end
    return found, screen, boat
end

function M.open()
    local terminal, screen, boat = M.host()
    if active then
        if active.owner == terminal and active.label:IsValid() then return active end
        M.close(active)
    end
    if not terminal or not screen:TerminalHasPower() then return nil end
    local label = StaticConstructObject(StaticFindObject("/Script/UMG.TextBlock"), screen.MainOL:GetOuter())
    local value = boat:GetModuleMaxResources(16)
    label:SetText(FText(("Engineering   Diesel capacity %.0f L"):format(value)))
    label:SetVisibility(3) -- HitTestInvisible
    local slot = screen.MainOL:AddChildToOverlay(label)
    slot:SetHorizontalAlignment(2)
    slot:SetVerticalAlignment(2)
    active = { owner = terminal, label = label, previous = terminal:GetStyleIndex() }
    return active
end

function M.preview(view)
    local terminal = M.host()
    if not terminal or view ~= active or view.owner ~= terminal or terminal:GetNumStyles() < 2 then return false end
    view.preview = (view.previous + 1) % terminal:GetNumStyles()
    terminal:ApplyStyle(view.preview)
    return true
end

function M.close(view)
    if not view or view ~= active then return end
    active = nil
    if view.label:IsValid() then view.label:RemoveFromParent() end
    if view.owner:IsValid() and view.owner:GetStyleIndex() == view.preview then
        view.owner:ApplyStyle(view.previous)
    end
end

return M

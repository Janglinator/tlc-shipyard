local S = require("sy_state")
local yard = require("sy_yard")
local intro = require("sy_intro")
local service = require("sy_service")
local console = require("sy_console")
local terminals = require("sy_terminals")
local diesel = require("sy_diesel")
diesel.observe()
intro.observeAbandonment()

local synced, pending, lastError
local function tick(key)
    local game = FindFirstOf("VoyageGameInstance")
    if not game:IsValid() or game:GetCurrentState():ToString() ~= "Playing" then
        synced = nil
        return
    end
    local loc = FindFirstOf("VoyageLocatorSubsystem")
    local pc = FindFirstOf("PlayerController")
    if not loc:IsValid() or loc.bLoadingInProgress or not pc:IsValid() or not pc:K2_GetPawn():IsValid() then return end
    local world = loc:GetFullName()
    local safe, why = S.check()
    if safe then safe, why = diesel.verify() end
    if not safe then
        terminals.pin(why)
        error(why)
    end
    if not synced or not synced:IsValid() or synced:GetAddress()~=loc:GetAddress() then
        if intro.sync()~="waiting" then synced=loc end
    end
    local player = pc:K2_GetPawn()
    local current = yard.update(world,player)
    if current then
        service.update(current,player)
        if not current.terminals then
            terminals.build(current,diesel.install)
            current.terminals = true
        end
        if key then console.input(current,player,key,service.time(player)) end
    end
    if key==9 and S.read("Pinned")==1 then S.set("Pinned",0) end
    terminals.pin()
end

local function run(key)
    local ok, err = pcall(tick,key)
    if not ok and err ~= lastError then print("[ShipYard] " .. tostring(err) .. "\n") end
    lastError = err
end

for _, key in ipairs({6,7,8,9}) do
    RegisterKeyBind(Key["F"..key],function()
        ExecuteInGameThread(function() run(key) end)
    end)
end

LoopAsync(500, function()
    if pending then return false end
    pending = true
    ExecuteInGameThread(function()
        run()
        pending = false
    end)
    return false
end)
print("[ShipYard] 0.1.0-m1 ready\n")

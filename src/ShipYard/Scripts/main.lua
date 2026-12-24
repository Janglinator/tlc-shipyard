local S = require("sy_state")
local yard = require("sy_yard")
local intro = require("sy_intro")
local service = require("sy_service")
local console = require("sy_console")
local terminals = require("sy_terminals")
local storage = require("sy_storage")
storage.observe()
intro.observeAbandonment()

local salvage = require("sy_salvage")
local synced, lastError
local function fitOut(site)
    service.build(site)
    terminals.build(site,storage.install)
end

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
    if safe then safe, why = storage.verify() end
    if not safe then
        terminals.pin(why)
        error(why)
    end
    if not synced or not synced:IsValid() or synced:GetAddress()~=loc:GetAddress() then
        if intro.sync()~="waiting" then synced=loc end
    end
    local player = pc:K2_GetPawn()
    local current = yard.update(world,player,fitOut)
    if current then
        service.update(current,player)
        if key then console.input(current,player,key,service.time(player)) end
    end
    if key==9 and S.read("Pinned")~=0 then S.set("Pinned",0) end
    terminals.pin()
    if current and not key then salvage.update(current,player) end
end

local function run(key)
    local ok, err = pcall(tick,key)
    if not ok and err ~= lastError then print("[ShipYard] " .. tostring(err) .. "\n") end
    lastError = err
end

for _, key in ipairs({5,6,7,8,9}) do
    RegisterKeyBind(Key["F"..key],function()
        ExecuteInGameThread(function() run(key) end)
    end)
end

LoopInGameThreadWithDelay(500,function() run() end)
print("[ShipYard] 0.2.0-m2 ready\n")

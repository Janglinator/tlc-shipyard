-- All reads and writes happen on the game thread. Never cache a world or player.
local S = {}
local prefix = "ShipYard."
local busy = false
local recovery = "Orders suspended. Load the last good backup."
local function name(key) return FName(prefix .. key) end

function S.hull(boat,resource)
    local id = boat.VoyagePersistentActor.PersistentUniqueId
    assert(math.type(id) == "integer" and id ~= 0, "No vessel ID")
    return ("%s.%016x"):format(resource or "Diesel",id)
end

-- Reuse only the subsystem lookup during this synchronous game-thread
-- pass. Read every value live, including reads after transaction writes.
local active
function S.beginSync()
    local scope=setmetatable({prior=active},{__close=function(self) active=self.prior end})
    active=FindFirstOf("VoyageQuestSubsystem")
    return scope
end

function S.read(key)
    local q = active or FindFirstOf("VoyageQuestSubsystem")
    assert(q:IsValid(), "World not ready")
    return q:GetQuestVariable(name(key), 0)
end

local function write(key, value)
    local q = FindFirstOf("VoyageQuestSubsystem")
    q:SetQuestVariable(name(key), value)
    assert(S.read(key) == value, "Could not store " .. key)
end

function S.check()
    local level=S.read("Level")
    if level<0 or level>6 then return false,recovery end
    local version = S.read("Schema")
    if (version ~= 0 and version ~= 1) or S.read("Pending") ~= 0 then return false, recovery end
    if version == 0 then
        for _, key in ipairs({"Switch", "Rail", "Charge", "Level", "Intro", "Pinned"}) do
            if S.read(key) ~= 0 then return false, recovery end
        end
    end
    return true
end

function S.set(key, value)
    assert(S.check())
    if S.read("Schema") == 0 then write("Schema", 1) end
    write(key, value)
end

function S.asset(id)
    local group = (id == "Iron" or id == "Plastic" or id == "Copper") and "Material" or "Part"
    local n = "DA_" .. group .. "_" .. id
    local a = StaticFindObject("/Game/Data/Assets/" .. group .. "s/" .. n .. "." .. n)
    assert(a:IsValid(), "Item unavailable: " .. id)
    return a
end

function S.bag()
    local player = FindFirstOf("PlayerController"):K2_GetPawn()
    if player:IsValid() and not player.WeightInventory:IsValid()
        and player:GetClass():GetFName():ToString()=="BP_Boat_Barge_C" then
        player=player:GetDriver()
    end
    assert(player:IsValid() and player.WeightInventory:IsValid(), "Inventory unavailable")
    return player.WeightInventory
end

function S.quote(cost)
    local bag, bill = S.bag(), {}
    for _, part in ipairs(cost) do
        local item = S.asset(part[1])
        bill[#bill + 1] = {id=part[1], item=item, need=part[2], have=bag:GetNumItems(item)}
    end
    return bill, bag
end

-- Compare and advance exactly one permanent flag, mark or yard level.
-- The journal and inventory travel together in the native save. Only ordinary
-- stackable materials / components may be used as payment.
function S.buy(key, cost, validate, apply, undo, expected, target)
    expected,target=expected or 0,target or 1
    assert(target==expected+1)
    if busy then return false, "Order in progress" end
    local bill, bag, pending, attempted
    local journal={}
    local function record(field,value)
        assert(field~=key and field~="Pending" and field~="Schema")
        if journal[field]==nil then journal[field]=S.read(field) end
        write(field,value)
    end
    local function commit()
        assert(S.check())
        local game = FindFirstOf("VoyageGameStateSubsystem")
        assert(game:IsValid() and not game:HasPendingSaveGame(), "Save in progress")
        assert(S.read(key) == expected, "Order changed")
        assert(validate())
        bill, bag = S.quote(cost)
        for _, row in ipairs(bill) do
            assert(row.have >= row.need, "Missing " .. row.id)
        end
        if S.read("Schema") == 0 then write("Schema", 1) end
        write("Pending", 1)
        pending = true
        for _, row in ipairs(bill) do
            bag:RemoveItem(row.item, row.need, -1, true)
            assert(bag:GetNumItems(row.item) == row.have - row.need, "Payment failed")
        end
        if apply then
            attempted = true
            assert(apply(record))
        end
        write(key, target)
        write("Pending", 0)
    end
    local function rollback()
        if attempted then assert(undo()) end
        for field,value in pairs(journal) do write(field,value) end
        for _, row in ipairs(bill) do
            local missing = row.have - bag:GetNumItems(row.item)
            if missing > 0 then bag:AddItem(row.item, {ItemCount=missing}, true, true) end
            assert(bag:GetNumItems(row.item) == row.have)
        end
        write(key, expected)
        write("Pending", 0)
    end
    busy = true
    local ok, reason = pcall(commit)
    if not ok and pending and not pcall(rollback) then reason = recovery end
    busy = false
    if not ok then return false, (tostring(reason):gsub("^.-:%d+: ", "")) end
    return true, "Order complete"
end

return S

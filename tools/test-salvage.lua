-- Run with Lua 5.4 from the repository root. No game or save access.
-- Simulate a blocked spot and an exception after the engine creates an
-- item. Both cases must be safe across teardown and re-entry.
local now, distance, saving, blocked = 0, 13000, false, true
local attempts, errors, ledger, current = {}, {}, {}
local function valid() return true end
local geometry = {
    at = function(x,y,z) return {X=x,Y=y,Z=z} end,
    rot = function(yaw) return {Yaw=yaw or 0} end
}
local state = {
    read = function(key) return ledger[key] or 0 end,
    set = function(key, value)
        assert(not ledger[key] and value==1)
        current,ledger[key] = key,value
    end
}
local player = {}
function player:K2_GetActorLocation() return {X=470000+distance,Y=86000} end
local engine = {IsValid=valid}
function engine:HasPendingSaveGame() return saving end
function engine:GetTimeSeconds() return now end
function engine:BoxTraceSingleByProfile(_,center)
    return blocked and center.X==4490 and center.Y==-2880
end
local supported=false
function engine:LineTraceSingleByProfile(_,center)
    return supported or center.X~=4326
end
function engine:Conv_ObjectToSoftObjectReference(item) return item end
function engine:SpawnActorForItem(world,item,xf,stack,options)
    assert(world and item:IsValid() and current)
    assert(stack.ItemCount==1 and options.bSimulatePhysics and not options.bForceAutoCollect)
    assert(math.abs(xf.Translation.Y)>2500 and xf.Translation.Z<900)
    attempts[current] = (attempts[current] or 0)+1
    if current=="Salvage.Workshop" then error("after native spawn") end
    return {{get=function() return engine end}}
end
local function mock() return engine end
local env = setmetatable({
    require = function(name)
        if name=="sy_geometry" then return geometry end
        assert(name=="sy_state")
        return state
    end,
    FindFirstOf=mock, StaticFindObject=mock, FName=tostring,
    print=function(msg) errors[#errors+1]=msg end
},{__index=_G})
local mod = assert(loadfile("src/ShipYard/Scripts/sy_salvage.lua","t",env))()
local function check(count)
    local actual = 0
    for _,n in pairs(attempts) do
        assert(n==1,"repeated placement")
        actual = actual+1
    end
    assert(actual==count)
end

local function room(world)
    local s={world=world}
    mod.plan(s)
    s.find("FreightA","case",4490,-2880,100)
    s.find("OfficeC","monitor",4326,2850,193)
    s.find("Workshop","crayon",1200,4330,205)
    assert(not pcall(s.find,"WORKSHOP","iron",1200,4330,205))
    for i=1,20 do s.find("Spare"..i,"iron",i*55,-3800,185) end
    return s
end

local site=room({})
mod.update(site,player)
distance,saving=0,true
mod.update(site,player)
check(0)
saving=false
mod.update(site,player)
check(17) -- One partial failure plus sixteen confirmed placements.
assert(not ledger["Salvage.FreightA"] and not ledger["Salvage.OfficeC"])
assert(#errors==1 and errors[1]:find("after native spawn"))
now=1
mod.update(site,player)
check(21)
assert(not site.stocked)
blocked,now=false,2
mod.update(site,player)
check(21)
now=11
mod.update(site,player)
check(22)
supported,now=true,21
mod.update(site,player)
check(23)
assert(site.stocked)
mod.update(room(site.world),player)
check(23)
assert(#errors==1)
attempts,ledger,errors={},{},{}
local fresh=room({})
mod.update(fresh,player)
now=22
mod.update(fresh,player)
check(23)
assert(#errors==1 and errors[1]:find("after native spawn"))
print("Salvage placement checks passed")

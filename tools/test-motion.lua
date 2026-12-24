-- Run from the repository root using Lua 5.4. Supply only arithmetic
-- and table helpers. A pose must never look up a save or make a payment.
local env={math=math,table=table,setmetatable=setmetatable,assert=assert,
    type=type,error=error,pairs=pairs,ipairs=ipairs}
local M=assert(loadfile("src/ShipYard/Scripts/sy_motion.lua","t",env))()
local phases={offline=true,wake=true,inspect=true,idle=true,install=true,retract=true}
local function step(d,t,heading,clear,look)
    local p=d:step(t,heading,look or 0,clear~=false)
    assert(phases[p.phase],"Unknown service phase")
    assert(math.abs(p.look)<=1 and math.abs(p.slide)<=90,"Carriage limit")
    assert(p.reach>=0 and p.reach<=1,"Tool travel")
    assert(type(p.arc)=="boolean" and (not p.arc or p.phase=="install"),"Unexpected arc")
    if clear==false or p.phase=="idle" or p.phase=="offline" then
        assert(p.reach==0,"Tool outside cradle")
    end
    return p
end

local d=M.new()
assert(step(d,0,1).phase=="offline")
d:start("wake",1,1)
assert(step(d,1,nil).phase=="wake")
assert(step(d,8,nil).phase=="idle")
for _,heading in ipairs({-1,1}) do
    local t=heading==-1 and 10 or 20
    assert(step(d,t,heading).phase=="inspect")
    assert(step(d,t+4,heading).phase=="idle")
    assert(step(d,t+6,heading).phase=="idle","Inspection repeated")
end

local function install(heading,mode)
    local robot=M.new()
    robot:resume()
    assert(step(robot,0,nil).phase=="idle")
    step(robot,1,heading)
    assert(step(robot,6,heading).phase=="idle")
    robot:start("install",7,heading)
    local blocked,gone,sawArc,sawReach,sawReturn
    for i=0,140 do
        local t=7+i/20
        -- Interrupt at an observed event instead of assuming a weld time.
        local obstruct=mode=="short" and sawReach and not blocked
        local direction
        if not gone then direction=heading end
        local p=step(robot,t,direction,not obstruct,heading)
        if obstruct then blocked=true end
        if blocked then assert(p.reach==0,"Tool extended after obstruction") end
        if gone then
            assert(not p.arc,"Welding after departure")
            if t>=gone+2 then assert(p.phase=="idle","Late retraction") end
        end
        if p.arc then
            if mode~="short" or blocked then sawArc=true end
            if mode=="leave" then gone=t end
        end
        if p.reach>0 then sawReach=true end
        if p.phase=="retract" then sawReturn=true end
    end
    assert(sawReach and sawArc and sawReturn,"Incomplete service motion")
    if mode=="short" then assert(blocked) end
    if mode=="leave" then assert(gone) end
    local p=step(robot,14.1,mode~="leave" and heading or nil)
    assert(p.phase=="idle" and not p.arc,"Installation replay")
end

for _,heading in ipairs({-1,1}) do
    for _,mode in ipairs({"full","short","leave"}) do install(heading,mode) end
end
print("Checked startup, both approaches, full and shortened welds and departure")

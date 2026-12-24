-- Run with Lua 5.4 from the repository root. No game or save access.
local quests = {
    "DA_Quest_CU5_5_WayofFluids", "DA_Quest_CU8_Player_Portal",
    "DA_Quest_CU4_Gyro_Lost_Blueprints", "DA_Quest_CU5_Dumpster"
}
local parts = {"AlloyFrame","ConnectorPorts","StorageCylinder","LogicChip"}
local prices = {
    [2]={2,3,1,1}, [3]={4,5,4,1}, [4]={8,8,4,2},
    [5]={12,12,8,4}, [6]={20,16,12,6}
}
local function checkCost(target,bill)
    local expected = {}
    for i,id in ipairs(parts) do expected[id] = prices[target][i] end
    for _,row in ipairs(bill) do
        assert(expected[row[1]] and expected[row[1]]==row[2],"Wrong price for "..row[1])
        expected[row[1]]=nil
    end
    assert(not next(expected),"Incomplete expansion bill")
end

local function valid() return true end
local pc,log = {IsValid=valid},{IsValid=valid}
local completed,level,charges
function log:GetQuestByPrimaryAssetId(id)
    for i,key in ipairs(quests) do
        if key==id.PrimaryAssetName then return {index=i,IsValid=valid} end
    end
    error("Unexpected challenge "..tostring(id.PrimaryAssetName))
end
function log:IsQuestsCompletedIdGameProgress(owner,asset)
    assert(owner==pc)
    return completed[asset.index]==true
end

local state={}
function state.read(key)
    assert(key=="Level")
    return level
end
function state.buy(key,bill,validate,apply,undo,prior,target)
    assert(key=="Level" and not apply and not undo)
    assert(target==prior+1 and target>=2 and target<=6)
    checkCost(target,bill)
    if level~=prior then return false,"Level changed" end
    local ok,why=validate()
    if not ok then return false,why end
    charges,level=charges+1,target
    return true,"Order complete"
end
local objects={PlayerController=pc,VoyageQuestSubsystem=log}
local env=setmetatable({
    require=function(id) assert(id=="sy_state") return state end,
    FName=tostring,
    FindFirstOf=function(id) return assert(objects[id],id) end
},{__index=_G})
local levels=assert(loadfile("src/ShipYard/Scripts/sy_levels.lua","t",env))()
local function credit(n)
    local count,done=levels.credit(pc)
    assert(count==n)
    for i=1,4 do assert(done[i]==(completed[i]==true)) end
end
local function buy(target,near,expected)
    local previous,before=level,charges
    local ok,why=levels.purchase(target,function() return near end)
    assert((not not ok)==expected,"Unexpected result at level "..target.." / "..tostring(why))
    assert(level==(expected and target or previous))
    assert(charges==before+(expected and 1 or 0))
end

for target=2,6 do checkCost(target,levels.cost(target)) end
local orders=0
local function exercise(order)
    completed,level,charges={},0,0
    credit(0)
    buy(1,true,false)
    buy(2,true,false) -- Cannot skip commissioning.
    level=1
    for target=2,6 do
        if target>2 then
            buy(target,true,false) -- Insufficient credit.
            completed[order[target-2]]=true
        end
        credit(target-2)
        buy(target,false,false) -- Left the panel before confirmation.
        buy(target,true,true)
        buy(target,true,false)
        credit(target-2) -- No quest credit spent or counted twice.
    end
    assert(charges==5)
    orders=orders+1
end
local function permute(order,n)
    if n==5 then exercise(order) return end
    for i=n,4 do
        order[i],order[n]=order[n],order[i]
        permute(order,n+1)
        order[i],order[n]=order[n],order[i]
    end
end
permute({1,2,3,4},1)
assert(orders==24)

-- Older world with all challenges complete and the yard still at level one.
completed,level,charges={true,true,true,true},1,0
credit(4)
for target=2,6 do
    if target<6 then buy(target+1,true,false) end
    buy(target,true,true)
    buy(target,true,false)
end
assert(charges==5 and level==6)
buy(7,true,false)
print("Checked 24 quest orders, five expansions and a returning world")

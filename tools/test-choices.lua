-- T07/T08/T11. Run from the repository root with Lua 5.4.
-- Compare builds made from stock, including every earlier mark. A piece is
-- one quoted part, not its rarity, weight or crafting time. At a given yard
-- level all builds have already paid the same yard expansion bills.
local K=assert(loadfile("src/ShipYard/Scripts/sy_catalog.lua"))()
local R=assert(loadfile("src/ShipYard/Scripts/sy_recipes.lua"))()
local resources={}
for _,r in ipairs(K.list) do resources[r.id]=r end

-- Same candidate cargo as balance.md. This is a capacity benchmark, not
-- a verified launch requirement. Assume all capacity available, no reserve,
-- no travel consumption and no spare tanks. Count standard deck modules,
-- without assuming they occupy identical areas or fit a particular layout.
local deckPieces={Oxygen=15,Methane=11,Battery=8} -- native recipes in tools/economy/vanilla.json
local function choices(id,load,level)
    local r=assert(resources[id])
    local deckBill=assert(deckPieces[id])
    local options={}
    local capacity,spent=r.stock,0
    for m=0,#K.marks do
        if m>0 then
            local q=K.quote(r,m)
            if not K.allowed(q,m-1,level,true,true) then break end
            assert(q.before==capacity)
            capacity=q.total
            for _,part in ipairs(q.cost) do spent=spent+part[2] end
        end
        local count=math.max(0,math.ceil((load-capacity)/r.unit))
        options[#options+1]={mark=m,count=count,cost=spent+count*deckBill}
    end
    return options
end

-- Check the cheapest way to achieve the smallest deck count at each level.
-- Columns are deck modules, total pieces, O2, methane and battery marks.
local expected={
    {12,113,0,0,0}, {12,113,0,0,0}, {9,171,2,2,2},
    {9,171,2,2,2}, {5,234,3,2,3}, {0,260,3,2,4}
}
for level,row in ipairs(expected) do
    local oxygen=choices("Oxygen",12000,level)
    local methane=choices("Methane",3000,level)
    local battery=choices("Battery",60000,level)
    local best,minimum={},math.huge
    for _,o in ipairs(oxygen) do
        for _,m in ipairs(methane) do
            for _,b in ipairs(battery) do
                local n,cost=o.count+m.count+b.count,o.cost+m.cost+b.cost
                minimum=math.min(minimum,n)
                if not best[n] or cost<best[n].cost then
                    best[n]={cost=cost,o.mark,m.mark,b.mark}
                end
            end
        end
    end
    local winner=best[minimum]
    assert(minimum==row[1] and winner.cost==row[2],"Check freight bill at L"..level)
    for i=1,3 do assert(winner[i]==row[i+2],"Check freight marks at L"..level) end
    assert(best[12].cost==113) -- stock hull with standard deck modules
    if level==6 then
        -- A lone battery line plus two O2 tanks and one methane tank.
        assert(best[3].cost==163 and table.concat(best[3],",")=="0,0,4")
        assert(oxygen[#oxygen].cost+methane[#methane].cost+battery[#battery].cost==507)
    end
end

-- Continuous limits of the integrated refinery at first eligibility.
-- Full crude and battery, no external supply, empty outputs and no other
-- consumers. In play the final discrete cycle may stop just short.
local ref=R.byId.Refine
local function throughput(mark,reserve)
    local level=R.quote(ref,mark).level
    local function limit(id,rate,available)
        local r=resources[id]
        local cap=r.stock
        for m=1,#K.marks do
            local q=K.quote(r,m)
            if not K.allowed(q,m-1,level,true,true) then break end
            cap=q.total
        end
        return cap*available/R.amount(rate,mark,3600)
    end
    local hours=math.huge
    for id,rate in pairs(ref.inputs) do
        hours=math.min(hours,limit(id,rate,id=="Battery" and 1-reserve/100 or 1))
    end
    for id,rate in pairs(ref.outputs) do hours=math.min(hours,limit(id,rate,1)) end
    return R.amount(ref.inputs.Oil,mark,hours*3600)
end
for mark,litres in ipairs({2000,8000,17600}) do
    assert(math.abs(throughput(mark,20)-litres)<1e-6,"Check refinery limit at mark "..mark)
end
assert(math.abs(throughput(3,9)-20000)<1e-6 and throughput(3,10)<20000)
print("Checked deck tradeoffs at six yard levels and battery-limited refinery runs")

-- Run with Lua 5.4 from the repository root. No game or save access.
-- Independent values from balance.md, in table order. Battery uses Wh.
local expected={
    -- Stock and four totals                  One recipe
    {{2000,2500,4000,10000,22000},             {2,2,1,1}},       -- Diesel
    {{6000,7500,12000,30000,66000},            {2,3,0,0,0,2,1}}, -- Battery
    {{0,500,2000,8000,20000},                  {2,2,1,2}},       -- Petrol
    {{0,500,2000,8000,20000},                  {2,2,1,2}},       -- Fresh water
    {{0,500,2000,8000,20000},                  {2,2,1,2}},       -- Salt water
    {{0,2250,9000,36000,90000},                {6,2,1,4,2}},     -- Oxygen
    {{0,1500,6000,24000,60000},                {4,2,1,2,2}},     -- Methane
    {{0,1500,6000,24000,60000},                {4,2,1,1,2}},     -- CO2
    {{0,500,2000,8000,20000},                  {2,2,1,2,1}}      -- Crude oil
}
local parts={"AlloyFrame","ConnectorPorts","FilteringSystem","StorageCylinder",
    "AdvancedAlloyMesh","BatteryCell","LogicChip"}
local fittings={"ConnectorPorts","LogicChip","NanoFabricMesh","StorageMatrix"}
local multiples={1,2,4,8}
local levels={1,3,5,6}

local env=setmetatable({
    FindFirstOf=function(id) error("Unexpected game query "..id) end
},{__index=_G})
local K=assert(loadfile("src/ShipYard/Scripts/sy_catalog.lua","t",env))()
local function checkBill(cost,recipe,mark,tag)
    local remaining={}
    for i,n in ipairs(recipe) do
        if n>0 then remaining[parts[i]]=n*multiples[mark] end
    end
    local fitting=fittings[mark]
    remaining[fitting]=(remaining[fitting] or 0)+1
    local total=0
    for _,row in ipairs(cost) do
        local id,n=row[1],row[2]
        assert(remaining[id] and remaining[id]==n,tag.." wrong or duplicate "..id)
        remaining[id]=nil
        total=total+n
    end
    assert(not next(remaining),tag.." missing parts")
    return total
end

local ids={}
assert(#K.list==#expected)
for i,r in ipairs(K.list) do
    assert(r.id and not ids[r.id],"Duplicate storage line")
    ids[r.id]=true
    assert(type(r.skill)=="string" and #r.skill>0,r.id.." missing skill")
    local totals,recipe=table.unpack(expected[i])
    for mark=1,4 do
        local tag=r.label.." mark "..mark
        local q=K.quote(r,mark)
        assert(q.mark==mark and q.level==levels[mark],tag.." wrong unlock")
        assert(q.before==totals[mark] and q.total==totals[mark+1],tag.." wrong capacity")
        local count=checkBill(q.cost,recipe,mark,tag)
        if i==6 and mark==4 then assert(count==121) end
        -- The yard level carries quest credit. No additional MOSES flag.
        for current=0,4 do
            for level=0,6 do
                local ok=K.allowed(q,current,level,true,true)
                local eligible=current==mark-1 and level>=levels[mark]
                assert((not not ok)==eligible,tag.." incorrect sequence or yard gate")
            end
        end
        assert(not K.allowed(q,mark-1,6,false,true),tag.." missing skill")
        -- A nearby chest can cover a shortfall but carried parts are insufficient.
        assert(not K.allowed(q,mark-1,6,true,false),tag.." accepted a short bill")
    end
end
print("Checked 36 storage bills and capacities, 1,260 mark/level pairs and 72 missing prerequisites")

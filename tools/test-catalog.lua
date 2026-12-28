-- Run with Lua 5.4 from the repository root. No game or save access.
-- Independent values from balance.md. Each vector is one payment.
local parts={"AlloyFrame","ConnectorPorts","FilteringSystem","StorageCylinder","AdvancedAlloyMesh",
    "BatteryCell","LogicChip","MagneticCoil","NanoFabricMesh","StorageMatrix"}
local fuel={{2,3,1,1},{3,4,0,3,0,0,1},{8,8,0,9,0,0,0,1},{16,16,0,18,0,0,0,0,0,1}}
local water={fuel[1],fuel[2],{9,8,3,10},{18,18,5,20,0,0,0,0,0,1}}
local expected={
    -- Permanent pin order, stock and four capacity totals (Wh for batteries), bills.
    {"Diesel",{2000,2500,4000,10000,22000},fuel},
    {"Battery",{6000,7500,12000,30000,66000},
        {{2,3,0,0,0,2,1},{4,6,0,0,0,4,1},{10,12,0,0,0,8,1,2},{21,24,0,0,0,16,1,3,0,1}}},
    {"Petrol",{0,500,2000,8000,20000},fuel},
    {"Fresh",{0,500,2000,8000,20000},water},
    {"Salt",{0,500,2000,8000,20000},water},
    {"Oxygen",{0,2250,9000,36000,90000},
        {{5,3,1,3,1},{10,5,0,9,2,0,1},{27,10,3,25,3,0,0,0,1},{45,20,5,38,4,0,0,0,0,1}}},
    {"Methane",{0,1500,6000,24000,60000},
        {{3,3,1,2,2},{6,5,0,4,2,0,1},{17,10,3,12,3,0,0,0,1},{34,20,5,24,4,0,0,0,0,1}}},
    {"CO2",{0,1500,6000,24000,60000},
        {{3,3,1,1,1},{6,5,0,3,2,0,1},{17,10,3,8,3,0,0,0,1},{34,20,5,16,4,0,0,0,0,1}}},
    {"Oil",{0,500,2000,8000,20000},
        {{2,3,1,1,1},{4,4,0,3,2,0,1},{9,8,3,9,2},{18,18,4,21,3,0,0,0,0,1}}}
}
local levels={1,3,5,6}

local env=setmetatable({
    FindFirstOf=function(id) error("Unexpected game query "..id) end
},{__index=_G})
local K=assert(loadfile("src/ShipYard/Scripts/sy_catalog.lua","t",env))()
local function checkBill(cost,recipe,tag)
    assert(#cost<=6,tag.." part hidden on terminal")
    local remaining={}
    for i,n in ipairs(recipe) do
        if n>0 then remaining[parts[i]]=n end
    end
    local total=0
    for _,row in ipairs(cost) do
        local id,n=row[1],row[2]
        assert(math.type(n)=="integer" and remaining[id]==n,tag.." wrong or duplicate "..id)
        remaining[id]=nil
        total=total+n
    end
    assert(not next(remaining),tag.." missing parts")
    return total
end

assert(#K.list==#expected)
for i,r in ipairs(K.list) do
    local id,totals,bills=table.unpack(expected[i])
    assert(r.id==id,"Changed storage pin "..i)
    assert(type(r.skill)=="string" and #r.skill>0,r.id.." missing skill")
    assert(not K.quote(r,0) and not K.quote(r,5))
    for mark=1,4 do
        local tag=r.label.." mark "..mark
        local q=K.quote(r,mark)
        assert(q.mark==mark and q.level==levels[mark],tag.." wrong unlock")
        assert(q.before==totals[mark] and q.total==totals[mark+1],tag.." wrong capacity")
        local count=checkBill(q.cost,bills[mark],tag)
        if id=="Oxygen" and mark==4 then assert(count==113) end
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

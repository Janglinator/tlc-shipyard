-- Indices are saved for pinned quotes. Preserve this order.
-- Use native Wh and liters throughout. Only the display uses kWh.
local K={}
local function row(id,label,skill,unit,stock,recipe)
    return {id=id,label=label,skill="DA_Skill_Engineering_"..skill,unit=unit,stock=stock,recipe=recipe}
end
-- Each column is a separate payment, Mk I through IV. Lines sharing
-- prices still have independent unlocks, storage and purchase history.
local fuel={
    {"AlloyFrame",      2,3,8,16},
    {"ConnectorPorts",  3,4,8,16},
    {"FilteringSystem", 1,0,0,0},
    {"StorageCylinder", 1,3,9,18},
    {"LogicChip",       0,1,0,0},
    {"MagneticCoil",    0,0,1,0},
    {"StorageMatrix",   0,0,0,1}
}
local water={
    {"AlloyFrame",      2,3,9,18},
    {"ConnectorPorts",  3,4,8,18},
    {"FilteringSystem", 1,0,3,5},
    {"StorageCylinder", 1,3,10,20},
    {"LogicChip",       0,1,0,0},
    {"StorageMatrix",   0,0,0,1}
}
K.list={
    row("Diesel","Diesel","Large_Diesel_Tank",2000,2000,fuel),
    row("Battery","Battery","Medium_Battery",6000,6000,{
        {"AlloyFrame",     2,4,10,21},
        {"ConnectorPorts", 3,6,12,24},
        {"BatteryCell",    2,4,8,16},
        {"LogicChip",      1,1,1,1},
        {"MagneticCoil",   0,0,2,3},
        {"StorageMatrix",  0,0,0,1}
    }),
    row("Petrol","Petrol","Large_Petrol_Tank",2000,0,fuel),
    row("Fresh","Fresh water","Large_Water_Tank",2000,0,water),
    row("Salt","Salt water","Large_Water_Tank",2000,0,water),
    row("Oxygen","Oxygen","Large_O2_Tank",9000,0,{
        {"AlloyFrame",        5,10,27,45},
        {"ConnectorPorts",    3,5,10,20},
        {"FilteringSystem",   1,0,3,5},
        {"StorageCylinder",   3,9,25,38},
        {"AdvancedAlloyMesh", 1,2,3,4},
        {"LogicChip",         0,1,0,0},
        {"NanoFabricMesh",    0,0,1,0},
        {"StorageMatrix",     0,0,0,1}
    }),
    row("Methane","Methane","Large_Methane_Tank",6000,0,{
        {"AlloyFrame",        3,6,17,34},
        {"ConnectorPorts",    3,5,10,20},
        {"FilteringSystem",   1,0,3,5},
        {"StorageCylinder",   2,4,12,24},
        {"AdvancedAlloyMesh", 2,2,3,4},
        {"LogicChip",         0,1,0,0},
        {"NanoFabricMesh",    0,0,1,0},
        {"StorageMatrix",     0,0,0,1}
    }),
    row("CO2","CO2","Small_CO2_Tank",6000,0,{
        {"AlloyFrame",        3,6,17,34},
        {"ConnectorPorts",    3,5,10,20},
        {"FilteringSystem",   1,0,3,5},
        {"StorageCylinder",   1,3,8,16},
        {"AdvancedAlloyMesh", 1,2,3,4},
        {"LogicChip",         0,1,0,0},
        {"NanoFabricMesh",    0,0,1,0},
        {"StorageMatrix",     0,0,0,1}
    }),
    row("Oil","Crude oil","Large_Oil_Tank",2000,0,{
        {"AlloyFrame",        2,4,9,18},
        {"ConnectorPorts",    3,4,8,18},
        {"FilteringSystem",   1,0,3,4},
        {"StorageCylinder",   1,3,9,21},
        {"AdvancedAlloyMesh", 1,2,2,3},
        {"LogicChip",         0,1,0,0},
        {"StorageMatrix",     0,0,0,1}
    })
}
local levels={1,3,5,6}
local units={[0]=0,.25,1,4,10}
K.marks={"I","II","III","IV"}

function K.skill(r)
    local a=StaticFindObject("/Game/Data/Assets/Skill/Modules/"..r.skill.."."..r.skill)
    local ps=FindFirstOf("VoyagePlayerState")
    if not a:IsValid() or not ps:IsValid() then return false,"Skill unavailable" end
    local learned=ps:HasSkill(a)
    return learned,a.Name:ToString()..(learned and "   OK" or "   "..a.Unlock.Cost.." SP")
end

function K.capacity(r,mark) return r.stock+r.unit*units[mark] end

function K.format(r,value)
    if r.id=="Battery" then return ("%g kWh"):format(value/1000) end
    return ("%g L"):format(value)
end

function K.quote(r,mark)
    if not levels[mark] then return end
    local cost={}
    for _,part in ipairs(r.recipe) do
        local n=part[mark+1]
        if n>0 then cost[#cost+1]={part[1],n} end
    end
    return {resource=r,mark=mark,level=levels[mark],cost=cost,
        before=K.capacity(r,mark-1),total=K.capacity(r,mark)}
end

function K.allowed(q,current,level,learned,enough)
    if not q or q.mark~=current+1 then return false,"Check installed mark" end
    if level<q.level then return false,"Yard Operations L"..q.level end
    if not learned then return false,"Learn skill first" end
    if not enough then return false,"Bring missing parts" end
    return true
end
return K

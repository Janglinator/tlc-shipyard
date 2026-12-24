-- Indices are saved for pinned quotes. Preserve this order.
-- Use native Wh and liters throughout. Only the display uses kWh.
local K={}
local function row(id,label,skill,unit,stock,recipe)
    return {id=id,label=label,skill="DA_Skill_Engineering_"..skill,unit=unit,stock=stock,recipe=recipe}
end
K.list={
    row("Diesel","Diesel","Large_Diesel_Tank",2000,2000,{2,2,1,1}),
    row("Battery","Battery","Medium_Battery",6000,6000,{2,3,0,0,0,2,1}),
    row("Petrol","Petrol","Large_Petrol_Tank",2000,0,{2,2,1,2}),
    row("Fresh","Fresh water","Large_Water_Tank",2000,0,{2,2,1,2}),
    row("Salt","Salt water","Large_Water_Tank",2000,0,{2,2,1,2}),
    row("Oxygen","Oxygen","Large_O2_Tank",9000,0,{6,2,1,4,2}),
    row("Methane","Methane","Large_Methane_Tank",6000,0,{4,2,1,2,2}),
    row("CO2","CO2","Small_CO2_Tank",6000,0,{4,2,1,1,2}),
    row("Oil","Crude oil","Large_Oil_Tank",2000,0,{2,2,1,2,1})
}
local parts={"AlloyFrame","ConnectorPorts","FilteringSystem","StorageCylinder",
    "AdvancedAlloyMesh","BatteryCell","LogicChip","NanoFabricMesh","StorageMatrix"}
local levels={1,3,5,6}
local factors={1,2,4,8}
local units={[0]=0,.25,1,4,10}
local fitting={2,7,8,9}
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
    for i,id in ipairs(parts) do
        local n=(r.recipe[i] or 0)*factors[mark]+(i==fitting[mark] and 1 or 0)
        if n>0 then cost[#cost+1]={id,n} end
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

-- Append after Cargo. Saved pins 47..50 and paid marks belong to the hull.
local S=require("sy_state")
local boat=require("sy_boat")
local O={list={},byId={}}
local function service(id,label,rate,hint,cost)
    local r={id=id,label=label,installed=rate,hint=hint,cost=cost}
    O.list[#O.list+1]=r
    O.byId[id]=r
end
service("Room","Moonpool","Aft dive room","Drop anchor to open the dive well",
    {{"AlloyFrame",28},{"Iron",24},{"Plastic",16},{"StorageCylinder",6},{"ConnectorPorts",6},{"CompressionPump",2}})
service("Power","Dive power","500 kW ship battery port","Forward wall of the flooded shaft",
    {{"AlloyFrame",2},{"ConnectorPorts",3},{"Copper",8},{"Plastic",6}})
service("Med","Heal station","Restores vitality","Connect your suit by the dive well",
    {{"AlloyFrame",2},{"LogicChip",1},{"FilteringSystem",1},{"MagneticCoil",2}})
service("Sonar","Dive sonar","900 m range","Plots submerged ore and depth")

-- Measured Scan-50 and Deep Scan-500 with the snap-in fitted. Repeat
-- the 400 m gain once more with two sets of add-on components.
local sonar={
    {"I",100,"Scan-50 Sonar",{{"AlloyFrame",2},{"BatteryCell",1},{"DisplayScreen",1},
        {"ConnectorPorts",1},{"LogicChip",1},{"DataStorageChip",1},{"PowerCore",1}}},
    {"II",500,"Deep Scan-500",{{"AdvancedAlloyMesh",1},{"ReactiveCore",1}}},
    {"III",900,"Twin deep scan",{{"AdvancedAlloyMesh",2},{"ReactiveCore",2}}}
}
function O.range(mark) return sonar[mark] and sonar[mark][2] end
local function key(b,id) return S.hull(b,"Moonpool."..id) end
function O.mark(b,r) return S.read(key(b,type(r)=="string" and r or r.id)) end

function O.quote(r,mark)
    if O.byId[r.id]~=r then return end
    local radar=r.id=="Sonar"
    local step=radar and sonar[mark]
    if (radar and not step) or (not radar and mark~=1) then return end
    return {kind="moonpool",resource=r,mark=mark,level=mark==3 and 4 or 2,
        title=step and r.label.." Mk "..step[1] or r.label,
        rate=step and step[2].." m range" or r.installed,
        hint=step and step[3].."   /   Maps submerged ore" or r.hint,cost=step and step[4] or r.cost}
end

local function skills(mark)
    local player=FindFirstOf("VoyagePlayerState")
    if not player:IsValid() then return false,"Skills unavailable" end
    for i=1,math.min(2,mark) do
        local id="DA_Skill_Utility_Sonar"..(i==2 and "_Addon_500" or "")
        local skill=StaticFindObject("/Game/Data/Assets/Skill/Utility/Misc/"..id.."."..id)
        if not skill:IsValid() then return false,"Skill unavailable" end
        if not player:HasSkill(skill) then return false,"Learn "..sonar[i][3] end
    end
    return true
end

function O.allowed(b,r,q,fresh)
    if not b or not q or q.kind~="moonpool" or q.resource~=r or q.mark~=O.mark(b,r)+1 then
        return false,"Refresh order"
    end
    local order=O.quote(r,q.mark)
    if not order then return false,"Refresh order" end
    if S.read("Level")<order.level then return false,"Needs yard level "..order.level end
    if r.id~="Room" and O.mark(b,"Room")~=1 then return false,"Fit moonpool first" end
    if r.id=="Sonar" then
        local ok,why=skills(q.mark)
        if not ok then return false,why end
    end
    return require("sy_moonpool").ready(b,r.id,fresh)
end

function O.buy(b,r,near,site,time,q)
    local ok,why=O.allowed(b,r,q)
    if not ok then return why end
    local order=O.quote(r,q.mark)
    local apply,undo=require("sy_moonpool").install(b,r.id,q.mark)
    ok,why=S.buy(key(b,r.id),order.cost,function()
        if boat()~=b or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        return O.allowed(b,r,order,true)
    end,apply,undo,q.mark-1,q.mark)
    if not ok then return why end
    site.animate(time,b,b)
    return order.title.." installed"
end

return O

-- The cargo mark is hull-specific. Both access points expose the same
-- inventory, so these are total capacities, never per-hatch allowances.
local S=require("sy_state")
local K=require("sy_catalog")
local boat=require("sy_boat")
local levels={1,3,5,6}
local fitting={[2]="LogicChip",[3]="NanoFabricMesh",[4]="StorageMatrix"}
local sizes={[0]=0,25,100,400,1200}
local r={id="Cargo",label="Cargo hold",hint="Shared   /   Cabin + workshop"}
local O={list={r}}
local function key(b) return S.hull(b,"Cargo") end
function O.mark(b) return S.read(key(b)) end
function O.capacity(mark) return sizes[mark] end

function O.quote(resource,mark)
    if resource~=r or not levels[mark] then return end
    local n=1<<mark
    local cost={{"AlloyFrame",n},{"ConnectorPorts",n},{"Plastic",n}}
    if mark==1 then cost[2][2]=n+1
    else cost[4]={fitting[mark],1} end
    return {kind="cargo",resource=r,level=levels[mark],mark=mark,cost=cost,
        before=sizes[mark-1],total=sizes[mark],
        rate=("%d  >  %d kg"):format(sizes[mark-1],sizes[mark]),hint=r.hint}
end
r.installed=("%d kg   /   Mk IV"):format(sizes[4])

local function learned()
    local skill=StaticFindObject("/Game/Data/Assets/Skill/Utility/Containers/DA_Skill_Engineering_Storage_Container.DA_Skill_Engineering_Storage_Container")
    local player=FindFirstOf("VoyagePlayerState")
    if not skill:IsValid() or not player:IsValid() then return false,"Skill unavailable" end
    if not player:HasSkill(skill) then
        return false,"Learn "..skill.Name:ToString().."   /   "..skill.Unlock.Cost.." SP"
    end
    return true
end

function O.allowed(b,resource,q)
    if not b or resource~=r or not q or q.kind~="cargo" or q.resource~=r
        or not levels[q.mark] or q.mark~=O.mark(b)+1 then return false,"Refresh order" end
    if S.read("Level")<levels[q.mark] then return false,"Needs yard level "..levels[q.mark] end
    if q.mark==1 then
        local ok,why=learned()
        if not ok then return false,why end
    end
    return require("sy_cargo").supported(b,q.mark)
end

function O.buy(b,resource,near,site,time,q)
    local ok,why=O.allowed(b,resource,q)
    if not ok then return why end
    local mark=q.mark
    local apply,undo=require("sy_cargo").install(b,mark)
    if not apply or not undo then return "Check hold access" end
    ok,why=S.buy(key(b),O.quote(r,mark).cost,function()
        if boat()~=b or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        return O.allowed(b,resource,q)
    end,apply,undo,mark-1,mark)
    if not ok then return why end
    site.animate(time,b,b)
    return r.label.." Mk "..K.marks[mark].." installed"
end
return O

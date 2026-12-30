-- The cargo mark is hull-specific. Both access points expose the same
-- inventory, so these are total capacities, never per-hatch allowances.
local S=require("sy_state")
local boat=require("sy_boat")
local stages={"Mk I","Mk II","Mk III","Mk IV","Mk V","Mk VI"}
local legacy={[0]=0,1,3,5,6}
local sizes={[0]=0,100,250,400,600,800,1200}
local extension=400
-- Every total after Mk VI is a multiple of 16. The native float can
-- represent these exactly through 2^28 kg, then skips the next +400.
local lastExact=#stages+((1<<28)-sizes[#stages])//extension
local r={id="Cargo",label="Cargo hold",hint="One hold for cabin and workshop"}
local O={list={r}}
local function key(b) return S.hull(b,"Cargo") end

function O.capacity(mark)
    if math.type(mark)~="integer" or mark<0 or mark>lastExact then return end
    return sizes[mark] or sizes[#stages]+(mark-#stages)*extension
end

function O.label(mark)
    if not O.capacity(mark) or mark==0 then return end
    return stages[mark] or "Expansion "..(mark-#stages)
end

-- Keep old world variables intact. Only paid orders made after #53
-- advance Steps, including the first order on an older hull.
function O.legacy(mark) return legacy[mark] end
function O.mark(b)
    local base=key(b)
    local prior=O.legacy(S.read(base))
    local steps=S.read(base..".Steps")
    if not prior or steps<0 or not O.capacity(prior+steps) then return -1 end
    return prior+steps
end

local frames={2,3,3,4,4,8}
local function bill(mark)
    -- Each repeat order costs two large FortiHolds. The two service
    -- hatches already exist, so only yard stages need connector ports.
    if mark>#stages then return {{"AlloyFrame",8},{"DisplayScreen",2}} end
    local n=mark==#stages and 2 or 1
    return {{"AlloyFrame",frames[mark]},{"DisplayScreen",n},{"ConnectorPorts",n}}
end

function O.quote(resource,mark)
    local label=O.label(mark)
    if resource~=r or not label then return end
    local before,total=O.capacity(mark-1),O.capacity(mark)
    local expanded=mark>#stages
    return {kind="cargo",resource=r,level=math.min(mark,#stages),mark=mark,label=label,
        title=expanded and "Cargo expansion "..(mark-#stages) or r.label.." "..label,
        before=before,total=total,cost=bill(mark),rate=("%d  >  %d kg"):format(before,total),
        hint=expanded and ("Repeatable   /   +"..extension.." kg shared") or r.hint}
end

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
        or not O.label(q.mark) or q.mark~=O.mark(b)+1 then return false,"Refresh order" end
    local level=math.min(q.mark,#stages)
    if S.read("Level")<level then return false,"Needs yard level "..level end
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
    local order=O.quote(r,mark)
    local steps=key(b)..".Steps"
    local paid=S.read(steps)
    local apply,undo=require("sy_cargo").install(b,mark)
    if not apply or not undo then return "Check hold access" end
    ok,why=S.buy(steps,order.cost,function()
        if boat()~=b or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        return O.allowed(b,resource,q)
    end,apply,undo,paid,paid+1)
    if not ok then return why end
    site.animate(time,b,b)
    return order.title.." installed"
end
return O

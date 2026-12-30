-- One view per vessel, shared by both hosts. No refit or payment actions.
local S=require("sy_state")
local K=require("sy_catalog")
local storage=require("sy_storage")
local cargo=require("sy_cargo_order")
local E={}
local names={"Overview","Storage","Machinery","Appearance","Plumbing","Fittings","Wireless"}
local function page(lines,progress)
    return table.concat(lines,"\n"),progress
end

local function overview(b,v,action,lines,level)
    local key=S.hull(b,"HelmCompact")
    local compact=S.read(key)==1
    if action=="apply" then
        compact=not compact
        S.set(key,compact and 1 or 0)
    end
    local mark=cargo.mark(b)
    local hold=mark<0 and "Check hold" or "Not installed"
    if mark>0 then
        hold=(v.fallback and "" or cargo.label(mark).."   /   ")..cargo.capacity(mark).." kg"
    end
    return page({
        "VESSEL SYSTEMS                         "..(b.AnchorsDropped and "MOORED" or "UNDER WAY"),
        ("Shipyard     %s"):format(level>0 and (v.fallback and "Online" or "Level "..level) or "Offline"),
        ("Storage      %d lines installed"):format(#lines),
        "Machinery    "..require("sy_machines").summary(b),
        "Cargo hold   "..hold,
        "> Bridge display    "..(compact and "Compact" or "Detailed").."    [Set]",
        "",
        "Left / Right    Browse ship systems",
        "Visit the yard for new installations."
    },level/6)
end

local function store(b,v,action,lines)
    return require("sy_gauges").page(b,v,action,lines)
end
local function machinery(b,v,action,lines,level)
    return require("sy_machines").page(b,v,action,lines,level)
end
local function appearance(b,v,action,lines)
    return require("sy_cradle").page(b,v,action,lines,storage,require("sy_armor"))
end
local pages={overview,store,machinery,appearance,require("sy_flow").page,require("sy_structure").page,
    require("sy_coverage").page}

function E.render(b,v,action)
    local index=v.page or 1
    if action=="left" or action=="right" then
        index=(index-1+(action=="left" and -1 or 1))%#pages+1
        v.page=index
        v.notice,v.review,v.selecting=nil,nil,nil
        action=nil
    end
    local lines={}
    for _,r in ipairs(K.list) do
        if r.stock>0 or storage.mark(b,r)>0 then lines[#lines+1]=r end
    end
    local body,value=pages[index](b,v,action,lines,S.read("Level"))
    return "Engineering / "..names[index],("%d / %d"):format(index,#pages),body,
        math.min(1,math.max(0,value or index/#pages))
end
return E

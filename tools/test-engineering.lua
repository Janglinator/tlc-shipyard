-- Host-independent navigation. No UE objects, inventory or yard services.
local data={}
local state={hull=function(b,k) return b.id..k end,
    read=function(k) return data[k] or 0 end,set=function(k,v) data[k]=v end}
local K=loadfile("src/ShipYard/Scripts/sy_catalog.lua")()
local modules={sy_catalog=K,sy_state=state,sy_storage={mark=function() return 0 end},sy_boat=function()end}
local env=setmetatable({require=function(n) return assert(modules[n],n) end},{__index=_G})
modules.sy_cargo_order=assert(loadfile("src/ShipYard/Scripts/sy_cargo_order.lua","t",env))()
modules.sy_machines={summary=function()return "No integrated machines" end,page=function()return "Unlock at yard level 4."end}
modules.sy_gauges={page=function(b,v,action,lines) return lines[1].label,0 end}
modules.sy_flow={page=function() return "Plumbing",0 end}
modules.sy_structure={page=function() return "Fittings",0 end}
local devices={}
modules.sy_wireless={
    preview=function()return devices end,
    mark=function(b)return b.mark or 0 end,
    ready=function(b)return b.mark==1 end,
    mount=function()end,
    on=function(b)return b.enabled end,
    toggle=function(b)assert(b.mark==1) b.enabled=not b.enabled end,
    status=function()return "Transmitting" end
}
modules.sy_coverage=assert(loadfile("src/ShipYard/Scripts/sy_coverage.lua","t",env))()
modules.sy_fit={decode=function() end}
modules.sy_kit={}
modules.sy_armor={fitted=function() return false end}
modules.sy_cradle=assert(loadfile("src/ShipYard/Scripts/sy_cradle.lua","t",env))()
local E=assert(loadfile("src/ShipYard/Scripts/sy_engineering.lua","t",env))()
local b,v={id="main"},{}
local function show(action,expected)
    local title,status,body,value=E.render(b,v,action)
    assert(title:find(expected) and #status>0 and value>=0 and value<=1)
    local _,breaks=body:gsub("\n","")
    assert(breaks<10)
    for row in body:gmatch("[^\n]+") do assert(utf8.len(row)<=52,row) end
    return body
end
assert(show(nil,"Overview"):find("Bridge display%s+Detailed"))
data["mainCargo.Steps"]=6
assert(show(nil,"Overview"):find("Mk VI   /   1200 kg"))
data["mainCargo.Steps"]=7
assert(show(nil,"Overview"):find("Expansion 1   /   1600 kg"))
v.fallback=true
local screen=show(nil,"Overview")
assert(screen:find("Cargo hold   1600 kg") and not screen:find("Expansion"))
v.fallback=false
assert(show("apply","Overview"):find("Compact"))
assert(show("right","Storage"):find("Diesel"))
assert(show("right","Machinery"):find("level 4"))
show("right","Appearance")
show("right","Plumbing")
show("right","Fittings")
assert(show("right","Wireless"):find("No onboard receivers"))
assert(show("apply","Wireless"):find("yard level 6"))
data.Level=6
devices={{label="Pump",metres=12},{label="Purifier",metres=12.01,reason="Out of range"},
    {label="Sonar",metres=3,reason="Wired"}}
assert(show("apply","Wireless"):find("Ship Engineering / 38"))
assert(show(nil,"Wireless"):find("1 / 3 eligible"))
assert(show("down","Wireless"):find("12.01 m   /   Out of range",1,true))
assert(show("down","Wireless"):find("Wired"))
assert(show("down","Wireless"):find("Eligible"))
assert(show("up","Wireless"):find("Sonar"))
devices={{label=string.rep("é",55).."\nlabel",metres=4}}
b.mark=1
assert(show(nil,"Wireless"):find("Turn on"))
assert(show("apply","Wireless"):find("Transmitting") and b.enabled)
assert(show("apply","Wireless"):find("Turn on") and not b.enabled)
assert(show("right","Overview"):find("Compact"))
v={}
assert(show(nil,"Overview"):find("Compact"))
b={id="other"}
assert(show(nil,"Overview"):find("Detailed"))
assert(show("left","Wireless"):find("PREVIEW"))
show("left","Fittings")
print("Engineering navigation and vessel scope passed")

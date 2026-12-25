-- Host-independent navigation. No UE objects, inventory or yard services.
local data={}
local state={hull=function(b,k) return b.id..k end,
    read=function(k) return data[k] or 0 end,set=function(k,v) data[k]=v end}
local K=loadfile("src/ShipYard/Scripts/sy_catalog.lua")()
local modules={sy_catalog=K,sy_state=state,sy_storage={mark=function() return 0 end}}
local env=setmetatable({require=function(n) return assert(modules[n],n) end},{__index=_G})
modules.sy_machines={summary=function()return "No integrated machines" end,page=function()return "Unlock at yard level 4."end}
modules.sy_gauges={page=function(b,v,action,lines) return lines[1].label,0 end}
modules.sy_flow={page=function() return "Plumbing",0 end}
modules.sy_structure={page=function() return "Fittings",0 end}
modules.sy_fit={decode=function() end}
modules.sy_kit={}
modules.sy_cradle=assert(loadfile("src/ShipYard/Scripts/sy_cradle.lua","t",env))()
local E=assert(loadfile("src/ShipYard/Scripts/sy_engineering.lua","t",env))()
local b,v={id="main"},{}
local function show(action,expected)
    local title,status,body,value=E.render(b,v,action)
    assert(title:find(expected) and #status>0 and value>=0 and value<=1)
    for row in body:gmatch("[^\n]+") do assert(#row<=52,row) end
    return body
end
assert(show(nil,"Overview"):find("Detailed"))
assert(show("apply","Overview"):find("Compact"))
assert(show("right","Storage"):find("Diesel"))
assert(show("right","Machinery"):find("level 4"))
show("right","Appearance")
show("right","Plumbing")
show("right","Fittings")
assert(show("right","Overview"):find("Compact"))
v={}
assert(show(nil,"Overview"):find("Compact"))
b={id="other"}
assert(show(nil,"Overview"):find("Detailed"))
show("left","Fittings")
print("Engineering navigation and vessel scope passed")

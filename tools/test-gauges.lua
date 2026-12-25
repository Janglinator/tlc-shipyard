-- T09/T10 share the same readings on the helm and in Engineering.
local modules={sy_state={},sy_storage={},sy_reserve={},sy_catalog={}}
local env=setmetatable({require=function(name) return assert(modules[name],name) end},{__index=_G})
local G=assert(loadfile("src/ShipYard/Scripts/sy_gauges.lua","t",env))()

local function check(label,amount,capacity,percent,rate,limit,available,eta)
    local r=G.reading(amount,capacity,percent,rate)
    for field,expected in pairs({limit=limit,available=available,eta=eta}) do
        local actual=r[field]
        assert(actual==expected,("%s %s expected %s, got %s"):format(label,field,expected,actual))
    end
end

-- Signed rates use the same native units as the store, per second.
check("T10 diesel",550,2000,20,-30/60,400,150,"5 min")
check("smaller tank",350,1000,20,-0.5,200,150,"5 min")
check("3600 W draw in Wh",800,2500,20,-3600/3600,500,300,"5 min")
check("no reserve",75,2000,0,-0.25,0,75,"5 min")
check("positive flow",550,2000,20,0.5,400,150,"Filling")
check("no flow",550,2000,20,0,400,150,"Steady")
check("rate unavailable",550,2000,20,nil,400,150,"Estimating")

-- Upgrading capacity can move the threshold above the current stock.
check("threshold",400,2000,20,-0.5,400,0,"At reserve")
check("after refit",550,3000,20,-0.5,600,0,"At reserve")
check("recovering",399,2000,20,0.5,400,0,"At reserve")
check("empty",0,2000,0,nil,0,0,"At reserve")
print("Storage thresholds, available supply and time to reserve passed")

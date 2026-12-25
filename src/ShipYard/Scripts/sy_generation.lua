local roof=require("sy_generation_fit")
local S=require("sy_state")
local G={}
local speed=0

local function wind(weather)
    return math.min(1,math.max(0,weather.CurrentWind.SpeedInKm/60))
end
local function key(b,id) return S.hull(b,"Roof."..id) end
-- The first playtest stored flat-deck slot indices. Fold retired
-- slots onto the first corner, subject to the same clearance check.
local function selected(b,id)
    local n=S.read(key(b,id))
    return n>3 and 1 or n
end
function G.fit(b,r)
    local index=selected(b,r.id)
    local chosen,why=roof.fit(b,r.id,index)
    if not chosen then return false,why end
    return true,nil,chosen
end
function G.install(b,r,index,record)
    local chosen=roof.fit(b,r.id,index)
    if chosen~=index then return false end
    record(key(b,r.id),chosen)
    return true
end
function G.sync(b)
    speed=0
    if not b then roof.sync(nil,0,0) return end
    local solar,turbine=selected(b,"Solar"),selected(b,"Wind")
    roof.sync(b,solar,turbine)
    if turbine>0 and S.read(S.hull(b,"Machine.Wind")..".On")==1 then
        local weather=FindFirstOf("VoyageWeatherSubsystem")
        if weather:IsValid() then speed=wind(weather) end
    end
end
function G.frame(time) roof.frame(time,speed) end
function G.source(b,r)
    local ready,why=roof.ready(b,r.id,selected(b,r.id))
    if not ready then return 0,why or "Check roof clearance" end
    local weather=FindFirstOf("VoyageWeatherSubsystem")
    if not weather:IsValid() then return 0,"Check weather" end
    if r.id=="Wind" then
        local v=wind(weather)
        return v*v,"Waiting for wind"
    end
    local sun=weather:GetSunDirection().Z
    if sun<=0 then return 0,"Waiting for daylight" end
    local shade=math.max(0,math.min(1,weather.CurrentClimate.CloudCoverage))
    return math.min(1,sun)*(1-shade),"Cloud cover"
end
return G

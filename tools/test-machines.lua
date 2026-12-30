-- T11. Rates here are independent Mk II references per game hour.
local cases={
    Desal={Salt=-10000,Battery=-8000,Fresh=10000},
    Air={Battery=-10000,Oxygen=20000},
    Rain={Fresh=1000},
    Solar={Battery=10000},Wind={Battery=10000},
    Refine={Oil=-20000,Battery=-60000,Diesel=10000,Petrol=3600},
    React={Fresh=-5000,CO2=-60000,Battery=-60000,Oxygen=120000,Methane=60000}
}
local b={}
local game={IsValid=function()return true end,HasPendingSaveGame=function(self)return self.saving end}
local weather={IsValid=game.IsValid,CurrentClimate={Precipitation=1,Temperature=30,CloudCoverage=0},
    CurrentWind={SpeedInKm=60},sun=1,GetSunDirection=function(self)return {Z=self.sun} end}
local services={VoyageGameStateSubsystem=game,VoyageWeatherSubsystem=weather}
local data,tanks,writes
local S={
    hull=function(h,id)assert(h==b) return id end,
    check=function()return true end,
    read=function(k)return data[k] or 0 end,
    set=function(k,v)data[k]=v end
}
local deps={
    sy_state=S,sy_storage={resolve=function(h,r)assert(h==b) return tanks[r.id] end},
    sy_generation_fit={fit=function()return 1 end,ready=function()return true end},
    sy_boat=function()return b end,sy_cabinet={ready=function()return true end}
}
local env=setmetatable({
    require=function(n)return assert(deps[n],n) end,
    FindFirstOf=function(n)return assert(services[n],n) end
},{__index=_G})
local function load(name)
    deps[name]=assert(loadfile("src/ShipYard/Scripts/"..name..".lua","t",env))()
    return deps[name]
end
local K,R=load("sy_catalog"),load("sy_recipes")
local reserve=load("sy_reserve")
load("sy_cycle")
load("sy_recovery")
load("sy_generation")
local M=load("sy_machines")

-- The wall and PECO use the same installed switches, independent of
-- display order. Generation continues even when production is paused.
do
    data={Level=6}
    local v={}
    assert(#M.rows(b)==0 and M.page(b,v,"apply",nil,6):find("No integrated machines"))
    assert(data.PauseProduction==nil and v.machine==nil)
    data["Machine.Wind"]=1
    local rows,ids=M.rows(b)
    assert(#rows==1 and ids[1]==9)
    local text=M.page(b,v,nil,nil,6)
    assert(v.machine==9 and text:find("1 of 1") and not text:find("pause"))
    data["Machine.Air"]=1
    rows,ids=M.rows(b)
    assert(table.concat(ids,",")=="3,9,10" and rows[3]=="Pause production")
    assert(M.page(b,v,nil,nil,6):find("2 of 3") and v.machine==9)
    M.page(b,v,"apply",nil,6)
    assert(data["Machine.Wind.On"]==1 and not data["Machine.Air.On"])
    assert(M.page(b,v,"down",nil,6):find("Pause production") and v.machine==10)
    assert(M.page(b,v,"apply",nil,6):find("Resume production") and data.PauseProduction==1)
    assert(M.page(b,v,"down",nil,6):find("1 of 3") and v.machine==3)
    assert(M.page(b,v,"up",nil,6):find("3 of 3") and v.machine==10)
    data["Machine.Air"]=nil
    M.page(b,v,"apply",nil,6)
    assert(v.machine==9 and data["Machine.Wind.On"]==1,"Stale selection changed a switch")
end

local function tank(id)
    local c={amount=5000}
    function c:GetPrimaryResourceType()return id end
    function c:GetResourceAmount(t)assert(t==id) return self.amount end
    function c:GetMaxResourceAmount(t)assert(t==id) return 10000 end
    function c:ForceAddResource(t,n)
        assert(t==id and n>0)
        writes=writes+1
        self.amount=self.amount+n
    end
    function c:RemoveResource(t,n,mode)
        assert(t==id and n>0 and mode==2)
        writes=writes+1
        self.amount=self.amount-n
    end
    return {ModuleComponent=c}
end

for id,rates in pairs(cases) do
    local r=assert(R.byId[id])
    for mark,mult in ipairs({.5,1,2}) do
        M.tick(nil)
        data,tanks,writes={Level=mark+3},{},0
        for _,k in ipairs(K.list) do tanks[k.id]=tank(k.id) end
        local key="Machine."..id
        data[key]=mark-1
        local q=R.quote(r,mark)
        assert(M.allowed(b,r,q))
        for store in pairs(rates) do
            local saved=tanks[store]
            tanks[store]=nil
            assert(not M.allowed(b,r,q))
            tanks[store]=saved
        end
        data[key]=mark
        local now=0
        M.tick(b,now)
        local function step(state)
            now=now+1
            M.tick(b,now)
            local rows,ids=M.rows(b)
            assert(ids[1]==r.index and rows[1]==r.label.."   /   "..state,rows[1])
            local view=M.page(b,{machine=r.index},nil,nil,data.Level)
            local fallback=M.page(b,{machine=r.index,fallback=true},nil,nil,data.Level)
            assert(view:find(r.label.."  "..K.marks[mark].."    /    "..state,1,true),view)
            assert(fallback:find(r.label.."    /    "..state,1,true),fallback)
            if state~="Running" then assert(writes==0,id) end
        end
        step("Off")
        M.toggle(b,r.index)
        if not r.generator then
            M.toggle(b,10)
            step("Paused")
            M.toggle(b,10)
        end
        game.saving=true
        step("Checking")
        game.saving=false
        if id=="Solar" then
            weather.sun=-1
            step("Waiting")
            weather.sun=1
            weather.CurrentClimate.CloudCoverage=1
            step("Waiting")
            weather.CurrentClimate.CloudCoverage=0
        elseif id=="Wind" then
            weather.CurrentWind.SpeedInKm=0
            step("Waiting")
            weather.CurrentWind.SpeedInKm=60
        elseif id=="Rain" then
            weather.CurrentClimate.Precipitation=0
            step("Waiting")
            weather.CurrentClimate.Precipitation=1
            weather.CurrentClimate.Temperature=0
            step("Waiting")
            weather.CurrentClimate.Temperature=30
        end
        for _,k in ipairs(K.list) do
            local n=rates[k.id]
            if n then
                local saved=tanks[k.id]
                tanks[k.id]=nil
                step("Waiting")
                tanks[k.id]=saved
                local c=saved.ModuleComponent
                c.amount=n>0 and 10000 or 0
                step("Waiting")
                c.amount=5000
                if n<0 then
                    assert(reserve.set(b,k,50))
                    step("Waiting")
                    assert(reserve.set(b,k,0))
                end
            end
        end
        if r.generator then M.toggle(b,10) end
        for i=1,60 do step("Running") end
        for store,a in pairs(tanks) do
            local expected=5000+(rates[store] or 0)*mult/60
            assert(math.abs(a.ModuleComponent.amount-expected)<1e-6,id.." "..store)
        end
        writes=0
        M.toggle(b,r.index)
        step("Off")
    end
end
print("Checked 60-second machine rates, all stores, reserves, weather, save, pause and restart")

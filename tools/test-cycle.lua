local data={Level=4}
local ready=true
local S={check=function()return ready end,read=function(k)return data[k] or 0 end,
    hull=function(_,id)return id end,set=function(k,v)data[k]=v end}
local stores,writes={},0
local function tank(id,amount)
    local row={id=id,label=id}
    local c={amount=amount,max=100}
    function c:GetPrimaryResourceType()return 1 end
    function c:GetResourceAmount(t)assert(t==1) return self.amount end
    function c:GetMaxResourceAmount(t)assert(t==1) return self.max end
    function c:RemoveResource(t,n,mode)
        assert(t==1 and mode==2)
        writes=writes+1
        self.amount=self.amount-n*(self.removeScale or 1)
    end
    function c:ForceAddResource(t,n)
        assert(t==1)
        writes=writes+1
        self.amount=self.amount+n*(self.addScale or 1)
        if self.fail then error("Native fault after write") end
    end
    stores[row]={ModuleComponent=c}
    return row,c
end
local deps={sy_state=S,sy_storage={resolve=function(_,r)return stores[r] end}}
local env=setmetatable({require=function(n)return assert(deps[n]) end},{__index=_G})
deps.sy_reserve=assert(loadfile("src/ShipYard/Scripts/sy_reserve.lua","t",env))()
local C=assert(loadfile("src/ShipYard/Scripts/sy_cycle.lua","t",env))()
local battery,power=tank("Battery",21)
local crude,oil=tank("Oil",40)
local diesel,d=tank("Diesel",0)
local petrol,p=tank("Petrol",99)
local _,heat=tank("Heat",3)
local source={c=heat,t=1,label="Heat",amount=4}
local input={{battery,2},{crude,10}}
local output={{diesel,5},{petrol,1},{petrol,1}}
local function blocked(ins,outs,src)
    local ok,why=C.run("boat",ins,outs,src)
    assert(not ok and #why>0 and #why<=33)
    return why
end
assert(blocked(input,output):find("Petrol"))
p.amount=98
assert(blocked(input,output,source):find("Heat"))
assert(deps.sy_reserve.set("boat",battery,20))
assert(blocked(input,output):find("reserve"))
assert(deps.sy_reserve.set("boat",battery,0))
blocked(input,{{{id="Missing",label="Missing"},1}})
blocked(input,{})
blocked(input,{{diesel,0/0}})
blocked({{crude,-5}},output)
blocked(input,{{crude,1}})
ready=false
blocked({},output)
ready=true
assert(writes==0)
local function unchanged()
    assert(power.amount==21 and oil.amount==40 and d.amount==0 and p.amount==98 and heat.amount==3)
end
source.amount=2
oil.removeScale=.5
blocked(input,output)
unchanged()
oil.removeScale=nil
heat.removeScale=.5
blocked(input,output,source)
unchanged()
heat.removeScale=nil
p.addScale=.5
blocked(input,output,source)
unchanged()
p.addScale=nil
p.fail=true
blocked(input,output)
unchanged()
p.fail=false
assert(C.run("boat",input,output))
assert(power.amount==19 and oil.amount==30 and d.amount==5 and p.amount==100)
assert(C.run("boat",{},{{battery,0.25}},source))
assert(heat.amount==1 and power.amount==19.25)
assert(C.run("boat",{},{{battery,1}}))
assert(power.amount==20.25)
print("Cycle preflight, reserves, source limits, rollback, paired credits and restart passed")

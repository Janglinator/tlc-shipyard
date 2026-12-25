local data={Level=1}
local S={read=function(k)return data[k] or 0 end,set=function(k,v)data[k]=v end,
    hull=function(b,k)return b..k end,check=function()return true end}
local a,b={id="Fresh",label="Water"},{id="Salt",label="Brine"}
local function tank()
    local c={amount=405,max=2000,GetPrimaryResourceType=function()return 1 end,
        GetMaxResourceAmount=function(self)return self.max end,
        GetResourceAmount=function(self)return self.amount end,
        RemoveResource=function(self,t,n,mode)assert(mode==2) self.amount=self.amount-n*(self.fault or 1) end,
        ForceAddResource=function(self,t,n)self.amount=self.amount+n end}
    return {ModuleComponent=c}
end
local store={[a]=tank(),[b]=tank()}
local env=setmetatable({require=function(n)
    if n=="sy_state" then return S end
    return {resolve=function(_,r)return store[r]end}
end},{__index=_G})
local R=loadfile("src/ShipYard/Scripts/sy_reserve.lua","t",env)()
assert(not R.set("A",a,20))
data.Level=2
assert(R.set("A",a,20) and R.percent("B",a)==0 and R.percent("A",b)==0)
local x,y=store[a].ModuleComponent,store[b].ModuleComponent
assert(not R.consume("A",{{a,3},{a,3}}) and x.amount==405)
y.fault=.5
assert(not R.consume("A",{{a,5},{b,2}}) and x.amount==405 and y.amount==405)
assert(R.consume("A",{{a,5}}) and x.amount==400)
assert(not R.consume("A",{{a,1}}) and x.amount==400)
x.max=8000
assert(not R.consume("A",{{a,1}}) and x.amount==400 and R.percent("A",a)==20)
assert(R.set("A",a,0) and R.consume("A",{{a,400}}) and x.amount==0)
print("Reserve scope, threshold, repeated inputs and transaction recovery passed")

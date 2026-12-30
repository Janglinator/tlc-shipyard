local data={Level=1}
local b={}
local S={read=function(k)return data[k] or 0 end,hull=function(h,r)assert(h==b)return r end,
    buy=function(k,cost,check)
        local ok,why=check()
        if not ok then return false,why end
        assert(not data[k] and #cost==4)
        data[k]=1
        return true
    end}
local r={id="Battery",label="Battery"}
local water={id="Fresh",label="Fresh water"}
local tank={}
local modules={sy_state=S,sy_mount={read=function()end},sy_reel={},sy_catalog={},sy_boat=function()return b end,
    sy_yard={berth=function()return "READY",b end},sy_storage={resolve=function(_,x) if r==x then return tank end end}}
local env=setmetatable({require=function(n)return assert(modules[n])end},{__index=_G})
local P=loadfile("src/ShipYard/Scripts/sy_flow.lua","t",env)()
assert(not P.allowed(b,r))
data.Level=2
assert(P.allowed(b,r) and not P.allowed(b,water))
assert(P.quote(r).rate=="500 kW" and P.quote(water).rate=="10 L/s")
local function order(near)
    return P.buy(b,r,function()return near end,{animate=function(_,_,a) assert(a==tank) end},0)
end
order(false)
assert(not P.owned(b,r))
order(true)
assert(P.owned(b,r) and not P.allowed(b,r) and not P.owned(b,water))
assert(P.canPlace(b,r,1) and not P.canPlace(b,r,2))
assert(not P.canPlace(b,water,1) and not P.canPlace(b,water,2))
assert(not P.place(b,r,3,{}))
data.Level=1
assert(not P.canPlace(b,r,1) and not P.canPlace(b,r,2))
print("Ship-side branch eligibility, duplicate and level gates passed")

local paid,slot,obstruction,fail=false,0,nil,false
local created,removed=0,0
local S={check=function()return true end,hull=function()return "Step"end,
    read=function()return slot end,set=function(k,n)assert(k=="Step" and not fail) slot=n end}
local a
local step={build=function()
        created=created+1
        a={on=true,IsValid=function()return true end}
        return a
    end,
    visible=function(actor,on)actor.on=on return true end,
    remove=function(actor)actor.on=false removed=removed+1 return true end,
    blocker=function()return obstruction end}
local K={list={{stock=0}}}
local F={scan=function()return {index=3}end,station=function(i)return {name="Port "..i,index=i}end}
local deps={sy_step=step,sy_fit=F,sy_policy={},sy_state=S,sy_catalog=K,
    sy_storage={resolve=function()return nil end,mark=function()return paid and 1 or 0 end}}
local env=setmetatable({require=function(n)return deps[n]end,
    FindFirstOf=function()return {HasPendingSaveGame=function()return false end}end},{__index=_G})
local function reload()return loadfile("src/ShipYard/Scripts/sy_structure.lua","t",env)()end
local H=reload()
local function select(v,...)
    local out
    for _,action in ipairs({...})do out=H.page("ship",v,action,K.list) end
    return out
end
select({},"apply","apply","down","apply")
assert(slot==0 and created==0)
paid=true
select({},"apply","apply","apply")
assert(slot==0 and created==0)
select({},"apply","apply","down","apply")
assert(slot==3 and created==1 and a.on)
H=reload()
H.sync("ship")
H.sync("ship")
assert(created==2 and a.on)
local v={}
select(v,"apply","down")
obstruction="Workbench"
assert(select(v,"apply"):find("Port 3 / Workbench") and a.on)
obstruction=nil
select(v,"apply")
assert(v.review and not v.review.confirm and slot==3)
select(v,"apply")
assert(slot==3 and removed==0)
fail=true
select({},"apply","down","apply")
assert(a.on and slot==3)
fail=false
select({},"apply","apply")
assert(slot==3)
select({},"apply","down","apply","apply")
assert(not a.on and slot==0 and removed==1)
H.sync("ship")
assert(created==2 and removed==1)
print("Service step entitlement, cancel, retry, rollback, removal and reload passed")

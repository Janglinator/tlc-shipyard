-- Real purchase journal, disposable inventory and two persistent vessel IDs.
local function yes() return true end
local hull={VoyagePersistentActor={PersistentUniqueId=510}}
local other={VoyagePersistentActor={PersistentUniqueId=511}}
local boat,berthed,supported,near=hull,hull,true,true
local state={["ShipYard.Schema"]=1,["ShipYard.Pinned"]=38,["ShipYard.Level"]=6}
local balance,work={},0
local bag={IsValid=yes}
function bag:GetNumItems(id) return balance[id] or 0 end
function bag:RemoveItem(id,n) balance[id]=balance[id]-n end
function bag:AddItem(id,stack) balance[id]=balance[id]+stack.ItemCount end
local quest={IsValid=yes}
function quest:GetQuestVariable(k,fallback) return state[k] or fallback end
function quest:SetQuestVariable(k,v) state[k]=v end
local objects={
    VoyageQuestSubsystem=quest,
    VoyageGameStateSubsystem={IsValid=yes,HasPendingSaveGame=function() return false end},
    PlayerController={K2_GetPawn=function() return {IsValid=yes,WeightInventory=bag} end}
}
local hullOrders={Hull=true,Armor=true,Stabilizer=true}
local modules={
    sy_boat=function() return boat end,
    sy_yard={berth=function() return "Berth",berthed end},
    sy_drive={supported=function(b,id)
        assert(b==hull and type(id)=="string" and not hullOrders[id])
        return supported,"Engine unavailable"
    end},
    sy_hull={reinforce=function() end,supported=function(b,id)
        assert(b==hull and hullOrders[id])
        return supported,"Hull unavailable"
    end}
}
local env=setmetatable({
    require=function(name) return assert(modules[name],name) end,
    FName=tostring,FindFirstOf=function(id) return assert(objects[id]) end
},{__index=_G})
local function read(name)
    return assert(loadfile("src/ShipYard/Scripts/"..name..".lua","t",env))()
end
local S=read("sy_state")
modules.sy_state=S
S.asset=function(id) return id end
local H=read("sy_handling")
local site={animate=function(time,b,target)
    assert(time==15 and b==hull and target==hull and S.check())
    work=work+1
end}
for i,r in ipairs(H.list) do
    local q=assert(H.quote(r,1))
    assert(#q.cost>0 and #q.cost<=6 and q.rate and q.hint and not H.quote(r,2))
    assert(H.mark(hull,r)==0 and H.mark(hull,r.id)==0 and H.mark(other,r)==0)
    for _,p in ipairs(q.cost) do
        assert(p[2]>0 and (balance[p[1]] or 0)==0)
        balance[p[1]]=p[2]
    end
    local function buy(bill)
        return H.buy(hull,r,function() return near end,site,15,bill or q)
    end
    S.set("Level",q.level-1)
    assert(not H.allowed(hull,r,q))
    buy()
    S.set("Level",q.level)
    assert(H.allowed(hull,r,q))
    supported=false
    assert(not H.allowed(hull,r,q))
    buy()
    supported=true
    boat=other
    buy()
    boat=hull
    berthed=nil
    buy()
    berthed=hull
    near=false
    buy()
    near=true
    buy(H.quote(H.list[i%#H.list+1],1))
    assert(H.mark(hull,r)==0 and work==i-1 and S.check())
    for _,p in ipairs(q.cost) do assert(balance[p[1]]==p[2]) end
    local last=q.cost[#q.cost]
    balance[last[1]]=last[2]-1
    buy()
    assert(work==i-1 and H.mark(hull,r)==0)
    balance[last[1]]=last[2]
    buy()
    assert(work==i and H.mark(hull,r)==1 and H.mark(other,r)==0)
    for _,p in ipairs(q.cost) do assert(balance[p[1]]==0) balance[p[1]]=p[2] end
    buy()
    assert(work==i and S.check() and not H.allowed(hull,r,q))
    for _,p in ipairs(q.cost) do assert(balance[p[1]]==p[2]) balance[p[1]]=0 end
end
H=read("sy_handling")
for _,r in ipairs(H.list) do assert(H.mark(hull,r.id)==1 and H.mark(other,r)==0) end
assert(S.read("Pinned")==38)
print("Checked handling orders, gates, support, revalidation, exact bills, duplicate rejection and reload")

-- Use the real journal and order service, with native peripherals stubbed.
local b={VoyagePersistentActor={PersistentUniqueId=19}}
local other={VoyagePersistentActor={PersistentUniqueId=20}}
local vars,bag={},{}
local function yes() return true end
local quest={IsValid=yes}
function quest:GetQuestVariable(id) return vars[id] or 0 end
function quest:SetQuestVariable(id,v) vars[id]=v end
local known={}
local state={IsValid=yes,HasSkill=function(_,s)return known[s.id] end}
local actors={VoyagePlayerState=state,VoyageQuestSubsystem=quest,
    VoyageGameStateSubsystem={IsValid=yes,HasPendingSaveGame=function()return false end}}
local api={FName=function(s)return s end,FindFirstOf=function(id)return actors[id] end,
    StaticFindObject=function(s)return {IsValid=yes,id=s:match("_Addon_500%.") and 2 or 1} end}
setmetatable(api,{__index=_G})
local function loadmod(id)
    return assert(loadfile("src/ShipYard/Scripts/sy_"..id..".lua","t",api))()
end
local S=loadmod("state")
function S.asset(id) return id end
function S.bag() return bag end
local spent=0
function bag:GetNumItems(id) return self[id] or 100 end
function bag:RemoveItem(id,n) self[id]=self:GetNumItems(id)-n spent=spent+n end
function bag:AddItem(id,row) self[id]=self:GetNumItems(id)+row.ItemCount spent=spent-row.ItemCount end
local blocked,fail,undo,shown=false,false,0,0
local room={}
function room.ready(h,id,fresh)
    assert(h==b)
    if blocked and fresh then return false,"Crossing cable" end
    return true
end
function room.install(h,id)
    assert(h==b)
    return function(record)
        assert(S.read("Pending")==1)
        if id=="Med" then record("medId",1) end
        return not fail
    end,function() undo=undo+1 return true end
end
local berthed=b
local modules={sy_state=S,sy_moonpool=room,sy_boat=function()return b end,
    sy_yard={berth=function()return "OK",berthed end}}
function api.require(id) return assert(modules[id],id) end
local O=loadmod("moon_order")
local function order(id)
    return O.quote(O.byId[id],O.mark(b,id)+1)
end
local function buy(q)
    local result=O.buy(b,q.resource,yes,{animate=function()shown=shown+1 end},0,q)
    assert(S.read("Pending")==0)
    return result
end
S.set("Level",1)
local q=order("Room")
assert(buy(q)=="Needs yard level 2")
S.set("Level",2)
for _,id in ipairs({"Power","Med","Sonar"})do assert(buy(order(id))=="Fit moonpool first") end
berthed=other
assert(buy(q)=="Recheck berth")
berthed=b
blocked=true
assert(buy(q)=="Crossing cable")
blocked=false
bag.Plastic=0
buy(q)
assert(spent==0 and shown==0 and undo==0 and O.mark(b,"Room")==0)
bag.Plastic=nil
q.cost={} -- the purchase must still debit the canonical bill
assert(buy(q)=="Moonpool installed" and spent==82)
assert(buy(q)=="Refresh order" and O.mark(other,"Room")==0)
assert(not order("Room") and buy(order("Power"))=="Dive power installed")
fail=true
buy(order("Med"))
assert(undo==1 and S.read("medId")==0 and O.mark(b,"Med")==0 and spent==101)
fail=false
assert(buy(order("Med"))=="Heal station installed" and S.read("medId")==1)
assert(buy(order("Sonar"))=="Learn Scan-50 Sonar")
known[1]=true
local first=order("Sonar")
assert(buy(first)=="Dive sonar Mk I installed")
assert(buy(first)=="Refresh order" and buy(order("Sonar"))=="Learn Deep Scan-500")
known[2]=true
assert(buy(order("Sonar"))=="Dive sonar Mk II installed")
assert(buy(order("Sonar"))=="Needs yard level 4")
S.set("Level",4)
assert(buy(order("Sonar"))=="Dive sonar Mk III installed")
assert(not order("Sonar") and O.range(1)==100 and O.range(2)==500 and O.range(3)==900)
assert(spent==121 and shown==6 and O.mark(other,"Sonar")==0)
print("Checked moonpool payments, rollback, stale orders, skills and independent hull marks")

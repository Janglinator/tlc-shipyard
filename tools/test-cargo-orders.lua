-- The real order and journal with a simulated native hold. Failing an
-- installation after payment must restore both the old capacity and parts.
local function yes() return true end
local ship={VoyagePersistentActor={PersistentUniqueId=53}}
local other={VoyagePersistentActor={PersistentUniqueId=54}}
local current,docked,near,clear,saving,fail=ship,ship,true,true,false,false
local learned,available=false,true
local skill={IsValid=function() return available end,Unlock={Cost=1},Name={ToString=function()return "Durapack" end}}
local stock,save={},{}
local bag={IsValid=yes}
function bag:GetNumItems(id) return stock[id] or 0 end
function bag:RemoveItem(id,n) stock[id]=stock[id]-n end
function bag:AddItem(id,row) stock[id]=stock[id]+row.ItemCount end
local game={IsValid=yes}
function game:K2_GetPawn() return {IsValid=yes,WeightInventory=bag} end
function game:HasSkill(s) assert(s==skill) return learned end
function game:GetQuestVariable(id,default) return save[id] or default end
function game:SetQuestVariable(id,x) save[id]=x end
function game:HasPendingSaveGame() return saving end
local jobs,capacity,undos=0,0,0
local site={animate=function(t,b,target)
    assert(t==12 and b==ship and target==ship)
    jobs=jobs+1
end}
local O
local modules={
    sy_boat=function() return current end,
    sy_yard={berth=function() return "",docked end},
    sy_cargo={
        supported=function(b,i)
            assert(b==ship and i==O.mark(ship)+1)
            return clear,"Blocked"
        end,
        install=function(b,i)
            local old=capacity
            return function(record)
                assert(b==ship and old==O.capacity(i-1))
                capacity=O.capacity(i)
                record("TestMount",i)
                return not fail
            end,function() undos=undos+1 capacity=old return true end
        end
    }
}
local env=setmetatable({
    StaticFindObject=function(path)
        assert(path=="/Game/Data/Assets/Skill/Utility/Containers/DA_Skill_Engineering_Storage_Container.DA_Skill_Engineering_Storage_Container")
        return skill
    end,
    FName=tostring,FindFirstOf=function() return game end,
    require=function(id) return assert(modules[id],id) end
},{__index=_G})
local function loadModule(name)
    modules[name]=assert(loadfile("src/ShipYard/Scripts/"..name..".lua","t",env))()
    return modules[name]
end
local S=loadModule("sy_state")
S.asset=function(id) return id end
local base=S.hull(ship,"Cargo")
local steps=base..".Steps"
local labels={"Mk I","Mk II","Mk III","Mk IV","Mk V","Mk VI","Expansion 1","Expansion 2","Expansion 3"}
local sizes={100,250,400,600,800,1200,1600,2000,2400}
S.set("Pinned",45)
for i,label in ipairs(labels) do
    local level=math.min(i,6)
    O=loadModule("sy_cargo_order")
    local r=O.list[1]
    local q=assert(O.quote(r,i))
    assert(q.level==level and q.before==capacity and q.total==sizes[i])
    assert(O.label(i)==label and q.label==label)
    assert(q.rate:find(q.total.." kg",1,true) and q.total==O.capacity(i))
    local n=({2,3,3,4,4,8})[i] or 8
    assert(q.cost[1][1]=="AlloyFrame" and q.cost[1][2]==n)
    assert(q.cost[2][1]=="DisplayScreen" and q.cost[2][2]==(i<6 and 1 or 2))
    if i<=6 then
        assert(q.title=="Cargo hold "..label and #q.cost==3)
        assert(q.cost[3][1]=="ConnectorPorts" and q.cost[3][2]==q.cost[2][2])
    else
        assert(q.title=="Cargo expansion "..(i-6) and #q.cost==2 and q.total-q.before==400)
    end
    local function buy(order) O.buy(ship,r,function()return near end,site,12,order or q) end
    local function check(mark)
        assert(O.mark(ship)==mark and O.mark(other)==0 and capacity==O.capacity(mark))
        assert(S.read(steps)==mark and S.read(base)==0)
        assert(S.read("TestMount")==mark and S.check() and jobs==mark)
        for _,row in ipairs(q.cost) do assert(stock[row[1]]==(1+i-mark)*row[2]) end
    end
    for _,row in ipairs(q.cost) do
        assert(math.type(row[2])=="integer" and row[2]>0)
        stock[row[1]]=row[2]*2
    end
    S.set("Level",level-1)
    buy()
    check(i-1)
    S.set("Level",level)
    buy(O.quote(r,i+1))
    check(i-1)
    if i==1 then
        local ok,why=O.allowed(ship,r,q)
        assert(not ok and why:find("Durapack") and why:find("1 SP"))
        buy()
        available=false buy() available=true
        check(0)
        learned=true
    else
        -- A loaded hold remains upgradeable even if the skill is unavailable.
        learned,available=false,false
    end
    clear=false buy() clear=true
    docked=other buy() docked=ship
    current=other buy() current=ship
    near=false buy() near=true
    saving=true buy() saving=false
    local id,n=table.unpack(q.cost[1])
    stock[id]=n-1 buy() stock[id]=n*2
    fail=true buy() fail=false
    assert(undos==i)
    check(i-1)
    -- A modified quote must never let a buyer bypass the fixed bill.
    local edited=O.quote(r,i)
    edited.cost[1][2]=0
    edited.cost[2]=nil
    buy(edited)
    check(i)
    buy()
    check(i)
end
O=loadModule("sy_cargo_order")
assert(O.mark(ship)==9 and S.read("Pinned")==45)

-- Load each original mark. Browsing must not rewrite the old hull key.
-- A failed first payment must restore both the mapped mark and inventory.
for old,stage in ipairs({1,3,5,6}) do
    save={}
    S.set(base,old)
    S.set("Level",6)
    capacity=O.capacity(stage)
    assert(O.mark(ship)==stage and O.legacy(old)==stage)
    assert(O.label(O.mark(ship))==labels[stage] and capacity==sizes[stage])
    assert(capacity>=({25,100,400,1200})[old])
    local r=O.list[1]
    local q=assert(O.quote(r,stage+1))
    for _,part in ipairs(q.cost) do stock[part[1]]=part[2] end
    assert(not save["ShipYard."..steps])
    fail=true
    O.buy(ship,r,yes,site,12,q)
    fail=false
    assert(O.mark(ship)==stage and S.read(steps)==0 and S.check() and capacity==q.before)
    for _,part in ipairs(q.cost) do assert(stock[part[1]]==part[2]) end
    O.buy(ship,r,yes,site,12,q)
    O=loadModule("sy_cargo_order")
    assert(O.mark(ship)==stage+1 and capacity==q.total and S.read(base)==old and S.read(steps)==1)
    for _,part in ipairs(q.cost) do assert(stock[part[1]]==0) end
end

-- Far beyond practical play, stop before the first inexact native float.
local r=O.list[1]
S.set(steps,671084)
local last=O.quote(r,O.mark(ship)+1)
assert(last.total==268435200 and last.total-last.before==400)
assert(string.unpack("f",string.pack("f",last.total))==last.total)
assert(string.unpack("f",string.pack("f",last.total+400))~=last.total+400)
capacity=last.before
stock.AlloyFrame,stock.DisplayScreen=16,4
O.buy(ship,r,yes,site,12,last)
assert(capacity==last.total and not O.quote(r,last.mark+1))
O.buy(ship,r,yes,site,12,{kind="cargo",mark=last.mark+1,resource=r})
assert(stock.AlloyFrame==8 and stock.DisplayScreen==2 and O.mark(ship)==last.mark)
for _,bad in ipairs({-1,671086,math.maxinteger}) do
    S.set(steps,bad)
    assert(O.mark(ship)==-1 and not O.quote(r,O.mark(ship)+1))
end
S.set(steps,0)
S.set(base,5)
assert(O.mark(ship)==-1)
print("Checked six cargo stages, repeat purchases, legacy saves, native precision, fit, berth, refunds and duplicate payment")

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
loadModule("sy_catalog")
S.set("Pinned",45)
for i,level in ipairs({1,3,5,6}) do
    O=loadModule("sy_cargo_order")
    local r=O.list[1]
    local q=assert(O.quote(r,i))
    assert(q.level==level and q.before==capacity and q.total==({25,100,400,1200})[i])
    assert(q.rate:find(q.total.." kg",1,true) and q.total==O.capacity(i))
    local function buy(order) O.buy(ship,r,function()return near end,site,12,order or q) end
    local function check(mark)
        assert(O.mark(ship)==mark and O.mark(other)==0 and capacity==O.capacity(mark))
        assert(S.read("TestMount")==mark and S.check() and jobs==mark)
        for _,row in ipairs(q.cost) do assert(stock[row[1]]==(1+i-mark)*row[2]) end
    end
    for _,row in ipairs(q.cost) do
        assert(math.type(row[2])=="integer" and row[2]>0)
        stock[row[1]]=row[2]*2
    end
    S.set("Level",level-1)
    buy()
    S.set("Level",level)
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
    buy({kind=q.kind,mark=i,resource=r,cost={}})
    check(i)
    buy()
    check(i)
end
O=loadModule("sy_cargo_order")
assert(O.mark(ship)==4 and not O.quote(O.list[1],5) and S.read("Pinned")==45)
print("Checked Durapack skill, four cargo marks, fit and berth loss, refunds, duplicate payment and hull-specific reload")

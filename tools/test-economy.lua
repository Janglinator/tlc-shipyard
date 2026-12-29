-- T07, T08 and T11. Run with Lua 5.4 from the repository root.
-- Buy each finite upgrade at first eligibility and sample two repeat
-- orders separately. Isolate prices from travel and inventory weight.
local stock,save,done={}, {["ShipYard.Level"]=1,["ShipYard.Schema"]=1}, {}
local function yes() return true end
local bag={IsValid=yes}
function bag:GetNumItems(id) return stock[id] or 0 end
function bag:RemoveItem(id,n) stock[id]=stock[id]-n end
local quests={IsValid=yes}
function quests:GetQuestVariable(id,fallback) return save[id] or fallback end
function quests:SetQuestVariable(id,v) save[id]=v end
function quests:GetQuestByPrimaryAssetId(id)
    return {name=id.PrimaryAssetName,IsValid=yes}
end
function quests:IsQuestsCompletedIdGameProgress(_,asset) return done[asset.name] end
local objects={
    VoyageQuestSubsystem=quests,
    PlayerController={K2_GetPawn=function() return {WeightInventory=bag,IsValid=yes} end},
    VoyageGameStateSubsystem={IsValid=yes,HasPendingSaveGame=function() return false end}
}
local mods={sy_boat={},sy_storage={},sy_mount={},sy_trunk_fit={},sy_cycle={}}
local env=setmetatable({FName=tostring,FindFirstOf=function(id)return assert(objects[id]) end,
    require=function(id)return assert(mods[id],id) end},{__index=_G})
local function read(name)
    local id="sy_"..name
    mods[id]=assert(loadfile("src/ShipYard/Scripts/"..id..".lua","t",env))()
    return mods[id]
end
local S=read("state")
S.asset=function(id) return id end
local cargo=read("cargo_order")
local moon=read("moon_order")
local K,L,R=read("catalog"),read("levels"),read("recipes")
local reel=read("reel")
local flow,trunk,wireless,H=read("flow"),read("trunk"),read("wireless"),read("handling")

-- Yard, tanks, distribution, production, running gear, cargo, moonpool, orders.
local expected={
    {0,77,0,0,0,4,0,10}, {7,0,81,0,0,5,117,16}, {14,135,0,0,42,5,0,14},
    {22,0,144,136,29,6,4,23}, {36,333,59,182,42,6,0,23}, {54,638,26,271,0,12,0,21}
}
local cumulative={81,291,487,828,1486,2487}
local order={"CU4_Gyro_Lost_Blueprints","CU5_Dumpster","CU8_Player_Portal","CU5_5_WayofFluids"}
local total,orders,largest=0,0,0
local caps={}
for level=1,6 do
    local stage={0,0,0,0,0,0,0,0}
    local function charge(group,id,q)
        if q.level~=level then return end
        local pieces=0
        for _,part in ipairs(q.cost) do
            local item,n=table.unpack(part)
            assert(n>0 and bag:GetNumItems(item)==0)
            stock[item]=n
            pieces=pieces+n
        end
        if group==1 then
            assert(L.purchase(level,yes))
        else
            local mark=q.mark or 1
            -- Missing one rare part must leave the mark and every other
            -- stack intact, even when the missing item is last in the quote.
            if id=="Machine.Refine" or id=="Machine.React" then
                for _,missing in ipairs({"IsotopeStabilizer","StorageMatrix"}) do
                    assert(stock[missing]==(mark==3 and 2 or 1))
                    stock[missing]=stock[missing]-1
                    local ok,why=S.buy(id,q.cost,yes,nil,nil,mark-1,mark)
                    assert(not ok and why=="Missing "..missing)
                    assert(S.check() and S.read(id)==mark-1)
                    stock[missing]=stock[missing]+1
                    for _,part in ipairs(q.cost) do assert(stock[part[1]]==part[2]) end
                end
            end
            assert(S.buy(id,q.cost,function()return S.read("Level")==level end,nil,nil,mark-1,mark))
        end
        for _,part in ipairs(q.cost) do assert(stock[part[1]]==0) end
        if pieces>=113 then assert(id=="Oxygen" and q.mark==4) end
        largest=math.max(largest,pieces)
        stage[group]=stage[group]+pieces
        stage[8]=stage[8]+1
        orders,total=orders+1,total+pieces
    end
    if level>2 then
        assert(L.credit(objects.PlayerController)==level-3)
        done["DA_Quest_"..order[level-2]]=true
    end
    assert(L.credit(objects.PlayerController)==math.max(0,level-2))
    if level>1 then charge(1,"Level",{level=level,cost=L.cost(level)}) end
    for _,r in ipairs(K.list) do
        for mark=1,4 do
            local q=K.quote(r,mark)
            if q.level==level then
                assert(K.allowed(q,S.read(r.id),level,true,true))
                if mark==1 then assert((q.total-q.before)*4==r.unit) end
                charge(2,r.id,q)
                caps[r.id]=q.total
            end
        end
        charge(3,"Flow."..r.id,flow.quote(r))
        charge(3,"Reel."..r.id,reel.quote(r))
    end
    for _,svc in ipairs({trunk,wireless}) do
        local r=svc.list[1]
        charge(3,r.id,svc.quote(r,1))
    end
    for _,r in ipairs(R.list) do
        for mark=1,3 do
            local q=R.quote(r,mark)
            if level==q.level then
                for id,rate in pairs(r.outputs) do
                    assert(caps[id]>0 and R.amount(rate,mark,3600)==rate*({.5,1,2})[mark])
                end
                for id in pairs(r.inputs) do assert(caps[id]>0) end
                charge(4,"Machine."..r.id,q)
            end
        end
    end
    for _,r in ipairs(H.list) do charge(5,r.id,H.quote(r,1)) end
    charge(6,"Cargo.Steps",cargo.quote(cargo.list[1],level))
    for _,r in ipairs(moon.list) do
        for mark=1,r.id=="Sonar" and 3 or 1 do
            local q=moon.quote(r,mark)
            if q.level==level and r.id~="Room" then assert(S.read("Moonpool.Room")==1) end
            charge(7,"Moonpool."..r.id,q)
        end
    end
    for i,n in ipairs(expected[level]) do
        assert(stage[i]==n,("Level %d column %d expected %d got %d"):format(level,i,n,stage[i]))
    end
    assert(total==cumulative[level])
    if level==6 then
        assert(largest==113 and orders==107)
        for n=1,2 do
            local q=cargo.quote(cargo.list[1],6+n)
            assert(q.total==1200+n*400 and q.before==q.total-400)
            charge(6,"Cargo.Steps",q)
            assert(total==2487+n*10 and orders==107+n)
        end
    end
    -- Full inputs, 20% electricity reserve, empty outputs. Determine
    -- the first storage limit for an uninterrupted Sabatier run.
    if level>=4 then
        local r,m=R.byId.React,level-3
        local seconds=caps.Oxygen/R.amount(r.outputs.Oxygen,m,1)
        assert(math.abs(seconds-({540,1080,1350})[m])<1e-6)
        assert(R.amount(r.outputs.Methane,m,seconds)<caps.Methane)
        for id,rate in pairs(r.inputs) do
            assert(R.amount(rate,m,seconds)<caps[id]*(id=="Battery" and .8 or 1))
        end
    end
end
assert(largest==113 and S.check())
print("Checked 107 orders for 2487 pieces, two extra cargo orders for 20 pieces, 113-piece peak and gas limits")

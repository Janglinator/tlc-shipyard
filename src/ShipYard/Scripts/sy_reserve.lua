-- Native balancing, manual transfers and propulsion do not consult these
-- settings. All automatic ShipYard input debits go through R.consume.
local S=require("sy_state")
local D=require("sy_storage")
local R={}
local function key(b,r) return S.hull(b,r.id)..".Reserve" end
function R.percent(b,r)
    if S.read("Level")<2 then return 0 end
    local p=S.read(key(b,r))
    assert(p>=0 and p<=100,"Invalid reserve")
    return p
end
function R.set(b,r,p)
    if S.read("Level")<2 or not D.resolve(b,r) then return false end
    assert(math.type(p)=="integer" and p>=0 and p<=100)
    S.set(key(b,r),p)
    return true
end

-- Inputs are {catalog row, native amount} pairs. Preflight the whole
-- cycle, including repeated inputs, before the first game-thread write.
function R.consume(b,inputs)
    assert(S.check())
    local bill,byId={},{}
    for _,input in ipairs(inputs) do
        local r,n=table.unpack(input)
        assert(n>0 and n<math.huge)
        local row=byId[r.id]
        if not row then
            local a=D.resolve(b,r)
            if not a then return false,"Install "..r.label end
            local c=a.ModuleComponent
            local t=c:GetPrimaryResourceType()
            row={c=c,t=t,label=r.label,before=c:GetResourceAmount(t),need=0,
                limit=c:GetMaxResourceAmount(t)*R.percent(b,r)/100}
            bill[#bill+1]=row
            byId[r.id]=row
        end
        row.need=row.need+n
        if row.before-row.need<row.limit then return false,r.label.." / Refill or lower reserve" end
    end
    local attempted=0
    local function debit()
        for i,x in ipairs(bill) do
            if x.c:GetResourceAmount(x.t)~=x.before then return false end
            attempted=i
            x.c:RemoveResource(x.t,x.need,2) -- Transfer, without player efficiency perks
            local after=x.c:GetResourceAmount(x.t)
            if after<x.limit or math.abs(x.before-after-x.need)>.000001 then return false end
        end
        return true
    end
    local ok,done=pcall(debit)
    if ok and done then return true end
    for i=attempted,1,-1 do
        local x=bill[i]
        local loss=x.before-x.c:GetResourceAmount(x.t)
        if loss>0 then x.c:ForceAddResource(x.t,loss) end
        assert(math.abs(x.before-x.c:GetResourceAmount(x.t))<.000001,"Check input recovery")
    end
    return false,"Input changed / Check supplies"
end
return R

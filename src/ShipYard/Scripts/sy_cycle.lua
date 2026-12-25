-- One synchronous game-thread transaction. Never keep actor references or a
-- partial batch between ticks. Amounts are in the tank's native Wh or litres.
local storage=require("sy_storage")
local reserve=require("sy_reserve")
local C={}

local function positive(n)
    return type(n)=="number" and n>0 and n<math.huge
end

local function snapshot(c,t,label,n)
    assert(positive(n))
    local before=c:GetResourceAmount(t)
    assert(before>=0 and before<math.huge)
    return {c=c,t=t,label=label,n=n,before=before}
end

local function close(actual,wanted)
    return math.abs(actual-wanted)<=1e-7
end

local function restore(x)
    local delta=x.c:GetResourceAmount(x.t)-x.before
    if delta>0 then x.c:RemoveResource(x.t,delta,2)
    elseif delta<0 then x.c:ForceAddResource(x.t,-delta) end
    return close(x.c:GetResourceAmount(x.t),x.before)
end

local function execute(b,inputs,outputs,source,touched)
    assert(b and inputs~=outputs and #outputs>0)
    local byId,credits,charges={},{},{}
    -- Coalesce repeated destinations before checking space. Cycles never
    -- spend a product from the same cycle or overflow one side of a pair.
    for _,list in ipairs({outputs,inputs}) do
        for _,pair in ipairs(list) do
            local r,n=pair[1],pair[2]
            assert(positive(n))
            local x=byId[r.id]
            if x then
                assert(x.list==list and positive(x.n+n))
                x.n=x.n+n
            else
                if list==outputs and pair.receiver then
                    -- Wireless credits a verified native load's 0 (electric)
                    -- buffer, which need not be its primary resource.
                    x=snapshot(pair.receiver,0,r.label,n)
                else
                    local a=storage.resolve(b,r)
                    if not a then return false,"Install "..r.label end
                    local c=a.ModuleComponent
                    x=snapshot(c,c:GetPrimaryResourceType(),r.label,n)
                end
                x.list=list
                byId[r.id]=x
                local target=list==outputs and credits or charges
                target[#target+1]=x
            end
        end
    end
    for _,x in ipairs(credits) do
        local capacity=x.c:GetMaxResourceAmount(x.t)
        assert(positive(capacity))
        if x.before+x.n>capacity then return false,"Make room for "..x.label end
    end
    local extra
    if source then
        extra=snapshot(source.c,source.t,source.label,source.amount)
        if extra.before<extra.n then return false,"Waiting for "..extra.label end
    end

    for _,x in ipairs(charges) do touched[#touched+1]=x end
    local paid,why=reserve.consume(b,inputs)
    if not paid then return false,why end
    if extra then
        if extra.c:GetResourceAmount(extra.t)~=extra.before then return false,"Source changed" end
        touched[#touched+1]=extra
        extra.c:RemoveResource(extra.t,extra.n,2)
        if not close(extra.c:GetResourceAmount(extra.t),extra.before-extra.n) then
            return false,"Check "..extra.label
        end
    end
    for _,x in ipairs(credits) do
        if x.c:GetResourceAmount(x.t)~=x.before then return false,"Output changed" end
        touched[#touched+1]=x
        x.c:ForceAddResource(x.t,x.n)
        if not close(x.c:GetResourceAmount(x.t),x.before+x.n) then
            return false,"Check "..x.label
        end
    end
    return true
end

function C.run(b,inputs,outputs,source)
    local touched={}
    local ok,done,why=pcall(execute,b,inputs,outputs,source,touched)
    if ok and done then return true end
    local recovered=true
    for i=#touched,1,-1 do
        local good,restored=pcall(restore,touched[i])
        if not good or not restored then recovered=false end
    end
    if not recovered then return false,"Cycle failed / Restore backup" end
    if not ok then return false,"Check machine connections" end
    return false,why:gsub(" / Refill or lower reserve"," / Refill or unreserve"):sub(1,33)
end
return C

local S=require("sy_state")
local D=require("sy_storage")
local K=require("sy_catalog")
local F=require("sy_fit")
local step=require("sy_step")
local policy=require("sy_policy")
local H={}
local current
local function key(b) return S.hull(b,"Step") end
local function entitled(b)
    for _,r in ipairs(K.list) do
        if r.stock==0 and D.mark(b,r)>0 then return true end
    end
    return false
end

-- Rebuild at the recorded station only. Gear resting on top must not
-- cause a new station to be selected or its support to be discarded.
function H.sync(b)
    if not b then return end
    if current and (not current.actor:IsValid() or current.b~=b) then current=nil end
    local index=S.read(key(b))
    if index==0 then return end
    assert(index>=1 and index<=22 and entitled(b),"Check service step")
    if not current then
        local actor=step.build(b,F.station(index))
        current={actor=actor,index=index,b=b}
    end
end

local function commit(b,q)
    local field=key(b)
    if not S.check() or not entitled(b) or S.read(field)~=q.old or q.b~=b then return "Review again" end
    if FindFirstOf("VoyageGameStateSubsystem"):HasPendingSaveGame() then return "Saving / Retry" end
    local f=F.station(q.index)
    local actor=current and current.actor
    if q.old~=0 then
        if not actor or actor~=q.actor or not actor:IsValid() or current.index~=q.old
            or q.index~=q.old then return "Check step" end
    elseif current then return "Review again" end
    local why=step.blocker(b,f,actor)
    if why then return f.name.." / "..why end
    if actor then
        if not step.visible(actor,false) then
            step.visible(actor,true)
            return "Check step collision"
        end
        if not pcall(S.set,field,0) then
            step.visible(actor,true)
            return "Save failed / Step retained"
        end
        if not step.remove(actor) then
            S.set(field,q.old)
            step.visible(actor,true)
            return "Cannot stow / Step retained"
        end
        current=nil
        return "Step stowed / Deck clear"
    end
    actor=step.build(b,f)
    if not pcall(S.set,field,q.index) then
        step.remove(actor)
        return "Save failed / Canceled"
    end
    current={b=b,index=q.index,actor=actor}
    return "Step deployed / "..f.name
end

local function inspectLine(b,r)
    local a=D.resolve(b,r)
    if not a then return "Check fixture" end
    local c=a.ModuleComponent
    local t=c:GetPrimaryResourceType()
    local amount=c:GetResourceAmount(t)
    local branch=require("sy_flow").owned(b,r)
    local x=policy.inspect(r.stock,amount,c:NumConnectedSockets(),branch and 1 or 0)
    return table.concat({
        r.label.."   /   Removal unavailable",
        "Installed    "..K.format(r,c:GetMaxResourceAmount(t)),
        "Stored       "..K.format(r,amount),
        "Stock limit  "..K.format(r,r.stock),
        "Excess       "..K.format(r,x.excess),
        "Live links   "..x.links,
        branch and "High-flow branch installed" or "No auxiliary branch",
        "No downgrade or refund. Keep your refit.",
        "Up / Down   Inspect systems or service step"
    },"\n")
end

function H.page(b,v,action,lines)
    local delta=action=="down" and 1 or action=="up" and -1 or 0
    local q=v.review
    if q then
        if delta~=0 then q.confirm=not q.confirm end
        if action=="apply" then
            v.review=nil
            v.notice=q.confirm and commit(b,q) or "Canceled"
        else
            local f=F.station(q.index)
            return table.concat({"SERVICE STEP    "..f.name,"",q.old==0 and "Deploy on deck?" or "Stow and clear the deck?",
                "No cost or refund.","","Up / Down   Choose    Set   Accept",
                q.confirm and "  Cancel        > Confirm" or "> Cancel          Confirm"},"\n")
        end
    elseif v.selecting then
        if delta~=0 then v.station=(v.station+delta)%23 end
        if v.station==0 then
            if action=="apply" then v.selecting=nil v.notice="Canceled" action=nil
            else return "SERVICE STEP\n\nCancel    [Set]\nUp / Down   Choose station" end
        else
            local f=F.station(v.station)
            local why=step.blocker(b,f)
            if action=="apply" and not why then
                v.selecting=nil
                v.review={b=b,index=f.index,old=0}
                return H.page(b,v,nil,lines)
            end
            return table.concat({"SERVICE STEP    "..f.name,"","Up / Down   Cycle mounts or Cancel",
                why or "Clear    Set to review"},"\n"),f.index/22
        end
    elseif delta~=0 then
        v.notice=nil
        v.part=((v.part or 0)+delta)%(#lines+1)
    end
    if v.part and lines[v.part] then return inspectLine(b,lines[v.part]) end
    if not entitled(b) then return "Service step included with a forward fitting.\nUp / Down   Inspect installed systems" end
    local index=S.read(key(b))
    if action=="apply" and not q then
        v.notice=nil
        if index==0 then
            v.station=F.scan(b).index
            v.selecting=true
        else
            v.review={b=b,index=index,old=index,actor=current and current.actor}
        end
        return H.page(b,v,nil,lines)
    end
    return table.concat({"SERVICE STEP",index==0 and "Stowed" or F.station(index).name,
        index==0 and "Set to choose a deck station" or "Set to review removal",
        "Up / Down   Inspect installed systems","",v.notice or "Keep supporting gear and cables clear."},"\n")
end
return H

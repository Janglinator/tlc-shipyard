local S=require("sy_state")
local D=require("sy_storage")
local K=require("sy_catalog")
local F=require("sy_fit")
local step=require("sy_step")
local policy=require("sy_policy")
local H={}
local current
local function key(b) return S.hull(b,"Step") end
function H.location(b) return b and S.read(key(b)) or 0 end
function H.entitled(b)
    if not b then return false end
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
    assert(index>=1 and index<=22 and H.entitled(b),"Check service step")
    if not current then
        local actor=step.build(b,F.station(index))
        current={actor=actor,index=index,b=b}
    end
end

-- Ignore just our own tread for the support trace. On removal the same
-- hull station is required, even if an adjacent station is also clear.
function H.target(b,pc)
    if not H.entitled(b) then return nil,"Install a new tank type" end
    local old=H.location(b)
    local actor=current and current.b==b and current.actor
    if old~=0 and (not actor or not actor:IsValid()) then return nil,"Check step" end
    local m,why=require("sy_mount").target(b,pc,actor or nil)
    if not m then return nil,why end
    local best,dist=nil,90^2
    for i=1,22 do
        local f=F.station(i)
        local d=(m.x-f.x)^2+(m.y-f.y)^2
        if m.pitch>=85 and math.abs(m.z-f.z)<6 and d<=dist then best,dist=f,d end
    end
    if old~=0 and (not best or best.index~=old) then return nil,"Aim at the deployed step" end
    if not best then return nil,"Aim along the forward cargo deck" end
    if old==0 and require("sy_mount").fixtureBlocked(b,best,40,19,45) then
        return nil,"Keep deck fittings clear"
    end
    why=step.blocker(b,best,actor)
    if why then return nil,best.name.." / "..why end
    best.pitch,best.yaw,best.old=90,0,old
    return best
end

function H.place(b,m)
    if not b or require("sy_boat")()~=b or not H.entitled(b) then return false,"Check ship and tank" end
    if not m or not S.check() or H.location(b)~=m.old then return false,"Review again" end
    if FindFirstOf("VoyageGameStateSubsystem"):HasPendingSaveGame() then return false,"Saving / Retry" end
    local target,reason=H.target(b,FindFirstOf("PlayerController"))
    if not target or target.index~=m.index then return false,reason or "Aim at the preview again" end
    local field=key(b)
    local f=F.station(m.index)
    local actor=current and current.actor
    if m.old~=0 then
        if not actor or current.b~=b or not actor:IsValid() or current.index~=m.old
            or m.index~=m.old then return false,"Check step" end
    elseif current then return false,"Review again" end
    if actor then
        if not step.visible(actor,false) then
            step.visible(actor,true)
            return false,"Check step collision"
        end
        if not pcall(S.set,field,0) then
            step.visible(actor,true)
            return false,"Save failed / Step retained"
        end
        if not step.remove(actor) then
            S.set(field,m.old)
            step.visible(actor,true)
            return false,"Cannot stow / Step retained"
        end
        current=nil
        return true,"Step stowed / Deck clear"
    end
    actor=step.build(b,f)
    if not pcall(S.set,field,m.index) then
        step.remove(actor)
        return false,"Save failed / Canceled"
    end
    current={b=b,index=m.index,actor=actor}
    return true,"Step deployed / "..f.name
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
    if delta~=0 then
        v.notice=nil
        v.part=((v.part or 0)+delta)%(#lines+1)
    end
    if v.part and lines[v.part] then return inspectLine(b,lines[v.part]) end
    if not H.entitled(b) then return "Service step included with a new tank type.\nUp / Down   Inspect installed systems" end
    local index=H.location(b)
    return table.concat({"SERVICE STEP",index==0 and "Stowed" or F.station(index).name,
        index==0 and "Build > Shipyard   /   Forward deck" or "Build > Shipyard   /   Aim at step to stow",
        "Up / Down   Inspect installed systems","","Keep supporting gear and cables clear."},"\n")
end
return H

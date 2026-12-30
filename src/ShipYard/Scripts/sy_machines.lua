local S=require("sy_state")
local K=require("sy_catalog")
local D=require("sy_storage")
local R=require("sy_recipes")
local cycle=require("sy_cycle")
local boat=require("sy_boat")
local M={}
-- Each provider supplies its live fraction, wait reason and optional native
-- byproduct debit. A family without a verified source cannot be purchased.
local function supplied() return 1 end
local function rain()
    local weather=FindFirstOf("VoyageWeatherSubsystem")
    if not weather:IsValid() then return 0,"Check weather" end
    local climate=weather.CurrentClimate
    if climate.Temperature<=0 then return 0,"Waiting for thaw" end
    return math.min(1,climate.Precipitation),"Waiting for rain"
end
local recovery=require("sy_recovery")
local generation=require("sy_generation")
local providers={Solar=generation.source,Wind=generation.source,Desal=supplied,Air=supplied,Rain=rain,
    Exhaust=recovery.exhaust,Heat=recovery.heat,Refine=supplied,React=supplied}
local last,owner,states=nil,nil,{}
local function key(b,r) return S.hull(b,"Machine."..r.id) end
local function paused(b) return S.read(S.hull(b,"PauseProduction"))==1 end
local function enabled(b,r) return S.read(key(b,r)..".On")==1 end
function M.mark(b,r) return S.read(key(b,r)) end
local function stores(b,r)
    for _,k in ipairs(K.list) do
        if (r.inputs[k.id] or r.outputs[k.id]) and not D.resolve(b,k) then
            return false,"Install "..k.label.." storage"
        end
    end
    return true
end

function M.allowed(b,r,q)
    if not b or not q or q.resource~=r or q.mark~=M.mark(b,r)+1 or not R.speed[q.mark] then
        return false,"Refresh machine quote"
    end
    if S.read("Level")<q.mark+3 then return false,"Needs yard level "..(q.mark+3) end
    if not providers[r.id] then return false,"Service unavailable" end
    local ok,why=stores(b,r)
    if not ok then return false,why end
    if not require("sy_cabinet").ready(b) then return false,"Clear space for cabinet" end
    if r.id=="Solar" or r.id=="Wind" then return generation.fit(b,r) end
    return true
end

function M.buy(b,r,near,site,time,q)
    local bill=R.quote(r,q.mark)
    if not bill then return "Refresh machine quote" end
    local index
    local ok,why=S.buy(key(b,r),bill.cost,function()
        if boat()~=b or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        local eligible,reason,slot=M.allowed(b,r,q)
        index=slot
        return eligible,reason
    end,function(record)
        return not index or generation.install(b,r,index,record)
    end,function() return true end,q.mark-1,q.mark)
    if not ok then return why end
    states[r.id]=nil
    for _,k in ipairs(K.list) do
        if r.outputs[k.id] then site.animate(time,b,D.resolve(b,k)) break end
    end
    return "Installed / See Machinery"
end

function M.toggle(b,i)
    if not b or S.read("Level")<4 then return end
    local r=R.list[i]
    if i==10 then
        S.set(S.hull(b,"PauseProduction"),paused(b) and 0 or 1)
        states={}
    elseif r and M.mark(b,r)>0 then
        S.set(key(b,r)..".On",enabled(b,r) and 0 or 1)
        states[r.id]=nil
    end
end

local function quantities(r,mark,seconds,fraction)
    local inputs,outputs={},{}
    for _,k in ipairs(K.list) do
        if r.inputs[k.id] then inputs[#inputs+1]={k,R.amount(r.inputs[k.id],mark,seconds,fraction)} end
        if r.outputs[k.id] then outputs[#outputs+1]={k,R.amount(r.outputs[k.id],mark,seconds,fraction)} end
    end
    return inputs,outputs
end

local function run(b,r,m,dt)
    local provider=providers[r.id]
    if not provider then return "Service unavailable" end
    local fraction,why,source=provider(b,r,m,dt)
    if not fraction or fraction<=0 then return why or "Check source" end
    local inputs,outputs=quantities(r,m,dt,fraction)
    local ok,wait=cycle.run(b,inputs,outputs,source)
    if not ok then return wait end
    return "Running",fraction
end

-- One synchronous transaction per active line. Never catch up across a
-- pause, streaming gap or save boundary. A partial cycle has no saved debt.
function M.tick(b,now)
    if b~=owner or not now or not b then owner,last,states=b,now,{} return end
    local dt=now-last
    last=now
    local game=FindFirstOf("VoyageGameStateSubsystem")
    if dt<=0 or dt>2 or S.read("Level")<4 or not game:IsValid() or game:HasPendingSaveGame() then
        states={}
        return
    end
    local stopped=paused(b)
    for _,r in ipairs(R.list) do
        local mark=M.mark(b,r)
        if mark>0 and enabled(b,r) and (r.generator or not stopped) then
            local status,fraction=run(b,r,mark,dt)
            states[r.id]={status=status,fraction=fraction}
        end
    end
end

local function status(b,r)
    if not enabled(b,r) then return "Off" end
    if not r.generator and paused(b) then return "Paused" end
    local state=owner==b and states[r.id]
    if not state then return "Checking" end
    if state.status=="Running" then return state.status,nil,state.fraction end
    return "Waiting",state.status
end

function M.summary(b)
    local total,running,waiting=0,0,0
    for _,r in ipairs(R.list) do
        if M.mark(b,r)>0 then
            total=total+1
            local s=status(b,r)
            if s=="Running" then running=running+1 elseif s=="Waiting" then waiting=waiting+1 end
        end
    end
    if total==0 then return "No integrated machines" end
    return ("%d fitted   %d running   %d waiting"):format(total,running,waiting)
end

-- Visible lines are compact. Switches keep their recipe IDs even when
-- another order inserts a new line ahead of the current selection.
local function controls(b)
    local ids,production={},false
    for i,r in ipairs(R.list) do
        if M.mark(b,r)>0 then
            ids[#ids+1]=i
            if not r.generator then production=true end
        end
    end
    if production then ids[#ids+1]=10 end
    return ids
end

local function pauseLabel(b)
    return paused(b) and "Resume production" or "Pause production"
end

function M.rows(b)
    local rows,ids={},controls(b)
    for line,i in ipairs(ids) do
        local r=R.list[i]
        rows[line]=i==10 and pauseLabel(b) or r.label.."   /   "..status(b,r)
    end
    return rows,ids
end

local function rates(map,mult,short)
    local t={}
    for _,k in ipairs(K.list) do
        local n=map[k.id]
        if n then
            t[#t+1]=k.id=="Battery" and ("%.2g kW"):format(n*mult/1000)
                or ("%s %.1f"):format(short and k.id or k.label,n*mult/60)
        end
    end
    return table.concat(t,"  ")..((#t>1 or not map.Battery) and #t>0 and " L/min" or "")
end
function M.page(b,v,action,lines,level)
    if level<4 then return "MACHINE SHOP\n\nUnlock at yard level 4." end
    local ids=controls(b)
    if #ids==0 then
        v.machine=nil
        return "MACHINERY\n\nNo integrated machines"
    end
    local current
    for n,id in ipairs(ids) do if v.machine==id then current=n break end end
    local delta=action=="up" and -1 or action=="down" and 1 or 0
    local line=((current or 1)-1+delta)%#ids+1
    local i=ids[line]
    v.machine=i
    if action=="apply" and current then M.toggle(b,i) end
    local top=("Up / Down    %d of %d    /    Machinery"):format(line,#ids)
    if i==10 then
        return table.concat({top,"",M.summary(b),"",pauseLabel(b).."    [Set]",
            "Keeps generation and propulsion available.",
            "Resume respects individual switches."},"\n")
    end
    local r=R.list[i]
    local mark=M.mark(b,r)
    local s,reason,fraction=status(b,r)
    local mult=R.speed[mark]
    local input=rates(r.inputs,mult,r.id=="React")
    local name=v.fallback and r.label or r.label.."  "..K.marks[mark]
    return table.concat({top,name.."    /    "..s,
        reason or (fraction and "Delivering" or "Rated output"),
        (reason and "Rated   " or "")..rates(r.outputs,mult*(fraction or 1)),
        input~="" and "In   "..input or "Source   "..r.source,
        "",enabled(b,r) and "Switch off    [Set]" or "Switch on    [Set]",
        ids[#ids]==10 and "Up from line 1 for production pause." or ""},"\n"),mark/3
end
return M

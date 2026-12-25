-- Amounts in L and Wh, signed rates per game second.
local S=require("sy_state")
local K=require("sy_catalog")
local D=require("sy_storage")
local R=require("sy_reserve")
local G={}
function G.reading(amount,capacity,percent,rate)
    local limit=capacity*percent/100
    local usable=math.max(0,amount-limit)
    local eta
    if usable==0 then eta="At reserve"
    elseif not rate or rate~=rate or math.abs(rate)==math.huge then eta="Estimating"
    elseif rate>0 then eta="Filling"
    elseif rate==0 then eta="Steady"
    else
        local minutes=usable/(-rate*60)
        eta=minutes<1 and "<1 min" or math.floor(minutes).." min"
    end
    return {amount=amount,capacity=capacity,limit=limit,available=usable,eta=eta,rate=rate}
end

local function unit(r) return r.id=="Battery" and "Wh" or "L" end
local function flow(r,x)
    if not x.rate then return "--" end
    return r.id=="Battery" and ("%+.0f W"):format(x.rate*3600)
        or ("%+.1f L/min"):format(x.rate*60)
end

-- Measure the actual contents. A socket's instantaneous flow can miss
-- propulsion, internal loads and redistribution between attached tanks.
local samples={}
function G.sample(b,r,now)
    local a=D.resolve(b,r)
    if not a then return end
    local c=a.ModuleComponent
    local t=c:GetPrimaryResourceType()
    local amount,capacity=c:GetResourceAmount(t),c:GetMaxResourceAmount(t)
    local prev=samples[r.id]
    if not prev or not prev.actor:IsValid() or prev.actor~=a or now<prev.time or now-prev.time>4 then
        prev={actor=a,amount=amount,time=now}
        samples[r.id]=prev
    end
    if now-prev.time>=1 then
        prev.rate=(amount-prev.amount)/(now-prev.time)
        prev.time,prev.amount=now,amount
    end
    local x=G.reading(amount,capacity,R.percent(b,r),prev.rate)
    x.actor,x.type,x.links=a,t,c:NumConnectedSockets()
    return x
end

-- Attached storage is informational. Neither plumbing reachability nor
-- automatic consumption is implied by membership of the hull.
local function deck(b,x)
    local actors,total,cap={},0,0
    b:GetAttachedActors(actors,true,true)
    local module=StaticFindObject("/Script/Voyage.VoyageModuleActor")
    for _,ref in ipairs(actors) do
        local a=ref:get()
        if a:IsValid() and a:GetAddress()~=x.actor:GetAddress() and a:IsA(module) then
            local id=a:GetClass():GetFName():ToString():lower()
            if id:find("tank") or id:find("container") or id:find("barrel") or id:find("battery") then
                local c=a.ModuleComponent
                if c:IsValid() and c:GetPrimaryResourceType()==x.type then
                    cap=cap+c:GetMaxResourceAmount(x.type)
                    total=total+c:GetResourceAmount(x.type)
                end
            end
        end
    end
    return total,cap
end

local function alert(x)
    if x.amount<=0 then return "EMPTY    Connect a supply" end
    if x.available<=0 then return "RESERVE    Refill for automatic use" end
    if x.amount>=x.capacity then return "FULL    Drain before filling" end
    if x.available<x.capacity*.1 then return "LOW    Refill soon" end
    return "Ready"
end
local function time(b)
    return StaticFindObject("/Script/Engine.Default__GameplayStatics"):GetTimeSeconds(b)
end
function G.page(b,v,action,lines)
    if #lines==0 then return "No lines installed. Visit Ship Engineering.",0 end
    local index=v.line or 1
    if action=="down" or action=="up" then index=index+(action=="down" and 1 or -1) end
    v.line=(index-1)%#lines+1
    local r=lines[v.line]
    if action=="apply" then R.set(b,r,(R.percent(b,r)+5)%105) end
    local x=G.sample(b,r,time(b))
    if not x then return r.label.." / Check fitting at the yard",0 end
    local amount,cap=deck(b,x)
    local u=unit(r)
    return table.concat({
        ("%s   %d/%d   Up / Down for next line"):format(r.label,v.line,#lines),
        ("Internal      %.1f / %.0f %s"):format(x.amount,x.capacity,u),
        ("Net flow      %s   %s"):format(flow(r,x),x.eta),
        ("Deck total    %.1f / %.0f %s (all)"):format(amount,cap,u),
        ("Reserve       %.1f %s   (%d%%)"):format(x.limit,u,R.percent(b,r)),
        ("Available     %.1f %s for machines"):format(x.available,u),
        alert(x),
        S.read("Level")<2 and "Reserve controls unlock at yard level 2" or "Set  +5%   (100% wraps to 0%)   Yard machines only",
        x.rate and x.rate<0 and "Net draw / Engines and cables bypass reserve" or "Engines and cables bypass reserve"
    },"\n"),x.amount/x.capacity
end

local panel,label,owner
function G.helm(b)
    if not b or not b.Driver:IsValid() then
        if panel and panel:IsValid() then panel:RemoveFromParent() end
        panel,label,owner=nil,nil,nil
        return
    end
    local hud=FindFirstOf("BP_VoyageIngameBoatHud_C")
    if not hud:IsValid() or not hud:IsInViewport() then return end
    local canvas=hud.RootCanvasPanel
    if not canvas:IsValid() then return end
    if not label or not label:IsValid() or owner~=canvas:GetAddress() then
        label=StaticConstructObject(StaticFindObject("/Script/UMG.TextBlock"),canvas:GetOuter())
        panel=StaticConstructObject(StaticFindObject("/Script/UMG.Border"),canvas:GetOuter())
        panel:SetBrushColor({R=.005,G=.023,B=.035,A=.72})
        panel:SetPadding({Left=18,Right=18,Top=12,Bottom=12})
        panel:SetVisibility(3)
        panel:SetContent(label)
        local slot=canvas:AddChildToCanvas(panel)
        slot:SetAnchors({Minimum={X=1,Y=0},Maximum={X=1,Y=0}})
        slot:SetAlignment({X=1,Y=0})
        slot:SetPosition({X=-32,Y=95})
        slot:SetAutoSize(true)
        local font=label.Font
        font.Size=16
        label:SetFont(font)
        label:SetShadowOffset({X=2,Y=2})
        label:SetShadowColorAndOpacity({R=0,G=0,B=0,A=1})
        label:SetVisibility(3)
        label:SetJustification(2)
        owner=canvas:GetAddress()
    end
    local compact=S.read(S.hull(b,"HelmCompact"))==1
    local rows={"INTERNAL STORAGE     /     ! LOW"}
    local now=time(b)
    for _,r in ipairs(K.list) do
        if r.stock>0 or D.mark(b,r)>0 then
            local x=G.sample(b,r,now)
            local text=r.label.."    "
            if not x then text=text.."! Check fitting"
            else
                if x.available<=x.capacity*.1 then text="! "..text end
                text=text..(compact and ("%.0f%%"):format(100*x.amount/x.capacity)
                    or ("%.0f / %.0f %s"):format(x.amount,x.capacity,unit(r)))
                text=text.."    "..flow(r,x)
            end
            rows[#rows+1]=text
        end
    end
    label:SetText(FText(table.concat(rows,"\n")))
end
return G

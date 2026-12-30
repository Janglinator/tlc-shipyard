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

-- The starboard bridge monitor hangs from the roof above the clock.
-- Include the ceiling rail in clearance checks, even though the case
-- itself has no collision and never captures the player's input.
local panel,retry
local bounds={x=-415,y=136,z=723}
local rx,ry,rz=45,9,38
local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
local function remove()
    if panel and valid(panel.actor) then panel.actor:K2_DestroyActor() end
    panel,retry=nil,nil
end
function G.reserved(b,m,w,h)
    return panel and panel.b==b and valid(panel.actor)
        and require("sy_mount").panelOverlap(m,w,h,bounds,rx,ry,rz)
end
local function clear(ctx)
    local b,pawn=ctx.b,ctx.pc:K2_GetPawn()
    local ignore=pawn~=b and pawn:IsValid() and {b,pawn} or {b}
    return not require("sy_mount").fixtureBlocked(b,bounds,ry,rz,rx)
        and not require("sy_fit").obstruction(ctx,bounds,rx,ry,rz,0,ignore)
end

local white={R=233,G=239,B=236,A=255}
local amber={R=255,G=194,B=79,A=255}
local aqua={R=103,G=235,B=246,A=255}
local function build(p,ctx)
    local b,mathLib=ctx.b,ctx.math
    local pos=mathLib:TransformLocation(ctx.tf,{X=bounds.x,Y=bounds.y,Z=bounds.z-7})
    local rot=mathLib:ComposeRotators({Yaw=180,Pitch=0,Roll=0},ctx.rot)
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),pos,rot)
    p.actor=a
    assert(valid(a),"No bridge display actor")
    a:SetActorEnableCollision(false)
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Bridge display attachment failed")
    local part=require("sy_moon_parts")(a)
    part("steel",0,0,43,58,12,4)
    for _,x in ipairs({-22,22}) do part("smallArm",x,-1,35,6,6,17) end
    part("console",0,0,0,86,9,58)

    local L=require("sy_letter")
    local cls=StaticFindObject("/Script/Engine.TextRenderComponent")
    local q=mathLib:Conv_RotatorToQuaternion({Pitch=0,Yaw=90,Roll=0})
    local function label(x,z,size,align,width)
        local t=a:AddComponentByClass(cls,false,{
            Translation={X=x,Y=L.glass(0,9),Z=z},Rotation=q,Scale3D={X=1,Y=1,Z=1}},false)
        t:SetMobility(2)
        t:SetCollisionEnabled(0)
        t:SetHorizontalAlignment(align)
        t:SetWorldSize(size)
        local last,tint
        return function(text,color)
            if tint~=color then t:SetTextRenderColor(color) tint=color end
            if text~=last then L.write(t,text,width) last=text end
        end
    end
    p.title=label(0,18.6,4.4,1,64)
    local function row(z,size)
        local name=label(-32,z,size,0,18)
        local level=label(12,z,size,2,25)
        local rate=label(32,z,size,2,18)
        return function(n,l,r,color)
            name(n,color)
            level(l,color)
            rate(r,color)
        end
    end
    row(14.3,2.8)("STORE","ON BOARD","NET FLOW",aqua)
    p.rows={}
    for i=1,#K.list do p.rows[i]=row(14-(i*3.95),3.25) end
end

local function draw(p)
    local b=p.b
    local compact=S.read(S.hull(b,"HelmCompact"))==1
    local now,n,warning=time(b),0,false
    for _,r in ipairs(K.list) do
        if r.stock>0 or D.mark(b,r)>0 then
            n=n+1
            local x=G.sample(b,r,now)
            if not x or x.capacity<=0 then
                p.rows[n]("! "..r.label,"Check fitting","--",amber)
            else
                local low=x.available<=x.capacity*.1
                warning=warning or low
                local level=compact and ("%.0f%%"):format(100*x.amount/x.capacity)
                    or ("%.0f / %.0f %s"):format(x.amount,x.capacity,unit(r))
                p.rows[n]((low and "! " or "")..r.label,level,flow(r,x),low and amber or white)
            end
        end
    end
    for i=n+1,#p.rows do p.rows[i]("","","",white) end
    p.title(warning and "INTERNAL STORAGE    /    ! LOW" or "INTERNAL STORAGE",amber)
end

function G.sync(b)
    if not valid(b) or b.VoyagePersistentActor.PersistentUniqueId==0 then remove() return end
    if panel and (panel.b~=b or not valid(panel.actor) or panel.actor:GetAttachParentActor()~=b) then
        remove()
    end
    if not retry or retry==0 then
        local ctx=require("sy_fit").space(b)
        if not clear(ctx) then remove() retry=9 return end
        if not panel then
            panel={b=b}
            local ok,why=pcall(build,panel,ctx)
            if not ok then remove() retry=9 error(why) end
        end
        retry=9
    else retry=retry-1 end
    if panel then draw(panel) end
end
return G

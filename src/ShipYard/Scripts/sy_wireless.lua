local S=require("sy_state")
local K=require("sy_catalog")
local D=require("sy_storage")
local cycle=require("sy_cycle")
local boat=require("sy_boat")
local battery=K.list[2]
local sink={id="Receiver",label="Receiver"}
local W={list={{id="Wireless",label="Wireless power",installed="PECO > Wireless"}}}
local owner,active,last,scan,loads,offset,notice,preview
local function key(b)return S.hull(b,"Wireless")end
function W.mark(b)return S.read(key(b))end
function W.on(b)return W.mark(b)==1 and S.read(key(b)..".On")==1 end
function W.toggle(b)
    if W.mark(b)==1 then
        S.set(key(b)..".On",W.on(b) and 0 or 1)
        active,last,scan=false,nil,nil
    end
end
function W.quote(r,m)
    if m~=1 then return end
    return {kind="wireless",level=6,mark=1,resource=r,title=r.label,
        rate="12 m   /   12 kW",hint="80%   /   Preview on PECO",
        cost={{"AlloyFrame",4},{"MagneticCoil",8},{"BatteryCell",4},
            {"PowerCore",2},{"AdvancedAlloyMesh",4},{"LogicChip",4}}}
end
function W.allowed(b,r,q)
    if not b or not q or q.resource~=W.list[1] or W.mark(b)~=0 or S.read("Level")<6 then
        return false,"Check wireless order"
    end
    if not D.resolve(b,battery) then return false,"Check ship battery" end
    return true
end
function W.buy(b,r,near,site,time,q)
    local ok,why=S.buy(key(b),W.quote(r,1).cost,function()
        if boat()~=b or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        return W.allowed(b,r,q)
    end)
    if not ok then return why end
    site.animate(time,b,D.resolve(b,battery))
    return "Installed / PECO Wireless"
end
local function origin(b)
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    return lib:TransformLocation(b:GetTransform(),{X=-345,Y=0,Z=260})
end
local function inspect(b,a,center)
    if not a:IsValid() or a:IsActorBeingDestroyed() or a:GetAttachParentActor()~=b then return end
    local c=a.ModuleComponent
    if not c:IsValid() then return end
    local input,wired=false,false
    for i=1,c:GetNumSockets() do
        local s=c.Sockets[i]
        if not s:IsValid() then return end
        if s.Port.ResourceType==0 then
            -- Reject virtual junctions, stores, outputs and bidirectional ports.
            if s.bIsVirtual or s.Port.Type~=1 then return end
            input=true
            if s:IsSocketConnectedOrHasCable() then wired=true end
        end
    end
    if not input then return end
    local p=a:K2_GetActorLocation()
    local metres=math.sqrt((p.X-center.X)^2+(p.Y-center.Y)^2+(p.Z-center.Z)^2)/100
    local reason
    if wired then reason="Wired"
    elseif metres>12 then reason="Out of range"
    elseif c:GetDesiredModuleState()==0 then reason="Switch on device"
    elseif c:GetMaxResourceAmount(0)<=0 then reason="No electric buffer" end
    return c,metres,reason
end
local function collect(b)
    local attached,t={},{}
    local center=origin(b)
    b:GetAttachedActors(attached,true,false)
    local cls=StaticFindObject("/Script/Voyage.VoyageModuleActor")
    for _,v in ipairs(attached) do
        local a=v:get()
        if a:IsValid() and a:IsA(cls) then
            local c,metres,reason=inspect(b,a,center)
            if c then
                local data=c:GetItemData()
                local label=data:IsValid() and data.Name:ToString() or "Equipment"
                t[#t+1]={a=a,label=label,metres=metres,reason=reason}
            end
        end
    end
    table.sort(t,function(x,y)
        if x.label==y.label then return x.metres<y.metres end
        return x.label<y.label
    end)
    return t
end
function W.preview(b)
    preview=b
    if b==owner and loads then return loads end
    return {}
end
function W.status(b)
    return b==owner and active and notice or "Standby"
end
function W.sync(b,now)
    if b~=owner or not b or not now then
        owner,active,last,scan,loads,offset,notice=b,false,nil,nil,nil,0,nil
    end
    if not b or not now then return end
    active=W.on(b)
    if not active then last,notice=nil,nil end
    local wanted=active or preview==b
    preview=nil
    if wanted and (not scan or now<scan or now-scan>=2) then
        scan=now
        loads=collect(b)
    end
end

function W.frame(b,now)
    if not active or not b or b~=owner or not loads or #loads==0 then return end
    local dt=now-(last or now)
    if not last or dt<0 or dt>.5 then last=now return end
    if dt<.08 then return end
    last=now
    local game=FindFirstOf("VoyageGameStateSubsystem")
    if not game:IsValid() or game:HasPendingSaveGame() then return end
    local center=origin(b)
    local budget=12000*dt/3600
    local delivered=0
    offset=(offset+1)%#loads
    notice="No demand"
    -- Rotate first call on a limited supply. Recheck every lead, position
    -- and hull immediately before the debit, even between coverage scans.
    for i=1,#loads do
        local row=loads[(i-1+offset)%#loads+1]
        if not row.reason then
            local c,_,reason=inspect(b,row.a,center)
            if c and not reason then
                local n=math.min(budget-delivered,c:GetMaxResourceAmount(0)-c:GetResourceAmount(0))
                if n>1e-6 then
                    local ok,why=cycle.run(b,{{battery,n/.8}},{{sink,n,receiver=c}})
                    if not ok then notice=why return end
                    delivered=delivered+n
                    if budget-delivered<=1e-6 then break end
                end
            end
        end
    end
    if delivered>0 then notice=("Supplying %.2f kW"):format(delivered*3.6/dt) end
end
return W

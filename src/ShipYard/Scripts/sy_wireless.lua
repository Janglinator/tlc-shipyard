local S=require("sy_state")
local K=require("sy_catalog")
local D=require("sy_storage")
local cycle=require("sy_cycle")
local boat=require("sy_boat")
local battery=K.list[2]
local sink={id="Receiver",label="Receiver"}
local W={list={{id="Wireless",label="Wireless power",installed="Build > Shipyard > Wireless power",hint="PECO > Engineering > Wireless"}}}
local owner,active,last,scan,loads,offset,notice,preview
local panel
local function key(b)return S.hull(b,"Wireless")end
function W.mark(b)return S.read(key(b))end
function W.mount(b)
    if not b then return end
    local prefix=key(b)..".Mount"
    if S.read(prefix..".x")==0 then return end
    return require("sy_mount").read(S.read,prefix)
end
function W.reserved(b,m,x,y,z)
    local p=W.mount(b)
    if not p or not m then return false end
    local M=require("sy_mount")
    if x then return M.panelOverlap(p,13,13,m,x,y,z) end
    return M.panelOverlap(p,27,27,m,0,0,0)
end
-- Orders made before Build support already had power at the cabin door.
-- Keep that range until the player gives the transmitter a physical home.
function W.ready(b)
    return b and W.mark(b)==1 and (S.read(key(b)..".Build")==0 or W.mount(b)~=nil)
end
function W.on(b)return W.ready(b) and S.read(key(b)..".On")==1 end
function W.toggle(b)
    if W.ready(b) then
        S.set(key(b)..".On",W.on(b) and 0 or 1)
        active,last,scan=false,nil,nil
    end
end
function W.quote(r,m)
    if m~=1 then return end
    return {kind="wireless",level=6,mark=1,resource=r,title=r.label,
        rate="12 m   /   12 kW shared",hint="80% efficient, unwired gear only",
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
    end,function(record)
        record(key(b)..".Build",1)
        return true
    end,function()return true end)
    if not ok then return why end
    site.animate(time,b,D.resolve(b,battery))
    return "Unlocked / Place via Build"
end

local function remove(p)
    if p and p.actor and p.actor:IsValid() then p.actor:K2_DestroyActor() end
end

-- A shallow induction coil on a guarded steel backplate. Local +X is the
-- face normal for walls, ceilings and floors. No collision or inventory.
local function assemble(b,p)
    local kit=require("sy_kit")
    local pos,rot=require("sy_mount").pose(b,p.mount)
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),pos,rot)
    p.actor=a
    assert(a and a:IsValid(),"No transmitter housing")
    a:SetActorEnableCollision(false)
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Check transmitter mount")
    local class=StaticFindObject("/Script/Engine.StaticMeshComponent")
    local function part(id,x,y,z,l,w,h,pitch,roll)
        local path=kit[id] and "/Game/"..kit[id].."."..kit[id]:match("[^/]+$")
            or "/Engine/BasicShapes/"..id.."."..id
        local mesh=StaticFindObject(path)
        if not mesh:IsValid() then mesh=LoadAsset(path) end
        assert(mesh:IsValid(),"Missing transmitter part")
        local bb=mesh:GetBoundingBox()
        local lo,hi=bb.Min,bb.Max
        local sx,sy,sz=l/(hi.X-lo.X),w/(hi.Y-lo.Y),h/(hi.Z-lo.Z)
        local xf={Translation={X=x-(lo.X+hi.X)*sx/2,Y=y-(lo.Y+hi.Y)*sy/2,Z=z-(lo.Z+hi.Z)*sz/2},
            Rotation=lib:Conv_RotatorToQuaternion({Pitch=pitch or 0,Yaw=0,Roll=roll or 0}),
            Scale3D={X=sx,Y=sy,Z=sz}}
        local c=a:AddComponentByClass(class,false,xf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        assert(c:SetStaticMesh(mesh))
        return c
    end
    part("steel",0,0,0,4.2,24,25)
    for _,sign in ipairs({-1,1}) do part("yellow",2,sign*11.4,0,4,2.2,25) end
    part("coupler",3,0,0,4,20,20)
    local paint=StaticFindObject("/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial")
    local color=FName("Color")
    local function disc(x,d,material)
        local c=part("Cylinder",x,0,0,d,d,1,90)
        if material then c:SetMaterial(0,material) return end
        return c:CreateDynamicMaterialInstance(0,paint,FName("None"))
    end
    local dark=disc(5,17)
    dark:SetVectorParameterValue(color,{R=.012,G=.021,B=.035,A=1})
    p.ring=disc(5.4,15)
    disc(5.8,14,dark)
    disc(6.2,11,p.ring)
    disc(6.6,10,dark)
    for _,sign in ipairs({-1,1}) do
        part("Cube",7.2,-sign*.35,sign*1.7,.4,1,4.2,0,35):SetMaterial(0,p.ring)
    end
    part("Cube",7.4,0,0,.4,3.6,1):SetMaterial(0,p.ring)
end
local function indicator(p,on)
    if p.on==on then return end
    p.ring:SetVectorParameterValue(FName("Color"),on and {R=.03,G=.85,B=1,A=1} or {R=.65,G=.24,B=.04,A=1})
    p.on=on
end
local function build(b,m,on)
    local p={b=b,mount=m}
    local ok,err=pcall(function() assemble(b,p) indicator(p,on) end)
    if not ok then remove(p) print("[ShipYard] Wireless: "..tostring(err).."\n") return end
    return p
end
function W.place(b,m)
    if not b or boat()~=b or S.read("Level")<6 or W.mark(b)~=1 then return false,"Check wireless order" end
    if not S.check() or FindFirstOf("VoyageGameStateSubsystem"):HasPendingSaveGame() then
        return false,"Saving / Retry"
    end
    if not D.resolve(b,battery) then return false,"Check ship battery" end
    local M=require("sy_mount")
    local clear,why=M.clear(b,m)
    if not clear then return false,why end
    local reason=M.fittingBlocked(b,m,"wireless")
    if reason then return false,reason end
    local p=build(b,m,S.read(key(b)..".On")==1)
    if not p then return false,"Check transmitter mount" end
    local prefix=key(b)..".Mount"
    local prior=W.mount(b)
    local saved=pcall(M.write,S.set,prefix,m)
    if not saved then
        remove(p)
        if prior then M.write(S.set,prefix,prior) else S.set(prefix..".x",0) end
        return false,"Cannot save mount"
    end
    remove(panel)
    panel=p
    active,last,scan,loads,notice=false,nil,nil,nil,nil
    return true,"Transmitter fitted / PECO Wireless"
end
local function origin(b)
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local m=panel and panel.b==b and panel.mount
    return lib:TransformLocation(b:GetTransform(),m and {X=m.x,Y=m.y,Z=m.z} or {X=-345,Y=0,Z=260})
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
    if panel and (panel.b~=b or not panel.actor:IsValid() or panel.actor:GetAttachParentActor()~=b) then
        remove(panel)
        panel=nil
    end
    if not b or not now then return end
    if W.mark(b)==1 and not panel then
        local m=W.mount(b)
        if m then panel=build(b,m,W.on(b)) end
        if not panel and (m or not W.ready(b)) then
            active,last,scan,loads,notice=false,nil,nil,nil,nil
            return
        end
    end
    active=W.on(b)
    if panel then indicator(panel,active) end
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

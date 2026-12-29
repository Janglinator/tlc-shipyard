-- Additional native service ports. Never rewrite the factory sockets, tank
-- resource table or cable data assets. Each branch has two rated circuits.
local S=require("sy_state")
local D=require("sy_storage")
local K=require("sy_catalog")
local M=require("sy_mount")
local boat=require("sy_boat")
local R=require("sy_reel")
local P={}
local function key(b,r) return S.hull(b,r.id)..".Flow" end
local function tap(b,r,i) return key(b,r).."."..i end
local function rating(r) return r.id=="Battery" and 500000 or 36000 end
local function rate(r) return r.id=="Battery" and "500 kW" or "10 L/s" end

function P.quote(r)
    return {resource=r,level=2,kind="flow",rate=rate(r).." x2",
        cost={{"AlloyFrame",2},{"ConnectorPorts",4},{"LogicChip",1},
            {r.id=="Battery" and "BatteryCell" or "StorageCylinder",2}}}
end
function P.owned(b,r) return S.read(key(b,r))==1 end
function P.allowed(b,r)
    if S.read("Level")<2 then return false,"Needs yard level 2" end
    if not b then return false,"Check berth" end
    if P.owned(b,r) then return false,"Already installed" end
    if not D.resolve(b,r) then return false,"Install "..r.label.." storage" end
    return true
end
function P.buy(b,r,near,site,time)
    local ok,why=S.buy(key(b,r),P.quote(r).cost,function()
        if boat()~=b or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        return P.allowed(b,r)
    end)
    if not ok then return why end
    site.animate(time,b,D.resolve(b,r))
    return "Fitted / Place via PECO"
end

local function id(r,i) return "ShipYard"..r.id..i end
local sockets={}
local function socket(a,r,i)
    local v=sockets[id(r,i)]
    if v and v:IsValid() and v:GetOwner()==a then return v end
end
function P.tap(b,r,i,a)
    return socket(a,r,i),M.read(S.read,tap(b,r,i))
end
local function pose(b,v,m,bank)
    local loc,rot=M.pose(b,m)
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    -- Native socket meshes face down local Z and extend 7 cm behind the pivot.
    local n=lib:GreaterGreater_VectorRotator({X=5,Y=0,Z=0},rot)
    loc.X,loc.Y,loc.Z=loc.X+n.X,loc.Y+n.Y,loc.Z+n.Z
    local direction=lib:ComposeRotators({Pitch=90,Yaw=0,Roll=0},rot)
    if bank then direction=lib:ComposeRotators({Pitch=0,Yaw=-90,Roll=0},direction) end
    v:K2_SetWorldLocationAndRotation(loc,direction,false,{},true)
end
P.position=pose

local function configure(v,r,t)
    local p=v.Port
    p.ResourceType=t
    p.Type=0
    p.DefaultDirection=0
    p.bBalanceResourceLevels=true
    p.bMatchByResourceCategory=false
    p.bIgnoreCableBandwidth=false
    assert(#p.AdditionalAcceptedResourceTypes==0,"Check resource filter")
    p.Bandwidth.Input,p.Bandwidth.Output=rating(r),rating(r)
end

local function create(b,a,r,i,m,bank)
    local c=a.ModuleComponent
    local src=c.Sockets[1]
    local t=c:GetPrimaryResourceType()
    assert(src.Port.ResourceType==t,"Check service line")
    local xf={Translation={X=0,Y=0,Z=0},Rotation={X=0,Y=0,Z=0,W=1},Scale3D={X=1,Y=1,Z=1}}
    local v=a:AddComponentByClass(src:GetClass(),true,xf,true)
    local function mount()
        v.DataAsset=src.DataAsset
        v.bAutoInitialize=false
        if not bank and R.owned(b,r) then R.configure(v,r) end
        v:SetSocketID(FName(bank and "ShipYardBank"..bank..r.id or id(r,i)))
        a:FinishAddComponent(v,false,xf)
        configure(v,r,t)
        pose(b,v,m,bank)
        c:AddExternalSocket(v)
        assert(not v.bIsVirtual and v:GetModule():GetAddress()==c:GetAddress()
            and c:GetSocketWithID(v.SocketId):GetAddress()==v:GetAddress()
            and v:GetSocketBandwidth(t).Input==rating(r)
            and v:GetSocketBandwidth(t).Output==rating(r),"Cannot register outlet")
    end
    local ok,err=pcall(mount)
    if not ok then
        if v:IsValid() then
            c:RemoveExternalSocket(v)
            v:K2_DestroyComponent(a)
        end
        error(err)
    end
    if not bank then sockets[id(r,i)]=v end
    return v
end

-- The workshop reuses the original endpoint on each paid tank. Its ID
-- and any existing hose survive the move. Never move a factory fitting.
-- Fixed outlets are independent of the two PECO taps and their reels.
local fixed={}
function P.bank(b,a,r,bank,m,created)
    local name=bank..r.id
    local v=fixed[name]
    if v and v:IsValid() and v:GetOwner()==a then return v end
    local c=a.ModuleComponent
    if bank=="B" and r.stock==0 then
        v=c.Sockets[1]
        assert(not v.bIsVirtual and v.Port.ResourceType==c:GetPrimaryResourceType(),"Check workshop socket")
        configure(v,r,c:GetPrimaryResourceType())
        pose(b,v,m,true)
    else
        v=create(b,a,r,nil,m,bank)
        if created then created[#created+1]={name=name,actor=a,socket=v} end
    end
    fixed[name]=v
    return v
end
function P.undoBanks(created)
    for _,entry in ipairs(created) do
        local a,v=entry.actor,entry.socket
        fixed[entry.name]=nil
        if a:IsValid() and v:IsValid() then
            a.ModuleComponent:RemoveExternalSocket(v)
            v:K2_DestroyComponent(a)
        end
    end
end

function P.restore(b,r,a)
    if not P.owned(b,r) then return end
    for i=1,2 do
        if not socket(a,r,i) then
            local m=M.read(S.read,tap(b,r,i))
            if m then create(b,a,r,i,m) end
        end
    end
end

function P.valid(a,r)
    local c=a.ModuleComponent
    local n=1
    local function registered(v)
        if not v or not v:IsValid() or v:GetOwner()~=a then return true end
        n=n+1
        return v.Port.ResourceType==c:GetPrimaryResourceType()
            and v:GetModule():GetAddress()==c:GetAddress()
            and c:GetSocketWithID(v.SocketId):GetAddress()==v:GetAddress()
    end
    -- On a non-factory tank B is already the first socket.
    return registered(sockets[id(r,1)]) and registered(sockets[id(r,2)])
        and registered(fixed["A"..r.id]) and c:GetNumSockets()==n
end

local function canPlace(b,r,i)
    if not b or boat()~=b then return false,"Aim at the main ship" end
    local level=S.read("Level")
    if not P.owned(b,r) or level<2 or (i~=1 and i~=2) then return false,"Check pump" end
    local a=D.resolve(b,r)
    if not a then return false,"Check "..r.label.." storage" end
    local v=socket(a,r,i)
    if level<3 and (i==2 or v) then return false,"Yard L3 to move or add a tap" end
    -- Saved cables can reconnect well after the outlet is visible.
    if v and require("sy_service").time(b)<30 then return false,"Waiting for saved cables" end
    if v and v:IsSocketConnectedOrHasCable() then return false,"Disconnect the cable first" end
    return true,nil,a,v
end

local function reserved(b,m)
    return require("sy_trunk_fit").reserved(S.read(S.hull(b,"Trunk")..".Route"),m)
end
function P.place(b,r,i,m)
    local ok,why,a,v=canPlace(b,r,i)
    if not ok then return false,why end
    if not S.check() or FindFirstOf("VoyageGameStateSubsystem"):HasPendingSaveGame() then
        return false,"Saving / Retry later"
    end
    if reserved(b,m) then return false,"Keep trunk clear" end
    if not M.free(b,m) then return false,"Mount obstructed" end
    local prefix=tap(b,r,i)
    local prior=M.read(S.read,prefix)
    if prior and not v then return false,"Check existing mount" end
    if v then pose(b,v,m) else v=create(b,a,r,i,m) end
    local saved=pcall(M.write,S.set,prefix,m)
    if not saved then
        if prior then pose(b,v,prior) M.write(S.set,prefix,prior)
        else
            a.ModuleComponent:RemoveExternalSocket(v)
            v:K2_DestroyComponent(a)
            sockets[id(r,i)]=nil
            S.set(prefix..".x",0)
        end
        return false,"Cannot save mount"
    end
    return true,r.label.." / Tap "..i.." fitted"
end

local pending
function P.page(b,v,action,lines,level)
    local options={}
    for _,r in ipairs(lines) do
        if P.owned(b,r) then
            for i=1,level>=3 and 2 or 1 do options[#options+1]={r,i} end
        end
    end
    if #options==0 then return "No auxiliary branches.\nVisit Ship Engineering from yard level 2.",0 end
    local n=v.tap or 1
    if action=="up" or action=="down" then
        n=n+(action=="up" and -1 or 1)
        v.notice=nil
    end
    n=(n-1)%#options+1
    v.tap=n
    local r,i=table.unpack(options[n])
    local ok,why=canPlace(b,r,i)
    local placed=M.read(S.read,tap(b,r,i))
    if action=="apply" and ok then
        pending={b=b,r=r,i=i}
        v.notice="Exit PECO. Aim and press E to mount."
    end
    return table.concat({
        ("%s   Tap %d   %d/%d    Up / Down"):format(r.label,i,n,#options),
        "In / out    "..rate(r).." per tap"..(R.owned(b,r) and "    20 m reel" or ""),
        level<3 and "First mount fixed until level 3" or "Two taps share the branch",
        placed and ("Mounted   %d  %d  %d cm"):format(placed.x,placed.y,placed.z) or "Awaiting placement",
        "",
        why or (placed and "Set to reposition" or "Set to place"),
        "Use a clear ship wall, ceiling or floor.",
        "Right mouse cancels placement.",
        v.notice or ""
    },"\n"),n/#options
end

function P.reset() pending=nil end
function P.frame(pc,player,pressed,time)
    if not pressed then R.check(player,sockets) end
    local p=pending
    if not p then return end
    if not p.b:IsValid() or p.b:IsActorBeingDestroyed() or player==p.b then return P.reset() end
    if pc:HasCameraWidgetFocus() or pc.bShowMouseCursor then return end
    if pc:WasInputKeyJustPressed({KeyName=FName("RightMouseButton")}) then return P.reset() end
    if p.finish then
        if time>=p.finish then return P.reset() end
        return p.message
    end
    if pressed and not p.mount then return p.message or "Aim at the hull" end
    if pressed then
        local ok,why=M.clear(p.b,p.mount)
        if ok then ok,why=P.place(p.b,p.r,p.i,p.mount) end
        p.message=why
        if ok then p.finish=time+2 end
        return p.message
    end
    if not p.next or time>=p.next then
        local m,why=M.aim(p.b,pc)
        if m and reserved(p.b,m) then m,why=nil,"Keep trunk clear" end
        p.mount=m
        p.message=p.r.label.." "..p.i.."   /   "..(why or "E   Mount outlet").."   /   RMB   Cancel"
        p.next=time+.15
    end
    return p.message
end
return P

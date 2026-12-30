-- Use the game's integrated line, never add disposable cables to the bag.
local S=require("sy_state")
local D=require("sy_storage")
local M=require("sy_mount")
local boat=require("sy_boat")
local R={}
local items={Battery="Electricity",Fresh="Water",Salt="Water",Diesel="Fuel",
    Oil="Fuel",Petrol="Fuel",Oxygen="Gas",Methane="Gas",CO2="Gas"}
local function item(r)
    local n="DA_Cable_"..items[r.id]
    local path="/Game/Data/Assets/Cable/"..n.."."..n
    local a=StaticFindObject(path)
    if not a:IsValid() then a=LoadAsset(path) end
    return a
end
local function key(b,r) return S.hull(b,r.id)..".Reel" end
function R.owned(b,r) return S.read(key(b,r))==1 end
function R.quote(r)
    return {kind="reel",rate="20 m",resource=r,level=4,
        cost={{"AdvancedAlloyMesh",2},{"ConnectorPorts",2},{"LogicChip",2},{"Plastic",10}}}
end

function R.configure(v,r)
    local cable=item(r)
    assert(cable:IsValid(),"Check cable type")
    v.IntegratedCable=cable
    v.IntegratedCableLength=2000
    v.bAllowMountedCable=false
end

function R.allowed(b,r)
    local P=require("sy_flow")
    if S.read("Level")<4 then return false,"Needs yard level 4" end
    if not b or not P.owned(b,r) then return false,"Fit high flow first" end
    if R.owned(b,r) then return false,"Already installed" end
    local a=D.resolve(b,r)
    if not a then return false,"Check storage" end
    local found={}
    -- Older saves can have two mounts. Check and convert both together.
    for i=1,2 do
        local v,m=P.tap(b,r,i,a)
        if m then
            if not v then return false,"Check wall socket" end
            if require("sy_service").time(b)<30 then return false,"Waiting for saved cables" end
            if v:IsSocketConnectedOrHasCable() then return false,"Disconnect wall socket" end
            if not M.free(b,m,{a}) then return false,"Clear wall socket" end
            found[#found+1]=v
        end
    end
    if #found==0 then return false,"Place wall socket in Build" end
    if not item(r):IsValid() then return false,"Missing cable type" end
    return true,nil,found
end

function R.buy(b,r,near,site,time)
    local taps,prior=nil,{}
    local ok,why=S.buy(key(b,r),R.quote(r).cost,function()
        if boat()~=b or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        local eligible,msg
        eligible,msg,taps=R.allowed(b,r)
        return eligible,msg
    end,function()
        for i,v in ipairs(taps) do
            prior[i]={v.IntegratedCable,v.IntegratedCableLength,v.bAllowMountedCable}
            R.configure(v,r)
        end
        return true
    end,function()
        for i,snapshot in ipairs(prior) do
            local v=taps[i]
            v.IntegratedCable=snapshot[1]:IsValid() and snapshot[1] or nil
            v.IntegratedCableLength=snapshot[2]
            v.bAllowMountedCable=snapshot[3]
        end
        return true
    end)
    if not ok then return why end
    site.animate(time,b,D.resolve(b,r))
    return "20 m reel fitted"
end

-- Native cable length includes slack and can briefly exceed MaxLength.
-- Limit reach by plug separation while the player is carrying our line.
function R.check(player,sockets)
    if not player:IsA(StaticFindObject("/Script/Voyage.VoyageBaseCharacter")) or not player:IsGrabbingObject() then return end
    local endPoint=player:GetGrabbedObject()
    if not endPoint:IsValid() then return end
    local cable=endPoint:GetOwner()
    if not cable:IsValid() or not cable:IsA(StaticFindObject("/Script/Voyage.ModulesConnectCable"))
        or not cable.bIntegratedCable or cable:IsConnected() then return end
    for _,v in pairs(sockets) do
        if v:IsValid() and v.IntegratedCable:IsValid() then
            local l=v.ConnectionCable:get()
            if l:IsValid() and l:GetAddress()==cable:GetAddress() then
                local a,p=v:K2_GetComponentLocation(),endPoint:K2_GetComponentLocation()
                if (a.X-p.X)^2+(a.Y-p.Y)^2+(a.Z-p.Z)^2>2000^2 then
                    player.PhysicsGrabber:ReleaseObject(false)
                end
                return
            end
        end
    end
end
return R

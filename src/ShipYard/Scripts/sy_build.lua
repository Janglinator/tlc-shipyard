-- Build is the only placement entry point. These are fittings already paid
-- for at the yard. The menu never creates a vanilla item or consumes parts.
local S=require("sy_state")
local K=require("sy_catalog")
local M=require("sy_mount")
local P=require("sy_flow")
local R=require("sy_reel")
local W=require("sy_wireless")
local N=require("sy_node")
local H=require("sy_structure")
local Menu=require("sy_build_menu")
local V=require("sy_build_preview")
local fit=require("sy_fit")
local B={}
local pending
local icons={Diesel="Fuel",Battery="Electric",Petrol="Fuel",Fresh="Water",Salt="Water",
    Oxygen="Gas",CO2="Gas",Methane="Gas",Oil="Fuel"}

local function wallSocket(b,r)
    local i,m=P.wallSocket(b,r)
    local rate=P.quote(r).rate
    local line=r.id=="Battery" and "power cable" or "hose"
    local resource=r.id=="Battery" and "electricity" or (r.id=="CO2" and r.label or r.label:lower())
    local action=R.owned(b,r) and "Use the built-in 20 m "..line or "Attach a "..line
    return {kind="tap",r=r,i=i,group="Wall sockets",name=r.label,
        icon="Cable/DA_Module_WallSocket_"..icons[r.id],
        caption=(m and "Move" or "Place").."  /  "..rate,
        description=("Connect directly to the ship's integrated storage. %s to transfer %s in either direction at up to %s. Disconnect before moving."):format(action,resource,rate)}
end

function B.choices(b)
    local rows={}
    if not b then return rows end
    local scope <close> = S.beginSync()
    local level=S.read("Level")
    local function equipment(kind,name,icon,caption,description)
        rows[#rows+1]={kind=kind,group="Equipment",name=name,icon=icon,caption=caption,description=description}
    end
    if N.owned(b) then
        equipment("node","Universal node","Cable/DA_Cable_Extender_Electricity",N.mount(b) and "Move" or "Place",
            "Adds a nine-port panel linked to the ship's integrated storage. Ports activate as you install their stores. Disconnect all lines before moving.")
    end
    if level>=6 and W.mark(b)==1 then
        equipment("wireless","Wireless power","Parts/DA_Part_MagneticCoil",W.ready(b) and "Move" or "Place",
            "Uses the ship's battery to supply up to 12 kW total to unwired equipment within 12 m. Switch it on in PECO > Engineering > Wireless.")
    end
    if H.entitled(b) then
        equipment("step","Service step","Loot/New/Metal/DA_ItemLoot_Metal_Stair_02",H.location(b)~=0 and "Stow" or "Place",
            "Adds a raised foothold on the forward cargo deck. Aim at a clear mounting point to place it or at the step to stow it.")
    end
    if level<2 then return rows end
    for _,r in ipairs(K.list) do
        if P.owned(b,r) then rows[#rows+1]=wallSocket(b,r) end
    end
    return rows
end

function B.reset()
    pending=nil
    Menu.clear()
    V.clear()
end

local function preview(b,pc,item)
    local scope <close> = S.beginSync()
    local survey <close> = fit.beginSync(true)
    if item.kind=="step" then return H.target(b,pc) end
    local m,reason=M.target(b,pc)
    if not m then return nil,reason end
    if item.kind=="node" then
        local _,why=N.check(b,m)
        return m,why
    end
    local previous
    if item.kind=="tap" then
        local ok,why=P.canPlace(b,item.r,item.i)
        if not ok then return m,why end
        previous=select(2,P.tap(b,item.r,item.i))
    elseif S.read("Level")<6 or W.mark(b)~=1 then return m,"Check wireless order" end
    local clear,why=M.free(b,m)
    if not clear then return m,why or "Mount obstructed" end
    return m,M.fittingBlocked(b,m,item.kind,previous)
end

local function commit(b,item,m)
    local scope <close> = S.beginSync()
    if item.kind=="tap" then return P.place(b,item.r,item.i,m) end
    if item.kind=="wireless" then return W.place(b,m) end
    if item.kind=="node" then return N.place(b,m) end
    if item.kind=="step" then return H.place(b,m) end
end

local function key(pc,name)
    return pc:WasInputKeyJustPressed({KeyName=FName(name)})
end
function B.frame(pc,player,b,time,pressed)
    if not b or not b:IsValid() or b:IsActorBeingDestroyed() or player==b then
        B.reset()
        return
    end
    local p=pending
    if pressed then return p and p.message end
    if not p then
        local item=Menu.frame(pc,b,B.choices)
        if not item or item.locked then return end
        Menu.clear()
        pc:RemoveOverlayWidget()
        local h=player.WeaponHolsterComponent
        if h:IsValid() and h:HasActiveSlotActor() then h:HolsterEquipment(h:GetActiveSlot()) end
        pending={b=b,player=player,item=item,closing=time+1.5,message="Aim at the ship within 3 m"}
        return pending.message
    end
    if b~=p.b or player~=p.player
        or key(pc,"RightMouseButton") or key(pc,"Gamepad_FaceButton_Right") then return B.reset() end
    -- The native overlay fades out over several frames. Don't cancel the
    -- selection on its own cursor or accept the click that closed the menu.
    local h=player.WeaponHolsterComponent
    if pc:HasCameraWidgetFocus() or pc.bShowMouseCursor or h:IsValid() and h:HasActiveSlotActor() then
        if p.closing and time<p.closing then return p.message end
        return B.reset()
    end
    p.closing=nil
    if p.finish then
        if time>=p.finish then return B.reset() end
        return p.message
    end
    local item=p.item
    -- Only commit a preview the player has seen. Re-trace and recheck
    -- clearance, ownership, live cables and save state inside each setter.
    if p.mount and (key(pc,"LeftMouseButton") or key(pc,"Gamepad_RightTrigger")) then
        local ok,why=commit(b,item,p.mount)
        V.clear()
        p.message,p.mount,p.next=why,nil,time+.8
        if ok then p.finish=time+1.6 end
    elseif not p.next or time>=p.next then
        local m,why=preview(b,pc,item)
        V.show(b,m,item.kind,m~=nil and not why)
        p.mount=not why and m or nil
        local action=item.caption:match("^%w+")
        local name=item.name..(item.kind=="tap" and " wall socket" or "")
        p.message=name.."   /   "..(why or "LMB or RT   "..action).."   /   RMB or B   Cancel"
        p.next=time+.08
    end
    return p.message
end
return B

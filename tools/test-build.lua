-- Build's central browser shares types with workbench fabricators. Validate
-- the active path before substituting tile clicks in the placement tests.
local base="src/ShipYard/Scripts/"
local function yes() return true end
local function no() return false end
local function widget(class)
    local w={IsValid=yes}
    function w:GetAddress() return self end
    function w:GetClass() return self end
    function w:GetFName() return self end
    function w:ToString() return class end
    function w:GetParent() return self.parent end
    return w
end
local pc,player,b,other=widget(),widget(),widget(),widget()
b.IsActorBeingDestroyed,other.IsActorBeingDestroyed=no,no
do
    local menu=assert(loadfile(base.."sy_build_menu.lua"))()
    local rail=widget()
    function rail:GetChildrenCount() return 2 end
    local tab,screen,patterns=widget(),widget(),widget()
    tab.parent,screen.parent=widget(),tab
    function tab.parent:GetActiveWidget() return self.selected end
    patterns.GroupRail,patterns.NavigationContainerRootPanel=rail,widget()
    screen.PatternSelectionWidget=patterns
    local center=widget("BP_VoyageCentralWidget_C")
    center.WBP_Fabricator_Screen=screen
    local overlay=widget("BP_VoyageOverlayMenuWidget_C")
    function overlay:GetCurrentChildWidget() return self.child end
    function pc:GetPlayerFocusWidget() return self.focus end
    local opened=0
    local function choices(ship)
        assert(ship==b)
        opened=opened+1
        return {}
    end
    pc.focus=screen
    menu.frame(pc,b,choices)
    pc.focus,overlay.child=overlay,screen
    menu.frame(pc,b,choices)
    overlay.child,tab.parent.selected=center,tab
    menu.frame(pc,b,choices)
    screen.bShowBuildable,tab.parent.selected=true,widget()
    menu.frame(pc,b,choices)
    tab.parent.selected=tab
    menu.frame(pc,nil,choices)
    assert(opened==0,"Only the main menu's active Build tab can offer fittings")
    menu.frame(pc,b,choices)
    menu.frame(pc,b,choices)
    assert(opened==1,"Build only scans the catalog once per open")
    pc.focus=nil
    menu.frame(pc,b,choices)
end

-- Keep progression tied to one boat. No build path can bill, grant,
-- or refund anything in this fixture.
local main,data=b,{Level=1}
local K=assert(loadfile(base.."sy_catalog.lua"))()
local function noPayment()error("Build must not edit progression or inventory")end
local S={check=yes,buy=noPayment,set=noPayment,beginSync=function() end}
function S.hull(ship,id)
    assert(ship==b or ship==other)
    return ship==b and id or "other."..id
end
function S.read(k) return data[k] or 0 end
local hit={x=12,y=45,z=-28,pitch=0,yaw=90}
local blocked,offship,selected,preview,key,time=false,false,nil,nil,nil,0
local overlays,actions=0,{}
local holster=widget()
function holster:HasActiveSlotActor() return self.active end
function holster:GetActiveSlot() return 4 end
function holster:HolsterEquipment(i) assert(i==4) self.active=false end
player.WeaponHolsterComponent=holster
function pc:RemoveOverlayWidget() overlays=overlays+1 self.bShowMouseCursor=false end
function pc:K2_GetPawn() return player end
function pc:HasCameraWidgetFocus() return false end
function pc:WasInputKeyJustPressed(k) return k.KeyName==key end
local function aim(ship,controller)
    assert(ship==b and controller==pc)
    if offship then return nil,"Aim at the ship" end
    return hit
end
local function clear(ship,m)
    assert(ship==b and m==hit)
    if blocked then return false,"Occupied" end
    return true
end
local function place(kind,ship,m,r,i)
    assert(ship==b and m==hit and not offship and not blocked)
    actions[#actions+1]={kind=kind,r=r,i=i}
    return true,"Fitted"
end
local function fitting(kind)
    return function(ship,m)return place(kind,ship,m)end
end
local deps
deps={
    sy_catalog=K,sy_state=S,sy_boat=function()return main end,
    sy_build_menu={clear=function()end,frame=function(controller,ship,choices)
        assert(controller==pc and choices==deps.sy_build.choices)
        local item=selected
        selected=nil
        return item
    end},
    sy_build_preview={clear=function() preview=nil end,show=function(ship,m,kind,ok)
        assert(ship==b)
        preview=m and {kind=kind,ok=ok} or nil
    end},
    sy_fit={beginSync=function()end},sy_cycle={},sy_trunk_fit={},sy_reel={},sy_policy={},sy_step={},
    sy_storage={resolve=function()return {}end,
        mark=function(ship,r)return S.read(S.hull(ship,r.id))end}
}
local env=setmetatable({require=function(k)return assert(deps[k],k)end,FName=tostring},{__index=_G})
local function loadMod(k)
    local m=assert(loadfile(base..k..".lua","t",env))()
    deps[k]=m
    return m
end
local M=loadMod("sy_mount")
M.target,M.free,M.clear,M.fittingBlocked=aim,clear,clear,function()end
local P,W,N,H=loadMod("sy_flow"),loadMod("sy_wireless"),loadMod("sy_node"),loadMod("sy_structure")
function P.place(ship,r,i,m)return place("tap",ship,m,r,i)end
W.place,N.place,H.place=fitting("wireless"),fitting("node"),fitting("step")
N.check,H.target=clear,aim
local B=loadMod("sy_build")
local function tick(input,pressed,actor)
    time,key=time+.12,input
    return B.frame(pc,actor or player,main,time,pressed)
end
local function pick(item)
    local old=overlays
    selected,holster.active,pc.bShowMouseCursor=item,true,true
    assert(tick() and overlays==old+1 and not selected and not holster.active)
end
local function save(k,v)data[k]=v end
local function find(kind,r,i)
    for _,row in ipairs(B.choices(b)) do
        if row.kind==kind and row.r==r and row.i==i then return row end
    end
end
local battery=K.list[2]
assert(#B.choices(nil)==0 and #B.choices(b)==0)
data["Battery.Flow"]=1
assert(#B.choices(b)==0)
data.Level=2
local pair=B.choices(b)
assert(#pair==2 and pair[1].group=="Wall sockets" and pair[2].group==pair[1].group)
assert(pair[1].caption=="Place  /  Tap A" and pair[2].caption=="Place  /  Tap B")
M.write(save,"Battery.Flow.1",hit)
local first=find("tap",battery,1)
assert(first.caption=="Move  /  Tap A" and not first.locked)
assert(find("tap",battery,2).caption=="Place  /  Tap B")
pick(first)
assert(tick():find("Battery Tap A") and preview.ok)
assert(not tick("RightMouseButton") and not preview and #actions==0)
data.Level=3
assert(#B.choices(b)==2 and find("tap",battery,1).caption==first.caption)
data.Level=6
assert(#B.choices(b)==2,"Yard level alone must not grant any equipment")
data.Diesel=1
assert(not find("step"))
data.Fresh=1
assert(find("step").caption=="Place")
data.Step=5
assert(find("step").caption=="Stow")
data.Level,data.Step,data.Trunk,data.Wireless=4,0,1,1
assert(not find("node") and not find("wireless"))
data.Level=5
assert(find("node") and not find("wireless"))
data.Level,data["Wireless.Build"]=6,1
assert(find("wireless").caption=="Place")
for _,r in ipairs(K.list)do data[r.id..".Flow"]=1 end
assert(#B.choices(b)==21 and #B.choices(other)==0)
local all=B.choices(b)
for n,r in ipairs(K.list)do
    for i=1,2 do
        local row=all[3+(n-1)*2+i]
        assert(row.kind=="tap" and row.r==r and row.i==i and row.group=="Wall sockets")
        assert(row.name==r.label and row.icon and not row.locked)
    end
end

-- Arming a fitting never commits it. Require a clear preview and a fresh
-- click, dispatch exactly once, then time out the success notice.
local tap=find("tap",battery,2)
for _,item in ipairs({tap,find("step"),find("wireless"),find("node")}) do
    local count=#actions
    pick(item)
    pc.bShowMouseCursor=true
    assert(tick() and not preview,"Wait for the closing menu to release its cursor")
    pc.bShowMouseCursor=false
    assert(tick("LeftMouseButton") and preview.ok and preview.kind==item.kind and #actions==count)
    assert(tick(nil,true) and #actions==count,"Interact cannot place a fitting")
    assert(tick("LeftMouseButton") and #actions==count+1 and not preview)
    local a=actions[#actions]
    assert(a.kind==item.kind and a.r==item.r and a.i==item.i)
    tick("LeftMouseButton")
    assert(#actions==count+1)
    time=time+2
    assert(not tick())
end
assert(#actions==4)
pick(tap)
offship=true
assert(tick() and not preview)
tick("LeftMouseButton")
offship,blocked=false,true
assert(tick() and preview and not preview.ok)
tick("LeftMouseButton")
blocked=false
assert(tick() and preview.ok and #actions==4)
assert(not tick("RightMouseButton") and not preview)
assert(not tick("LeftMouseButton") and #actions==4)
pick(find("node"))
tick()
main=other
assert(not tick("LeftMouseButton") and not preview)
main=b
pick(find("wireless"))
tick()
assert(not tick("LeftMouseButton",false,b) and not preview and #actions==4)
-- A stale browser row cannot arm a branch after its entitlement is gone.
pick(tap)
data["Battery.Flow"]=0
assert(tick() and preview and not preview.ok)
tick("Gamepad_RightTrigger")
assert(#actions==4 and not tick("Gamepad_FaceButton_Right") and not preview)
data["Battery.Flow"]=1
pick(tap)
assert(tick() and preview.ok and tick("Gamepad_RightTrigger"))
assert(not preview and #actions==5 and actions[5].i==2)
B.reset()
print("Checked active Build tab, 21 fittings, unlocks, preview, confirmation, cancellation and hull changes")

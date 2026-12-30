-- Run from the repository root with Lua 5.4. Drive the cabinet glass
-- through the reticle ray without emulating any keyboard shortcuts.
local function noop() end
local function yes() return true end
local eye={X=0,Y=86000-2510,Z=265}
local view={Yaw=-90,Pitch=0}
local blocked,ready,parts=false,true,true
local stabilizer=false
local player={K2_GetActorLocation=function() return {X=eye.X,Y=eye.Y,Z=202} end}
local camera={IsValid=yes,GetCameraLocation=function() return eye end,GetCameraRotation=function() return view end}
local pc={PlayerCameraManager=camera,K2_GetPawn=function() return player end}
local objects={
    PlayerController=pc,
    VoyagePlayerState={IsValid=yes,HasSkill=yes},
    VoyageQuestSubsystem={GetQuestByPrimaryAssetId=function() return {IsValid=yes} end,
        IsQuestsCompletedIdGameProgress=yes}
}
local function text()
    return {SetTextRenderColor=noop,SetHorizontalAlignment=noop,K2_SetText=function(self,t)
        assert(not t:find("F[5-9]"),t)
        self.value=t
    end}
end
local site={mesh=noop,solid=noop,label=text,light=function() return {SetSpecularScale=noop,SetLightColor=noop} end,
    actors={},rig=function()return {actor={SetActorHiddenInGame=noop,SetActorScale3D=noop},mark=noop,move=noop}end,animate=noop}
local state={Level=1,Intro=1,Pinned=0}
local debits,mark,mount=0,0,nil
local function quote(cost)
    local rows={}
    for i,row in ipairs(cost) do
        rows[i]={id=row[1],need=row[2],have=parts and row[2] or 0,
            item={Name={ToString=function()return row[1] end}}}
    end
    return rows
end
local hull={K2_GetActorLocation=function()return {X=470000,Y=86000}end,K2_GetActorRotation=function()return {Yaw=0}end}
local branches={}
local flow={}
function flow.quote(r)
    return {resource=r,kind="flow",cost={{"ConnectorPorts",3},{"AlloyFrame",2}},level=2,
        rate=r.id=="Battery" and "500 kW" or "10 L/s"}
end
function flow.owned(b,r) return branches[r.id]==b end
function flow.allowed(b,r)
    if state.Level<2 then return false,"Yard L2" end
    if r.id=="Salt" then return false,"Install salt water first" end
    if flow.owned(b,r) then return false,"Already fitted" end
    return true
end
function flow.buy(b,r,near,where,time)
    assert(near() and ready and b==hull and parts and where==site and time==1)
    assert(flow.allowed(b,r))
    branches[r.id]=b
    debits=debits+1
    return "Installed"
end
local reels,mounted,connected={},false,false
local reel={}
function reel.quote(r)
    return {resource=r,kind="reel",cost={{"ConnectorPorts",4},{"LogicChip",1}},level=4,rate="20 m"}
end
function reel.owned(b,r) return reels[r.id]==b end
function reel.allowed(b,r)
    if state.Level<4 then return false,"Yard L4" end
    if not flow.owned(b,r) then return false,"Install high flow" end
    if not mounted then return false,"Place wall socket in Build" end
    if connected then return false,"Disconnect wall socket first" end
    if reel.owned(b,r) then return false,"Already fitted" end
    return true
end
function reel.buy(b,r,near,where,time)
    assert(near() and ready and b==hull and parts and where==site and time==1)
    assert(reel.allowed(b,r))
    reels[r.id]=b
    debits=debits+1
    return "Installed"
end
local machineMarks,stores={},false
local machines={}
function machines.mark(b,r) return machineMarks[r.id] or 0 end
function machines.allowed(b,r,q)
    if state.Level<q.level then return false,"Yard L"..q.level end
    if not stores then return false,"Install salt water first" end
    return true
end
function machines.buy(b,r,near,where,time,q)
    assert(near() and ready and b==hull and parts and where==site and time==1)
    assert(q.mark==machines.mark(b,r)+1 and machines.allowed(b,r,q))
    machineMarks[r.id]=q.mark
    debits=debits+1
    return "Installed"
end
local modules={
    sy_state={read=function(k) return state[k] or 0 end,set=function(k,v) state[k]=v end,
        check=yes,hull=function(_,key) return key or "A" end,quote=quote,
        buy=function(key,bill,validate,apply,_,prior,target)
            if key=="Cargo.Steps" then
                assert(parts and (state[key] or 0)==prior and target==prior+1 and validate() and apply())
                state[key]=target
                debits=debits+1
                return true
            end
            if key:match("^Handling%.") then
                assert(not state[key] and parts and validate())
                state[key]=1
                debits=debits+1
                return true
            end
            assert(key=="Level" and parts and state.Level==prior and validate())
            state.Level=target
            debits=debits+1
            return true
        end},
    sy_intro={diagnose=function() state.Intro=2 return true end},
    sy_storage={mark=function() return mark end},
    sy_moonpool={ready=yes},
    sy_cargo={supported=yes,install=function()return yes,yes end},
    sy_flow=flow,
    sy_reel=reel,
    sy_machines=machines,
    sy_drive={supported=yes},
    sy_hull={reinforce=function() end,supported=function(_,id)
        if id=="Stabilizer" and not stabilizer then return false,"Check stock stabilizer" end
        return true
    end},
    sy_wireless={list={{id="Wireless",label="Wireless power"}},mark=function()return 0 end,
        allowed=yes,quote=function(r)return {kind="wireless",resource=r,level=6,mark=1,
            title=r.label,cost={{"PowerCore",2}},rate="12 m",hint="80%"} end},
    sy_trunk={list={{id="Trunk",label="Universal trunk"}},mark=function()return 0 end,
        allowed=yes,quote=function(r)return {kind="trunk",resource=r,level=5,mark=1,
            title=r.label,cost={{"ConnectorPorts",18}},rate="9 paired lines",hint="500 kW"} end},
    sy_boat=function() return hull end,
    sy_yard={envelope={length=4830,width=2030,points={{-2172,560},{2055,0}}},berth=function()
        if ready then return "READY",hull end
        return "LOWER ANCHORS"
    end},
    sy_preview={check=yes}
}
modules.sy_audio=function()return {play=noop}end
modules.sy_geometry={rot=noop,at=noop}
local env=setmetatable({
    require=function(name) return assert(modules[name],name) end,
    FText=tostring,FName=tostring,FindFirstOf=function(id) return assert(objects[id],id) end,
    LoadAsset=function()return {IsValid=function()return false end}end,
    StaticFindObject=function(path)
        if path:find("DA_Skill_Engineering_Storage_Container") then return {IsValid=yes} end
        return {IsValid=function()return false end,LineTraceSingleByProfile=function() return blocked end}
    end
},{__index=_G})
for _,name in ipairs({"sy_letter","sy_console","sy_refit","sy_operations","sy_cargo_order","sy_moon_order","sy_levels","sy_catalog","sy_recipes","sy_handling","sy_terminals"}) do
    modules[name]=assert(loadfile("src/ShipYard/Scripts/"..name..".lua","t",env))()
end
modules.sy_catalog.skill=function() return true,"Learned" end
local C=modules.sy_console
site.operationsX=-1775
modules.sy_terminals.build(site,function(b,q,fit,near)
    assert(near() and ready and b==hull and parts and q.mark==mark+1)
    mark=q.mark
    mount=fit and fit.index
    debits=debits+1
    return "Installed"
end)
C.new(site,0,C.quay,"02",function() return {"Repair"} end,function() error("Wrong panel") end)
C.refresh(site,0)
local panel
for _,p in ipairs(site.panels) do if p.x==1450 then panel=p end end

local left,right,prev,nextItem={-96,149},{96,149},{-149,295},{149,295}
local function aim(slot)
    local dx,z=table.unpack(slot)
    view.Yaw=math.deg(math.atan(-200,dx))
    view.Pitch=math.deg(math.atan(z-eye.Z,math.sqrt(200^2+dx^2)))
    return C.focus(site,player)
end
local function use(slot,expected)
    local prompt=aim(slot)
    assert(prompt and prompt:find(expected,1,true),tostring(prompt).." expected "..expected)
    assert(C.use(site,player,1))
end

eye.X=470000
assert(not aim(right) and not C.use(site,player,1))
eye.X=470000+1450
state.Level=0
C.refresh(site,0)
assert(not aim(right) and not aim(nextItem) and not aim({316,269}))
state.Level=1
C.refresh(site,0)
assert(not aim({-316,266}),"Locked High flow must not be actionable")
use({316,306-18.5*9},"Select Crude oil")
use({316,306-18.5},"Select Diesel")
assert(debits==0 and not aim({316,306-18.5}))
assert(not aim({0,230}) and not C.use(site,player,1))
blocked=true
assert(not aim(right))
blocked=false
use(right,"diagnostic")
assert(state.Intro==2 and debits==0)
use(left,"Pin parts")
assert(state.Pinned==1)
use(left,"Unpin")
assert(state.Pinned==0)
use(prev,"Previous resource")
use(right,"Review Cargo hold Mk I")
assert(panel.draw()[3]:find("One hold for cabin and workshop"))
use(right,"Cancel")
use(prev,"Previous resource")
use(right,"Crude oil")
assert(panel.draw()[3]:find("New tank and workshop socket"))
assert(not aim(prev) and not aim(nextItem),"No deck selector on tank orders")
use(right,"Cancel")
assert(debits==0)
use(nextItem,"Next resource") -- Cargo, permanent pin 46
use(nextItem,"Next resource")
use(right,"Review Diesel")
assert(panel.draw()[3]:find("keep connections"))
parts=false
C.refresh(site,2)
assert(aim(left):find("Pin"))
parts=true
assert(not C.use(site,player,2) and debits==0,"Pin changed into payment")
use(right,"Cancel")
assert(debits==0)
use(nextItem,"Next resource")
use(nextItem,"Next resource")
use(right,"Review Petrol")
assert(aim(left):find("Pay"))
ready=false
assert(not C.use(site,player,2) and debits==0)
ready=true
C.refresh(site,3)
use(right,"Review Petrol")
assert(not aim(prev))
use(left,"Pay")
assert(debits==1 and mark==1 and mount==nil)
C.use(site,player,4)
assert(debits==1)

eye.X=470000-1775
left,right={-90,149},{90,149}
local operations=site.panels[1]
assert(operations.x==-1775 and operations.draw().target==2)
for i=1,6 do
    use({-302,312-27*i},"Inspect level "..i)
    local detail=operations.draw()
    assert(detail.target==i and #detail.unlocks>=4 and not (i~=2 and aim(right)))
    if i>1 then
        assert(detail.data[1][1]=="Alloy Frame" and detail.data[4][1]=="Logic Chip")
        assert(detail.data[1][2]==({0,2,4,8,12,20})[i].." / "..({0,2,4,8,12,20})[i])
    end
end
assert(debits==1)
use({-302,258},"Inspect level 2")
use(left,"challenges")
use(right,"Find challenges")
use(left,"Back")
use(right,"Review yard")
assert(not aim({-302,150}) and operations.draw().target==2,"Review must freeze the selected level")
use(right,"Cancel")
assert(debits==1)
use(right,"Review yard")
assert(aim(left):find("Pay"))
parts=false
assert(not C.use(site,player,4) and debits==1)
parts=true
C.refresh(site,5)
use(left,"Pay for yard")
assert(state.Level==2 and debits==2)
assert(operations.draw().target==3 and not aim(left):find("Pay"))

-- Level 2 inserts High flow after the nine storage orders.
eye.X=470000+1450
left,right={-96,149},{96,149}
use({-316,266},"Browse High flow")
use({316,306-18.5*4},"Select Fresh water")
use({-316,286.5},"Browse Storage")
assert(panel.draw()[1]:find("Petrol"),"Remember the last item in each system")
-- A click between the last paint and a level change cannot bypass the gate.
assert(aim({-316,266}):find("Browse High flow"))
state.Level=1
assert(not C.use(site,player,1) and debits==2)
state.Level=2
C.refresh(site,6)
for i=4,10 do use(nextItem,"Next resource") end
local rows=panel.draw()
assert(rows[1]=="Diesel High flow" and rows[2]:find("10 L/s"))
assert(rows[3]=="Wall socket to integrated storage")
assert(rows[4]:find("Ports 3/3") and rows[4]:find("Frame 2/2"))
use(left,"Pin parts")
assert(state.Pinned==10 and state.PinnedMark==0)
use(right,"Review Diesel High flow")
assert(not aim(nextItem))
assert(not aim({-316,286.5}) and not aim({316,306-18.5*4}),"Quote freezes side panels")
use(right,"Cancel")
assert(debits==2)
use(right,"Review Diesel High flow")
assert(aim(left):find("Pay"))
parts=false
assert(not C.use(site,player,1) and debits==2)
parts=true
C.refresh(site,6)
ready=false
assert(not C.use(site,player,1) and debits==2)
ready=true
C.refresh(site,7)
use(right,"Review Diesel High flow")
use(left,"Pay and fit Diesel High flow")
assert(debits==3 and state.Pinned==0 and branches.Diesel==hull)
assert(not aim(right) and not aim(left) and panel.draw()[6]=="Build > Shipyard")
assert(panel.draw()[7]=="Disconnect socket to move it")
use(nextItem,"Next resource")
assert(panel.draw()[2]:find("500 kW"))
use(right,"Review Battery High flow")
use(right,"Cancel")
use(nextItem,"Next resource")
use(nextItem,"Next resource")
assert(aim(right):find("Review Fresh water High flow"))
use(nextItem,"Next resource")
assert(panel.draw()[7]=="Install salt water first" and not aim(right))
for i=6,9 do use(nextItem,"Next resource") end
assert(aim(right):find("Review Crude oil High flow"))
use(nextItem,"Next resource") -- Cargo
for i=1,4 do use(nextItem,"Next resource") end
use(nextItem,"Next resource")
assert(panel.draw()[1]=="Diesel Mk II" and debits==3)
for i=1,4 do use(prev,"Previous resource") end
use(prev,"Previous resource") -- Cargo
use(prev,"Previous resource")
assert(aim(right):find("Review Crude oil High flow"))

-- Handling unlocks before some lower pin numbers. Skip hidden groups
-- in both directions without renumbering any earlier pins.
state.Level=3
use(left,"Pin parts")
assert(state.Pinned==18)
use(nextItem,"Next resource")
assert(aim(right):find("Review Fuel injection") and panel.draw()[2]:find("Yard L3"))
use(nextItem,"Next resource")
assert(aim(right):find("Review Efficient motors"))
use(nextItem,"Next resource")
assert(not aim(right) and panel.draw()[7]=="Needs yard level 5")
use(nextItem,"Next resource")
assert(not aim(right) and panel.draw()[7]=="Needs yard level 4")
for i=4,#modules.sy_handling.list do use(nextItem,"Next resource") end
assert(panel.draw()[1]=="Cargo hold Mk I")
use(nextItem,"Next resource")
assert(panel.draw()[1]=="Moonpool" and aim(right):find("Review Moonpool"))
for i=1,4 do use(nextItem,"Next resource") end
assert(panel.draw()[1]=="Diesel Mk II")
state.Level=4
for i=1,4 do use(prev,"Previous resource") end
use(prev,"Previous resource") -- Cargo
for i=1,#modules.sy_handling.list do use(prev,"Previous resource") end
use(prev,"Previous resource")
assert(panel.draw()[1]=="Compact wind Mk I" and panel.draw()[3]=="Up to 5000 W")
for i=1,9 do use(prev,"Previous resource") end
assert(panel.draw()[1]=="Crude oil reel" and panel.draw()[7]=="Install high flow")
assert(not aim(right) and state.Pinned==18)
use(left,"Pin parts")
assert(state.Pinned==27)
for i=28,36 do use(nextItem,"Next resource") end
for i=1,#modules.sy_handling.list do use(nextItem,"Next resource") end
use(nextItem,"Next resource") -- Cargo
for i=1,4 do use(nextItem,"Next resource") end
use(nextItem,"Next resource")
for i=2,19 do use(nextItem,"Next resource") end
rows=panel.draw()
assert(rows[1]=="Diesel reel" and rows[2]:find("20 m") and rows[3]:find("mounted wall socket"))
assert(rows[4]:find("Ports 4/4") and rows[7]=="Place wall socket in Build" and not aim(right))
use(left,"Pin parts")
assert(state.Pinned==19)
mounted=true
C.refresh(site,8)
use(right,"Review Diesel reel")
assert(panel.draw()[3]=="Disconnect wall socket first")
use(right,"Cancel")
assert(debits==3)
use(right,"Review Diesel reel")
assert(aim(left):find("Pay"))
connected=true
assert(not C.use(site,player,1) and debits==3)
assert(panel.draw()[7]=="Disconnect wall socket first")
connected=false
C.refresh(site,9)
use(left,"Pay and fit Diesel reel")
assert(debits==4 and state.Pinned==0 and reels.Diesel==hull and branches.Diesel==hull)
assert(not aim(left) and not aim(right) and panel.draw()[4]:find("E to grab   /   Q to drop"))
use(nextItem,"Next resource")
assert(panel.draw()[1]=="Battery reel" and not aim(right))

-- Machine pages use the same glass and confirmation safeguards as reels.
for i=21,28 do use(nextItem,"Next resource") end
rows=panel.draw()
assert(rows[1]=="Desalination Mk I" and rows[2]:find("50%%") and rows[3]=="Up to 5000 L/h fresh water")
assert(rows[2]:find("Salt water + power",1,true))
assert(rows[4]:find("Pump 1/1") and rows[7]=="Install salt water first" and not aim(right))
use(left,"Pin parts")
assert(state.Pinned==28 and state.PinnedMark==1)
stores=true
C.refresh(site,10)
use(right,"Review Desalination Mk I")
assert(aim(left):find("Pay"))
machineMarks.Desal=1
assert(not C.use(site,player,1) and debits==4,"A stale quote purchased a different mark")
machineMarks.Desal=0
C.refresh(site,11)
use(right,"Review Desalination Mk I")
use(right,"Cancel")
use(right,"Review Desalination Mk I")
assert(aim(left):find("Pay"))
parts=false
assert(not C.use(site,player,1) and debits==4)
parts=true
C.refresh(site,12)
use(left,"Pay and fit Desalination Mk I")
assert(debits==5 and state.Pinned==0 and machineMarks.Desal==1)
assert(not aim(right) and panel.draw()[7]=="Yard L5")
state.Level=6
C.refresh(site,13)
for _,roman in ipairs({"II","III"}) do
    use(right,"Review Desalination Mk "..roman)
    use(left,"Pay and fit Desalination Mk "..roman)
    C.use(site,player,1)
end
assert(debits==7 and machineMarks.Desal==3 and panel.draw()[2]=="Fully upgraded")
assert(panel.draw()[4]:find("Salt water + power",1,true))
assert(not aim(left) and not aim(right))
use(nextItem,"Next resource")
assert(aim(right):find("Review Rain collector Mk I"))
assert(panel.draw()[2]:find("Rain above 0 C"))
local sources={"Air + power","Surplus diesel exhaust","Diesel engine heat","Crude oil + power",
    "CO2 + fresh water + power","Sunlight","Wind"}
for i=30,37 do
    use(nextItem,"Next resource")
    if i<37 then
        local details=panel.draw()
        assert(details[2]:find(sources[i-29],1,true) and details[3]:find("Up to"))
    end
    if i==33 or i==34 then
        rows=panel.draw()
        assert(rows[3]==(i==33 and "Up to 5000 L/h diesel + 1800 L/h petrol"
            or "Up to 60000 L/h oxygen + 30000 L/h methane"))
        local bill=table.concat(rows," ",4,6)
        assert(bill:find("Stabilizer 1/1") and bill:find("Matrix 1/1"))
    end
end
assert(aim(right):find("Review Universal trunk"))
use(left,"Pin")
assert(state.Pinned==37)
use(nextItem,"Next resource")
assert(aim(right):find("Review Wireless power"))
use(left,"Pin")
assert(state.Pinned==38)
use(nextItem,"Next resource")
use(left,"Pin")
assert(state.Pinned==39)
use(right,"Review Fuel injection")
use(right,"Cancel")
assert(state.Pinned==39 and debits==7)
use(right,"Review Fuel injection")
use(left,"Pay and fit Fuel injection")
assert(state.Pinned==0 and debits==8 and panel.draw()[2]=="Installed")
assert(panel.draw()[3]=="15% less fuel" and panel.draw()[4]:find("diesel engine"))
assert(not aim(left) and not aim(right))
use(nextItem,"Next resource")
assert(aim(right):find("Review Efficient motors"))
for i=41,43 do use(nextItem,"Next resource") end
rows=panel.draw()
assert(rows[2]:find("+25%",1,true) and rows[3]:find("damage stays"))
use(left,"Pin")
assert(state.Pinned==43)
use(nextItem,"Next resource")
rows=panel.draw()
assert(rows[2]:find("-20%",1,true) and rows[3]:find("Appearance"))
use(right,"Review Composite armor")
use(left,"Pay and fit Composite armor")
assert(panel.draw()[2]=="Installed" and not state["Handling.Hull"] and debits==9)
use(nextItem,"Next resource")
assert(panel.draw()[7]=="Check stock stabilizer" and not aim(right))
assert(panel.draw()[2]:find("roll and pitch") and panel.draw()[3]:find("powered stock stabilizer"))
stabilizer=true
C.refresh(site,14)
use(right,"Review Advanced stabilizer")
assert(aim(left):find("Pay"))
stabilizer=false
assert(not C.use(site,player,15) and debits==9)
use(right,"Cancel")
use(prev,"Previous resource")
use(prev,"Previous resource")
use(right,"Review Reinforced hull")
use(left,"Pay and fit Reinforced hull")
assert(debits==10 and state.Pinned==0 and state["Handling.Armor"]==1 and state["Handling.Hull"]==1)
use(nextItem,"Next resource")
use(nextItem,"Next resource")
stabilizer=true
C.refresh(site,16)
assert(aim(right):find("Review Advanced stabilizer"))
use({-316,225},"Browse Cargo")
assert(panel.draw()[1]=="Cargo hold Mk I")
-- An old parts list is readable before the player revisits the yard.
local pinText={Font={},IsValid=yes,GetClass=function()return {GetFName=function()
    return {ToString=function()return "TextBlock" end} end} end,
    SetVisibility=noop,SetFont=noop,SetShadowOffset=noop,SetShadowColorAndOpacity=noop,
    SetText=function(self,str)self.value=str end}
local canvas={IsValid=yes,GetAddress=function() return 123 end,GetOuter=noop,
    AddChildToCanvas=function()return {SetAnchors=noop,SetPosition=noop,SetAutoSize=noop}end}
objects.BP_VoyageIngameHud_C={IsValid=yes,IsInViewport=yes,CanvasPanel_0=canvas}
env.StaticConstructObject=function() return pinText end
for i,roman in ipairs({"I","III","V","VI"}) do
    state.Pinned,state.PinnedMark=46,i
    modules.sy_terminals.pin()
    assert(pinText.value:find("Cargo hold Mk "..roman.."   /   Pinned",1,true))
    assert(not state.PinnedCargoV2 and not state["Cargo.Steps"])
end
state.Pinned=0
use(left,"Pin")
assert(state.Pinned==46 and state.PinnedMark==1 and state.PinnedCargoV2==1)
use(right,"Review Cargo hold Mk I")
assert(not aim({-316,286.5}))
use(right,"Cancel")
assert(debits==10 and state.Pinned==46)
for i,stage in ipairs({"hold Mk I","hold Mk II","hold Mk III","hold Mk IV","hold Mk V","hold Mk VI",
        "expansion 1","expansion 2"}) do
    local level=math.min(i,6)
    if i>1 then
        state.Level=level-1
        C.refresh(site,17)
        assert(not aim(right) and panel.draw()[7]=="Needs yard level "..level)
    end
    state.Level=level
    C.refresh(site,18)
    if i>1 then use(left,"Pin") end
    modules.sy_terminals.pin()
    assert(pinText.value:find("Cargo "..stage.."   /   Pinned",1,true))
    assert(state.Pinned==46 and state.PinnedMark==i)
    if i>6 then
        local order=panel.draw()
        assert(order[3]:find("Repeatable") and order[3]:find("+400 kg",1,true))
        assert(order[4]:find("Frame 8/8") and order[4]:find("Screen 2/2"))
        assert(pinText.value:find("DisplayScreen   2/2",1,true))
    end
    use(right,"Review Cargo "..stage)
    use(left,"Pay and fit Cargo "..stage)
    assert(state.Pinned==0 and state["Cargo.Steps"]==i and debits==10+i)
end
assert(panel.draw()[1]=="Cargo expansion 3" and panel.draw()[2]:find("2400 kg"))
use(right,"Review Cargo expansion 3")
assert(aim(left):find("Pay"))
state["Cargo.Steps"]=9
assert(not C.use(site,player,18) and debits==18,"Stale confirmation bought a different expansion")
assert(panel.draw()[1]=="Cargo expansion 4")
state["Cargo.Steps"]=6+(268435200-1200)//400
C.refresh(site,19)
assert(panel.draw()[2]=="Capacity limit" and panel.draw()[3]=="268435200 kg")
assert(not aim(left) and not aim(right))
-- A four-tier save's second order is the 400 kg stage, now Mk III.
state.Cargo,state["Cargo.Steps"]=1,0
state.Pinned,state.PinnedMark,state.PinnedCargoV2=46,2,0
C.refresh(site,20)
use(right,"Review Cargo hold Mk II")
use(left,"Pay and fit Cargo hold Mk II")
assert(state.Pinned==46 and state["Cargo.Steps"]==1)
modules.sy_terminals.pin()
assert(pinText.value:find("Cargo hold Mk III   /   Pinned",1,true))
use(right,"Review Cargo hold Mk III")
use(left,"Pay and fit Cargo hold Mk III")
assert(state.Pinned==0 and state["Cargo.Steps"]==2 and debits==20)
use({-316,139.5},"Browse Moonpool")
-- Previous-page traversal visited the final sonar page. Returning
-- to its group should keep it and show all seven ingredients.
rows=panel.draw()
assert(panel.buttons.group9.entry[2] and rows[1]=="Dive sonar Mk I")
assert(rows[3]:find("Maps submerged ore"))
local _,count=table.concat(rows," ",4,6):gsub("%d+/%d+","")
assert(count==7)
use({316,287.5},"Select Moonpool")
assert(panel.draw()[1]=="Moonpool" and panel.draw()[3]:find("Drop anchor"))
use({316,269},"Select Dive power")
assert(panel.draw()[7]=="Fit moonpool first" and panel.draw()[2]:find("ship battery"))
use({316,250.5},"Select Heal station")
assert(panel.draw()[2]:find("vitality") and panel.draw()[3]:find("Connect your suit"))
use({-316,158},"Browse Wireless")
assert(panel.buttons.group8.entry[2] and panel.draw()[1]=="Wireless power")
use({-316,245.5},"Browse Handling")
assert(aim(right):find("Review Advanced stabilizer"))
eye.Y=eye.Y+330
assert(not aim(right) and not C.use(site,player,6))
print("Checked aimed menus, diagnostics, storage, cargo, high flow, reels, machines, pins, mounts, cancellation and payment")

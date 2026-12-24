-- Run from the repository root with Lua 5.4. Drive the cabinet glass
-- through the reticle ray without emulating any keyboard shortcuts.
local function noop() end
local function yes() return true end
local eye={X=0,Y=86000-2510,Z=265}
local view={Yaw=-90,Pitch=0}
local blocked,ready,parts=false,true,true
local player={K2_GetActorLocation=function() return {X=eye.X,Y=eye.Y,Z=202} end}
local camera={IsValid=yes,GetCameraLocation=function() return eye end,GetCameraRotation=function() return view end}
local pc={PlayerCameraManager=camera,K2_GetPawn=function() return player end}
local objects={
    PlayerController=pc,
    VoyageQuestSubsystem={GetQuestByPrimaryAssetId=function() return {IsValid=yes} end,
        IsQuestsCompletedIdGameProgress=yes}
}
local function text()
    return {SetTextRenderColor=noop,K2_SetText=function(self,t)
        assert(not t:find("F[5-9]"),t)
        self.value=t
    end}
end
local site={mesh=noop,solid=noop,label=text,light=function() return {SetSpecularScale=noop} end}
local state={Level=1,Intro=1,Pinned=0}
local debits,mark,mount=0,0,nil
local function quote(cost)
    local rows={}
    for i,row in ipairs(cost) do
        rows[i]={id=row[1],need=row[2],have=parts and row[2] or 0}
    end
    return rows
end
local function scan(_,i)
    return {index=i or 1,name="Mount "..(i or 1)}
end
local hull={}
local modules={
    sy_state={read=function(k) return state[k] or 0 end,set=function(k,v) state[k]=v end,
        check=yes,hull=function() return "A" end,quote=quote,
        buy=function(key,bill,validate,_,_,prior,target)
            assert(key=="Level" and parts and state.Level==prior and validate())
            state.Level=target
            debits=debits+1
            return true
        end},
    sy_intro={diagnose=function() state.Intro=2 return true end},
    sy_storage={mark=function() return mark end},
    sy_boat=function() return hull end,
    sy_yard={berth=function()
        if ready then return "READY",hull end
        return "LOWER ANCHORS"
    end},
    sy_fit={preview=function(_,b,r,i) return scan(b,i) end,scan=scan},
    sy_preview={clear=noop,show=noop}
}
local env=setmetatable({
    require=function(name) return assert(modules[name],name) end,
    FText=tostring,FName=tostring,FindFirstOf=function(id) return assert(objects[id],id) end,
    StaticFindObject=function() return {LineTraceSingleByProfile=function() return blocked end} end
},{__index=_G})
for _,name in ipairs({"sy_console","sy_levels","sy_catalog","sy_terminals"}) do
    modules[name]=assert(loadfile("src/ShipYard/Scripts/"..name..".lua","t",env))()
end
modules.sy_catalog.skill=function() return true,"Learned" end
local C=modules.sy_console
modules.sy_terminals.build(site,function(b,q,fit,near)
    assert(near() and ready and b==hull and parts and q.mark==mark+1)
    mark=q.mark
    mount=fit and fit.index
    debits=debits+1
    return "Installed"
end)
C.new(site,0,C.quay,"02",function() return {"Repair"} end,function() error("Wrong panel") end)
C.refresh(site,0)

local left,right,prev,nextItem={-74,152},{74,152},{-116,275},{116,275}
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
eye.X=470000+1210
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
use(right,"Crude oil")
use(prev,"Previous mount")
use(nextItem,"Next mount")
use(right,"Cancel")
assert(debits==0)
use(nextItem,"Next resource")
use(right,"Review Diesel")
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
use(prev,"Previous mount")
use(left,"Pay")
assert(debits==1 and mark==1 and mount==22)
C.use(site,player,4)
assert(debits==1)

eye.X=470000-1550
use(left,"challenges")
use(right,"Find challenges")
use(left,"Back")
use(right,"Review yard")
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
eye.Y=eye.Y+150
assert(not aim(right) and not C.use(site,player,6))
print("Checked aimed menus, bidirectional browsing, diagnostics, pin, cancellation, mount, quote invalidation and payment")

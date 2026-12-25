-- T06/T08. Run at the repo root with Lua 5.4. Drive actual terminal
-- actions through storage and the payment journal. Fake the deck scan,
-- game objects and native attachment result, never the decision to pay.
local function yes() return true end
local function noop() end
local function zero() return 0 end
local bill={AlloyFrame=2,ConnectorPorts=3,FilteringSystem=1,StorageCylinder=2}
local parts,vars={},{}
for id,n in pairs(bill) do parts[id]=2*n end
local spent,refunds,live,jobs=0,0,0,0
local bag={IsValid=yes}
function bag:GetNumItems(id) return parts[id] or 0 end
function bag:RemoveItem(id,n) parts[id]=parts[id]-n spent=spent+n end
function bag:AddItem(id,s) parts[id]=parts[id]+s.ItemCount refunds=refunds+s.ItemCount end
local game={IsValid=yes,WeightInventory=bag,HasPendingSaveGame=function() return false end}
function game:K2_GetPawn() return self end
function game:GetQuestVariable(k,fallback) return vars[k] or fallback end
function game:SetQuestVariable(k,v) vars[k]=v end
local b={VoyagePersistentActor={PersistentUniqueId=17},GetTransform=noop,
    K2_GetActorRotation=noop,GetWorld=noop}
local attach=false
local native={IsValid=yes,Conv_ObjectToSoftObjectReference=noop,TransformLocation=noop,
    Conv_RotatorToQuaternion=noop}
function native:SpawnActorForItem()
    live=live+1
    local a={PersistentComponent={PersistentUniqueId=42},RootComponent={SetSimulatePhysics=noop},
        DestructibleObjectComponent={},K2_AttachToComponent=function() return attach end,
        GetAttachParentActor=function() return b end,ModuleComponent={
            IsValid=yes,GetResourceAmount=zero,GetNumSockets=function() return 1 end,
            GetPrimaryResourceType=function() return 1 end,GetMaxResourceAmount=function() return 500 end,
            Sockets={{Port={ResourceType=1,Type=0}}}}}
    function a:IsValid() return not self.gone end
    function a:K2_DestroyActor() self.gone=true live=live-1 end
    function a:GetClass() return self end
    function a:GetFName() return self end
    function a:ToString() return "BP_Module_Petrol_Barrel_C" end
    return {{get=function() return a end}}
end
local near,panel=true,nil
local deps={sy_boat=function() return b end,sy_yard={berth=function() return "READY",b end},
    sy_console={near=function() return near end,new=function(_,_,_,_,draw,press)
        panel={draw=draw,press=press}
        return panel
    end},sy_levels={panel=noop},sy_preview={show=noop,clear=noop}}
local env=setmetatable({require=function(k) return deps[k] or {list={}} end,
    FName=tostring,FindFirstOf=function() return game end,StaticFindObject=function() return native end},
    {__index=_G})
for _,k in ipairs({"sy_state","sy_catalog","sy_fit","sy_storage","sy_terminals"}) do
    deps[k]=assert(loadfile("src/ShipYard/Scripts/"..k..".lua","t",env))()
end
local S,F=deps.sy_state,deps.sy_fit
S.asset=function(id) return id end
S.set("Level",1)
S.set("Pinned",3) -- Petrol
deps.sy_catalog.skill=function() return true,"Learned" end
local crate=false
function F.scan(_,index)
    local fit=F.station(index or 8)
    if crate then fit.blocked="Crate" end
    return fit
end
deps.sy_terminals.build({animate=function() jobs=jobs+1 end},deps.sy_storage.install)
local function press(side,label)
    local action=panel.draw().actions[side]
    assert(action and action[2]==label,label)
    return panel.press(action[1],1)
end
local function check(mark)
    for id,n in pairs(bill) do assert(parts[id]==(2-mark)*n,id) end
    assert(S.check() and S.read("Pending")==0 and live==mark and jobs==mark)
    local key,port=S.hull(b,"Petrol"),"Port.000000000000002a"
    assert(S.read(key)==mark and S.read(port)==mark)
    assert(S.read(key..".Mount")==8*mark and S.read(key.."."..port)==8*mark)
end
press("right","REVIEW")
crate=true
assert(press("left","INSTALL")=="Crate")
crate=false
press("left","RECHECK")
check(0)
near=false -- back away before final validation
assert(press("left","INSTALL"):find("Recheck berth",1,true))
check(0)
assert(spent==0 and refunds==0)
near=true
press("right","REVIEW")
assert(press("left","INSTALL"):find("Cannot secure fitting",1,true))
check(0)
assert(spent==8 and refunds==8)
attach=true
press("right","REVIEW")
assert(press("left","INSTALL")=="Petrol Mk I fitted")
check(1)
-- A delayed duplicate still has a whole spare bill available.
panel.press(6,2)
check(1)
assert(spent==16 and refunds==8)
print("Checked new obstruction, recheck, lost reach, port rollback, retry and duplicate payment")

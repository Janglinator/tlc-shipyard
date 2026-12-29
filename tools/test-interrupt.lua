-- T06/T08. Run at the repo root with Lua 5.4. Drive actual terminal
-- actions through storage and the payment journal. Fake the bulkhead scan,
-- game objects and native attachment result, never the decision to pay.
local function yes() return true end
local function noop() end
local function zero() return 0 end
local bill={AlloyFrame=2,ConnectorPorts=3,FilteringSystem=1,StorageCylinder=1}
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
local attach,placed=false,nil
local native={IsValid=yes,Conv_ObjectToSoftObjectReference=noop,TransformLocation=noop,
    Conv_RotatorToQuaternion=noop}
function native:SpawnActorForItem()
    live=live+1
    local a={PersistentComponent={PersistentUniqueId=42},RootComponent={SetSimulatePhysics=noop,SetCollisionEnabled=noop},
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
    placed=a
    return {{get=function() return a end}}
end
local near,panel=true,nil
local crate=false
local fault,connections=true,0
local deps={sy_boat=function() return b end,sy_yard={berth=function() return "READY",b end},
    sy_trunk_fit={workshop=function(ship)
        assert(ship==b)
        if crate then return nil,"Crate blocking workshop" end
        return 2
    end},
    sy_trunk={list={},connect=function(ship,route,r,a)
        assert(ship==b and route==2 and r.id=="Petrol" and a==placed)
        if fault then error("Socket failed") end
        connections=connections+1
    end},
    sy_console={near=function() return near end,new=function(_,_,_,_,draw,press)
        panel={draw=draw,press=press}
        return panel
    end},sy_levels={panel=noop},sy_cradle={mount=noop}}
local env=setmetatable({require=function(k) return deps[k] or {list={}} end,
    FName=tostring,FindFirstOf=function() return game end,StaticFindObject=function() return native end},
    {__index=_G})
for _,k in ipairs({"sy_state","sy_catalog","sy_fit","sy_preview","sy_storage","sy_terminals"}) do
    deps[k]=assert(loadfile("src/ShipYard/Scripts/"..k..".lua","t",env))()
end
local S=deps.sy_state
S.asset=function(id) return id end
S.set("Level",1)
S.set("Pinned",3) -- Petrol
deps.sy_catalog.skill=function() return true,"Learned" end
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
    assert(S.read(S.hull(b,"Trunk")..".Route")==2*mark and connections==mark)
    assert(S.read(key)==mark and S.read(port)==mark)
    assert(S.read(key..".Mount")==101*mark and S.read(key.."."..port)==101*mark)
end
press("right","REVIEW")
crate=true
assert(press("left","INSTALL"):find("Crate"))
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
assert(spent==7 and refunds==7)
attach=true
-- A socket failure follows the route write. Roll back B as well as the tank.
press("right","REVIEW")
assert(press("left","INSTALL"):find("Socket failed",1,true))
check(0)
assert(spent==14 and refunds==14)
fault=false
press("right","REVIEW")
assert(press("left","INSTALL")=="Petrol Mk I fitted")
check(1)
-- A delayed duplicate still has a whole spare bill available.
panel.press(6,2)
check(1)
assert(spent==21 and refunds==14)
-- Only the paid persistent ID may restore the installation. A streamed
-- hull can arrive before the tank, or lose it after a successful lookup.
function b:GetModuleMaxResources() return 1 end
function placed:IsActorBeingDestroyed() return false end
local D,r=deps.sy_storage,deps.sy_catalog.list[3]
deps.sy_catalog.list={r}
deps.sy_flow={restore=noop,valid=yes}
deps.sy_cradle.ready=yes
local other=setmetatable({PersistentComponent={PersistentUniqueId=43}},{__index=placed})
env.FindAllOf=function() return {other} end
for _=1,20 do
    local ok,msg=D.verify()
    assert(not ok and not msg)
end
local ok,msg=D.verify()
assert(not ok and msg:find("Petrol missing"))
env.FindAllOf=function() return {other,placed} end
assert(D.verify() and D.resolve(b,r)==placed)
placed.PersistentComponent.PersistentUniqueId=44
assert(not D.verify() and not D.resolve(b,r))
placed.PersistentComponent.PersistentUniqueId=42
assert(D.verify())
placed.ModuleComponent.Sockets[1].Port.ResourceType=4
ok,msg=D.verify()
assert(not ok and msg:find("mismatch"))
check(1)
print("Checked new obstruction, recheck, lost reach, port rollback, retry and duplicate payment")

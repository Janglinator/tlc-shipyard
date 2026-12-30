-- Run with Lua 5.4 from the repository root. World locators and quest
-- objects are transient, while the Intro journal survives world reloads.
local function yes() return true end
local function ref(v) return {get=function()return v end} end
local function name(v) return {ToString=function()return v end} end
local signals="DA_Quest_New_Main_Signals_From_Silence"
local intro="DA_Quest_ShipYard_M1"
local hash="8_SHIPYARD_SHIPYARD_M1"
local state={Intro=0,Level=0}
local store={check=yes,read=function(k)return state[k] end,set=function(k,v)state[k]=v end}
local pc,q,loc={},{Quests={}},{IsValid=yes}
local story={IsValid=yes,GetClass=function()return "Quest" end}
local complete,progress=false,0
local asset,active,marker,post
local starts,registrations=0,0
function q:GetFullName()return "QuestSubsystem" end
function q:GetQuestByPrimaryAssetId(id)
    if id.PrimaryAssetName==signals then return story end
    assert(id.PrimaryAssetName==intro)
    return asset or {IsValid=function()return false end}
end
function q:IsQuestsCompletedIdGameProgress(player,obj)
    assert(player==pc and obj==story)
    return complete
end
function q:GetPlayerQuestData(_,data)
    local tasks={ForEach=function(_,visit)visit(ref(4),ref(progress)) end}
    data.QuestState={[ref({PrimaryAssetName=name(signals)})]=ref({TaskProgress=tasks})}
    return true
end
function q.Quests:Add(id,obj)
    assert(not asset and id.PrimaryAssetName==intro)
    asset=obj
end
function q:StartQuest(player,obj,status)
    assert(not active and player==pc and asset==obj and status.Status==4)
    starts,active=starts+1,obj
    return true
end
function q:GetQuestsByStatus(_,status,out)
    if active and status==4 then out[1]=ref(active) end
end
function q:GetQuestStatus(_,obj)return active==obj and 4 or 0 end
function q:CompleteQuest(_,obj)
    assert(active==obj)
    active=nil
    return true
end

local beacon="5_NAVIGATIONBEACON49_TEST"
local tower={UplinkActivated=false,x=100}
function tower:K2_GetActorLocation()return {X=self.x,Y=200} end
function loc:GetLocatorProgress()return {[ref(name(beacon))]=true} end
function loc:GetLocatorWorldLocation(id)assert(id==beacon) return {X=100,Y=200} end
function loc:GetRegisteredVirtualLocators()
    return marker and {[ref(name(marker.HashKey))]=marker} or {}
end
function loc:IsVirtualLocatorRegistered(pin)return marker and marker.HashKey==pin.HashKey end
function loc:RegisterVirtualLocator(pin,persist)
    assert(not marker and pin.HashKey==hash and not persist)
    local c=pin.Config
    assert(c.bIsVirtual and c.ShowInMap==1 and c.ShowNameInMap==1 and c.ShowIconInMap==1)
    assert(c.VirtualLocation.X==470000 and c.VirtualLocation.Y==86000 and c.VirtualLocation.Z==100)
    registrations,marker=registrations+1,pin
    return true
end

local objects={PlayerController=pc,VoyageQuestSubsystem=q,VoyageLocatorSubsystem=loc}
local env=setmetatable({
    require=function(id)assert(id=="sy_state")return store end,FText=tostring,FName=tostring,
    FindFirstOf=function(id)return assert(objects[id],id) end,
    FindAllOf=function(id)assert(id=="BP_Uplink_Tower_V2_C")return {tower} end,
    StaticConstructObject=function(class,outer,id)
        assert(class=="Quest" and outer==q and id==intro)
        return {Type={},IsValid=yes,GetOuter=function()return outer end,GetFName=function()return name(id) end}
    end,
    RegisterHook=function(path,_,callback)assert(path:find("AbandonQuest")) post=callback end
},{__index=_G})
local M=assert(loadfile("src/ShipYard/Scripts/sy_intro.lua","t",env))()
M.observeAbandonment()
local function check(stage,jobs,pins)
    local s,j,p=M.inspect()
    assert(s==stage and j==jobs and p==pins)
end
local function sync(status)
    for i=1,3 do assert(M.sync()==status) end
end
sync("waiting") -- Beacon 49 in range, still inactive
tower.UplinkActivated,tower.x=true,5000
sync("waiting") -- a different active tower must not unlock the yard
check(0,0,0)
assert(starts==0 and registrations==0)

for i,route in ipairs({"tower","task","story"}) do
    state.Intro,state.Level=0,0
    tower.x,progress,complete=route=="tower" and 100 or 5000,route=="task" and 1 or 0,route=="story"
    sync("active")
    check(1,1,1)
    assert(starts==i and registrations==2*i-1)
    local dismissed=route=="task"
    if dismissed then
        active=nil
        post(ref(q),ref(true),ref(pc),ref(asset))
    else
        state.Level=1
        assert(M.diagnose())
    end
    local final,status=dismissed and 3 or 2,dismissed and "dismissed" or "complete"
    check(final,0,1)
    sync(status)
    assert(starts==i and registrations==2*i-1)
    -- Reload without any runtime asset or tower evidence. Rehydrate
    -- only the map entry, even when the player dismissed the job.
    asset,marker,progress,complete,tower.x=nil,nil,0,false,5000
    sync(status)
    check(final,0,1)
    assert(not asset and starts==i and registrations==2*i)
    marker=nil
end
print("Checked Beacon 49 gating, unique enrollment and durable map discovery after completion or dismissal")

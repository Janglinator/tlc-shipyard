-- Run with Lua 5.4 at the repo root. Simulated clock, world and in-memory CSV.
local saved = "X:/ShipYardLab/M5retest/Profile/Saved/"
local root, enabled, csv = "X:/Voyage/Saved/SaveGames", true, ""
local now, world, state, x = 40, 1, "Playing", 20000
local boat, values, complete = false, {}, false
local function yes() return true end
local function str(s) return {ToString=function() return s end} end
local game = {IsValid=yes, GetActorEnableCollision=yes, VoyagePersistentActor={PersistentUniqueId=42}}
function game:GetSaveGameRootDirectory() return str(root) end
function game:GetCurrentState() return str(state) end
function game:GetAddress() return world end
function game:GetTimeSeconds() return now end
function game:K2_GetPawn() return self end
function game:K2_GetActorLocation() return {X=470000+x,Y=86000} end
function game:GetQuestVariable(key,fallback) return values[key] or fallback end
function game:GetQuestByPrimaryAssetId(id) return {IsValid=yes,key=id.PrimaryAssetName} end
function game:IsQuestsCompletedIdGameProgress(_,a)
    return complete and a.key=="DA_Quest_CU5_5_WayofFluids"
end
function game:GetLocatorProgress()
    return boat and {[{get=function() return str("1_PLAYER_MAINBOAT_test") end}]=true} or {}
end
function game:GetLocatorComponent() return self end
function game:GetOwner() return self end
function game:IsActorBeingDestroyed() return false end
function game:GetClass() return self end
function game:GetFName() return str("BP_Boat_Barge_C") end

local file = setmetatable({flush=yes,close=yes},{__close=yes})
function file:seek(how) assert(how=="end") return #csv end
function file:write(...) csv=csv..table.concat({...}) return self end
local function open(path,mode)
    if mode=="r" then
        assert(path==saved.."FieldNotes.on","Access outside isolated profile")
        return enabled and file or nil
    end
    assert(enabled and mode=="a" and path==saved.."FieldNotes.csv")
    return file
end
local tick
local env = setmetatable({
    FindFirstOf=function() return game end, StaticFindObject=function() return game end,
    FName=function(key) return key end, io={open=open}, os={date=function() return "UTC" end},
    LoopInGameThreadWithDelay=function(_,fn) tick=fn end,
    print=function(s) error(s) end
},{__index=_G})
assert(loadfile("tools/FieldNotes/Scripts/main.lua","t",env))()

tick() -- Even with a flag, ignore a normal profile.
root=saved.."SaveGames-extra"
tick()
root=(saved.."SaveGames/"):gsub("/","\\")
enabled=false
tick()
assert(csv=="")
enabled=true
tick()
local first=csv
assert(first:match("\nUTC,1,0,load,away,waiting,0,empty,"))
tick() -- Paused.
now=99
tick()
assert(csv==first)
now=100
tick()
assert(csv:match("UTC,1,60,heartbeat,"))
now,x,boat,complete=102,9500,true,true
values["ShipYard.Intro"]=1
values["ShipYard.Charge"]=500
tick()
assert(csv:find("UTC,1,62,yard + intro + charge + moses + boat visible,near,active,0,partial,0,0,0,1,0,0,0,0,",1,true))
now,x=106,14000 -- Still inside exit radius.
values["ShipYard.Diesel.000000000000002a"]=1
values["ShipYard.Machine.Desal.000000000000002a"]=2
tick()
assert(csv:find("UTC,1,66,Diesel + Desal,near,active,0,partial,0,0,0,1,0,0,0,1,0,0,0,0,0,0,0,0,2,",1,true))
now,x=108,15500
tick()
assert(csv:find("UTC,1,68,yard,away",1,true))
values["ShipYard.Handling.Armor.000000000000002a"]=1
values["ShipYard.Trunk.000000000000002a"]=1
values["ShipYard.Oil.000000000000002a.Flow"]=1
values["ShipYard.Oil.000000000000002a.Reel"]=1
tick()
assert(csv:find("UTC,1,68,Armor + Trunk + Oil.Flow + Oil.Reel,away",1,true))
state="MainMenu"
tick()
state,now="Playing",200
tick()
assert(csv:find("UTC,2,0,load,",1,true))
world,now=2,205
values["ShipYard.Level"]=1
tick()
assert(csv:find("UTC,3,0,load,away,active,1,partial,1,1,1,",1,true))
enabled=false
local before=csv
now=600
tick()
assert(csv==before and not csv:find("000000000000002a"))
local lines=0
for row in csv:gmatch("[^\n]+") do
    local _,commas=row:gsub(",","")
    assert(commas==59)
    lines=lines+1
end
assert(lines==9)
print("Checked profile isolation, elapsed time, visits, marks and load boundaries")

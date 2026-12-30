-- Simulate the playtest Load Game menu. No disk or game access.
local root,state="X:/Voyage/Saved/SaveGames","PreparePlay"
local folder="X:/ShipYardLab/Playtest"
local saves=folder.."/Profile/Saved/SaveGames"
local files,reads={},0
local function open(path,mode)
    assert(root==saves and mode=="rb")
    reads=reads+1
    local data=files[path]
    if not data then return end
    local at=0
    return setmetatable({
        seek=function(_,whence) at=whence=="end" and #data or 0 return at end,
        read=function(_,n) at=at+n return data:sub(at-n+1,at) end
    },{__close=function()end})
end
local function text(value) return {ToString=function() return value end} end
local function yes() return true end
local game={IsValid=yes,GetCurrentState=function() return text(state) end,
    GetSaveGameRootDirectory=function() return text(root) end,
    GetSaveGameUserId=function() return text("12") end,
    GetSaveGameSlotNameForIndex=function(_,user,n,auto,localOnly)
        assert(user=="12" and not auto and not localOnly)
        return text("12/12_"..n)
    end}
local function row(id)
    return {IsValid=yes,IsVisible=yes,Text=text("Native"),GetAddress=function() return id end,
        GetSlotName=function() return text("12/12_"..id) end,
        SetText=function(self,v) self.Text=v end}
end
local rows={row(2),row(1),row(0),row(6),row("AutoSave_0"),row(7),row(8)}
local path,header=saves.."/12/12_0.sav","Native"
local details={
    IsValid=yes,IsVisible=yes,
    PathTB={IsValid=yes,GetText=function() return text(path) end},
    HeaderTB={IsValid=yes,GetText=function() return text(header) end,
        SetText=function(_,s) header=s:ToString() end}
}
local tick
local env=setmetatable({
    FindFirstOf=function() return game end,StaticFindObject=function() return game end,
    FindAllOf=function(c) if c=="BP_SaveGameSlot_C" then return rows end return {details} end,
    LoopInGameThreadWithDelay=function(_,fn)tick=fn end,
    io={open=open},FText=text,print=function(msg)error(msg)end
},{__index=_G})
assert(loadfile("tools/Scenarios/Scripts/main.lua","t",env))()
tick()
assert(reads==0 and header=="Native")
root=saves
local first="Powered berth - Rivet & refits"
local second="Offline yard - repairs & power"
local common=string.rep("s",65536)
files[folder.."/Scenarios/"..first..".sav"]=common.."a"
files[folder.."/Scenarios/"..second..".sav"]=common.."b"
files[path]=common.."a"
files[saves.."/12/12_1.sav"]=common.."c" -- Same size, different final byte
tick()
assert(header==first and rows[3].Text:ToString()==first)
for _,i in ipairs({1,2,4,5,6,7}) do assert(rows[i].Text:ToString()=="Native") end
-- A second Load Game screen may be built before the first is collected.
local duplicate=row(0)
duplicate.GetAddress=function() return 100 end
rows[#rows+1]=duplicate
tick()
assert(duplicate.Text:ToString()==first)
local before=reads
header,path="Auto",saves.."/12/12_AutoSave_0.sav"
tick()
assert(header=="Auto" and reads==before)
-- Reopen with an overwritten manual save and a restored second fixture.
state="Loading"
tick()
state="PreparePlay"
rows={row(0),row(1)}
files[saves.."/12/12_0.sav"]="new campaign"
header,path="Native",saves.."/12/12_1.sav"
files[path]=common.."b"
tick()
assert(header==second and rows[2].Text:ToString()==second and rows[1].Text:ToString()=="Native")
-- Both fully upgraded ships have distinct references. A swap or resave
-- must never advertise an unverified loadout, even for the same hull.
local loaded,empty="All upgrades - loaded ship","All upgrades - empty ship"
local sixth,seventh=saves.."/12/12_6.sav",saves.."/12/12_7.sav"
files[folder.."/Scenarios/"..loaded..".sav"]="deck"
files[folder.."/Scenarios/"..empty..".sav"]="bare"
files[sixth],files[seventh]="deck","bare"
rows={row(7),row(6),row(8)}
header,path="Native",seventh
tick()
assert(rows[1].Text:ToString()==empty and rows[2].Text:ToString()==loaded)
assert(header==empty and rows[3].Text:ToString()=="Native")
path=sixth
tick()
assert(header==loaded)
state="Loading"
tick()
state="PreparePlay"
files[sixth],files[seventh]="bare","deck"
rows={row(6),row(7)}
header="Native"
tick()
assert(header=="Native" and rows[1].Text:ToString()=="Native" and rows[2].Text:ToString()=="Native")
-- The paid dive room shares the original launch slot. The automatic
-- berth is a separate file and must never show a borrowed title.
local dive="Moonpool - dive services"
local zero=saves.."/12/12_0.sav"
files[folder.."/Scenarios/"..dive..".sav"]=common.."m"
files[zero]=common.."m"
files[saves.."/12/12_8.sav"]=common.."m"
path=zero
rows={row(0),row(8)}
tick()
assert(rows[1].Text:ToString()==dive and header==dive and rows[2].Text:ToString()=="Native")
before=reads
tick()
assert(before==reads)
state="Loading"
tick()
state="PreparePlay"
header="Native"
files[zero]=common.."a"
rows={row(0)}
tick()
assert(rows[1].Text:ToString()==first and header==first)
state="Loading"
tick()
state="PreparePlay"
header="Native"
files[zero]=common.."z"
rows={row(0)}
tick()
assert(rows[1].Text:ToString()=="Native" and header=="Native")
print("Checked prepared names, selected details, slot reuse, profile isolation and autosaves")

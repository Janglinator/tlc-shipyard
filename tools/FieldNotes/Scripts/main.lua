-- Optional UE4SS observer for disposable playtest profiles only. No game
-- writes, input hooks, account IDs, exact locations or persistent actor IDs.
local quests = {
    "CU5_5_WayofFluids", "CU8_Player_Portal",
    "CU4_Gyro_Lost_Blueprints", "CU5_Dumpster"
}
local marks, keys = {}, {}
local function track(id, prefix, tail)
    marks[#marks+1] = id..(tail or "")
    keys[#keys+1] = (prefix or "")..id.."%s"..(tail or "")
end
local stores = {"Diesel","Battery","Petrol","Fresh","Salt","Oxygen","Methane","CO2","Oil"}
for _,id in ipairs(stores) do track(id) end
for _,id in ipairs({"Desal","Rain","Air","Exhaust","Heat","Refine","React","Solar","Wind"}) do
    track(id,"Machine.")
end
for _,id in ipairs({"Injection","Motors","Propellers","Transmission","Hull","Armor","Stabilizer"}) do
    track(id,"Handling.")
end
track("Trunk")
track("Wireless")
for _,id in ipairs(stores) do
    track(id,nil,".Flow")
    track(id,nil,".Reel")
end
local fields = {
    "yard","intro","level","charge","rivet","engineering","switch",
    "moses","gate","gyro","ugly_work"
}
local header = "utc,load,active_s,event,"..table.concat(fields,",")..","..table.concat(marks,",")
local stages = {[0]="waiting","active","complete","dismissed"}
local session, previous, warned = 0, nil, false

local function destination()
    local save = StaticFindObject("/Script/Voyage.Default__VoyageSaveGame")
    if not save:IsValid() then return end
    local root = save:GetSaveGameRootDirectory():ToString():gsub("\\","/"):gsub("/+$","")
    if not root:match("/ShipYardLab/Playtest/Profile/Saved/SaveGames$")
        and not root:match("/ShipYardLab/M5retest/Profile/Saved/SaveGames$") then return end
    local folder = root:sub(1,-10) -- Drop SaveGames, keep the slash.
    local flag = io.open(folder.."FieldNotes.on","r")
    if not flag then return end
    flag:close()
    return folder.."FieldNotes.csv"
end

-- Follow the same main hull locator and quest variables as ShipYard.
-- An unloaded boat has unknown marks, never an inferred downgrade.
local function hullSuffix(loc)
    for k in pairs(loc:GetLocatorProgress()) do
        local id = k:get():ToString()
        if id:find("_PLAYER_MAINBOAT_",1,true) then
            local comp = loc:GetLocatorComponent(id)
            if comp:IsValid() then
                local b = comp:GetOwner()
                if b:IsValid() and not b:IsActorBeingDestroyed() and b:GetActorEnableCollision()
                    and b:GetClass():GetFName():ToString()=="BP_Boat_Barge_C" then
                    local n = b.VoyagePersistentActor.PersistentUniqueId
                    if math.type(n)=="integer" and n~=0 then return (".%016x"):format(n) end
                end
            end
        end
    end
end

local function snapshot(loc,pc,player,q,old)
    local function value(key) return q:GetQuestVariable(FName("ShipYard."..key),0) end
    local p = player:K2_GetActorLocation()
    local radius = old and old[1]=="near" and 15000 or 10000
    local near = (p.X-470000)^2+(p.Y-86000)^2 <= radius^2
    local wh = value("Charge")
    local level = value("Level")
    -- Older commissioned worlds may predate individual repair flags.
    local function ready(key) return level>0 and 1 or value(key) end
    local row = {
        near and "near" or "away", stages[value("Intro")] or "unknown", level,
        wh>=1000 and "full" or (wh>0 and "partial" or "empty"),
        ready("Rail"),ready("Engineering"),ready("Switch")
    }
    for _,id in ipairs(quests) do
        local asset = q:GetQuestByPrimaryAssetId({
            PrimaryAssetType={Name=FName("Quest")}, PrimaryAssetName=FName("DA_Quest_"..id)
        })
        row[#row+1] = asset:IsValid() and (q:IsQuestsCompletedIdGameProgress(pc,asset) and 1 or 0) or ""
    end
    local suffix = hullSuffix(loc)
    for _,key in ipairs(keys) do
        row[#row+1] = suffix and value(key:format(suffix)) or ""
    end
    return row
end

local function event(row,old)
    if not old then return "load" end
    local changed = {}
    for i,v in ipairs(row) do
        if old[i]~=v then
            if i<=#fields then
                changed[#changed+1] = fields[i]
            elseif v=="" or old[i]=="" then
                changed[#changed+1] = v=="" and "boat unavailable" or "boat visible"
                break
            else
                changed[#changed+1] = marks[i-#fields]
            end
        end
    end
    return #changed>0 and table.concat(changed," + ") or "heartbeat"
end

local function append(path,load,elapsed,reason,row)
    -- All cells are fixed labels, generated UTC or numbers. Never write game text.
    local record = table.concat({os.date("!%Y-%m-%dT%H:%M:%SZ"),load,elapsed,reason,table.concat(row,",")},",")
    local file <close> = assert(io.open(path,"a"))
    if assert(file:seek("end"))==0 then assert(file:write(header,"\n")) end
    assert(file:write(record,"\n"))
    assert(file:flush())
end

local function tick()
    local gi = FindFirstOf("VoyageGameInstance")
    if not gi:IsValid() or gi:GetCurrentState():ToString()~="Playing" then previous=nil return end
    local path = destination()
    if not path then previous=nil return end
    local loc,pc,q = FindFirstOf("VoyageLocatorSubsystem"),FindFirstOf("PlayerController"),FindFirstOf("VoyageQuestSubsystem")
    if not loc:IsValid() or loc.bLoadingInProgress or not pc:IsValid() or not q:IsValid() then return end
    local player = pc:K2_GetPawn()
    if not player:IsValid() then return end
    local now = StaticFindObject("/Script/Engine.Default__GameplayStatics"):GetTimeSeconds(player)
    local world = loc:GetAddress()
    if previous and (previous.world~=world or now<previous.last or previous.path~=path) then previous=nil end
    local start = previous and previous.start or now
    local old = previous and previous.row
    local row = snapshot(loc,pc,player,q,old)
    local reason = event(row,old)
    if reason=="heartbeat" and now-previous.last<60 then return end
    local load = previous and session or session+1
    append(path,load,math.floor(now-start),reason,row)
    session = load
    previous = {world=world,path=path,start=start,last=now,row=row}
end

LoopInGameThreadWithDelay(2000,function()
    local ok = pcall(tick)
    if not ok and not warned then print("[FieldNotes] Sample skipped. Check the local CSV and file access.\n") end
    warned = not ok
    return false
end)

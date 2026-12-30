-- Optional playtest helper only. The native slot string is the save path.
-- Give matching prepared worlds a title without changing that identifier.
local names={
    "Powered berth - Rivet & refits",
    "Offline yard - repairs & power",
    "Level 6 - storage orders",
    "PECO - plumbing & reserves",
    "Machinery & wireless power",
    "Ship handling & armor",
    "All upgrades - loaded ship",
    "All upgrades - empty ship"
}
-- There are eight manual slots. New kits keep the powered berth as the
-- automatic start and use its duplicate slot for the paid dive room.
-- A restored berth or an older kit still gets the original title.
local dive="Moonpool - dive services"

-- A player may have used the slot for something else. Match the entire
-- reference file, even when two different saves happen to be the same size.
local function matches(path,reference)
    local a <close> = io.open(path,"rb")
    if not a then return false end
    local b <close> = io.open(reference,"rb")
    if not b then return false end
    local size=a:seek("end")
    if not size or size==0 or b:seek("end")~=size then return false end
    if not a:seek("set") or not b:seek("set") then return false end
    while size>0 do
        local n=math.min(size,65536)
        local bytes=a:read(n)
        if not bytes or #bytes~=n or bytes~=b:read(n) then return false end
        size=size-n
    end
    return true
end

local function path(s) return s:ToString():gsub("\\","/"):gsub("/+$","") end

local function catalog()
    local save=StaticFindObject("/Script/Voyage.Default__VoyageSaveGame")
    local lp=FindFirstOf("LocalPlayer")
    if not save:IsValid() or not lp:IsValid() then return end
    local root=path(save:GetSaveGameRootDirectory())
    local folder=root:match("^(.*)/Profile/Saved/SaveGames$")
    if not folder or not (folder:match("/ShipYardLab/Playtest$") or folder:match("/ShipYardLab/M5names$")) then return end
    local user=save:GetSaveGameUserId(lp):ToString()
    if not user:match("^%d+$") then return end
    local slots={}
    for i,title in ipairs(names) do
        local slot=path(save:GetSaveGameSlotNameForIndex(user,i-1,false,false))
        if slot==user.."/"..user.."_"..(i-1) then
            local choices=i==1 and {dive,title} or {title}
            slots[slot]={choices=choices,file=root.."/"..slot..".sav",folder=folder.."/Scenarios/",rows={}}
        end
    end
    return slots
end

local slots
local function update()
    local game=FindFirstOf("VoyageGameInstance")
    if not game:IsValid() then slots=nil return end
    local state=game:GetCurrentState():ToString()
    if state=="Playing" then
        local pc=FindFirstOf("PlayerController")
        if not pc:IsValid() or not pc.bShowMouseCursor and
            not StaticFindObject("/Script/Engine.Default__GameplayStatics"):IsGamePaused(pc) then
            slots=nil
            return
        end
    elseif state~="PreparePlay" then slots=nil return end

    local rows=FindAllOf("BP_SaveGameSlot_C")
    if not rows then slots=nil return end
    slots=slots or catalog()
    if not slots then return end
    local titles,open={},false
    for _,w in ipairs(rows) do
        if w:IsValid() and w:IsVisible() then
            local s=slots[path(w:GetSlotName())]
            if s then
                open=true
                -- Old and new menu widgets can coexist until garbage collection.
                -- Cache strings by row, never references to game objects.
                local id=w:GetAddress()
                if s.rows[id]~=w.Text:ToString() then
                    s.title=nil
                    for _,title in ipairs(s.choices) do
                        if matches(s.file,s.folder..title..".sav") then
                            s.title=title
                            w:SetText(FText(title),0)
                            break
                        end
                    end
                    s.rows[id]=w.Text:ToString()
                end
                titles[s.file]=s.title
            end
        end
    end
    if not open then slots=nil return end
    if not next(titles) then return end
    -- Details load asynchronously. Use the loaded path, never row order or focus.
    for _,w in ipairs(FindAllOf("BP_SaveGameDetailsWidget_C") or {}) do
        if w:IsValid() and w:IsVisible() and w.PathTB:IsValid() and w.HeaderTB:IsValid() then
            local title=titles[path(w.PathTB:GetText())]
            if title and w.HeaderTB:GetText():ToString()~=title then w.HeaderTB:SetText(FText(title)) end
        end
    end
end

local warned
LoopInGameThreadWithDelay(200,function()
    local ok=pcall(update)
    if not ok and not warned then print("[Scenarios] Unable to label the current save menu.\n") end
    warned=not ok
    return false
end)

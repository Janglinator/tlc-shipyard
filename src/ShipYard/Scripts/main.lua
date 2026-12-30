local fit=require("sy_fit")
local S=require("sy_state")
local yard=require("sy_yard")
local intro=require("sy_intro")
local service=require("sy_service")
local terminals=require("sy_terminals")
local storage=require("sy_storage")
local salvage=require("sy_salvage")
local use=require("sy_use")
local structure=require("sy_structure")
local boat=require("sy_boat")
local ready
local flow=require("sy_flow")
local build=require("sy_build")
local node=require("sy_node")
local gauges=require("sy_gauges")
local peco=require("sy_peco")
local machines=require("sy_machines")
local generation=require("sy_generation")
local trunk=require("sy_trunk")
local wireless=require("sy_wireless")
local drive=require("sy_drive")
local hull=require("sy_hull")
local armor=require("sy_armor")
local cargo=require("sy_cargo")
local moonpool=require("sy_moonpool")
local vessel
storage.observe()
intro.observeAbandonment()

local synced,lastError,current,game,pc,loc,player
local entering=true
local nextService,lastFrame
local function fitOut(site)
    service.build(site)
    terminals.build(site,storage.install)
end

-- Slow stream, inventory and quest checks stay off the animation path.
local function sync()
    ready,current=false,nil
    game=FindFirstOf("VoyageGameInstance")
    if not game:IsValid() or game:GetCurrentState():ToString()~="Playing" then
        entering=true
        fit.advance(nil)
        build.reset()
        use.reset()
        vessel=nil
        moonpool.sync(nil)
        wireless.sync(nil)
        drive.sync(nil)
        hull.sync(nil)
        armor.sync(nil)
        cargo.sync(nil)
        trunk.sync(nil)
        node.sync(nil)
        generation.sync(nil)
        machines.tick(nil)
        peco.sync(false)
        synced=nil
        return
    end
    local previous=loc
    loc=FindFirstOf("VoyageLocatorSubsystem")
    pc=FindFirstOf("PlayerController")
    if not loc:IsValid() or loc.bLoadingInProgress or not pc:IsValid() then
        entering=true
        return
    end
    if not previous or not previous:IsValid() or previous:GetAddress()~=loc:GetAddress() then build.reset() end
    player=pc:K2_GetPawn()
    if not player:IsValid() then return end
    local world <close> = S.beginSync()
    local clearance <close> = fit.beginSync(true)
    local safe,why,stores=S.check()
    if safe then safe,why,stores=storage.verify() end
    if not safe then
        build.reset()
        peco.sync(false)
        terminals.pin(why)
        if why then error(why) end
        return
    end
    gauges.helm(player:GetClass():GetFName():ToString()=="BP_Boat_Barge_C" and player or nil)
    local b=boat()
    -- A streamed-out container must not interrupt unrelated ship systems.
    local _,warning=cargo.sync(b)
    drive.sync(b)
    hull.sync(b)
    armor.sync(b)
    structure.sync(b)
    local wiring=trunk.sync(b,stores)
    node.sync(b,stores)
    generation.sync(b)
    local now=service.time(player)
    local diveWarning=moonpool.sync(b,now)
    entering=false
    machines.tick(b,now)
    vessel=b
    wireless.sync(b,now)
    peco.sync(true)
    ready=true
    if not synced or not synced:IsValid() or synced:GetAddress()~=loc:GetAddress() then
        if intro.sync()~="waiting" then synced=loc end
    end
    local s=yard.update(loc:GetFullName(),player,fitOut)
    terminals.pin(warning or wiring or diveWarning)
    if s then
        salvage.update(s,player)
        if not s.last then nextService,lastFrame=nil,nil end
        current=s
    else use.clear() end
end

-- A spawn in the well intersects the stock hull. Waiting for the next
-- half-second inventory pass can eject the swimmer on the first physics
-- step. Restore the paid geometry and capsule together on entry.
local function enter()
    if not game or not game:IsValid() then game=FindFirstOf("VoyageGameInstance") end
    if not game:IsValid() or game:GetCurrentState():ToString()~="Playing" then return end
    local world=FindFirstOf("VoyageLocatorSubsystem")
    if not world:IsValid() or world.bLoadingInProgress then return end
    local controller=FindFirstOf("PlayerController")
    if not controller:IsValid() then return end
    local pawn=controller:K2_GetPawn()
    if not pawn:IsValid() then return end
    ready,current=false,nil
    pc,entering=controller,false
    local scope <close> = S.beginSync()
    if S.check() and S.read("Level")>=2 then
        local b=boat()
        if b and b.VoyagePersistentActor.PersistentUniqueId~=0 then
            moonpool.sync(b,service.time(pawn))
        end
    end
end

local function frame(pressed)
    if not pressed then
        -- A direct load can replace the controller between service passes.
        if not entering and not pc:IsValid() then entering=true end
        if entering then enter() end
        if not entering then moonpool.frame(pc) end
    end
    local s=current
    if not ready or not loc or not player or not pc then return end
    if not loc:IsValid() or loc.bLoadingInProgress or not pc:IsValid() or not player:IsValid()
        or (s and not s.actors[1]:IsValid()) or not game:IsValid() or game:GetCurrentState():ToString()~="Playing"
        or pc:K2_GetPawn():GetAddress()~=player:GetAddress() then current=nil return end
    local time=service.time(player)
    if vessel and vessel:IsValid() then
        if not pressed then fit.advance(vessel) end
        drive.frame(vessel)
        hull.frame(vessel)
        wireless.frame(vessel,time)
    end
    generation.frame(time)
    local cabinet=peco.frame(pc,player,pressed,time)
    if pressed and cabinet then return end
    if not pressed then flow.checkReels(player) end
    local placement=build.frame(pc,player,vessel,time,pressed)
    if not placement and not cabinet then placement=moonpool.control(pc,player,pressed,time) end
    if not placement and not cabinet then placement=cargo.frame(pc,player,pressed,time) end
    if placement then use.prompt(placement) elseif not s then use.clear() end
    if not s then return end
    -- Dispatch against the actual glass. C.use revalidates its old action.
    if pressed and placement then return end
    if pressed then return use.check(s,pc,player,time,true) end
    if not nextService or time>=nextService then
        service.update(s,player)
        nextService=time+.12
    end
    if lastFrame and lastFrame==time then return end
    local dt=math.min(.1,math.max(0,time-(lastFrame or time)))
    lastFrame=time
    service.frame(s,player,time,dt)
    if not placement then use.check(s,pc,player,time,false) end
end

local function run(fn,pressed)
    local ok,err=pcall(fn,pressed)
    if not ok and err~=lastError then
        print("[ShipYard] "..tostring(err).."\n")
        lastError=err
    end
end
RegisterKeyBind(Key.E,function()
    ExecuteInGameThread(function() run(frame,true) end)
end)
LoopInGameThreadWithDelay(500,function() run(sync) end)
LoopInGameThreadAfterFrames(1,function() run(frame,false) end)
print("[ShipYard] 0.5.0-m5 ready\n")

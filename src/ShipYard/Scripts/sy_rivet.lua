local G = require("sy_geometry")
local Motion = require("sy_motion")
local R = {}

-- Reference the installed game's existing one-shot effects. Missing VFX
-- or muted audio must never prevent a mechanical action.
local function effect(anchor,weld,p,g)
    local function asset(q)
        local path="/Game/"..q.."."..q:match("[^/]+$")
        local a=StaticFindObject(path)
        if not a:IsValid() then a=LoadAsset(path) end
        return a
    end
    local sound=asset(weld and "Audio/SFX/Player/Pla_Weapons/Pla_Wpn_Grenade/SW_Wep_Grenade_Electric_Explosion_Sparks_Large_02"
        or "Audio/SFX/World/Systems/Sys_Device_Gen/SW_Sys_Gen_Button_Metal_Activate_01")
    local pc=FindFirstOf("PlayerController")
    local camera=pc.PlayerCameraManager
    if camera:IsValid() and sound:IsValid() then
        local pos=camera:GetCameraLocation()
        local falloff=math.max(0,1-((pos.X-p.X)^2+(pos.Y-p.Y)^2+(pos.Z-p.Z)^2)/3800^2)
        if falloff>0 then
            g:PlaySoundAtLocation(anchor,sound,p,G.rot(),falloff*(weld and .16 or .38),
                weld and 1.23 or 1,0,nil,nil,anchor,nil)
        end
    end
    if weld then
        local fx=asset("VFX/Environment/Interactive/NS_PowerSwitchOnSparks")
        local lib=StaticFindObject("/Script/Niagara.Default__NiagaraFunctionLibrary")
        if lib:IsValid() and fx:IsValid() then
            lib:SpawnSystemAtLocation(anchor,fx,p,G.rot(),{X=.32,Y=.32,Z=.32},true,true,0,true)
        end
    end
end

function R.build(s)
    local m = s.mesh
    m("girder",410,-2790,515,1450,112,96)
    m("yellow",410,-2736,513,1440,17,39)
    s.solid(410,-2778,515,1450,137,96)
    for _,x in ipairs({-264,420,1085}) do
        -- Cantilever brackets tie the carriage rail into the power room.
        m("girder",x,-2982,577,287,120,48,G.rot(0,90,90))
        m("beam",x,-2880,582,268,63,50,90)
        m("beam",x,-2880,635,246,42,42,G.rot(90,-30))
        m("gears",x,-2730,523,66,70,72,90)
    end
    -- The recessed service cradle keeps the walkway outside the arm sweep.
    m("grate",570,-2815,114,574,350,28)
    m("yellow",570,-2638,113,579,17,28)
    m("panel",567,-2962,288,566,84,375)
    s.solid(570,-2810,286,574,374,372)
    local tag=s.label(570,-2626,157,90,13,"RIVET")
    tag:SetTextRenderColor({R=245,G=220,B=159,A=255})
    m("beam",570,-2646,157,107,37,64)
    local anchor,car=s.moving("gearbox",252,160,84)
    local _,neck=s.moving("smallArm",128,110,134)
    local _,case=s.moving("gearbox",195,149,141)
    local _,head=s.moving("generator",134,70,133)
    local _,box=s.moving("box",44,49,99)
    local _,wire=s.moving("wiring",73,86,131)
    local bulb,eye=s.moving("lamp",22,47,48)
    local _,chin=s.moving("yellow",181,30,39)
    local lens=s.light(468,-2590,328,192,0)
    local arc=s.light(717,-2625,260,296,0)
    local _,moveArm=s.moving("smallArm",49,47,152)
    local _,moveElbow=s.moving("gears",63,59,59)
    local _,moveWrist=s.moving("arm02",34,39,127)
    local _,moveTool=s.moving("crane",52,39,75)
    local motion=Motion.new()
    local clock=StaticFindObject("/Script/Engine.Default__GameplayStatics")
    local sys=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local function pose(d,time)
        local x=475+d.slide
        local yaw=-d.look*32
        local rad=math.rad(yaw)
        car(x,-2784,451,G.rot())
        neck(x,-2787,402,G.rot())
        case(x-9,-2760,330,G.rot())
        box(x-92,-2686,352,G.rot())
        wire(x-74,-2726,299,G.rot())
        chin(x+1,-2700,261,G.rot())
        local function focus(dist)
            return x-7-dist*math.sin(rad),-2718+dist*math.cos(rad)
        end
        local hx,hy=focus(30)
        head(hx,hy,328,G.rot(yaw))
        local ex,ey=focus(70)
        eye(ex,ey,328,G.rot(90+yaw))
        bulb:SetActorHiddenInGame(d.lens<.2)
        local lx,ly=focus(116)
        lens:GetOwner():K2_SetActorLocation(G.at(lx,ly,328),false,{},true)
        lens:SetIntensity(380*d.lens)
        local side=46*d.reach
        local function segment(move,ax,ay,az,length,pitch)
            local dz=length*math.sin(math.rad(pitch))
            local h=length*math.cos(math.rad(pitch))
            local dx,dy=h*math.cos(math.rad(side)),h*math.sin(math.rad(side))
            move(ax+dx/2,ay+dy/2,az+dz/2,G.rot(side,pitch-90))
            return ax+dx,ay+dy,az+dz
        end
        local ax,ay,az=segment(moveArm,x+80,-2720,333,119,d.angle)
        moveElbow(ax,ay,az,G.rot(side+90))
        ax,ay,az=segment(moveWrist,ax,ay,az,96,d.bend)
        moveTool(ax,ay,az,G.rot(side,d.bend+90))
        local tip=G.at(ax,ay+33,az)
        arc:GetOwner():K2_SetActorLocation(tip,false,{},true)
        arc:SetIntensity(d.arc and (1310+530*math.sin(time*38)) or 0)
        return tip
    end
    pose(motion,0)

    local timer,ship,sparked,lit
    local function cue(weld,p)
        local ok,err=pcall(effect,anchor,weld,p,clock)
        if not ok then print("[ShipYard] Service effect unavailable: "..tostring(err).."\n") end
    end
    function s.stopAnimation()
        if timer then CancelDelayedAction(timer) end
        timer=nil
    end
    local function frame(time)
        local pc=FindFirstOf("PlayerController")
        local look=0
        if pc:IsValid() and pc:K2_GetPawn():IsValid() then
            local p=pc:K2_GetPawn():K2_GetActorLocation()
            if math.abs(p.Y-83300)<1800 then look=(p.X-470475)/700 end
        end
        local heading
        if ship and ship:IsValid() and not ship:IsActorBeingDestroyed() and ship.AnchorsDropped then
            heading=math.cos(math.rad(ship:K2_GetActorRotation().Yaw))>=0 and 1 or -1
        end
        -- The protected cradle ends at y=-2623. Recheck the entire
        -- outward sweep each frame, including the player and loose gear.
        local clear=motion.phase~="install" or not sys:BoxTraceSingleByProfile(anchor,
            G.at(683,-2616,298),G.at(683,-2460,298),{X=244,Y=5,Z=147},
            G.rot(),FName("BlockAll"),false,{},0,{},false,{},{},0)
        local d=motion:step(time,heading,look,clear)
        local tip=pose(d,time)
        if d.arc and not sparked then
            sparked=true
            cue(true,tip)
        end
        if d.phase=="idle" then
            s.stopAnimation()
        elseif not timer then
            timer=LoopInGameThreadWithDelay(50,function()
                if not anchor:IsValid() or anchor:IsActorBeingDestroyed() then s.stopAnimation() return end
                local ok,err=pcall(frame,clock:GetTimeSeconds(anchor))
                if not ok then
                    s.stopAnimation()
                    print("[ShipYard] Rivet paused: "..tostring(err).."\n")
                end
            end)
        end
    end
    -- Called at the service tick. A restored yard resumes without replaying
    -- the breaker, an interrupted order or any startup sound.
    function s.frame(time,b)
        ship=b
        if not lit then motion:resume() lit=true end
        frame(time)
    end
    function s.animate(time,b,store)
        lit,sparked,ship=true,false,b
        local target=store and store:K2_GetActorLocation().X or 470475
        motion:start(store and "install" or "wake",time,target>=470475 and 1 or -1)
        cue(false,G.at(475,-2680,366))
        frame(time)
    end
end
return R

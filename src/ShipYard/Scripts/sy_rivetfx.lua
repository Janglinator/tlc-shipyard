-- Rivet listens to the same game-time poses as the crane. No delayed
-- actions, timers, saved objects or audio files of our own.
local G=require("sy_geometry")
local audio=require("sy_audio")
local systems="Audio/SFX/World/Systems/"
local doors=systems.."Sys_Doors/SW_Sys_Door_Gen_Sml_"
local ram="Audio/SFX/World/Enemies/Ene_LaserBob/SW_Ene_Rolling_Hydraulics_"
local robot="Audio/SFX/World/Enemies/Ene_RollerBoi/SW_Ene_Rolling_Rollerboi_"
local chirp=robot.."Mode_Idle_Beep_01"
local rails=systems.."Sys_Anchors/SW_Sys_Anchor_Gen_Up_Loop"
local reel=systems.."Sys_Cables/SW_Sys_Cables_"
local motor="Audio/SFX/Player/Pla_Foley/Pla_Fol_Footsteps/Pla_Fol_FS_Movement/SW_Pla_Fol_Movement_Motor_"
local knock="Audio/SFX/World/Physics/Phy_Metal_Solid/SW_Phy_Metal_S_L_Impact_L_"
local stress="Audio/SFX/Player/Pla_Damage/SW_Pla_Damage_Cold_Metal_Stress_Click_"
local arc="Audio/SFX/Player/Pla_Weapons/Pla_Wpn_Grenade/SW_Wep_Grenade_Electric_Explosion_Sparks_Large_"
local current=systems.."Sys_Cables/SW_Sys_Cable_Electric_Run_01"
local hammer="Audio/SFX/World/Physics/Phy_Metal_Solid/SW_Phy_Metal_S_L_Impact_H_"
local driver="Audio/SFX/World/Physics/Phy_Metal_Hollow/SW_Phy_Metal_H_S_Impact_H_"
local air="Audio/SFX/Player/Pla_Weapons/Pla_Wpn_Boltgun/Pla_Wpn_BoltGun_TheRod/SW_Pla_Wpn_BoltGun_TheRod_Shoot_Compressor_"
local shower="ModulesAnimations/MultiTool/NS_Dismantle_Grind_Sparks"
local flash="VFX/Environment/Interactive/NS_PowerSwitchOnSparks"

-- Primary voice, gain, pitch. Reserve the heaviest impacts for stops.
local sounds={
    ignition={systems.."Sys_Outlets/SW_Sys_Outlet_Power_On_02",.56,.89},
    release={ram.."03",.64,.93},
    scan={motor.."06",.54,.75},
    hoist={systems.."Sys_Anchors/SW_Sys_Anchor_Gen_Up_Start",.69,.77},
    traverse={doors.."OpenStart_02",.56,.84},
    align={doors.."CloseStop_03",.47,.90},
    extend={ram.."06",.70,1.04},
    withdraw={ram.."05",.63,1.11},
    ["return"]={doors.."CloseStart_01",.52,.91},
    settle={systems.."Sys_Refiners/SW_Sys_Refiner_Large_Steam_Outlet_01",.46,1.05}
}

-- Idle one-shots share a separate voice. Each entry gives its attachment,
-- gain, pitch, maximum audible seconds and native sound.
local device=systems.."Sys_Device_Gen/SW_Sys_Gen_"
local outlet=systems.."Sys_Outlets/SW_Sys_Outlet_Power_"
local gestures={
    lift   ={"hoist", .55,1.03,.62,sounds.hoist[1]},
    dip    ={"hoist", .50, .93,.77,systems.."Sys_Anchors/SW_Sys_Anchor_Gen_Down_Start"},
    slide  ={"rail",  .64,1.09,.72,doors.."OpenStart_02"},
    brake  ={"rail",  .52, .85,.48,"Audio/SFX/World/Physics/Phy_Metal_Solid/SW_Phy_Metal_S_M_Impact_L_03"},
    peek   ={"eye",   .44,1.26,.32,motor.."05"},
    blink  ={"eye",   .36,1.28,.16,device.."Button_Metal_Off_01"},
    flip   ={"hinge", .54,1.13,.47,ram.."07"},
    click  ={"lamp",  .46,1.04,.19,device.."Button_Metal_On_01"},
    fold   ={"hinge", .48, .93,.55,ram.."09"},
    ratchet={"wrist", .53,1.19,.23,device.."Wheel_Turn_StartStop_05"},
    rattle ={"body",  .51, .89,.57,"Audio/SFX/Player/Pla_Foley/Pla_Fol_Footsteps/Pla_Fol_FS_Movement/SW_Pla_Fol_Movement_Rattle_02"},
    hiss   ={"vent",  .46,1.19,.54,sounds.settle[1]},
    droop  ={"body",  .49, .86,.83,outlet.."Off_02"},
    snap   ={"eye",   .53,1.26,.51,outlet.."On_04"}
}

-- A separate robot reply at the telling beat of each action. The short
-- clips leave space for the catch, brake, relay and other physical sounds.
local replies={
    wave   ={"peek",  "02",1.14},
    ratchet={"rattle","11", .93},
    peek   ={"blink", "04",1.16},
    sneeze ={"hiss",  "10", .85},
    doze   ={"snap",  "14",1.27},
    lamp   ={"fold",  "12",1.01}
}

local function joint(name,d)
    if name=="rail" then return G.at(d.x,-2330,2660) end
    if name=="hoist" then return G.at(d.x,d.y,d.z+213) end
    if name=="wrist" then return G.at(d.x+215+d.out,d.y+140,d.z-171+d.elbow) end
    if name=="vent" then
        -- Outer face of the left gearbox, in the swaying body frame.
        local a=math.rad(d.sway)
        return G.at(d.x-211*math.cos(a)-12*math.sin(a),d.y+9,d.z-211*math.sin(a)+12*math.cos(a))
    end
    if name=="eye" then
        local yaw,pitch=math.rad(d.yaw),math.rad(d.pitch)
        local flat=135*math.cos(pitch)
        return G.at(d.x-flat*math.sin(yaw),d.y+20+flat*math.cos(yaw),d.z-95+135*math.sin(pitch))
    end
    if name=="hinge" or name=="lamp" then
        local a=math.rad(d.sway)
        local x=d.x-185*math.cos(a)+141*math.sin(a)
        local z=d.z-185*math.sin(a)-141*math.cos(a)
        if name=="hinge" then return G.at(x,d.y+125,z) end
        local yaw,pitch=math.rad(d.wave or 0),math.rad(d.boom)
        local flat=188*math.cos(pitch)
        return G.at(x-flat*math.sin(yaw),d.y+125+flat*math.cos(yaw),z-188*math.sin(pitch))
    end
    return G.at(d.x,d.y,d.z)
end

local function asset(name)
    local path="/Game/"..name.."."..name:match("[^/]+$")
    local a=StaticFindObject(path)
    if not a:IsValid() then a=LoadAsset(path) end
    if a and a:IsValid() then return a end
end

-- Emit from the live seam. Each spark keeps its launch point as the hull
-- rises and falls. The tangent shortens with age, over a fixed pool.
local function sparks(s,idx,main)
    local glow=asset("ModulesAnimations/Common/Materials/FakeEmissive_Inst")
    if not glow then return function() end end
    local batch=s.trails(glow)
    local bank,transforms={},{}
    local seed=31+idx*13
    local function random()
        seed=seed*16807%2147483647
        return seed/2147483647
    end
    -- 44 + 5 x 12 keeps the old three-torch budget of 104 streaks.
    for i=1,(main and 44 or 12) do
        bank[i]={}
        transforms[i]={Translation={},Rotation={X=0},Scale3D={}}
    end
    return function(time,p,dir)
        if not p then
            for _,a in ipairs(bank) do a.birth=nil end
            return batch()
        end
        for i,a in ipairs(bank) do
            if not a.birth or time-a.birth>=a.life then
                a.birth=time-(a.birth and 0 or random()*.09)
                a.life=.22+random()*.34
                a.x,a.y,a.z=p.x,p.y-7*dir,p.z
                a.vx=(i%2==0 and 1 or -1)*(195+random()*765)
                a.vy=-dir*(90+random()*610)
                a.vz=-435+random()*1030
                a.width=.022+random()*.026
            end
            local t=time-a.birth
            local f=transforms[i]
            local v,q,l=f.Translation,f.Rotation,f.Scale3D
            v.X,v.Y,v.Z=a.x+a.vx*t,a.y+a.vy*t,a.z+a.vz*t-490*t*t
            local dz=a.vz-980*t
            local speed=math.sqrt(a.vx*a.vx+a.vy*a.vy+dz*dz)
            -- Shortest rotation from a unit X streak to its velocity.
            local n=math.sqrt(2*speed*(speed+a.vx))
            q.Y,q.Z,q.W=-dz/n,a.vy/n,(speed+a.vx)/n
            local fade=1-(t/a.life)^2
            l.X,l.Y,l.Z=speed*.00042*fade,a.width*fade,a.width*fade
        end
        batch(transforms)
    end
end

-- Measure motion after the hull and rail constraints are applied. In
-- particular a blocked wrist can fold as the carriage keeps travelling.
-- Ease the two drivetrains down independently and ignore idle sway.
local function motors(mix,idx,main,tuning)
    local roll=idx%2==0 and robot.."Mode_Move_Loop_01" or rails
    local servo=idx%2==0 and reel.."Extract_Loop_02" or reel.."Retract_Loop_02"
    local function drive(id,sound,at,speed,gain,pitch)
        if speed<.035 then
            if mix.voices[id] then mix.stop(id) end
            return
        end
        gain=gain*math.sqrt(speed)
        pitch=pitch*tuning
        if not mix.track(id,at,gain,pitch) then mix.play(id,at,sound,gain,pitch) end
    end
    local last,x,y,z,reach,yaw,pitch,boom,curl
    local rail,arm=0,0
    return function(time,p,dir)
        if not p then
            last,rail,arm=nil,0,0
            return
        end
        local dt=last and time-last
        -- Sample audio at up to 40 Hz, leaving pose updates at render rate.
        if dt and dt<.025 then return end
        if dt then
            local idle=p.phase=="idle"
            local speed=math.abs(p.x-x)/dt
            local lift=math.max(math.abs(p.z-z)/500,math.abs(p.y-y)/460,math.abs(p.reach-reach)*1.4)
            if main then
                lift=math.max(lift,math.abs(p.yaw-yaw)/210,math.abs(p.pitch-pitch)/140,
                    math.abs(p.boom-boom)/210,math.abs(p.curl-curl)/180)
            end
            local gain=1-math.exp(-dt*12)
            rail=rail+gain*(math.min(1,math.max(0,speed-9)/(idle and 170 or 930))-rail)
            arm=arm+gain*(math.min(1,math.max(0,lift/dt-.055))-arm)
            if idle and not (p.gesture or p.nextShow) then rail,arm=0,0 end
            if rail>=.035 or mix.voices.rail then
                drive("rail",roll,G.at(p.x,-2330*dir,2660),rail,main and .57 or .125,.66+.47*rail)
            end
            if arm>=.035 or mix.voices.arm then
                local at=G.at(p.x,p.y+dir*(100+395*p.reach),p.z-80)
                drive("arm",servo,at,arm,main and .48 or .105,.92+.48*arm)
            end
        end
        last,x,y,z,reach=time,p.x,p.y,p.z,p.reach
        yaw,pitch,boom,curl=p.yaw,p.pitch,p.boom,p.curl
    end
end

return function(s,anchor,idx,kind)
    idx,kind=idx or 3,kind or "weld"
    local main=idx==3
    local torch=kind=="weld" or kind=="main"
    local strength=main and 1 or .48
    local voicePitch=main and 1 or .87+(idx*5%13)*.021
    local mix=audio(anchor)
    local move=motors(mix,idx,main,voicePitch)
    local niagara=StaticFindObject("/Script/Niagara.Default__NiagaraFunctionLibrary")
    local core,spill,draw
    if torch then
        core=s.light(0,0,0,main and 580 or 390,0)
        core:SetLightColor({R=.41,G=.72,B=1,A=1},false)
        if main then
            spill=s.light(0,0,0,340,0,true)
            spill:SetLightColor({R=1,G=.23,B=.035,A=1},false)
        end
        draw=sparks(s,idx,main)
    end
    local fx={}
    local voices,particles=mix.voices,{}
    local stage,started,nextTick,active,pass,burst,nextBurst
    local take,lastStrike=0,0
    local impactAt,taps,trackArc
    local faultAt,flashAt,beat
    local stopSound=mix.stop

    local function play(id,at,name,gain,pitch,range)
        mix.play(id,at,name,gain,pitch*voicePitch,range)
    end

    local function spray(id,path,at,yaw,pitch,size)
        local previous=particles[id]
        if previous and previous:IsValid() then previous:Deactivate() end
        local system=asset(path)
        if system and niagara:IsValid() then
            particles[id]=niagara:SpawnSystemAtLocation(anchor,system,at,G.rot(yaw,pitch),
                {X=size,Y=size,Z=size},true,true,0,true)
        end
    end

    local emote,source,untilTime,ventUntil
    local rest,restCount=nil,0
    local variation=0
    local function idleEffects(time,phase,p)
        local name=phase=="idle" and p.gesture or nil
        if not name and (phase~="idle" or not p.nextShow) then
            rest=nil
            stopSound("robot")
        elseif p.nextShow and not name and rest~=p.nextShow and time>=p.nextShow-1.55 then
            rest=p.nextShow
            -- A little acknowledgment before the first wave and in
            -- alternate pauses once Rivet has settled in.
            restCount=restCount+1
            if restCount%2==1 then
                play("robot",joint("eye",p),chirp,.40,1+(restCount%5-2)*.06,5000)
            end
        end
        if voices.robot then mix.track("robot",joint("eye",p),.40,nil,5000) end
        if ventUntil then
            local steam=particles.steam
            if time>=ventUntil or name~=emote then
                if steam and steam:IsValid() then steam:Deactivate() end
                particles.steam,ventUntil=nil,nil
            elseif steam and steam:IsValid() then
                steam:K2_SetWorldLocation(joint("vent",p),false,{},true)
            end
        end
        if source and (emote~=name or time>=untilTime) then
            stopSound("gesture")
            source=nil
        end
        local cue=name and gestures[p.cue]
        if cue then
            -- Consume the edge once. Audio never schedules a later beat.
            emote,source,untilTime=name,cue[1],time+cue[4]
            variation=(variation+3)%7
            local at=joint(source,p)
            if p.cue=="hiss" then
                spray("steam","VFX/Environment/NS_PipeSteam",at,162,7,1.05)
                ventUntil=time+.44
            end
            play("gesture",at,cue[5],cue[2],cue[3]*(1+(variation-3)*.012),5500)
            local reply=replies[name]
            if reply and p.cue==reply[1] then
                play("robot",joint("eye",p),robot.."VO_"..reply[2],.40,reply[3],5000)
            end
        elseif source then
            local c=mix.current("gesture")
            if c then
                c:K2_SetWorldLocation(joint(source,p),false,{},true)
            else
                source,voices.gesture=nil,nil
            end
        end
    end

    local function dark()
        if draw then draw() end
        for id,c in pairs(particles) do
            if c:IsValid() then c:Deactivate() end
            particles[id]=nil
        end
        if core and core:IsValid() then core:SetIntensity(0) end
        if spill and spill:IsValid() then spill:SetIntensity(0) end
        active=false
    end
    function fx.stop()
        dark()
        for id in pairs(voices) do stopSound(id,true) end
        move(nil,nil)
        rest,restCount=nil,0
        source,emote,ventUntil=nil,nil,nil
        stage,impactAt,lastStrike=nil,nil,0
        faultAt,flashAt,beat=nil,nil,nil
    end

    -- A frayed harness spits pairs of small arcs across the brow. Use the
    -- main torch's light and one native particle slot. Keep the lens dark
    -- and leave enough quiet time for the wrench card and repair sound.
    local intervals={.25,1.26,1.64,.35,1.92}
    local function fault(time,at)
        if not faultAt or time>=faultAt then
            beat=(beat or 0)%#intervals+1
            flashAt,faultAt=time,time+intervals[beat]
            local side=beat%2==0 and 1 or -1
            spray("fault",flash,at,90+side*40,-32,.61)
            core:GetOwner():K2_SetActorLocation(at,false,{},true)
            play("short",at,arc.."0"..beat,.19,1.25+.06*beat,2100)
        end
        if flashAt then
            local fade=math.max(0,1-(time-flashAt)/.16)
            core:SetIntensity(2200*fade*fade)
            if fade==0 then flashAt=nil end
        end
    end

    local function strike(time,t,number,dir)
        -- Keep the spray and reflected light on the near side of either hull face.
        local hit=G.at(t.x,t.y-6*dir,t.z)
        draw(time,t,dir)
        if not active or (number and pass~=number) then
            pass=(number and number>0) and number or ((pass or 0)%3+1)
            active,burst,nextBurst=true,0,time
            local sample=main and pass or 1+(idx+pass)%5
            play("arc",hit,arc.."0"..sample,main and .56 or .18,1.13+pass*.06)
            play("buzz",hit,current,main and .42 or .13,1.31-pass*.065)
            trackArc=time+.05
            if main then
                spray("trail",shower,hit,-90*dir,-16,1.25)
            end
        elseif time>=trackArc then
            -- Follow the seam while the barge rolls. The sizzle lives
            -- only for the current pass, with distinct crackle on top.
            trackArc=time+.05
            mix.track("arc",hit,main and .56 or .18)
            mix.track("buzz",hit,main and .42 or .13)
        end
        if time>=nextBurst then
            -- Alternating jets fan out from each pass. Two slots let the
            -- previous shower finish while bounding the number of emitters.
            local side=burst%2==0 and 1 or -1
            spray(main and side or 1,flash,G.at(t.x+side*6,t.y-9*dir,t.z+3),
                dir*(-90+side*39),-23,main and (burst==0 and 1.48 or 1.04) or .82)
            burst=burst+1
            nextBurst=time+(main and .19 or .46)+.037*((idx+pass+burst)%3)
        end
        local trail=particles.trail
        if trail and trail:IsValid() then trail:K2_SetWorldLocation(hit,false,{},true) end
        core:GetOwner():K2_SetActorLocation(G.at(t.x,t.y-49*dir,t.z+19),false,{},true)
        core:SetIntensity(strength*(8300+1300*math.sin(time*49+idx)+900*math.sin(time*83-idx)))
        if spill then
            spill:GetOwner():K2_SetActorLocation(G.at(t.x,t.y-29*dir,t.z-75),false,{},true)
            spill:SetIntensity(3300+500*math.sin(time*33))
        end
    end

    -- Follow the contact count, even on frames that skip part of a stroke.
    -- A driver seats with a puff of air, then chatters under load.
    -- Never replay missed beats or send percussion through Rivet's rail mix.
    local function percussion(time,p,tip,dir)
        local count=p.strike or 0
        if stage~=kind or not tip then
            if active then dark() end
            if impactAt then
                stopSound("hit")
                stopSound("air")
            end
            impactAt,lastStrike=nil,0
            return
        end
        if count>lastStrike then
            local hit=G.at(tip.x,tip.y-7*dir,tip.z)
            impactAt,taps=time,0
            local sample="0"..(1+(idx+count)%6)
            if kind=="hammer" then
                play("hit",hit,hammer..sample,.58,.76+.03*(count%3))
            else
                play("air",hit,air..sample,.42,1.33+.05*(count%3))
            end
            spray("chips",flash,hit,-90*dir,-36,kind=="hammer" and .43 or .23)
            active=true
        end
        lastStrike=count
        if not impactAt then return end
        local age=time-impactAt
        if active and age>.18 then dark() end
        if kind=="impact" then
            if age>.30 then
                stopSound("air")
                stopSound("hit")
                impactAt=nil
            elseif age>=.045+.064*taps and taps<4 then
                local hit=G.at(tip.x,tip.y-7*dir,tip.z)
                taps=math.min(4,1+math.floor((age-.045)/.064))
                play("hit",hit,driver.."0"..(1+(idx+count+taps)%6),.39-.035*taps,1.68-.08*taps)
            end
        end
    end

    local function update(time,phase,p,tip,weld,drive,step,number)
        step=step or phase
        if faultAt and (phase~="offline" or not tip) then fx.stop() end
        if phase=="offline" then
            if stage then fx.stop() end
            if main and tip then fault(time,tip) end
            return
        end
        local dir=p.dir or (idx<=6 and 1 or -1)
        move(time,p,dir)
        if not torch then
            stage=step
            percussion(time,p,tip,dir)
            return
        end
        if active and not (weld and tip) then
            dark()
            stopSound("arc")
            stopSound("buzz")
        end
        if weld and tip then strike(time,tip,number,dir) end
        if not main then
            stage=step
            return
        end
        idleEffects(time,phase,p)
        if step~=stage then
            stage,started,nextTick=step,time,time+.36
            if stage=="hoist" then take=take+1 end
            if stage=="align" or stage=="settle" then
                play("brake",G.at(p.x,p.y,p.z),knock..(stage=="align" and "02" or "05"),.57,.76)
            end
            local cue=sounds[stage]
            if cue then play("stage",G.at(p.x,p.y,p.z),table.unpack(cue)) end
        end
        -- Roller chatter follows travel speed. Each inspection has one
        -- answering servo movement, separate from the idle beats.
        if time>=nextTick then
            if stage=="scan" and time-started>1.35 then
                play("servo",G.at(p.x,p.y,p.z),motor.."03",.55,.88)
                nextTick=math.huge
            elseif (stage=="traverse" or stage=="return") and drive>.15 then
                take=take+1
                play("roller",joint("rail",p),stress..("0%d"):format(1+take%8),.46,.68+.29*drive)
                nextTick=time+.68-.32*drive
            end
        end
    end
    function fx.update(...)
        if fx.failed then return end
        local ok,err=pcall(update,...)
        if not ok then
            fx.failed=true
            pcall(fx.stop)
            print("[ShipYard] Crane effects paused: "..tostring(err).."\n")
        end
    end
    return fx
end

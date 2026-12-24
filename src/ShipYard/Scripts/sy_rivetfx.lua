-- Rivet listens to the same game-time poses as the crane. No delayed
-- actions, timers, saved objects or audio files of our own.
local G=require("sy_geometry")
local systems="Audio/SFX/World/Systems/"
local doors=systems.."Sys_Doors/SW_Sys_Door_Gen_Sml_"
local ram="Audio/SFX/World/Enemies/Ene_LaserBob/SW_Ene_Rolling_Hydraulics_"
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
    ignition={systems.."Sys_Outlets/SW_Sys_Outlet_Power_On_02",.32,.89},
    release={ram.."03",.45,.93},
    scan={motor.."06",.23,.75},
    hoist={systems.."Sys_Anchors/SW_Sys_Anchor_Gen_Up_Start",.38,.77},
    traverse={doors.."Moving_03",.44,.84},
    align={doors.."CloseStop_03",.28,.90},
    extend={ram.."06",.47,1.04},
    withdraw={ram.."05",.45,1.11},
    ["return"]={doors.."Moving_01",.38,.91},
    settle={systems.."Sys_Refiners/SW_Sys_Refiner_Large_Steam_Outlet_01",.21,1.05}
}

-- Idle one-shots share a separate voice. Each entry gives its attachment,
-- gain, pitch, maximum audible seconds and native sound.
local device=systems.."Sys_Device_Gen/SW_Sys_Gen_"
local outlet=systems.."Sys_Outlets/SW_Sys_Outlet_Power_"
local gestures={
    lift   ={"hoist", .21,1.03,.62,sounds.hoist[1]},
    dip    ={"hoist", .18, .93,.77,systems.."Sys_Anchors/SW_Sys_Anchor_Gen_Down_Start"},
    slide  ={"rail",  .23,1.09,.72,doors.."OpenStart_02"},
    brake  ={"rail",  .20, .85,.48,"Audio/SFX/World/Physics/Phy_Metal_Solid/SW_Phy_Metal_S_M_Impact_L_03"},
    peek   ={"eye",   .13,1.26,.32,motor.."05"},
    blink  ={"eye",   .10,1.28,.16,device.."Button_Metal_Off_01"},
    flip   ={"hinge", .17,1.13,.47,ram.."07"},
    click  ={"lamp",  .14,1.04,.19,device.."Button_Metal_On_01"},
    fold   ={"hinge", .15, .93,.55,ram.."09"},
    ratchet={"wrist", .16,1.19,.23,device.."Wheel_Turn_StartStop_05"},
    rattle ={"body",  .18, .89,.57,"Audio/SFX/Player/Pla_Foley/Pla_Fol_Footsteps/Pla_Fol_FS_Movement/SW_Pla_Fol_Movement_Rattle_02"},
    hiss   ={"vent",  .14,1.19,.54,sounds.settle[1]},
    droop  ={"body",  .17, .86,.83,outlet.."Off_02"},
    snap   ={"eye",   .19,1.26,.51,outlet.."On_04"}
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

return function(s,anchor,idx,kind)
    idx,kind=idx or 3,kind or "weld"
    local main=idx==3
    local torch=kind=="weld" or kind=="main"
    local strength=main and 1 or .48
    local voicePitch=main and 1 or .87+(idx*5%13)*.021
    local api=StaticFindObject("/Script/Engine.Default__GameplayStatics")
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
    local voices,particles={},{}
    local stage,started,nextTick,active,pass,burst,nextBurst
    local take,lastStrike=0,0
    local impactAt,taps,pc

    local function stopSound(id,immediate)
        local c=voices[id]
        voices[id]=nil
        if c and c:IsValid() and c:IsPlaying() then
            if immediate then c:Stop() else c:FadeOut(.085,0,0) end
        end
    end

    local function play(id,at,name,gain,pitch,range)
        stopSound(id)
        if not pc or not pc:IsValid() then pc=FindFirstOf("PlayerController") end
        if not pc:IsValid() or not pc.PlayerCameraManager:IsValid() then return end
        local p=pc.PlayerCameraManager:GetCameraLocation()
        local dist=(at.X-p.X)^2+(at.Y-p.Y)^2+(at.Z-p.Z)^2
        local falloff=1-dist/(range or 6500)^2
        if falloff<=0 then return end
        local sound=asset(name)
        if sound then
            local space=asset("Audio/Shares/Attenuations/Aten_Gen/SAT_Gen_Wide_600_8000")
            voices[id]=api:SpawnSoundAtLocation(anchor,sound,at,G.rot(),gain*falloff,
                pitch*voicePitch,0,space,nil,true)
        end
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
    local variation=0
    local function idleEffects(time,phase,p)
        local name=phase=="idle" and p.gesture or nil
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
            play("gesture",at,cue[5],cue[2],cue[3]*(1+(variation-3)*.012),4400)
        elseif source then
            local c=voices.gesture
            if c and c:IsValid() and c:IsPlaying() then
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
        source,emote,ventUntil=nil,nil,nil
        stage,impactAt,lastStrike=nil,nil,0
    end

    local function strike(time,t,number,dir)
        -- Keep the spray and reflected light on the near side of either hull face.
        local hit=G.at(t.x,t.y-6*dir,t.z)
        draw(time,t,dir)
        if not active or (number and pass~=number) then
            pass=(number and number>0) and number or ((pass or 0)%3+1)
            active,burst,nextBurst=true,0,time
            local sample=main and pass or 1+(idx+pass)%5
            play("arc",hit,arc.."0"..sample,main and .29 or .076,1.13+pass*.06)
            if main then
                play("buzz",hit,current,.18,1.31-pass*.065)
                spray("trail",shower,hit,-90*dir,-16,1.25)
            end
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
    -- A driver seats with a puff of air, then rattles twice under load.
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
                play("hit",hit,hammer..sample,.17,.76+.03*(count%3))
            else
                play("air",hit,air..sample,.068,1.45)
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
            elseif age>.08+.105*taps and taps<2 then
                local hit=G.at(tip.x,tip.y-7*dir,tip.z)
                taps=age>.185 and 2 or 1
                play("hit",hit,driver.."0"..(1+(idx+count+taps)%6),.10,1.22+.14*taps)
            end
        end
    end

    local function update(time,phase,p,tip,weld,drive,step,number)
        step=step or phase
        if phase=="offline" then
            if stage then fx.stop() end
            return
        end
        local dir=p.dir or (idx<=6 and 1 or -1)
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
        if source or ventUntil or p.gesture then idleEffects(time,phase,p) end
        if step~=stage then
            stage,started,nextTick=step,time,time+.36
            if stage=="hoist" then take=take+1 end
            if stage=="align" or stage=="settle" then
                play("brake",G.at(p.x,p.y,p.z),knock..(stage=="align" and "02" or "05"),.36,.76)
            end
            local cue=sounds[stage]
            if cue then play("stage",G.at(p.x,p.y,p.z),table.unpack(cue)) end
        end
        if stage=="traverse" or stage=="return" then
            local cart=voices.stage
            if cart and cart:IsValid() and cart:IsPlaying() then
                cart:K2_SetWorldLocation(G.at(p.x,p.y,p.z),false,{},true)
                cart:SetPitchMultiplier(.8+.23*drive)
            end
        end
        -- Roller chatter follows travel speed. Each inspection has one
        -- answering servo movement, separate from the idle beats.
        if time>=nextTick then
            if stage=="scan" and time-started>1.35 then
                play("servo",G.at(p.x,p.y,p.z),motor.."03",.25,.88)
                nextTick=math.huge
            elseif (stage=="traverse" or stage=="return") and drive>.15 then
                take=take+1
                play("roller",G.at(p.x,p.y,p.z),stress..("0%d"):format(1+take%8),.26,.68+.29*drive)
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

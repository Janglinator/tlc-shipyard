-- Follow the actual gate travel. A loaded save and a blocked interlock
-- produce no motion and therefore no release, motor or latch sounds.
local audio=require("sy_audio")
local shaft=require("sy_moon_shaft")
local A={}

local doors="Audio/SFX/World/Systems/Sys_Doors/SW_Sys_Door_"
local hull=doors.."Blast_"
local deck=doors.."Gen_Sml_"
local ram="Audio/SFX/World/Enemies/Ene_LaserBob/SW_Ene_Rolling_Hydraulics_07"
local thud="Audio/SFX/World/Physics/Phy_Metal_Solid/SW_Phy_Metal_S_L_Impact_L_05"
local rung="Audio/SFX/Player/Pla_Foley/Pla_Fol_Ladders/SW_Pla_Fol_Ladder_Metal_"
local range=2600

-- Release, travel and stop. Give the keel a deeper hydraulic stroke and
-- the deck a lighter rolling sound. Only short, finite catches ring out.
local stages={
    {lo=0,hi=.46,z=-555,
        open={{ram,.52,.91},{hull.."Open_Loop_01",.47,.83},{thud,.38,.81}},
        shut={{hull.."Close_Start_03",.46,.97},{hull.."Close_Loop_01",.44,.87},{hull.."Close_Stop_02",.52,1.09}}},
    {lo=.46,hi=.89,z=-405,
        open={{deck.."OpenStart_02",.53,.93},{deck.."Moving_02",.41,.96},{deck.."OpenStop_03",.47,.93}},
        shut={{deck.."CloseStart_02",.51,.91},{deck.."Moving_01",.44,.92},{deck.."CloseStop_03",.48,.88}}},
    {lo=.89,hi=1,z=-405,ladder=true,
        open={nil,nil,{rung.."06",.34,1.07}},
        shut={nil,nil,{rung.."12",.31,.96}}}
}

function A.build(pool)
    pool.audio={tails={}}
end

function A.remove(pool)
    local s=pool.audio
    pool.audio=nil
    if s and s.mix then pcall(s.mix.clear) end
end

local function position(pool,transform,stage,u)
    -- Follow the exposed section as the panel retracts into its pocket.
    local x,y=shaft.x,shaft.y
    if stage.ladder then y=y-shaft.ry+10
    else x=x+shaft.rx*u*u*(3-2*u) end
    return pool.math:TransformLocation(transform,{X=x,Y=y,Z=stage.z})
end

local function play(mix,id,at,cue)
    return mix.play(id,at,cue[1],cue[2],cue[3],range)
end

local function render(pool,s,t,prev)
    if not s.mix then s.mix=audio(pool.shell) end
    local mix=s.mix
    local transform=pool.boat:GetTransform()
    local up=t>prev
    if t~=prev and up~=s.up then
        -- On reversal there is no end-stop at the turnaround point.
        for id in pairs(mix.voices) do mix.stop(id) end
        s.tails={}
        s.active,s.up=nil,up
    end
    -- At a shared boundary finish the outgoing motor before starting
    -- the next one, including when closing in reverse order.
    for i=up and 1 or #stages,up and #stages or 1,up and 1 or -1 do
        local stage=stages[i]
        local tail=s.tails[i]
        if tail then
            local at=position(pool,transform,stage,s.up and 1 or 0)
            if not mix.track(i,at,tail[2],tail[3],range) then s.tails[i]=nil end
        end
        local low,high=stage.lo,stage.hi
        if up and prev<high and t>low or t<prev and prev>low and t<high then
            local cue=up and stage.open or stage.shut
            local u=math.max(0,math.min(1,(t-low)/(high-low)))
            local at=position(pool,transform,stage,u)
            if u==0 or u==1 then
                mix.stop("release")
                mix.stop("drive")
                s.active=nil
                if play(mix,i,at,cue[3]) then s.tails[i]=cue[3] end
            elseif cue[2] then
                -- The eased panel accelerates into its travel and brakes
                -- at both ends. Never retry a culled voice every frame.
                local speed=4*u*(1-u)
                local gain=cue[2][2]*(.45+.55*speed)
                local pitch=cue[2][3]*(.87+.2*speed)
                if s.active~=stage then
                    s.active=stage
                    if prev<=low or prev>=high then play(mix,"release",at,cue[1]) end
                    mix.play("drive",at,cue[2][1],gain,pitch,range)
                else
                    mix.track("release",at,cue[1][2],cue[1][3],range)
                    mix.track("drive",at,gain,pitch,range)
                end
            end
        end
    end
end

function A.update(pool,t)
    local s=pool.audio
    if not s then return end
    local prev=s.travel
    s.travel=t
    if not prev or (prev==t and not next(s.tails)) then return end
    local ok,err=pcall(render,pool,s,t,prev)
    if not ok then
        A.remove(pool)
        print("[ShipYard] Moonpool audio paused / "..tostring(err).."\n")
    end
end
return A

local G = require("sy_geometry")
local R = {}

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
    m("gearbox",475,-2784,451,252,160,84)
    m("smallArm",475,-2787,402,128,110,134)
    m("gearbox",466,-2760,330,195,149,141)
    m("generator",468,-2688,328,134,70,133)
    m("box",383,-2686,352,44,49,99)
    m("wiring",401,-2726,299,73,86,131)
    m("lamp",468,-2648,328,22,47,48,90)
    m("yellow",476,-2700,261,181,30,39)
    s.label(476,-2683,249,90,24,"R I V E T")
    -- The recessed service cradle keeps the walkway outside the arm sweep.
    m("grate",570,-2815,114,574,350,28)
    m("yellow",570,-2638,113,579,17,28)
    m("panel",567,-2962,288,566,84,375)
    s.solid(570,-2810,286,574,374,372)
    local lens = s.light(468,-2590,328,181,0)
    local arc = s.light(717,-2625,260,265,0)
    local arm,moveArm = s.moving("smallArm",49,47,152)
    local _,moveElbow = s.moving("gears",63,59,59)
    local _,moveWrist = s.moving("arm02",34,39,127)
    local _,moveTool = s.moving("crane",52,39,75)
    local function pose(angle, bend)
        local function segment(move,x,z,length,pitch)
            local dx = length*math.cos(math.rad(pitch))
            local dz = length*math.sin(math.rad(pitch))
            move(x+dx/2,-2720,z+dz/2,G.rot(0,pitch-90))
            return x+dx,z+dz
        end
        local x,z = segment(moveArm,555,333,119,angle)
        moveElbow(x,-2720,z,G.rot(90))
        x,z = segment(moveWrist,x,z,96,bend)
        moveTool(x,-2720,z,G.rot(0,bend+90))
    end
    pose(-57,-58)
    local active, idle, startAngle = nil, false, -57
    function s.animate(time)
        startAngle = idle and 24 or -57
        active, idle = time, false
        local pending, done
        LoopAsync(50,function()
            if done then return true end
            if not pending then
                pending = true
                ExecuteInGameThread(function()
                    done = true
                    if not idle and arm:IsValid() and not arm:IsActorBeingDestroyed() then
                        local clock = StaticFindObject("/Script/Engine.Default__GameplayStatics")
                        s.frame(clock:GetTimeSeconds(arm))
                        done = idle
                    end
                    pending = false
                end)
            end
            return false
        end)
    end
    function s.frame(time)
        if idle then return end
        local t = active and (time-active)/4 or 1
        if t>=1 then
            pose(24,-68)
            lens:SetIntensity(380)
            arc:SetIntensity(0)
            idle = true
        else
            local lift = math.min(t*5,1)
            local wave = math.sin(t*math.pi)
            pose(startAngle+(24-startAngle)*lift-28*wave,-58-10*lift+wave*(57+13*math.sin(t*19)))
            lens:SetIntensity(t<.25 and math.sin(t*64)*190+190 or 380)
            arc:SetIntensity((t>.37 and t<.77 and math.sin(t*48)>0) and 1500 or 0)
        end
    end
end
return R

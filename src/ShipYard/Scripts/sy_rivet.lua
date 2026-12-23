local G = require("sy_geometry")
local R = {}

function R.build(s)
    local m = s.mesh
    m("girder",410,-1660,515,1450,112,96)
    m("yellow",410,-1606,513,1440,17,39)
    for _,x in ipairs({-264,420,1085}) do
        m("beam",x,-1660,584,168,63,50,G.rot(0,90))
        m("gears",x,-1600,523,66,70,72,90)
    end
    m("gearbox",475,-1654,451,252,160,84)
    m("smallArm",475,-1657,402,128,110,134)
    m("hose",376,-1670,407,245,80,202)
    m("gearbox",466,-1630,330,195,149,141)
    m("generator",468,-1558,328,134,70,133)
    m("box",383,-1556,352,44,49,99)
    m("wiring",401,-1596,299,73,86,131)
    m("lamp",468,-1511,328,22,47,48,90)
    m("yellow",476,-1570,261,181,30,39)
    s.label(476,-1553,249,90,24,"R I V E T")
    s.solid(466,-1630,333,200,136,155)
    local lens = s.light(468,-1460,328,181,0)
    local arc = s.light(717,-1495,260,265,0)
    local arm,moveArm = s.moving("smallArm",49,47,152)
    local _,moveElbow = s.moving("gears",63,59,59)
    local _,moveWrist = s.moving("arm02",34,39,127)
    local _,moveTool = s.moving("crane",52,39,75)
    local function pose(angle, bend)
        local function segment(move,x,z,length,pitch)
            local dx = length*math.cos(math.rad(pitch))
            local dz = length*math.sin(math.rad(pitch))
            move(x+dx/2,-1590,z+dz/2,G.rot(0,pitch-90))
            return x+dx,z+dz
        end
        local x,z = segment(moveArm,555,333,119,angle)
        moveElbow(x,-1590,z,G.rot(90))
        x,z = segment(moveWrist,x,z,96,bend)
        moveTool(x,-1590,z,G.rot(0,bend+90))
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

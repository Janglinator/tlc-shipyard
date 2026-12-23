local G = require("sy_geometry")
local R = {}

function R.build(s)
    local part = s.part
    part(325,-1745,478,1280,66,36,"steel")
    part(325,-1711,478,1280,5,9,"trim")
    part(475,-1735,438,182,111,56,"dark")
    part(475,-1700,375,68,68,106,"ivory",false,nil,"Cylinder")
    part(475,-1645,323,150,127,120,"orange",true)
    part(475,-1580,337,138,15,68,"steel")
    part(475,-1560,337,64,64,40,"dark",false,G.rot(90,90),"Cylinder")
    part(475,-1544,337,44,44,20,"glass",false,G.rot(90,90),"Cylinder")
    s.label(475,-1579,277,90,22,"RIVET")
    local lens = s.light(475,-1515,337,158,0)
    local arc = s.light(717,-1495,260,265,0)
    local arm = part(0,0,0,119,40,38,"orange")
    local elbow = part(0,0,0,58,58,59,"dark",false,G.rot(0,0,90),"Cylinder")
    local wrist = part(0,0,0,96,29,29,"ivory")
    local tool = part(0,0,0,45,51,39,"steel")
    local function move(a,x,z,r)
        a:K2_SetActorLocationAndRotation(G.at(x,-1600,z),r,false,{},true)
    end
    local function pose(angle, bend)
        local function segment(a,x,z,length,pitch)
            local dx = length*math.cos(math.rad(pitch))
            local dz = length*math.sin(math.rad(pitch))
            move(a,x+dx/2,z+dz/2,G.rot(0,pitch))
            return x+dx,z+dz
        end
        local x,z = segment(arm,547,333,119,angle)
        move(elbow,x,z,G.rot(0,0,90))
        x,z = segment(wrist,x,z,96,bend)
        move(tool,x,z,G.rot(0,bend))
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

-- Rivet's service crane. Dimensions are centimetres, X along the track.
local G=require("sy_geometry")
local Motion=require("sy_motion")
local V=G.rot(0,90)
local sides={-1,1}
local function point(x,y,z) return {x=x,y=y,z=z} end
local function span(a,b)
    local dx,dy,dz=b.x-a.x,b.y-a.y,b.z-a.z
    local n=math.sqrt(dx*dx+dy*dy+dz*dz)
    local pitch=math.deg(math.asin(dz/n))
    local yaw=math.deg(math.atan(dy,dx))
    return n,G.rot(yaw,pitch-90),dx/n,dy/n,dz/n
end

-- A cut-steel maker's plate. Stencil strokes in local X/Z, bevelled
-- corners on the R, an open V and two separate arms on the E.
local function nameplate(r)
    local black={R=.014,G=.021,B=.024,A=1}
    local ivory={R=.98,G=.87,B=.6,A=1}
    r.add("trim",0,116,119,248,35,67)
    r.mark(0,135,119,237,6,56,0,black)
    local function stroke(ax,az,bx,bz,width)
        local u,v=bx-ax,bz-az
        r.mark((ax+bx)/2,139,119+(az+bz)/2,math.sqrt(u*u+v*v)+2,3,width or 6,
            G.rot(0,math.deg(math.atan(v,u))),ivory)
    end
    stroke(-89,-17,-89,17)
    stroke(-87,16,-68,16)
    stroke(-68,16,-61,10)
    stroke(-61,10,-61,5)
    stroke(-61,5,-67,0)
    stroke(-67,0,-80,0)
    stroke(-73,-1,-60,-18)
    stroke(-46,17,-46,-17,8)
    stroke(-32,17,-19,-17,7)
    stroke(-16,-17,-4,17,7)
    stroke(10,-17,10,17)
    for _,z in ipairs({-16,0,16}) do stroke(14,z,z==0 and 31 or 38,z) end
    stroke(50,16,88,16)
    stroke(69,9,69,-17,8)
    for _,v in ipairs(sides) do
        for _,z in ipairs({100,138}) do r.mark(v*108,139,z,5,3,5,45,ivory) end
    end
end

-- A hydraulic pair with a fixed-width ram and sleeve. The second
-- tube runs alongside and its end collars remain seated through travel.
local function hydraulic(s,diameter)
    local function part(id,w)
        local _,move=s.moving(id,w,w,100)
        return move
    end
    local sleeve=part("arm02",diameter)
    local rod=part("pole",diameter*.59)
    local returnLine=part("pole",diameter*.17)
    local collar=part("smallArm",diameter*1.08)
    return function(a,b)
        local length,r,x,y,z=span(a,b)
        local function place(move,t,h,offset)
            move(a.x+x*length*t+(offset or 0),a.y+y*length*t,a.z+z*length*t,r,h)
        end
        place(sleeve,.31,length*.65)
        place(rod,.77,length*.52)
        place(returnLine,.51,length*.92,diameter*.44)
        place(collar,.59,diameter*.45)
    end
end

local function knuckles(elbow,wrist,tool)
    for _,r in ipairs({elbow,wrist}) do
        local w=r==elbow and 118 or 87
        r.add("gears",0,0,0,w*.8,w,w)
        for _,v in ipairs(sides) do
            r.add("generator",v*w*.34,0,0,w*.84,w*.28,w*.84,v*90)
        end
    end
    if not tool then return end
    tool.add("gearbox",0,30,0,74,84,72)
    tool.add("coupler",0,67,0,42,56,56,90)
    tool.add("pole",0,90,0,27,27,47,G.rot(90,-90))
    tool.add("coupler",0,111,0,14,32,32,90)
    tool.add("pole",0,131,0,11,11,34,G.rot(90,-90))
end

-- The two banks face one another. Mirror the working direction at
-- the wrist, keeping each motor, return line and hammer on its own axis.
local function auxiliary(s,hand)
    local side,dir=hand.side,hand.dir
    local facing=dir==1 and 0 or 180
    local trolley,block=s.rig(),s.rig()
    local elbow,wrist=s.rig(),s.rig()
    local tool,driver
    if hand.kind=="weld" then tool=s.rig()
    else driver=require("sy_tools")(s,hand.kind) end
    knuckles(elbow,wrist,tool)
    local upper,fore=hydraulic(s,70),hydraulic(s,53)
    local _,drop=s.moving("pole",72,72,810)
    local wires={}
    trolley.add("gearbox",0,0,0,384,232,252)
    trolley.add("yellow",0,113,4,364,24,31)
    trolley.add("pipe",0,0,-301,390,104,104,V)
    trolley.add("coupler",0,0,-493,42,135,135,V)
    for _,v in ipairs(sides) do
        trolley.add("gears",125*v,91,68,79,105,105,90)
        trolley.add("winch",112*v,0,-121,108,145,118)
        local _,wire=s.moving("pole",16,16,810)
        wires[v]=wire
        block.add("gears",v*107,40,-36,49,140,140)
        block.add("hose",v*92,-67,8,74,95,147)
    end
    block.add("coupler",0,0,95,70,129,129,V)
    block.add("gearbox",0,0,16,275,178,156)
    block.add("yellow",0,86,46,262,19,27)
    block.add("lamp",side*70,92,9,35,52,40,90)
    local lastX,lastZ,lastReach
    local function pose(h,x)
        local z,y,k=h.z,h.y,h.reach
        if lastX~=x then trolley.move(x,y,2660,G.rot(facing)) end
        if lastX~=x or lastZ~=z then
            drop(x,y,(2210+z+62)/2,G.rot(),2210-z-62)
            for v,wire in pairs(wires) do wire(x+v*110,y,(2539+z)/2,G.rot(),2539-z) end
            block.move(x,y,z,G.rot(facing))
        end
        local shoulder=point(x,y+dir*46,z-37)
        local function mix(a,b) return a+((b or a)-a)*k end
        local joint=point(x+mix(side*64,h.ex),y+mix(dir*212,h.ey),z+35-259*k)
        local tip=point(mix(x+side*45,h.tx),mix(y+dir*301,h.ty),mix(z-267,h.tz))
        local angle=k*(h.angle or 0)
        local nx,ny=Motion.normal(dir,angle)
        local w=point(tip.x+148*nx,tip.y+148*ny,tip.z)
        if lastX~=x or lastZ~=z or lastReach~=k then
            upper(shoulder,joint)
            elbow.move(joint.x,joint.y,joint.z,G.rot(facing,0,-25-26*k))
            lastX,lastZ,lastReach=x,z,k
        end
        fore(joint,w)
        wrist.move(w.x,w.y,w.z,G.rot(facing+angle,0,-70*k))
        if tool then tool.move(w.x,w.y,w.z,G.rot(facing+angle))
        else driver.move(tip.x,tip.y,tip.z,facing+angle,h.spin,h.torque) end
        return tip
    end
    return pose,trolley.actor
end

return function(s)
    local cart,body,head=s.rig(),s.rig(),s.rig()
    local elbow,wrist,tool,probe=s.rig(),s.rig(),s.rig(),s.rig()
    local drive,fore=hydraulic(s,77),hydraulic(s,57)
    local ram=hydraulic(s,103)
    local struts={}
    for _,v in ipairs(sides) do
        local _,move=s.moving("pole",19,19,1600)
        struts[v*110]=move
    end
    -- Bogies clasp the existing rail. Twin wire runs flank the lift.
    cart.add("gearbox",0,0,0,608,294,251)
    cart.add("yellow",0,149,20,603,33,42)
    cart.add("pipe",0,0,-511,814,124,124,V)
    for _,z in ipairs({-207,-816,-892}) do cart.add("coupler",0,0,z,58,148,148,V) end
    cart.add("gears",0,0,-830,150,154,154)
    for _,v in ipairs(sides) do
        cart.add("gears",v*193,114,85,82,142,143,90)
        cart.add("beam",v*112,0,-115,85,225,82)
        cart.add("winch",v*112,61,-112,147,96,91)
    end

    -- Crosshead, service packs, swivel neck and the folded inspection arm.
    body.add("gearbox",0,0,127,427,209,151)
    body.add("yellow",0,103,164,417,24,32)
    body.add("coupler",0,0,213,85,144,144,V)
    body.add("pole",0,20,17,96,96,119)
    body.add("gears",0,20,38,39,154,154,V)
    local running,signal
    local warm={R=1,G=.58,B=.22,A=1}
    for _,v in ipairs(sides) do
        body.add("gears",v*167,9,12,85,142,151)
        body.add("box",v*158,-53,36,58,73,154)
        body.add("wiring",v*162,-70,2,74,82,181)
        local lamp=body.add("lamp",v*165,110,109,25,41,41,90)
        if not running then
            running=lamp:CreateDynamicMaterialInstance(1,lamp:GetMaterial(1),FName("None"))
            if running:IsValid() then
                running:SetVectorParameterValue(FName("Color"),warm)
                running:SetVectorParameterValue(FName("BaseColor"),warm)
            end
        elseif running:IsValid() then
            lamp:SetMaterial(1,running)
        end
        body.add("hose",v*129,-107,113,110,113,214)
    end
    body.add("arm02",-185,60,-61,59,54,186,G.rot(90,-145))
    body.add("gears",-185,125,-141,77,86,86)
    nameplate(body)
    -- Secondary boom unfolds its inspection light before the torch lands.
    -- All parts share an elbow pivot, including the two end sockets.
    probe.add("pole",0,70,0,30,30,147,G.rot(90,-90))
    probe.add("coupler",0,42,0,32,47,47,90)
    probe.add("gears",0,140,0,49,63,63)
    probe.add("box",0,160,0,64,56,60)
    local bulb=probe.add("lamp",0,188,0,25,50,43,90)
    local glass=bulb:CreateDynamicMaterialInstance(1,bulb:GetMaterial(1),FName("None"))
    local power
    if glass:IsValid() then
        glass:SetVectorParameterValue(FName("Color"),warm)
        glass:SetVectorParameterValue(FName("BaseColor"),warm)
    end
    local search=s.light(0,0,0,390,0)
    search:SetLightColor(warm,false)

    -- The entire optical barrel is gimballed, including its protective
    -- brow, cheek vents and illuminated centre.
    head.add("generator",0,0,0,219,175,222)
    head.add("coupler",0,76,0,45,117,117,90)
    head.add("gears",0,103,0,29,84,84,90)
    local eye=head.add("lamp",0,117,0,32,52,56,90)
    head.add("trim",0,52,100,157,97,21)
    -- Two shutters slide in guides on the front of the sight.
    local shutters={}
    local enamel={R=.027,G=.067,B=.076,A=1}
    local shade=1
    for _,v in ipairs(sides) do
        head.add("trim",v*30,117,0,7,46,90)
        shutters[v]=head.mark(0,135,v*15,57,6,30,0,enamel)
    end
    for _,v in ipairs(sides) do
        head.add("gears",v*100,6,0,34,109,107)
        head.add("yellow",v*98,66,-16,21,34,49)
    end
    local lens=s.light(0,0,0,315,0)
    lens:SetLightColor({R=.3,G=.87,B=1,A=1},false)
    local wash=s.light(0,0,0,730,0,true)
    -- Exposed knuckles and a shrouded torch with a narrow copper tip.
    knuckles(elbow,wrist,tool)

    local function pose(d)
        local x,y,z=d.x,d.y,d.z
        cart.move(x,-2330,2660,G.rot())
        body.move(x,y,z,G.rot(0,d.sway))
        -- The ram pivots at the end of the mast as the body reaches
        -- toward the ship. The outboard lift lines pay out on either side.
        ram(point(x,-2330,1830),point(x,y,z+205))
        for offset,move in pairs(struts) do
            local a=point(x+offset,-2330,2575)
            local b=point(x+offset,y,z+141)
            local length,r=span(a,b)
            move(a.x,(a.y+b.y)/2,(a.z+b.z)/2,r,length)
        end
        local rot=G.rot(d.yaw,d.roll,-d.pitch)
        head.move(x,y+20,z-95,rot)
        eye:SetVisibility(d.lens>.15,false)
        local closed=math.min(1,math.max(0,(.8-d.lens)*2))
        if shade~=closed then
            shade=closed
            for v,c in pairs(shutters) do
                c:K2_SetRelativeLocation({X=0,Y=135,Z=v*(42-27*shade)},false,{},true)
            end
        end
        local flat=157*math.cos(math.rad(d.pitch))
        local p=G.at(x-flat*math.sin(math.rad(d.yaw)),y+20+flat*math.cos(math.rad(d.yaw)),
            z-95+157*math.sin(math.rad(d.pitch)))
        lens:GetOwner():K2_SetActorLocation(p,false,{},true)
        lens:SetIntensity(840*d.lens)
        -- Leave the powered-down carriage in the room's emergency light.
        -- The paired running lamps sputter in sync with the ignition.
        local voltage=d.phase=="offline" and 0 or d.phase=="wake" and d.lens or 1
        if voltage~=signal and running:IsValid() then
            signal=voltage
            running:SetScalarParameterValue(FName("emission"),voltage*1450)
        end
        wash:GetOwner():K2_SetActorLocation(G.at(x,y+302,z+158),false,{},true)
        wash:SetIntensity(2670*voltage+1050*d.lens)

        local k=d.reach
        local tilt=math.rad(d.sway)
        local ax=x-185*math.cos(tilt)+141*math.sin(tilt)
        local az=z-185*math.sin(tilt)-141*math.cos(tilt)
        local angle=math.rad(d.boom)
        local sweep=math.rad(d.wave)
        local beam=211*math.cos(angle)
        probe.move(ax,y+125,az,G.rot(d.wave,0,d.boom))
        search:GetOwner():K2_SetActorLocation(G.at(ax-beam*math.sin(sweep),
            y+125+beam*math.cos(sweep),az-211*math.sin(angle)),false,{},true)
        search:SetIntensity(d.lens*(260+930*k)+1800*d.light)
        local glow=(d.lens>0 and 140 or 0)+d.light*1780+k*900
        if glow~=power and glass:IsValid() then
            power=glow
            glass:SetScalarParameterValue(FName("emission"),glow)
        end
        local function mix(a,b) return a+(b-a)*k end
        local shoulder=point(x+191,y+14,z)
        local joint=point(x+mix(254+d.out*.52,d.ex or 254),y+mix(180,d.ey or 370),z+92+d.elbow*.4-k*98)
        local tip=point(mix(x+215+d.out,d.tx),mix(y+288,d.ty),mix(z-171+d.elbow,d.tz))
        local angle=k*(d.angle or 0)
        local nx,ny=Motion.normal(1,angle)
        local w=point(tip.x+148*nx,tip.y+148*ny,tip.z)
        drive(shoulder,joint)
        elbow.move(joint.x,joint.y,joint.z,G.rot(0,0,-40*k))
        fore(joint,w)
        wrist.move(w.x,w.y,w.z,G.rot(angle,0,-85*k))
        tool.move(w.x,w.y,w.z,G.rot(angle+d.turn,0,-d.curl))
        if d.turn~=0 or d.curl~=0 then
            local turn,curl=math.rad(angle+d.turn),math.rad(d.curl)
            local shaft=148*math.cos(curl)
            return point(w.x-shaft*math.sin(turn),w.y+shaft*math.cos(turn),w.z+148*math.sin(curl))
        end
        return tip
    end
    return pose,cart.actor,auxiliary
end

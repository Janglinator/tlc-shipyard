-- Run from the repository root with Lua 5.4. The pose controller has
-- arithmetic and tables only, without inventory, billing or world access.
local env={math=math,table=table,setmetatable=setmetatable,assert=assert,
    type=type,error=error,pairs=pairs,ipairs=ipairs}
local M=assert(loadfile("src/ShipYard/Scripts/sy_motion.lua","t",env))()
local operator={x=1220,y=-2380,z=266}
local function check(p)
    assert(p.x>=-2740.001 and p.x<=1090.001,"Rail limit")
    assert(p.y>=-2360.001 and p.y<=-2250 and p.z>=675 and p.z<=1800,"Hoist limit")
    assert(p.reach>=0 and p.reach<=1 and p.drive>=0 and p.drive<=1,
        ("%s reach %.16g drive %.16g"):format(p.stage,p.reach,p.drive))
    assert(p.lens>=0 and p.lens<=1 and math.abs(p.pitch)<=70.001)
    assert(p.arc==(p.pass>0))
    if p.arc then
        assert(p.phase=="install" and p.stage=="weld" and p.reach==1,"Weld without contact")
    end
end

local d=M.new()
assert(d:step(0,1,operator,true).phase=="offline" and d.lens==0)
d:start("wake",1)
assert(d:step(1,nil,operator,true).phase=="wake")
assert(d:step(8,nil,operator,true).phase=="idle")
for _,heading in ipairs({-1,1}) do
    local t=heading==-1 and 10 or 20
    assert(d:step(t,heading,operator,true).phase=="inspect")
    assert(d:step(t+4,heading,operator,true).phase=="idle")
    assert(d:step(t+6,heading,operator,true).phase=="idle","Inspection repeated")
end

-- Follow someone all the way around the bearing without jumping at ±180°.
local tracker=M.new()
tracker:resume()
for i=0,360 do
    local a=math.rad(i)
    local player={x=460-700*math.sin(a),y=-2360+700*math.cos(a),z=1200}
    local last=tracker.yaw
    tracker:step(i/60,nil,player,true)
    assert(math.abs(tracker.yaw-last)<3,"Bearing jumped")
end
assert(tracker.yaw>340 and tracker.pitch>25,"Incomplete swivel")

local function trial(hz,heading,mode)
    local robot=M.new()
    local point={x=heading>0 and 1050 or -2700,y=-715,z=252}
    robot:resume()
    robot:step(0,heading,operator,true)
    robot:step(5,heading,operator,true)
    robot:start("install",6,point)
    local interrupted,returned,pass,accepted=nil,false,0,0
    local seen={}
    for i=0,23*hz do
        local t=6+i/hz
        local direction=heading
        if mode=="leave" and interrupted then direction=nil end
        local clear=mode~="blocked" or not interrupted
        -- Move the contact with the wave during the sweep and check the tip.
        local live={x=point.x,y=point.y+11*math.sin(t),z=point.z+24*math.cos(t)}
        local x,z,yaw=robot.x,robot.z,robot.yaw
        local p=robot:step(t,direction,operator,clear,live)
        check(p)
        assert(math.abs(p.x-x)*hz<2150,"Rail jump")
        assert(math.abs(p.z-z)*hz<1200,"Hoist jump")
        assert(math.abs(p.yaw-yaw)*hz<156,"Lens jump")
        seen[p.stage]=true
        if interrupted then
            assert(not p.arc and p.phase~="install","Weld repeated after interruption")
            if t-interrupted>=1.31 then assert(p.reach==0,"Tool still extended") end
        end
        if p.arc then
            assert(p.tx==live.x and p.ty==live.y and math.abs(p.tz-live.z)<8.001)
            if p.pass~=pass then
                assert(p.pass==pass+1,"Skipped weld stroke")
                pass=p.pass
            end
            accepted=accepted+1
            if mode=="leave" then interrupted=t end
        elseif mode=="blocked" and p.reach>.33 and not interrupted then interrupted=t end
        if p.phase=="retract" then returned=true end
    end
    assert(returned and robot.phase=="idle" and robot.x==460 and robot.reach==0)
    if mode=="full" then
        assert(pass==3 and accepted>2.9*hz)
        for _,stage in ipairs({"hoist","traverse","align","extend","weld","withdraw","return","settle"}) do
            assert(seen[stage],stage)
        end
    else
        assert(interrupted and robot.short and accepted==(mode=="leave" and 1 or 0))
    end
end

for _,heading in ipairs({-1,1}) do
    for _,mode in ipairs({"full","blocked","leave"}) do
        for _,fps in ipairs({20,60,144}) do trial(fps,heading,mode) end
    end
end

-- A second order folds at the old point instead of sweeping through the ship.
local west={x=-2640,y=-612,z=228}
local east={x=995,y=-727,z=246}
d:start("install",30,west)
assert(d:step(37.2,1,operator,true,west).arc)
d:start("install",37.21,east)
d:step(37.5,1,operator,true,east)
assert(d.x==west.x and d.tx==west.x and not d.arc)
d:step(38.3,1,operator,true,east)
assert(d.reach==0 and d.tx==east.x)
assert(d:step(80,1,operator,true,east).phase=="idle" and not d.arc)
d:start("install",81,nil)
assert(d:step(82,1,operator,false).phase=="retract" and d.reach==0)
print("Checked full swivel, both headings, moving weld contacts, interruptions and back-to-back orders at 20, 60 and 144 Hz")

-- Interpolate ordered stops on both rails with the same phase as Rivet.
-- Each contact moves with the waves independently of its carriage.
local function close(a,b) return math.abs(a-b)<.0001 end
local function group(hz,center)
    local lead=M.new()
    lead:resume()
    local target={x=center,y=-660,z=223}
    lead:start("install",0,target)
    local hands,stops,passes,strikes={},{},{},{}
    local together,spinning=0,false
    for i=1,12 do
        local x=center+610*((i-1)%6-2)
        stops[i]=x
        if i~=3 then
            local h=M.helper(i)
            assert(not h.active and h.stage=="park" and h.z==1930)
            assert(h.dir==(i<=6 and 1 or -1) and h.y==-2330*h.dir)
            assert(h.strike==0 and h.spin==0 and h.height>=960 and h.height<=1430)
            hands[i],passes[i],strikes[i]=h,0,0
            assert(h:start(0,{x=x,y=-660*h.dir,z=223},lead.run+lead.fold,lead.fold))
        end
    end
    for frame=0,21*hz do
        local t=frame/hz
        lead:step(t,1,operator,true,target)
        assert(lead.progress>=0 and lead.progress<=1)
        assert(close(lead.x,460+(center-460)*lead.progress))
        local last,working=nil,lead.arc and 1 or 0
        for i=1,12 do
            local x=lead.x
            if i~=3 then
                local h=hands[i]
                local live={x=stops[i],y=-660*h.dir+11*math.sin(t),z=223+21*math.cos(t)}
                assert(h:step(t,lead.phase=="install",live)==h)
                x=h.x
                assert(close(x,h.park+(h.stop-h.park)*lead.progress),"Rail mismatch")
                assert(h.reach>=0 and h.reach<=1 and h.drive>=0 and h.drive<=1)
                assert(h.z>=h.height-.001 and h.z<=1930.001)
                if h.arc then
                    assert(h.kind=="weld" and h.reach==1 and h.tx==live.x and h.ty==live.y)
                    assert(close(h.z,h.height) and math.abs(h.tz-live.z)<=8.001)
                    if h.pass~=passes[i] then
                        assert(h.pass==passes[i]+1,"Skipped weld stroke")
                        passes[i]=h.pass
                    end
                else assert(h.pass==0) end
                if h.active then
                    assert(h.strike>=strikes[i] and h.strike<=strikes[i]+1)
                    strikes[i]=h.strike
                end
                if h.stage=="hammer" or h.stage=="impact" then
                    assert(not h.arc and h.reach==1 and (live.y-h.ty)*h.dir>=-.001)
                    if h.spin~=0 then
                        assert(h.kind=="impact")
                        spinning=true
                    end
                end
                if h.arc or h.stage=="hammer" or h.stage=="impact" then working=working+1 end
            end
            if i~=1 and i~=7 then assert(x-last>=609.99,"Trolley overlap") end
            last=x
        end
        if working==12 then together=together+1 end
    end
    assert(together>hz*.5 and spinning,"No simultaneous service")
    assert(lead.progress==0)
    for i,h in pairs(hands) do
        if h.kind=="weld" then assert(passes[i]==3 and strikes[i]==0)
        else assert(strikes[i]==h.cycles and passes[i]==0) end
        assert(not h.active and h.x==h.park and h.stage=="park" and h.z==1930)
        assert(h.strike==0 and h.spin==0 and h.reach==0 and h.drive==0)
    end
end
for _,hz in ipairs({20,60,144}) do
    group(hz,-810)
    group(hz,610)
end

-- Missing seams stow at rail height. Loss mid-stroke retracts only the
-- affected arm. Neither case can resume a strike as the vessel drifts.
for _,i in ipairs({1,2,4,7,8,9}) do
    local h=M.helper(i)
    local target={x=h.side*800,y=-735*h.dir,z=217}
    assert(not h:start(0,nil,2))
    assert(h:start(0,target,2,0,true))
    for j=1,200 do
        h:step(j*.1,true,target)
        assert(h.z==1930 and h.reach==0 and not h.arc and h.strike==0)
    end
    assert(not h.active and h.stage=="park")
    assert(h:start(20,target,2,0))
    h:step(27,true,target)
    assert(h.reach>.99)
    assert(not h:start(27,target,2),"Retargeted active carriage")
    if h.dir>0 then h:step(27.1,false,target) else h:step(27.1,true,nil) end
    local strikes=h.strike
    assert(h.active and h.stage=="withdraw" and not h.arc)
    for j=1,600 do
        h:step(27.1+j/60,true,target)
        assert(not h.arc and h.pass==0,"Stroke restarted after loss of clearance")
        if h.active then assert(h.strike==strikes) end
        if j==93 then assert(h.z==1930 and h.reach==0 and h.x==target.x) end
    end
    assert(not h.active and h.stage=="park")
end

-- Losing the ship halfway down the rail must preserve the partial
-- interpolation until the crane actually starts its return journey.
local lead=M.new()
lead:resume()
lead:start("install",0,west)
lead:step(1+lead.run/2,1,operator,true,west)
assert(close(lead.progress,.5))
lead:step(1.01+lead.run/2,nil,operator,false)
assert(close(lead.progress,.5))
lead:step(19,nil,operator,false)
assert(lead.progress==0)
print("Checked twelve simultaneous tools, two rails, staggered hits and independent loss of contact")

local G=require("sy_geometry")
local Motion=require("sy_motion")
local rig=require("sy_rig")
local effects=require("sy_rivetfx")
local R={}
local function valid(a) return a and a:IsValid() and not a:IsActorBeingDestroyed() end
local function localPoint(p) return {x=p.X-470000,y=p.Y-86000,z=p.Z} end
local function mix(a,b,t) return a+(b-a)*t end
local function clamp(x,lo,hi) return math.max(lo,math.min(x,hi)) end

-- Sample common geometry once for the whole crew. A boarding ladder may
-- be climbable even when a normal hull trace goes straight through it.
local function sample(job,b)
    job.base=localPoint(b:K2_GetActorLocation())
    job.up=b:GetActorUpVector()
    job.yaw=b:K2_GetActorRotation().Yaw
    job.angle=(job.yaw+90)%180-90
    for _,ladder in ipairs(job.ladders) do
        if valid(ladder.actor) then ladder.p=localPoint(ladder.actor:K2_GetActorLocation()) end
    end
end

-- Require bare plating on the actual order's vessel. Keep away from the
-- bow taper, protrusions and boarding routes on both sides of the ship.
local function contact(job,x,stop,h,margin)
    local dir=h and h.dir or 1
    local k,anchor=job.api,job.anchor
    -- Intersect a plane 83 cm below the ship's local origin. With pitch
    -- and roll the two ends can differ in height by well over a metre.
    local base,n=job.base,job.up
    if n.Z<.94 then return end
    local function seam(y)
        return G.at(x,y,base.z+(-83-n.X*(x-base.x)-n.Y*(y-base.y))/n.Z)
    end
    local hit={}
    if not k:LineTraceSingleByProfile(anchor,seam(-2040*dir),seam(2040*dir),
        FName("BlockAll"),false,{},0,hit,true,{},{},0) then return end
    local part=hit.Component:get()
    local nx,ny=Motion.normal(dir,job.angle)
    if not part:IsValid() or part:GetOwner():GetAddress()~=job.id
        or hit.ImpactNormal.X*nx+hit.ImpactNormal.Y*ny<.85 then return end
    local p=localPoint(hit.ImpactPoint)
    if p.z<45 or p.z>500 then return end
    p.stop,p.angle=stop,job.angle
    for _,ladder in ipairs(job.ladders) do
        local v=ladder.p
        if v and (v.x-p.x)^2+(v.y-p.y)^2<(margin or 90)^2 then return end
    end

    local function blocked(x1,y1,z1,x2,y2,z2,radius)
        return k:SphereTraceSingleByProfile(anchor,G.at(x1,y1,z1),G.at(x2,y2,z2),radius,
            FName("BlockAll"),false,{},0,{},true,{},{},0)
    end
    local sx,sy,sz,ex,ey,ez
    if h then
        sx,sy,sz=stop,h.y+dir*46,h.height-37
        local dx,dy=Motion.elbow(h,stop,h.y,p.x,p.y,p.angle)
        ex,ey,ez=stop+(h.ex or dx),h.y+(h.ey or dy),h.height-224
    else
        -- Sweep the moving crosshead's path as well as the torch.
        -- Follow the fixed swivel point selected at the start of the job.
        local y=job.workY or Motion.station(p.y,stop,p.x,p.angle)
        if p.y-y<340 or blocked(stop,-2360,845,stop,y,845,221) then return end
        local dx,dy=Motion.elbow(nil,stop,y,p.x,p.y,p.angle)
        sx,sy,sz=stop+191,y+14,809
        ex,ey,ez=stop+dx,y+dy,803
    end
    local wx,wy=p.x+nx*148,p.y+ny*148
    if blocked(sx,sy,sz,ex,ey,ez,74) or blocked(ex,ey,ez,wx,wy,p.z,60)
        or blocked(wx,wy,p.z,p.x+nx*46,p.y+ny*46,p.z,24) then return end
    if h and h.kind=="hammer" and blocked(wx,wy,p.z,wx+126*nx,wy+126*ny,p.z,60) then return end
    return p
end

-- Trolleys cannot overtake. Start with six ordered work areas on each
-- rail, then move the contact within each area to clear ladders and kit.
local function plan(k,anchor,b,store,arms)
    local job={id=b:GetAddress(),api=k,anchor=anchor,ladders={}}
    for _,a in ipairs(FindAllOf("BP_Ladder_Boat_C") or {}) do
        if valid(a) and a:GetAttachParentActor()==b then job.ladders[#job.ladders+1]={actor=a} end
    end
    sample(job,b)
    -- Project each flank independently onto its own track. At an angle
    -- the contact pitch contracts. Keep full carriage clearance and let
    -- the wrists converge on the closer-spaced hull stations.
    local centre=job.base.x-340*math.cos(math.rad(job.yaw))
    local shift=749*math.sin(math.rad(job.angle))
    local pitch=656*math.cos(math.rad(job.angle))
    local spacing=math.max(600,pitch)
    local limit=4490-2.5*spacing
    local radius=math.min(172,(pitch-190)/2)
    local preferred=store:K2_GetActorLocation().X-470000
    local function station(i,hand)
        local index=(i-1)%6-2.5
        local axis=centre+(hand and hand.dir or 1)*shift
        local x=axis+index*pitch
        local stop=clamp(axis,-limit,limit)+index*spacing
        if i==3 then
            local hit=contact(job,x+clamp(preferred-x,-72,72),stop,nil,135)
            if hit then return hit end
        end
        for _,offset in ipairs({0,.36,-.36,.69,-.69,1,-1}) do
            local hit=contact(job,x+radius*offset,stop,hand,135)
            if hit then return hit end
        end
        return {x=x,stop=stop,y=0,z=job.base.z-83,stow=true}
    end
    job[3]=station(3)
    if job[3].stow then return end
    job.workY=Motion.station(job[3].y,job[3].stop,job[3].x,job[3].angle)
    for i,arm in pairs(arms) do
        job[i]=station(i,arm.d)
        -- Rivet can already be near his destination when a cart at
        -- the opposite end has most of the track to cross.
        local distance=math.abs(job[i].stop-arm.d.park)
        job[3].travel=math.max(job[3].travel or 0,distance/1300)
    end
    return job
end

function R.build(s)
    local pose,anchor,auxiliary=rig(s)
    local fx=effects(s,anchor)
    local motion=Motion.new()
    local k=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local job
    local arms,queue={},{}
    for i=1,12 do
        if i~=3 then
            local h=Motion.helper(i)
            local move,cart=auxiliary(s,h)
            move(h,h.x)
            arms[i]={d=h,move=move,fx=effects(s,cart,i,h.kind)}
        end
    end
    pose(motion)
    s.motion=motion
    -- The carriage stays mechanically locked on its service stop until
    -- commissioning. Only the damaged harness can emit during this time.
    function s.faultFrame(time,player)
        local drive=s.drives.Rail
        local at=drive.fault
        local p=player:K2_GetActorLocation()
        local close=(p.X-at.X)^2+(p.Y-at.Y)^2+(p.Z-at.Z)^2<3500^2
        fx.update(time,"offline",motion,close and drive.ready==false and at or nil)
    end
    function s.stopAnimation()
        if s.stopPower then s.stopPower() end
        job,queue=nil,{}
        fx.stop()
        for _,arm in pairs(arms) do arm.fx.stop() end
    end

    function s.animate(time,b,store)
        if not store then motion:start("wake",time) return end
        -- A second paid order waits for the entire bank to fold and clear.
        -- Only the performance is queued. Orders never run in a callback.
        if job then
            queue[#queue+1]={id=b:GetAddress(),store=store}
            return
        end
        job=plan(k,anchor,b,store,arms)
        motion:start("install",time,job and job[3])
        if job then
            for i,arm in pairs(arms) do
                arm.d:start(time,job[i],motion.run+motion.fold,motion.fold,job[i].stow)
            end
        end
    end

    function s.frame(time,b,player)
        if motion.phase=="offline" then motion:resume() end
        local heading,ship
        if valid(b) and b.AnchorsDropped then
            local yaw=math.rad(b:K2_GetActorRotation().Yaw)
            heading=math.cos(yaw)>=0 and 1 or -1
            if motion.phase=="inspect" or motion.phase=="wake" or motion.heading~=heading then
                ship=localPoint(b:K2_GetActorLocation())
                ship.dx,ship.dy=math.cos(yaw),math.sin(yaw)
            end
        end
        local target
        if job and motion.phase=="install" and heading and b:GetAddress()==job.id then
            sample(job,b)
            target=contact(job,job[3].x,job[3].stop)
        end
        local p=localPoint(player:K2_GetActorLocation())
        p.z=p.z+58
        local d=motion:step(time,heading,p,target~=nil,target,ship)
        local tip=pose(d)
        fx.update(time,d.phase,d,tip,d.arc,d.drive,d.stage,d.pass)
        if not job then return end
        for i,arm in pairs(arms) do
            local h=arm.d
            local hit
            if d.phase=="install" and h.phase=="install" and not h.stow then
                hit=contact(job,job[i].x,job[i].stop,h)
            end
            h:step(time,hit~=nil,hit)
            -- One rail clock keeps every cart in its own lane even on
            -- departure or when a single obstructed tool has folded early.
            h.x=mix(h.park,h.stop,d.progress)
            local endPoint=arm.move(h,h.x)
            arm.fx.update(time,h.phase,h,endPoint,h.arc,h.drive,h.stage,h.pass)
        end
        if d.phase=="idle" then
            for i,arm in pairs(arms) do
                arm.fx.stop()
                arm.d=Motion.helper(i)
                arm.move(arm.d,arm.d.park)
            end
            job=nil
            if not heading then queue={} end
            local nextOrder=table.remove(queue,1)
            if nextOrder and nextOrder.id==b:GetAddress() and valid(nextOrder.store) then
                s.animate(time,b,nextOrder.store)
            end
        end
    end
end
return R

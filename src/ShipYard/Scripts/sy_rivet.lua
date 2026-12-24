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
    for _,ladder in ipairs(job.ladders) do
        if valid(ladder.actor) then ladder.p=localPoint(ladder.actor:K2_GetActorLocation()) end
    end
end

-- Require bare plating on the actual order's vessel. Keep away from the
-- bow taper, protrusions and boarding routes on both sides of the ship.
local function contact(job,x,h,margin)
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
    if not k:LineTraceSingleByProfile(anchor,seam(-1890*dir),seam(900*dir),
        FName("BlockAll"),false,{},0,hit,true,{},{},0) then return end
    local part=hit.Component:get()
    if not part:IsValid() or part:GetOwner():GetAddress()~=job.id or hit.ImpactNormal.Y*dir>-.72 then return end
    local p=localPoint(hit.ImpactPoint)
    if p.z<45 or p.z>500 or p.y*dir< -1520 or p.y*dir>540 then return end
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
        sx,sy,sz=p.x,h.y+dir*46,h.height-37
        ex,ey,ez=p.x+h.side*128,h.y+dir*610,h.height-224
    else
        -- Sweep the moving crosshead's path as well as the torch.
        -- Follow the fixed swivel point selected at the start of the job.
        local y=job.workY or Motion.station(p.y)
        if p.y-y<600 or blocked(p.x,-2265,845,p.x,y,845,221) then return end
        sx,sy,sz=p.x+191,y+14,809
        ex,ey,ez=p.x+254,y+370,803
    end
    local wrist=p.y-dir*148
    if blocked(sx,sy,sz,ex,ey,ez,74) or blocked(ex,ey,ez,p.x,wrist,p.z,60)
        or blocked(p.x,wrist,p.z,p.x,p.y-dir*46,p.z,24) then return end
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
    local heading=math.cos(math.rad(b:K2_GetActorRotation().Yaw))>0 and 1 or -1
    local centre=clamp(b:K2_GetActorLocation().X-470000-heading*340,-1350,1300)
    local preferred=store:K2_GetActorLocation().X-470000
    local function station(i,hand,lo,hi)
        local x=centre+((i-1)%6-2.5)*656
        local first=i==3 and clamp(preferred,x-72,x+72) or x
        for _,offset in ipairs({first-x,62,-62,118,-118,172,-172,0}) do
            local px=x+offset
            if px>=lo and px<=hi then
                local hit=contact(job,px,hand,135)
                if hit then return hit end
            end
        end
        return {x=clamp(x,lo,hi),y=0,z=job.base.z-83,stow=true}
    end
    -- Reserve Rivet's larger carriage first, then fit its neighbours.
    job[3]=station(3,nil,centre-486,centre-170)
    if job[3].stow then return end
    job.workY=Motion.station(job[3].y)
    for _,i in ipairs({2,1,4,5,6,7,8,9,10,11,12}) do
        local lo,hi=-3160,3080
        if i==2 then hi=job[3].x-580
        elseif i==1 then hi=job[2].x-435
        elseif i==4 then lo=job[3].x+580
        elseif i~=7 then lo=job[i-1].x+435 end
        job[i]=station(i,arms[i].d,lo,hi)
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
        local heading
        if valid(b) and b.AnchorsDropped then
            heading=math.cos(math.rad(b:K2_GetActorRotation().Yaw))>=0 and 1 or -1
        end
        local target
        if job and motion.phase=="install" and heading and b:GetAddress()==job.id then
            sample(job,b)
            target=contact(job,job[3].x)
        end
        local p=localPoint(player:K2_GetActorLocation())
        p.z=p.z+58
        local d=motion:step(time,heading,p,target~=nil,target)
        local tip=pose(d)
        fx.update(time,d.phase,d,tip,d.arc,d.drive,d.stage,d.pass)
        if not job then return end
        for i,arm in pairs(arms) do
            local h=arm.d
            local hit
            if d.phase=="install" and h.phase=="install" and not h.stow then
                hit=contact(job,job[i].x,h)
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

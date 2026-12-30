-- Paid refits restore from native hull-specific flags. Runtime shells
-- and their clipped geometry never become permanent ship decorations.
local orders=require("sy_moon_order")
local power=require("sy_moon_power")
local health=require("sy_moon_med")
local fit=require("sy_fit")
local passage=require("sy_moon_passage")
local surface=require("sy_moon_surface")
local shaft=require("sy_moon_shaft")
local stop=require("sy_moon_stop")
local audio=require("sy_moon_audio")
local gate=require("sy_moon_gate")
local scope=require("sy_moon_scope")
local M={}
local pool,waiting,started,survey,problem

local function valid(v)
    return v and v:IsValid()
end

local function remove()
    if not pool then return end
    local old=pool
    pool=nil
    health.remove(old)
    audio.remove(old)
    passage.restore(old.pass)
    for _,v in pairs(old.originals or {}) do
        if valid(v) then v:SetVisibility(true,false) end
    end
    if valid(old.dry) then old.dry:K2_DestroyActor() end
    if valid(old.ladder) then old.ladder:K2_DestroyActor() end
    if valid(old.shell) then old.shell:K2_DestroyActor() end
end

local function ladder(p)
    -- The native boat ladder handles mounting, movement and dismount. Its
    -- overlap ends near sea level so a swimmer can pass freely underneath.
    local g=p.clock
    local cl=StaticFindObject("/Game/Blueprints/Props/BP_Ladder_Boat.BP_Ladder_Boat_C")
    local b,m=p.boat,p.math
    local x=m:TransformLocation(b:GetTransform(),{X=shaft.x,Y=shaft.y-shaft.ry+4,Z=-328})
    local r=m:ComposeRotators({Pitch=0,Roll=0,Yaw=90},b:K2_GetActorRotation())
    local t=m:MakeTransform(x,r,{X=1,Y=1,Z=1})
    p.ladder=g:BeginDeferredActorSpawnFromClass(b,cl,t,1,nil,0)
    local a=p.ladder
    assert(valid(a),"Missing boarding ladder")
    a.Height={X=0,Y=0,Z=-155}
    a.DisableCollisions=true
    a.Visible=false
    a.IsOnMovingObject=true
    g:FinishSpawningActor(a,t,0)
    a.RootComponent:SetMobility(2)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Ladder attachment failed")
end

local function clearance(b,preview)
    local sync <close> = fit.beginSync(preview==true)
    local ctx=fit.space(b)
    local ignore={b,ctx.pc:K2_GetPawn()}
    -- The pump deck is already solid outboard of Y -234.
    local rail=shaft.entry+shaft.half
    local why=fit.obstruction(ctx,{x=-1338,y=shaft.entry,z=-216},192,shaft.half-7,146,0,ignore)
        or fit.obstruction(ctx,{x=-1338,y=(rail-234)/2,z=-15},192,(234+rail)/2,54,0,ignore)
    if why then return "Clear aft stairs / "..why end
    local port,star=shaft.bays[1],shaft.bays[2]
    why=fit.obstruction(ctx,port,port.rx,port.ry,port.rz,0,ignore)
    if why then return "Port bay / "..why end
    -- Starboard has a covered chase over the forward end of the
    -- transmission. The existing pump line runs inside that corner.
    why=fit.obstruction(ctx,star,star.rx,star.ry,119,-20,ignore)
        or fit.obstruction(ctx,{x=-1365,y=star.y,z=-123},165,star.ry,20,0,ignore)
        or fit.obstruction(ctx,{x=-1166,y=484,z=-123},34,134,20,0,ignore)
    if why then return "Starboard bay / "..why end
end

local function assemble(b,med,sonar,plug)
    local ctx=fit.space(b)
    pool={boat=b,math=ctx.math,med=med,sonar=sonar,clock=StaticFindObject("/Script/Engine.Default__GameplayStatics")}
    local cl=StaticFindObject("/Script/Engine.StaticMeshActor")
    pool.shell=b:GetWorld():SpawnActor(cl,b:K2_GetActorLocation(),b:K2_GetActorRotation())
    local a=pool.shell
    assert(valid(a),"Shell creation failed")
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    -- Snap all axes. SpawnActor alone can leave a small pitch/roll error
    -- at the origin that turns into a large gap eighteen metres aft.
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),2,2,2,false),"Shell attachment failed")
    pool.originals,pool.keel=surface.prepare(b,a)
    shaft.build(pool)
    shaft.water(pool)
    ladder(pool)
    for _,v in pairs(pool.originals) do v:SetVisibility(false,false) end
    audio.build(pool)
    gate.update(pool,ctx.pc:K2_GetPawn(),0)
    if plug then power.sync(b,true,pool) end
    return true
end

-- Only the glass preview is cached. A purchase checks the actual
-- build and hose positions again in the payment transaction.
function M.ready(b,id,fresh)
    if id=="Room" then
        local now=StaticFindObject("/Script/Engine.Default__GameplayStatics"):GetTimeSeconds(b)
        if fresh or not survey or survey.boat~=b or now<survey.time or now-survey.time>.8 then
            survey={boat=b,time=now,blocked=clearance(b,not fresh)}
        end
        return not survey.blocked,survey.blocked
    end
    if not pool or pool.boat~=b or not valid(pool.shell) then return false,"Check moonpool access" end
    if pool.pass then return false,"Leave moonpool first" end
    if id=="Power" then return power.ready(pool) end
    return true
end

-- A shell can be replaced without moving the original vessel or
-- disconnecting its electrical lead. Undo reinstates the previous fit.
function M.install(b,id,mark)
    if id=="Power" then
        return function() return power.install(pool) end,function() return power.rollback(pool) end
    end
    local oldMed,oldSonar,plug=pool and pool.med,pool and pool.sonar,orders.mark(b,"Power")==1
    local place,rollback
    if id=="Med" then place,rollback=health.install(b) end
    return function(record)
        if place then assert(place(record)) end
        remove()
        return assemble(b,id=="Med" or oldMed or false,id=="Sonar" and mark or oldSonar or 0,plug)
    end,function()
        remove()
        if rollback then assert(rollback()) end
        if oldSonar then assemble(b,oldMed,oldSonar,plug) end
        return true
    end
end

function M.sync(b,time)
    if not b or not valid(waiting) or waiting~=b then
        remove()
        survey=nil
        power.sync(nil)
        waiting,started,problem=b,time,nil
    end
    if not b or orders.mark(b,"Room")~=1 then return end
    local plug=orders.mark(b,"Power")==1
    if plug then power.sync(b,true,pool) end
    if pool then
        if pool.med then health.sync(pool) end
        return
    end
    -- Keep a blocked restore visible long enough to read. Only try to
    -- rebuild after a background survey shows that the obstruction moved.
    if problem then
        if problem.recheck and time>=problem.recheck then
            if clearance(b,true) then problem.recheck=time+5
            else problem=nil end
        end
        if problem then return time<problem.expires and problem.message or nil end
    end
    local ok,ready,why=pcall(function()
        local blocked=clearance(b)
        if blocked then return false,blocked end
        return assemble(b,orders.mark(b,"Med")==1,orders.mark(b,"Sonar"),plug)
    end)
    if not ok or not ready then
        remove()
        local msg=tostring(ok and why or ready)
        -- Missing streamed meshes can become available on subsequent
        -- service passes. Roll back every partial assembly before retrying.
        if not ok and time-started<8 then return end
        print("[ShipYard] Moonpool unavailable / "..msg.."\n")
        problem={recheck=ok and time+5 or nil,expires=time+15,
            message="Moonpool unavailable\n"..msg.."\n"..(ok and "Clear work area" or "Check and reload")}
        return problem.message
    end
    print("[ShipYard] Aft moonpool ready\n")
end

function M.frame(pc)
    if not pool then return end
    if not valid(pool.boat) or not valid(pool.shell) or not valid(pool.ladder)
        or not valid(pool.dry) or pool.dry:GetAttachParentActor()~=pool.boat
        or pool.shell:GetAttachParentActor()~=pool.boat or pool.ladder:GetAttachParentActor()~=pool.boat then
        remove()
        return
    end
    local pawn=valid(pc) and pc:K2_GetPawn() or nil
    local time=pool.clock:GetTimeSeconds(pool.boat)
    gate.update(pool,pawn,time)
    power.update(pool)
    audio.update(pool,pool.gate.travel)
    passage.tick(pool,pawn)
    stop.tick(pool,pawn,pool.pass and pool.pass.wet and pawn:IsSwimming())
    health.frame(pool,pawn)
    scope.update(pool,time)
end
function M.control(pc,player,pressed,time)
    return gate.control(pool,pc,player,pressed,time) or power.control(pool,pc,player,pressed,time)
        or health.control(pool,pc,player,pressed,time)
end
return M

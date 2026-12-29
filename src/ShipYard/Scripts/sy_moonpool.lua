-- Branch-only prototype. A separate profile opts in via Saved/Moonpool.on.
-- No order, save variables, character relocation or physics changes to the boat.
local fit=require("sy_fit")
local passage=require("sy_moon_passage")
local surface=require("sy_moon_surface")
local shaft=require("sy_moon_shaft")
local stop=require("sy_moon_stop")
local audio=require("sy_moon_audio")
local gate=require("sy_moon_gate")
local scope=require("sy_moon_scope")
local M={}
local pool,enabled,waiting,started,attempted

local function valid(v)
    return v and v:IsValid()
end

local function remove()
    if not pool then return end
    local old=pool
    pool=nil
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

local function assemble(b)
    local sync <close> = fit.beginSync(false)
    local ctx=fit.space(b)
    local ignore={b,ctx.pc:K2_GetPawn()}
    -- The pump deck is already solid outboard of Y -234. Test the
    -- new landing between that edge and the relocated stair rail.
    local rail=shaft.entry+shaft.half
    local why=fit.obstruction(ctx,{x=-1338,y=shaft.entry,z=-216},192,shaft.half-7,146,0,ignore)
        or fit.obstruction(ctx,{x=-1338,y=(rail-234)/2,z=-15},192,(234+rail)/2,54,0,ignore)
    if why then return false,why end
    pool={boat=b,math=ctx.math,clock=StaticFindObject("/Script/Engine.Default__GameplayStatics")}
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
    return true
end

function M.sync(b,time)
    if enabled==nil then
        local dir=StaticFindObject("/Script/Engine.Default__BlueprintPathsLibrary"):ProjectSavedDir():ToString()
        local f=io.open(dir.."Moonpool.on","r")
        enabled=f~=nil
        if f then f:close() end
    end
    if not enabled then return end
    if not b or not valid(waiting) or waiting~=b then
        remove()
        waiting,started,attempted=b,time,false
    end
    if not b or attempted or time-started<8 then return end
    attempted=true
    local ok,ready,why=pcall(assemble,b)
    if not ok or not ready then
        remove()
        print("[ShipYard] Moonpool unavailable / "..tostring(ok and why or ready).."\n")
    else
        print("[ShipYard] Aft moonpool ready\n")
    end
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
    audio.update(pool,pool.gate.travel)
    passage.tick(pool,pawn)
    stop.tick(pool,pawn,pool.pass and pool.pass.wet and pawn:IsSwimming())
    scope.update(pool,time)
end
function M.control(pc,player,pressed,time)
    return gate.control(pool,pc,player,pressed,time)
end
return M

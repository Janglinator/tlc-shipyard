-- One removable step. Keep the art and its simple collision on the same
-- non-welded actor. The native storage fitting never becomes its child.
local F=require("sy_fit")
local kit=require("sy_kit")
local step={}

local function alive(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
function step.visible(a,on)
    if not alive(a) then return false end
    a:SetActorEnableCollision(on)
    a:SetActorHiddenInGame(not on)
    return a:GetActorEnableCollision()==on
end
function step.remove(a)
    if not alive(a) then return true end
    -- K2_DestroyActor is latent. Collision and visibility change immediately.
    if not step.visible(a,false) then return false end
    a:K2_DestroyActor()
    return true
end

local function assemble(a,b)
    a:SetActorEnableCollision(false)
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Step attachment failed")
    assert(a:GetAttachParentActor()==b,"Check step attachment")
    local class=StaticFindObject("/Script/Engine.StaticMeshComponent")
    local function part(id,x,y,z,l,w,h)
        local path=id and "/Game/"..kit[id].."."..kit[id]:match("[^/]+$") or "/Engine/BasicShapes/Cube.Cube"
        local mesh=StaticFindObject(path)
        if not mesh:IsValid() then mesh=LoadAsset(path) end
        assert(mesh:IsValid(),"Missing step part")
        local bb=mesh:GetBoundingBox()
        local lo,hi=bb.Min,bb.Max
        local sx,sy,sz=l/(hi.X-lo.X),w/(hi.Y-lo.Y),h/(hi.Z-lo.Z)
        local tf={Translation={X=x-(lo.X+hi.X)*sx/2,Y=y-(lo.Y+hi.Y)*sy/2,Z=z-(lo.Z+hi.Z)*sz/2},
            Rotation={X=0,Y=0,Z=0,W=1},Scale3D={X=sx,Y=sy,Z=sz}}
        local c=a:AddComponentByClass(class,false,tf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        assert(c:SetStaticMesh(mesh))
        return c
    end
    -- Art offsets are relative to the centre of the 90 x 80 x 22 cm box.
    part("deck",0,0,7,90,80,8)
    for _,side in ipairs({-1,1}) do
        part("beam",0,side*32,-4,90,16,14)
        part("yellow",0,side*39,0,88,2,5)
    end
    local box=part(nil,0,0,0,90,80,22)
    box:SetVisibility(false,false)
    box:SetCastShadow(false)
    box:SetSimulatePhysics(false)
    box:SetCollisionProfileName(FName("BlockAll"),true)
    box:SetCollisionEnabled(3)
    assert(step.visible(a,true),"Step collision unavailable")
end
function step.build(b,f)
    local lib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local pos=lib:TransformLocation(b:GetTransform(),{X=f.x,Y=f.y,Z=f.z+11})
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),pos,b:K2_GetActorRotation())
    assert(alive(a),"Step placement failed")
    local ok,why=pcall(assemble,a,b)
    if not ok then step.remove(a) error(why) end
    return a
end

function step.blocker(b,f,a)
    if a then
        if not alive(a) or a:GetAttachParentActor()~=b then return "Check step attachment" end
        local children={}
        a:GetAttachedActors(children,true,true)
        for _,ref in ipairs(children) do
            local child=ref:get()
            if alive(child) then
                local name=child:GetClass():GetFName():ToString()
                return "Attached "..(name:gsub("^BP_",""):gsub("^Module_",""):gsub("_C$",""):gsub("_"," ")):sub(1,23)
            end
        end
    end
    local ctx=F.space(b)
    -- Check the player's feet even if their current interaction mode
    -- ignores collision queries. Other pawns and loose gear use the trace.
    local pawn=ctx.pc:K2_GetPawn()
    if alive(pawn) and pawn~=b then
        local p=ctx.math:InverseTransformLocation(ctx.tf,pawn:K2_GetActorLocation())
        local dx,dy=math.max(0,math.abs(p.X-f.x)-45),math.max(0,math.abs(p.Y-f.y)-40)
        if dx*dx+dy*dy<=40*40 and p.Z>f.z-20 and p.Z<f.z+145 then return "Player on step" end
    end
    -- Equipment resting on the step can be parented directly to the ship.
    -- Include contact just above the tread and cables at floor level.
    local reason=F.obstruction(ctx,f,47,42,34,32,a and {b,a} or {b})
    if reason or a then return reason end
    local function point(dx,dy,dz)
        return ctx.math:TransformLocation(ctx.tf,{X=f.x+dx,Y=f.y+dy,Z=f.z+dz})
    end
    for _,dx in ipairs({-40,40}) do
        for _,dy in ipairs({-34,34}) do
            local hit={}
            if not ctx.k:LineTraceSingleByProfile(ctx.pc,point(dx,dy,5),point(dx,dy,-5),
                FName("BlockAll"),false,{},0,hit,false,{},{},0) or hit.Component:get():GetOwner()~=b then
                return "Deck covered"
            end
        end
    end
    return F.obstruction(ctx,f,45,40,108,110,{})
end
return step

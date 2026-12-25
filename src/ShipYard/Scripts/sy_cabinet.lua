-- A second host for the same Engineering view. The caller supplies a hull
-- only while the ship's native PECO command is unavailable. No saved actor,
-- inventory item, camera focus or independent settings belong to this host.
local F=require("sy_fit")
local kit=require("sy_kit")
local C={}
local panel,retry
local buttons={
    {"left","< PAGE",-48},{"right","PAGE >",-24},
    {"up","UP",0},{"down","DOWN",24},{"apply","APPLY",48}
}
local white={R=233,G=239,B=236,A=255}
local amber={R=255,G=194,B=79,A=255}
local aqua={R=103,G=235,B=246,A=255}
local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
local function remove()
    if panel and valid(panel.actor) then panel.actor:K2_DestroyActor() end
    panel,retry=nil,nil
end

-- Lower-deck local Z is below the cargo deck cable filter in F.scan.
-- Keep both endpoints even if they lie outside the footprint.
local function spans(p)
    local points={}
    local origin=p.b:K2_GetActorLocation()
    for _,c in ipairs(FindAllOf("VoyageCableComponent") or {}) do
        local owner=c:GetOwner()
        if valid(owner) then
            local loc=owner:K2_GetActorLocation()
            if math.abs(loc.X-origin.X)<5000 and math.abs(loc.Y-origin.Y)<5000 then
                local out,last={}
                c:GetCableParticleLocations(out)
                for _,v in ipairs(out) do
                    local here=p.math:InverseTransformLocation(p.tf,v:get())
                    if last then points[#points+1]={last,here} end
                    last=here
                end
            end
        end
    end
    return points
end

local function place(p,prior)
    local b,k=p.b,p.k
    p.tf=b:GetTransform()
    local rot=b:K2_GetActorRotation()
    local segments=spans(p)
    local pc=FindFirstOf("PlayerController")
    local function at(x,y,z)
        return p.math:TransformLocation(p.tf,{X=x,Y=y,Z=z})
    end
    local function floor(x,y,guess)
        local hit={}
        if k:LineTraceSingleByProfile(pc,at(x,y,guess+45),at(x,y,guess-45),FName("BlockAll"),
            false,{},0,hit,false,{},{},0) and hit.Component:get():GetOwner()==b then
            return p.math:InverseTransformLocation(p.tf,hit.ImpactPoint).Z
        end
    end
    local function check(x,y,guess)
        local z=floor(x,y,guess)
        if not z then return end
        local sign=y<0 and 1 or -1
        local function occupied(cy,w,d)
            local base={x=x,y=cy,z=z}
            for _,s in ipairs(segments) do
                if F.crosses(s[1],s[2],base,w+4,d+4,105,102) then return true end
            end
            -- During a recheck don't move the display away from its user.
            local ignore=prior and {pc:K2_GetPawn()} or {}
            return k:BoxTraceSingleByProfile(pc,at(x,cy,z+104),at(x,cy,z+104.1),
                {X=w,Y=d,Z=101},rot,FName("BlockAll"),false,ignore,0,{},false,{},{},0)
        end
        local front=y+sign*87
        if occupied(y,78,28) or occupied(front,44,58) then return end
        for _,dx in ipairs({-32,32}) do
            for _,dy in ipairs({-18,18,sign*90}) do
                local foot=floor(x+dx,y+dy,z)
                if not foot or math.abs(foot-z)>2 then return end
            end
        end
        return {x=x,y=y,z=z,sign=sign}
    end
    if prior then return check(prior.x,prior.y,prior.z) end
    for _,x in ipairs({-65,45,115,-385,-520,575}) do
        for _,y in ipairs({-260,260,-345,345}) do
            local slot=check(x,y,-330)
            if slot then return slot end
        end
    end
    -- On a crowded lower deck test both sides of the cargo deck instead.
    for i=1,22 do
        local f=F.station(i)
        local slot=check(f.x,f.y,f.z)
        if slot then return slot end
    end
end

local function build(p)
    local b,f=p.b,p.fit
    local pos=p.math:TransformLocation(p.tf,{X=f.x,Y=f.y,Z=f.z})
    local rot=p.math:ComposeRotators({Yaw=f.sign==1 and 0 or 180,Pitch=0,Roll=0},b:K2_GetActorRotation())
    local a=b:GetWorld():SpawnActor(StaticFindObject("/Script/Engine.StaticMeshActor"),pos,rot)
    p.actor=a
    assert(valid(a),"No cabinet actor")
    a:SetActorEnableCollision(false)
    a.StaticMeshComponent:SetMobility(2)
    a.StaticMeshComponent:SetCollisionEnabled(0)
    assert(a:K2_AttachToComponent(b.RootComponent,FName("None"),1,1,1,false),"Cabinet attachment failed")
    local function add(kind,x,y,z,scale,yaw)
        local xf={Translation={X=x,Y=y,Z=z},Scale3D=scale or {X=1,Y=1,Z=1},
            Rotation=p.math:Conv_RotatorToQuaternion({Pitch=0,Yaw=yaw or 0,Roll=0})}
        local c=a:AddComponentByClass(StaticFindObject("/Script/Engine."..kind),false,xf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        return c
    end
    local function part(id,z,l,w,h)
        local path="/Game/"..kit[id].."."..kit[id]:match("[^/]+$")
        local m=StaticFindObject(path)
        if not m:IsValid() then m=LoadAsset(path) end
        assert(m:IsValid(),"Missing cabinet part "..id)
        local bb=m:GetBoundingBox()
        local lo,hi=bb.Min,bb.Max
        local sx,sy,sz=l/(hi.X-lo.X),w/(hi.Y-lo.Y),h/(hi.Z-lo.Z)
        local c=add("StaticMeshComponent",-(lo.X+hi.X)*sx/2,-(lo.Y+hi.Y)*sy/2,
            z-(lo.Z+hi.Z)*sz/2,{X=sx,Y=sy,Z=sz})
        assert(c:SetStaticMesh(m))
    end
    part("deck",3,72,44,6)
    part("box",46,50,34,86)
    part("console",139,150,48,110)
    local function label(x,z,size,color)
        local t=add("TextRenderComponent",x,26,z,nil,90)
        t:SetHorizontalAlignment(1)
        t:SetWorldSize(size)
        t:SetTextRenderColor(color)
        t:K2_SetText(FText(""))
        return t
    end
    p.title=label(0,169,6,amber)
    p.status=label(0,162,4.4,aqua)
    p.rows,p.keys={},{}
    -- The storage overview can contain the heading and all nine lines.
    for i=1,10 do p.rows[i]=label(0,161-i*5.1,4.3,white) end
    for i,btn in ipairs(buttons) do p.keys[i]=label(btn[3],102,4.1,aqua) end
end

function C.sync(b)
    if not valid(b) then remove() return end
    if panel and (panel.b~=b or not valid(panel.actor) or panel.actor:GetAttachParentActor()~=b) then
        remove()
    end
    if panel then panel.dirty=true end
    if retry and retry>0 then retry=retry-1 return end
    if panel then
        if place(panel,panel.fit) then retry=9 return end
        remove()
    end
    local p={b=b,dirty=true,math=StaticFindObject("/Script/Engine.Default__KismetMathLibrary"),
        k=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")}
    p.fit=place(p)
    retry=9
    if not p.fit then return end
    panel=p
    local ok,why=pcall(build,p)
    if not ok then remove() retry=9 error(why) end
end

-- Intersect the view ray with the actual tilted cabinet, then check the
-- sight line in world coordinates. Walking away always leaves control free.
local function aim(p,pc,player)
    local camera=pc.PlayerCameraManager
    local detector=player.InteractiveDetectorPointerComponent
    if pc.bShowMouseCursor or pc:HasCameraWidgetFocus() or not camera:IsValid()
        or not detector or not detector:IsValid() or not detector.bAllowInteract then return end
    local tf=p.actor:GetTransform()
    local pos=p.math:InverseTransformLocation(tf,player:K2_GetActorLocation())
    if math.abs(pos.X)>110 or pos.Y<26 or pos.Y>260 or math.abs(pos.Z-95)>90 then return end
    local eye=camera:GetCameraLocation()
    local dir=p.math:GreaterGreater_VectorRotator({X=260,Y=0,Z=0},camera:GetCameraRotation())
    local from=p.math:InverseTransformLocation(tf,eye)
    local to=p.math:InverseTransformLocation(tf,{X=eye.X+dir.X,Y=eye.Y+dir.Y,Z=eye.Z+dir.Z})
    if from.Y<=26 or to.Y>26 then return end
    local d=(from.Y-26)/(from.Y-to.Y)
    local x,z=from.X+(to.X-from.X)*d,from.Z+(to.Z-from.Z)*d
    if math.abs(z-104)>5 then return end
    for i,btn in ipairs(buttons) do
        if math.abs(x-btn[3])<=11 then
            local target=p.math:TransformLocation(tf,{X=x,Y=26,Z=z})
            if not p.k:LineTraceSingleByProfile(player,eye,target,FName("BlockAll"),
                false,{},0,{},true,{},{},0) then return i end
        end
    end
end

function C.frame(pc,player,pressed,view)
    local p=panel
    if not p or not valid(p.b) or not valid(p.actor) then return false end
    local hot=aim(p,pc,player)
    if not p.drawn or hot~=p.hot then
        for i,t in ipairs(p.keys) do
            t:K2_SetText(FText((i==hot and "E  " or "").."["..buttons[i][2].."]"))
            t:SetTextRenderColor(i==hot and amber or aqua)
        end
        p.hot=hot
    end
    local action=pressed and hot and p.drawn and buttons[hot][1] or nil
    if p.dirty or action then
        local title,status,text=view(action)
        p.title:K2_SetText(FText(title))
        p.status:K2_SetText(FText(status.."      Aim and press E"))
        local lines=(text.."\n"):gmatch("([^\n]*)\n")
        for _,t in ipairs(p.rows) do t:K2_SetText(FText(lines() or "")) end
        p.dirty,p.drawn=false,true
    end
    return hot~=nil
end
return C

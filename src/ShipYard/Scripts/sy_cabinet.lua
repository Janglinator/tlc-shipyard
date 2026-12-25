-- One hull-mounted panel. With cabin PECO it presents machinery switches.
-- Without PECO it hosts the complete Engineering view. Neither owns settings.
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
local rowZ,rowPitch=163,5.1
local function valid(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed()
end
local function remove()
    if panel and valid(panel.actor) then panel.actor:K2_DestroyActor() end
    panel,retry=nil,nil
end

local function place(p,prior)
    local ctx=F.space(p.b)
    local b,k,pc=ctx.b,ctx.k,ctx.pc
    p.tf,p.math,p.k=ctx.tf,ctx.math,k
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
            -- During a recheck don't move the display away from its user.
            local ignore=prior and {pc:K2_GetPawn()} or {}
            return F.obstruction(ctx,base,w,d,101,104,ignore)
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
    -- Try the remaining workshop recesses before taking any cargo space.
    for _,x in ipairs({120,180,420,480,540}) do
        for _,y in ipairs({240,-240,210,-210}) do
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
    local function part(id,z,l,w,h,y)
        local path="/Game/"..kit[id].."."..kit[id]:match("[^/]+$")
        local m=StaticFindObject(path)
        if not m:IsValid() then m=LoadAsset(path) end
        assert(m:IsValid(),"Missing cabinet part "..id)
        local bb=m:GetBoundingBox()
        local lo,hi=bb.Min,bb.Max
        local sx,sy,sz=l/(hi.X-lo.X),w/(hi.Y-lo.Y),h/(hi.Z-lo.Z)
        local c=add("StaticMeshComponent",-(lo.X+hi.X)*sx/2,(y or 0)-(lo.Y+hi.Y)*sy/2,
            z-(lo.Z+hi.Z)*sz/2,{X=sx,Y=sy,Z=sz})
        assert(c:SetStaticMesh(m))
        return c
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
    p.rows,p.keys,p.covers={},{},{}
    for i=1,9 do
        local cover=part("steel",rowZ-i*rowPitch,86,2.5,4.2,23.9)
        cover:SetVisibility(false,false)
        p.covers[i]=cover
    end
    -- The storage overview can contain the heading and all nine lines.
    for i=1,10 do p.rows[i]=label(0,rowZ-i*rowPitch-2,4.3,white) end
    for i,btn in ipairs(buttons) do p.keys[i]=label(btn[3],102,4.1,aqua) end
end

function C.ready(b)
    return valid(b) and panel~=nil and panel.b==b and valid(panel.actor)
        and panel.actor:GetAttachParentActor()==b and place(panel,panel.fit)~=nil
end

function C.sync(b,mode)
    if not valid(b) then remove() return end
    if panel and (panel.b~=b or not valid(panel.actor) or panel.actor:GetAttachParentActor()~=b) then
        remove()
    end
    if panel then
        panel.dirty=true
        if panel.mode~=mode then
            panel.mode,panel.drawn,panel.hot,panel.lines=mode,nil,nil,nil
        end
    end
    if retry and retry>0 then retry=retry-1 return end
    if panel then
        if place(panel,panel.fit) then retry=9 return end
        remove()
    end
    local p={b=b,dirty=true,mode=mode}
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
    p.near=false
    local camera=pc.PlayerCameraManager
    local detector=player.InteractiveDetectorPointerComponent
    if pc.bShowMouseCursor or pc:HasCameraWidgetFocus() or not camera:IsValid()
        or not detector or not detector:IsValid() or not detector.bAllowInteract then return end
    local tf=p.actor:GetTransform()
    local pos=p.math:InverseTransformLocation(tf,player:K2_GetActorLocation())
    if math.abs(pos.X)>110 or pos.Y<26 or pos.Y>260 or math.abs(pos.Z-95)>90 then return end
    p.near=true
    local eye=camera:GetCameraLocation()
    local dir=p.math:GreaterGreater_VectorRotator({X=260,Y=0,Z=0},camera:GetCameraRotation())
    local from=p.math:InverseTransformLocation(tf,eye)
    local to=p.math:InverseTransformLocation(tf,{X=eye.X+dir.X,Y=eye.Y+dir.Y,Z=eye.Z+dir.Z})
    if from.Y<=26 or to.Y>26 then return end
    local d=(from.Y-26)/(from.Y-to.Y)
    local x,z=from.X+(to.X-from.X)*d,from.Z+(to.Z-from.Z)*d
    local hot
    if p.mode=="machines" then
        local i=math.floor((rowZ-z)/rowPitch+.5)
        if math.abs(x)<=44 and i>=1 and i<=10 and p.lines[i] and p.lines[i]~="" then hot=i end
    elseif math.abs(z-104)<=5 then
        for i,btn in ipairs(buttons) do
            if math.abs(x-btn[3])<=11 then hot=i break end
        end
    end
    if not hot then return end
    local target=p.math:TransformLocation(tf,{X=x,Y=26,Z=z})
    if not p.k:LineTraceSingleByProfile(player,eye,target,FName("BlockAll"),
        false,{},0,{},true,{},{},0) then return hot end
end

local function switches(p,pc,player,pressed)
    local machines=require("sy_machines")
    if p.dirty then p.lines=machines.rows(p.b) end
    local hot=aim(p,pc,player)
    if pressed and hot and p.drawn then
        machines.toggle(p.b,hot)
        p.lines=machines.rows(p.b)
        p.dirty=true
    end
    if not p.drawn then
        p.title:K2_SetText(FText("SHIP MACHINERY"))
        p.status:K2_SetText(FText("Aim and press E or pad X"))
        for _,t in ipairs(p.keys) do t:K2_SetText(FText("")) end
    end
    if p.dirty or hot~=p.hot then
        for i,t in ipairs(p.rows) do
            local line=p.lines[i] or ""
            if p.covers[i] then p.covers[i]:SetVisibility(line=="",false) end
            t:K2_SetText(FText(i==hot and "> "..line.." <" or line))
            t:SetTextRenderColor(i==hot and amber or i==10 and aqua or white)
        end
        p.dirty,p.drawn,p.hot=false,true,hot
    end
    return hot~=nil,p.near
end

function C.frame(pc,player,pressed,view)
    local p=panel
    if not p or not valid(p.b) or not valid(p.actor) then return false end
    if p.mode=="machines" then return switches(p,pc,player,pressed) end
    if not p.drawn then
        for _,cover in ipairs(p.covers) do cover:SetVisibility(false,false) end
        for _,t in ipairs(p.rows) do t:SetTextRenderColor(white) end
    end
    local hot=aim(p,pc,player)
    if not p.drawn or hot~=p.hot then
        for i,t in ipairs(p.keys) do
            t:K2_SetText(FText((i==hot and "> " or "").."["..buttons[i][2].."]"))
            t:SetTextRenderColor(i==hot and amber or aqua)
        end
        p.hot=hot
    end
    local action=pressed and hot and p.drawn and buttons[hot][1] or nil
    if p.dirty or action then
        local title,status,text=view(action)
        p.title:K2_SetText(FText(title))
        p.status:K2_SetText(FText(status.."    Aim and press E or pad X"))
        local lines=(text.."\n"):gmatch("([^\n]*)\n")
        for _,t in ipairs(p.rows) do t:K2_SetText(FText(lines() or "")) end
        p.dirty,p.drawn=false,true
    end
    return hot~=nil,p.near
end
return C

-- Three pieces of glass share a single reticle plane. Only the centre
-- glass can authorize work. The upper repeater faces the arriving boat.
local G=require("sy_geometry")
local audio=require("sy_audio")
local amber={R=255,G=190,B=76,A=255}
local aqua={R=89,G=232,B=248,A=255}
local white={R=222,G=238,B=242,A=255}
local green={R=121,G=249,B=177,A=255}
local red={R=255,G=76,B=64,A=255}
local dim={R=94,G=123,B=139,A=255}
local cold={R=.021,G=.45,B=.67,A=1}
local warm={R=.96,G=.38,B=.034,A=1}
local slate={R=.009,G=.06,B=.083,A=1}
-- FakeEmissive amplifies even a small tint. Keep the selected row dark
-- enough for the label to survive bloom under emergency lighting.
local selected={R=.0006,G=.004,B=.008,A=1}
local function shell(s,x,face)
    local m=s.mesh
    -- Cabinet 02 ends at 988. The east stairwell starts beyond 1940.
    -- Keep the player lane in front clear all the way to the water.
    -- One continuous sill bridges the recessed deck panels below the feet.
    m("yellow",x,face-143,93,846,266,32)
    for _,v in ipairs({{-316,206},{0,408},{316,206}}) do
        local dx,w=table.unpack(v)
        m("console",x+dx,face-88,236,w,159,264)
        m("girder",x+dx,face-139,113,w,260,32)
        m("beam",x+dx,face-206,264,w-8,138,105)
        s.solid(x+dx,face-143,224,w,266,292)
    end
    for _,d in ipairs({-1,1}) do
        m("beam",x+d*361,-2785,403,411,44,45,90)
        m("panel",x+d*321,-2956,551,202,86,289)
        m("winch",x+d*321,-2819,552,176,198,207)
        m("wiring",x+d*323,-2750,487,107,87,134)
        m("lamp",x+d*388,-2567,406,40,42,74,90)
        local l=s.light(x+d*308,-2535,401,476,1450)
        l:SetLightColor({R=.39,G=.77,B=1,A=1},false)
        l:SetSpecularScale(0)
    end
    m("girder",x,-2617,406,862,74,66)
    m("console",x,-2812,565,441,174,259)
    m("beam",x,-2935,565,400,130,183)
    s.solid(x,-2781,406,864,428,66)
    s.solid(x,-2850,563,840,277,262)
end

local function display(s,x,face)
    local path="/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst"
    local glow=StaticFindObject(path)
    if not glow:IsValid() then glow=LoadAsset(path) end
    local colors={}
    local function stroke(r,dx,z,w,h,color,tilt,y)
        local c=r.mark(dx,y or 0,z,w,1,h,G.rot(0,tilt),color)
        if glow and glow:IsValid() and color~=slate then
            if not colors[color] then
                local mat=c:CreateDynamicMaterialInstance(0,glow,FName("None"))
                mat:SetVectorParameterValue(FName("Color"),color)
                colors[color]=mat
            end
            c:SetMaterial(0,colors[color])
        end
    end
    local frame=s.rig()
    frame.move(x,face-3,0,G.rot())
    stroke(frame,0,406,370,44,slate,0,133)
    -- A 1:30 plan view of the 96 x 40 metre berth. Positive quay Y
    -- points towards the observer, so the far quay is at the top.
    local pads={}
    for _,d in ipairs({-1,1}) do
        stroke(frame,0,570+d*67,320,2,cold)
        stroke(frame,d*160,570,1,134,warm)
        for i=-3,3 do stroke(frame,i*40,570+d*62,1.2,8,cold) end
        stroke(frame,258*d,406,138,3,cold,0,136)
        stroke(frame,d*316,312,157,1,cold)
        local pad=s.rig()
        stroke(pad,0,0,142,26,slate)
        pad.move(x+d*96,face-4,149,G.rot())
        pads[d<0 and "left" or "right"]=pad.actor
    end
    stroke(frame,0,312,353,1,cold)
    stroke(frame,0,185,353,1,cold)
    local hull=s.rig()
    local function edge(a,b,c,d)
        stroke(hull,(a+c)/2,(b+d)/2,math.sqrt((c-a)^2+(d-b)^2)+1,2.3,cold,
            math.deg(math.atan(d-b,c-a)))
    end
    for _,side in ipairs({-1,1}) do
        edge(-72,25*side,35,25*side)
        edge(35,25*side,59,19*side)
        edge(59,19*side,68,0)
        edge(28,8*side,40,0)
        stroke(hull,-18,15*side,39,1.5,cold)
    end
    stroke(hull,-72,0,2.3,52,cold)
    stroke(hull,-18,0,25,20,cold)
    hull.actor:SetActorHiddenInGame(true)
    local rails={}
    for i,d in ipairs({-1,1}) do
        local r=s.rig()
        stroke(r,80,0,158,16,selected,0,-4)
        stroke(r,0,0,3,16,warm)
        r.actor:SetActorHiddenInGame(true)
        rails[i]={rig=r,x=x+d*316-79}
    end
    local function selectRow(i,z)
        local rail=rails[i]
        if rail.target==z then return end
        rail.target=z
        rail.rig.actor:SetActorHiddenInGame(not z)
        if z and not rail.at then rail.at=z rail.rig.move(rail.x,face,z,G.rot()) end
    end
    local shown,px,pz,pa=false
    function s.refitFrame(player,_,dt)
        local eye=player:K2_GetActorLocation()
        if math.abs(eye.X-470000-x)<1200 and math.abs(eye.Y-86000-face)<1200 then
            for _,r in ipairs(rails) do
                if r.target and r.at~=r.target then
                    r.at=r.target+(r.at-r.target)*math.exp(-24*dt)
                    if math.abs(r.at-r.target)<.1 then r.at=r.target end
                    r.rig.move(r.x,face,r.at,G.rot())
                end
            end
        end
    end
    local function track(ship)
        local p=ship and ship:K2_GetActorLocation()
        local visible=p and math.abs(p.X-470000)<7000 and math.abs(p.Y-86000)<3200 or false
        if shown~=visible then shown=visible hull.actor:SetActorHiddenInGame(not shown) end
        if not shown then return end
        -- Keep approaching ships on the glass. A boat outside the gates
        -- overlaps an amber threshold until it enters the work area.
        local a=ship:K2_GetActorRotation().Yaw
        local angle=math.rad(a)
        local mx=197-74*math.abs(math.cos(angle))-26*math.abs(math.sin(angle))
        local mz=82-74*math.abs(math.sin(angle))-26*math.abs(math.cos(angle))
        local dx=math.max(-mx,math.min(mx,(p.X-470000)/30))
        local dz=math.max(-mz,math.min(mz,(86000-p.Y)/30))
        if not px or math.abs(px-dx)+math.abs(pz-dz)+math.abs(pa-a)>.15 then
            hull.move(x+dx,face,570+dz,G.rot(0,-a))
            px,pz,pa=dx,dz,a
        end
    end
    return selectRow,track,pads
end

return function(s,p,title)
    local x,face=p.x,p.face
    shell(s,x,face)
    local selectRow,track,pads=display(s,x,face)
    local mix=audio(s.actors[1])
    function p.feedback(key)
        mix.play("select",G.at(x,face,245),
            "Audio/SFX/World/Systems/Sys_Device_Gen/SW_Sys_Gen_Button_Metal_On_01",
            .23,key==6 and 1 or key==8 and .8 or 1.35,1500)
    end
    p.buttons,p.left,p.right,p.reach={},422,422,515
    local function label(dx,z,size,text,color,y)
        local t=s.label(x+dx,y or face,z-size*.44,90,size,text)
        t:SetTextRenderColor(color)
        return t
    end
    local function field(dx,z,size,left)
        local t=label(dx,z,size,"",white)
        if left then t:SetHorizontalAlignment(0) end
        local prev,ink
        return function(text,color)
            if text~=prev then t:K2_SetText(FText(text)) prev=text end
            if ink~=color then t:SetTextRenderColor(color) ink=color end
        end
    end
    local function button(id,dx,z,half,height,size,list,group)
        local b={x=dx,z=z,half=half,height=height}
        p.buttons[id]=b
        local draw=field(list and dx-65 or dx,z,size,list)
        local tier=group and field(dx+62,z,13)
        local cursor=list and field(dx-72,z,12)
        local visible
        function b.paint(action,hot)
            local item=b.entry
            if pads[id] and visible~=(action~=nil) then
                visible=action~=nil
                pads[id]:SetActorHiddenInGame(not visible)
            end
            if tier then
                local tone=item and item[5]~=nil and (item[5] and green or red) or dim
                tier(item and item[4] or "",tone)
            end
            if cursor then cursor(hot and action and ">" or "",amber) end
            if item then
                local color=hot and action and amber or item[2] and aqua
                    or item[3] and not b.paused and white or dim
                draw(item[1],color)
            else
                local text=action and action[2] or ""
                draw(hot and action and "> "..text.." <" or text,hot and amber or aqua)
            end
        end
    end
    label(0,406,29,title,white,-2576)
    local status=field(0,653,17)
    local mode=field(0,332,16)
    local family=field(316,332,16)
    local systems=field(-316,332,16)
    for i=1,8 do button("group"..i,-316,307-i*20.5,86,10,15,true,true) end
    for i=1,9 do button("item"..i,316,306-i*18.5,86,9,14,true) end
    button("prev",-149,295,31,16,13)
    button("next",149,295,31,16,13)
    button("left",-96,149,73,14,16)
    button("right",96,149,73,14,16)
    for i,z in ipairs({295,272,253,233,215,197,176}) do
        p.rows[i]=label(0,z,i==1 and 17 or 14,"",i==2 and aqua or i==7 and green or white)
    end
    function p.update(rows)
        local n=rows.nav
        status(n.status=="READY" and "BERTH READY" or n.status,n.offline and red or n.ready and green or amber)
        track(n.ship)
        mode(n.offline and "LINK OFFLINE" or n.review and "CONFIRM ORDER" or "REFIT PREVIEW",n.offline and red or amber)
        systems(n.offline and "STATUS" or "SYSTEMS   /   L"..n.level,amber)
        local link=rows[4]=="Offline" and red or n.offline and amber or white
        if p.link~=link then p.link=link p.rows[4]:SetTextRenderColor(link) end
        family(n.title and n.title:upper() or "STANDBY",amber)
        local function updateList(key,entries,count,side)
            local z
            for i=1,count do
                local b=p.buttons[key..i]
                b.entry,b.paused=entries[i],n.review
                if b.entry and b.entry[2] then z=b.z end
            end
            selectRow(side,z)
        end
        updateList("group",n.groups,8,1)
        updateList("item",n.items,9,2)
        local ink=rows[7]=="READY" or rows[7]=="Ready to install" or rows.actions.left and rows.actions.left[2]=="INSTALL"
        ink=ink and green or amber
        if p.ink~=ink then p.ink=ink p.rows[7]:SetTextRenderColor(ink) end
    end
end

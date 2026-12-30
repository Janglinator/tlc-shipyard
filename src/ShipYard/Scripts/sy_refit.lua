-- Three pieces of glass share a single reticle plane. Only the centre
-- glass can authorize work. The upper repeater faces the arriving boat.
local G=require("sy_geometry")
local L=require("sy_letter")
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
        m("console",x+dx,L.center(face,159),236,w,159,264)
        m("girder",x+dx,face-139,113,w,260,32)
        m("beam",x+dx,face-206,264,w-8,138,105)
        s.solid(x+dx,face-143,224,w,266,292)
    end
    for _,d in ipairs({-1,1}) do
        m("beam",x+d*361,-2785,403,411,44,45,90)
        m("panel",x+d*321,-2956,551,202,86,289)
        m("beam",x+d*321,-2819,552,176,290,207)
        m("lamp",x+d*388,-2567,406,40,42,74,90)
        local l=s.light(x+d*308,-2535,401,476,1450)
        l:SetLightColor({R=.39,G=.77,B=1,A=1},false)
        l:SetSpecularScale(0)
    end
    m("girder",x,-2617,406,862,74,66)
    -- Set the instrument at the canopy lip so it is visible from the quay.
    m("console",x,L.center(face+111,174),580,846,174,284)
    m("beam",x,-2840,574,440,224,206)
    s.solid(x,-2781,406,864,428,66)
    s.solid(x,-2781,580,846,388,284)
end

-- This instrument reads the interlock's projection even while the lower
-- glass is quoting an order. Scale the plan and the ship together on approach.
local function guidance(s,x,face,stroke)
    local bounds=require("sy_yard").envelope
    local y,z=face+111,580
    local deck=s.rig()
    deck.move(x,y-.08,z,G.rot())
    -- Inset the plot into the monitor. Keep the bezel and the original
    -- glass visible around the side readouts.
    stroke(deck,0,0,394,229,selected,0,-6,12)
    for _,d in ipairs({-1,1}) do
        stroke(deck,203*d,0,1,204,cold)
        stroke(deck,281*d,52,127,1,cold)
    end
    local function readout(dx,dz,size,caption)
        local t=s.label(x+dx,y,z+dz-size*.44,90,size,caption or "")
        t:SetTextRenderColor(aqua)
        local prev,ink
        return function(value,tone)
            if prev~=value then prev=value L.write(t,value,dx==0 and 360 or 116) end
            if ink~=tone then ink=tone t:SetTextRenderColor(tone) end
        end
    end
    readout(0,96,19,"RIVET   /   GUIDANCE")
    readout(-281,78,16,"SHIP TRACK")
    readout(281,78,16,"CLEARANCE")
    local status=readout(0,-97,19)
    local angle=readout(-281,24,21)
    local along=readout(-281,-19,16)
    local across=readout(-281,-58,16)
    readout(281,28,13,"GATES")
    readout(281,-39,13,"QUAYS")
    local gates=readout(281,1,20)
    local quays=readout(281,-68,20)
    local scale=29
    local halfX,halfZ=bounds.length/scale,bounds.width/scale
    local bay=s.rig()
    bay.move(x,y,z,G.rot())
    for _,side in ipairs({-1,1}) do
        stroke(bay,0,halfZ*side,2*halfX,1.5,cold)
        stroke(bay,halfX*side,0,1.5,2*halfZ,warm)
        for i=-3,3 do stroke(bay,i*halfX/4,(halfZ-5)*side,1.1,8,cold) end
    end
    local hull=s.rig()
    local function edge(a,b,c,d)
        stroke(hull,(a+c)/2,(b+d)/2,math.sqrt((c-a)^2+(d-b)^2)+1,2,cold,
            math.deg(math.atan(d-b,c-a)))
    end
    for _,side in ipairs({-1,1}) do
        local last
        for _,point in ipairs(bounds.points) do
            if last then edge(last[1]/scale,side*last[2]/scale,point[1]/scale,side*point[2]/scale) end
            last=point
        end
        edge(24,9*side,39,0)
        stroke(hull,-18,15*side,39,1.5,cold)
    end
    local stern=bounds.points[1]
    stroke(hull,stern[1]/scale,0,2,stern[2]*2/scale,cold)
    stroke(hull,-18,0,25,20,cold)
    local fault={R=.86,G=.013,B=.003,A=1}
    local gate,quay=s.rig(),s.rig()
    stroke(gate,0,0,3,halfZ*2,fault)
    stroke(quay,0,0,halfX*2,3,fault)
    local sweep=s.rig()
    stroke(sweep,0,0,1,halfZ*2,{R=.012,G=.14,B=.2,A=1})
    local shown,zoom,scanning,locked
    local function tick(time)
        if scanning then
            -- Sweep continuously during the approach, then make a slower
            -- verification pass every few seconds while the hull is locked.
            local t=(time%(locked and 9 or 4))/4
            if t>=1 then
                if not sweep.parked then sweep.actor:SetActorHiddenInGame(true) sweep.parked=true end
                return
            end
            if sweep.parked then sweep.actor:SetActorHiddenInGame(false) sweep.parked=false end
            sweep.move(x-halfX*zoom*math.cos(2*math.pi*t),y+.1,z,G.rot())
        end
    end
    local function warning(rig,dx,dz,active)
        if rig.active~=active then
            rig.active=active
            rig.actor:SetActorHiddenInGame(not active)
        end
        if active then rig.move(x+dx*zoom,y+.1,z+dz*zoom,G.rot()) end
    end
    local function gap(n)
        -- Preserve the sign even for a millimetre beyond the interlock.
        if n<0 then return ("-%.1f m"):format(math.ceil(-n/10)/10),red end
        return ("+%.1f m"):format(math.floor(n/10)/10),green
    end
    local function offset(axis,n)
        return ("%s   %+.1f m"):format(axis,math.abs(n)<5 and 0 or n/100)
    end
    local function update(n)
        local r=n.reading
        local visible=r~=nil and math.abs(r.x)<=12000 and math.abs(r.y)<=7000
        if visible~=shown then shown=visible hull.actor:SetActorHiddenInGame(not visible) end
        locked=n.ready~=nil and n.ready~=false
        local scan=visible and not n.offline
        if scanning~=scan then
            scanning=scan
            sweep.parked=true
            sweep.actor:SetActorHiddenInGame(true)
        end
        local k=1
        if visible then
            -- Gate and quay gaps already include the full rotated outline.
            local w=bounds.length-math.min(0,r.gate)
            local h=bounds.width-math.min(0,r.quay)
            k=math.min(1,189*scale/w,80*scale/h)
            hull.move(x+r.x*k/scale,y+.2,z-r.y*k/scale,G.rot(0,-r.yaw))
            angle(("%03d DEG"):format(math.floor(r.yaw+.5)%360),white)
            along(offset("X",r.x),white)
            across(offset("Y",r.y),white)
            gates(gap(r.gate))
            quays(gap(r.quay))
        else
            angle("--",dim) along("X   --",dim) across("Y   --",dim)
            gates("--",dim) quays("--",dim)
        end
        if k~=zoom then
            zoom=k
            for _,rig in ipairs({bay,hull,sweep,gate,quay}) do rig.actor:SetActorScale3D({X=k,Y=1,Z=k}) end
        end
        warning(gate,r and r.gateSide*halfX or 0,0,visible and r.gate<0)
        warning(quay,0,r and -r.quaySide*halfZ or 0,visible and r.quay<0)
        if not visible then status(r and "OUT OF RANGE" or "NO SHIP",amber)
        elseif r.outside then status(r.outside,red)
        elseif n.offline then status("MAINS OFFLINE",red)
        elseif n.ready then status("CALIBRATED   /   READY",green)
        else status(n.berth,amber) end
    end
    return update,tick
end

local function display(s,x,face)
    local path="/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst"
    local glow=StaticFindObject(path)
    if not glow:IsValid() then glow=LoadAsset(path) end
    local colors={}
    local function stroke(r,dx,z,w,h,color,tilt,y,depth)
        local c=r.mark(dx,y or 0,z,w,depth or .08,h,G.rot(0,tilt),color)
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
    frame.move(x,face-.08,0,G.rot())
    stroke(frame,0,406,370,44,slate,0,130,2)
    local track,tick=guidance(s,x,face,stroke)
    local pads={}
    for _,d in ipairs({-1,1}) do
        stroke(frame,258*d,406,138,3,cold,0,131)
        stroke(frame,d*316,312,157,1,cold)
        local pad=s.rig()
        stroke(pad,0,0,126,26,slate)
        pad.move(x+d*96,face-.08,149,G.rot())
        pads[d<0 and "left" or "right"]=pad.actor
    end
    stroke(frame,0,312,300,1,cold)
    stroke(frame,0,185,300,1,cold)
    local rails={}
    for i,d in ipairs({-1,1}) do
        local r=s.rig()
        stroke(r,80,0,158,16,selected,0,-.08)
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
    function s.refitFrame(player,time,dt)
        tick(time)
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
    local function field(dx,z,size,left,width)
        local t=label(dx,z,size,"",white)
        if left then t:SetHorizontalAlignment(0) end
        local prev,ink
        return function(text,color)
            if text~=prev then L.write(t,text,width or 150) prev=text end
            if ink~=color then t:SetTextRenderColor(color) ink=color end
        end
    end
    local function button(id,dx,z,half,height,size,list,group)
        local b={x=dx,z=z,half=half,height=height}
        p.buttons[id]=b
        local draw=field(list and dx-65 or dx,z,size,list,
            group and 110 or list and 136 or math.min(118,half*1.8))
        local tier=group and field(dx+62,z,13,false,24)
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
    label(0,406,29,title,white,face+131.07)
    local mode=field(0,332,16)
    local family=field(316,332,16)
    local systems=field(-316,332,16)
    for i=1,9 do button("group"..i,-316,306-i*18.5,86,9,14,true,true) end
    for i=1,9 do button("item"..i,316,306-i*18.5,86,9,14,true) end
    button("prev",-135,295,25,16,13)
    button("next",135,295,25,16,13)
    button("left",-96,149,64,14,16)
    button("right",96,149,64,14,16)
    for i,z in ipairs({295,272,253,233,215,197,176}) do
        p.widths[i]=i==1 and 210 or 304
        p.rows[i]=label(0,z,i==1 and 17 or 14,"",i==2 and aqua or i==7 and green or white)
    end
    function p.update(rows)
        local n=rows.nav
        track(n)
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
        updateList("group",n.groups,9,1)
        updateList("item",n.items,9,2)
        local ink=rows[7]=="READY" or rows[7]=="Ready to install" or rows.actions.left and rows.actions.left[2]=="INSTALL"
        ink=ink and green or amber
        if p.ink~=ink then p.ink=ink p.rows[7]:SetTextRenderColor(ink) end
    end
end

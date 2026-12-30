local S = require("sy_state")
local L = require("sy_letter")
-- Y coordinate of the lettering. The cabinets face the channel on both
-- sides of the power room entrance, and face the aisle inside the room.
local C = {quay=-2710, room=-4420}

local amber={R=255,G=194,B=79,A=255}
local aqua={R=103,G=235,B=246,A=255}
local white={R=233,G=239,B=236,A=255}
local muted={R=152,G=197,B=214,A=255}
local green={R=141,G=237,B=165,A=255}
local diagnostics={ok=green,fault={R=255,G=74,B=64,A=255},idle=amber,live=aqua}

-- TextRender anchors text on the baseline. Store the reticle target at
-- the visual centre of each control. Coordinates are local to the monitor.
local controls={
    {"prev",-110,275,23}, {"next",110,275,23},
    {"left",-70,152,62}, {"right",70,152,62}
}
local function buttonState(btn,action,selected)
    btn.action=action
    if btn.paint then return btn.paint(action,selected) end
    local label=action and action[2] or ""
    if btn.label==label and btn.selected==selected then return end
    btn.label,btn.selected=label,selected
    local text=action and (selected and ">  "..label.."  <" or "[ "..label.." ]") or ""
    L.write(btn.text,text,btn.half*1.9)
    btn.text:SetTextRenderColor(selected and amber or aqua)
end

function C.new(site, x, face, title, draw, press, menu, engineering)
    site.panels = site.panels or {}
    local p = {x=x, face=face, left=152, draw=draw, press=press, rows={}, previous={}, widths={}}
    table.insert(site.panels,p)
    if engineering=="operations" then
        require("sy_operations")(site,p,title)
        return p
    end
    if engineering then
        require("sy_refit")(site,p,title)
        return p
    end
    site.mesh("console",x,L.center(face,159),230,353,159,229)
    site.mesh("beam",x,face-205,224,351,150,100)
    site.mesh("gearbox",x,face-192,159,280,176,118)
    site.mesh("box",x+163,face-35,177,29,40,87)
    site.mesh("wiring",x-134,face-172,200,68,44,166)
    site.solid(x,face-145,223,354,270,246)
    site.light(x,face+166,290,393,490):SetSpecularScale(0)
    local heading=site.label(x,face,293,90,menu and 16 or 18,title)
    heading:SetTextRenderColor(amber)
    if not menu and not press then
        -- Passive monitors have four pairs, with the status on a separate
        -- text component so only the value changes color.
        local colors={}
        for i=1,4 do
            local z=290-i*32
            local name=site.label(x-130,face,z,90,15,"")
            local value=site.label(x+130,face,z,90,15,"")
            name:SetHorizontalAlignment(0)
            value:SetHorizontalAlignment(2)
            name:SetTextRenderColor(white)
            p.rows[i],p.rows[i+4]=name,value
            p.widths[i],p.widths[i+4]=149,103
        end
        function p.update(rows)
            for i=1,4 do
                local name,value,state=table.unpack(rows[i])
                rows[i],rows[i+4]=name,value
                if colors[i]~=state then
                    p.rows[i+4]:SetTextRenderColor(diagnostics[state])
                    colors[i]=state
                end
            end
        end
        return p
    end
    if menu then
        p.widths[1]=164
        p.buttons={}
        for _,slot in ipairs(controls) do
            local name,dx,z,half=table.unpack(slot)
            local t=site.label(x+dx,face,z-6,90,half>32 and 14 or 12,"")
            p.buttons[name]={x=dx,z=z,half=half,text=t}
        end
    end
    for i=1,menu and 7 or 8 do
        local z=menu and 286-i*17 or 288-i*17
        local row=site.label(x,face,z,90,menu and i==1 and 15 or 13,"")
        local color=i==8 and aqua or white
        if menu and i==2 then color=muted end
        if menu and i==7 then color=green end
        row:SetTextRenderColor(color)
        p.rows[i]=row
    end
    return p
end

function C.refresh(site, time)
    for _, p in ipairs(site.panels) do
        local rows = p.draw()
        if p.update then p.update(rows) end
        if p.buttons then
            for name,btn in pairs(p.buttons) do
                buttonState(btn,rows.actions[name],site.hotButton==btn)
            end
            if p.untilTime and time<p.untilTime then rows[7]=p.message end
        elseif p.untilTime and time<p.untilTime then rows[8]=p.message end
        for i,t in ipairs(p.rows) do
            local text = rows[i] or ""
            if p.previous[i] ~= text then
                L.write(t,text,p.widths[i] or 260)
                p.previous[i] = text
            end
        end
    end
end

function C.near(player,p)
    local a = player:K2_GetActorLocation()
    local x,y = a.X-470000-p.x, a.Y-86000-p.face
    return x>=-p.left and x<=(p.right or 152) and y>=0 and y<=(p.reach or (p.buttons and 320 or 245)) and math.abs(a.Z-202)<85
end

-- Intersect the view ray with the cabinet glass. Do not capture input
-- focus, attach to a native PECO, or claim the adjacent repair controls.
local function hit(player,p)
    local camera=FindFirstOf("PlayerController").PlayerCameraManager
    if not camera:IsValid() then return end
    local eye,rotation=camera:GetCameraLocation(),camera:GetCameraRotation()
    local y=86000+p.face
    local yaw=math.rad(rotation.Yaw)
    if eye.Y<=y or eye.Y-y>(p.reach or 340) or math.sin(yaw)>=-.05 then return end
    local distance=(y-eye.Y)/math.sin(yaw)
    local targetX=eye.X+distance*math.cos(yaw)
    local x=targetX-470000-p.x
    local z=eye.Z+distance*math.tan(math.rad(rotation.Pitch))
    for _,btn in pairs(p.buttons) do
        if btn.action and math.abs(x-btn.x)<=btn.half and math.abs(z-btn.z)<=(btn.height or 12) then
            local k=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
            if not k:LineTraceSingleByProfile(player,eye,{X=targetX,Y=y,Z=z},FName("BlockAll"),
                false,{},0,{},true,{},{},0) then return btn end
        end
    end
end

local function active(site,player)
    if not site or not site.panels then return end
    local target,panel
    for _,p in ipairs(site.panels) do
        if p.buttons and C.near(player,p) then target,panel=hit(player,p),p break end
    end
    local last=site.hotButton
    if last~=target then
        if last then buttonState(last,last.action,false) end
        if target then buttonState(target,target.action,true) end
        site.hotButton=target
    end
    return target,panel
end

function C.focus(site,player)
    local btn=active(site,player)
    if btn then return "E   "..btn.action[3] end
end

local function dispatch(site,p,key,time)
    assert(S.check())
    p.untilTime=nil
    local message=p.press(key,time)
    if p.feedback then p.feedback(key) end
    if message then p.message,p.untilTime=message,time+3 end
    C.refresh(site,time)
    return message
end

function C.use(site,player,time)
    local btn,p=active(site,player)
    if not btn then return false end
    -- Refresh prerequisites before using a screen that could have
    -- changed since the previous tick. Never reinterpret a stale click.
    local action=btn.action
    C.refresh(site,time)
    if btn.action and btn.action[1]==action[1] and btn.action[3]==action[3] then
        return true,dispatch(site,p,action[1],time)
    end
    return false
end

return C

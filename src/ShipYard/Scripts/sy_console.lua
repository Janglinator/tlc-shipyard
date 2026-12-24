local S = require("sy_state")
-- Y coordinate of the lettering. The cabinets face the channel on both
-- sides of the power room entrance, and face the aisle inside the room.
local C = {quay=-2710, room=-4420}

function C.new(site, x, face, title, draw, press)
    site.panels = site.panels or {}
    local p = {x=x, face=face, left=152, draw=draw, press=press, rows={}, previous={}}
    table.insert(site.panels,p)
    site.mesh("console",x,face-88,230,353,159,229)
    site.mesh("beam",x,face-205,224,351,150,100)
    site.mesh("gearbox",x,face-192,159,280,176,118)
    site.mesh("box",x+163,face-35,177,29,40,87)
    site.mesh("wiring",x-134,face-172,200,68,44,166)
    site.solid(x,face-145,223,354,270,246)
    site.light(x,face+166,290,393,490):SetSpecularScale(0)
    local heading=site.label(x,face,293,90,18,title)
    heading:SetTextRenderColor({R=247,G=197,B=93,A=255})
    for i=1,8 do
        local row=site.label(x,face,288-i*17,90,13,"")
        row:SetTextRenderColor(i==8 and {R=110,G=240,B=235,A=255} or {R=233,G=239,B=236,A=255})
        p.rows[i] = row
    end
    return p
end

function C.refresh(site, time)
    for _, p in ipairs(site.panels) do
        local rows = p.draw()
        if p.untilTime and time < p.untilTime then rows[8] = p.message end
        for i,t in ipairs(p.rows) do
            local text = rows[i] or ""
            if p.previous[i] ~= text then
                t:K2_SetText(FText(text))
                p.previous[i] = text
            end
        end
    end
end

function C.near(player,p)
    local a = player:K2_GetActorLocation()
    local x,y = a.X-470000-p.x, a.Y-86000-p.face
    return x>=-p.left and x<=152 and y>=0 and y<=245 and math.abs(a.Z-202)<85
end

function C.input(site,player,key,time)
    if not site or not site.panels then return end
    assert(S.check())
    for _, p in ipairs(site.panels) do
        if C.near(player,p) then
            local message = p.press(key, time)
            if message then p.message, p.untilTime = message, time+3 end
            C.refresh(site,time)
            return message
        end
    end
end
return C

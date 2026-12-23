local S = require("sy_state")
local C = {}

function C.new(site, x, title, draw, press)
    site.panels = site.panels or {}
    local p = {x=x, draw=draw, press=press, rows={}, previous={}}
    table.insert(site.panels,p)
    site.mesh("console",x,-1874,230,353,159,229)
    site.mesh("beam",x,-1960,224,351,125,100)
    site.mesh("gearbox",x,-1983,159,260,173,118)
    site.mesh("box",x+163,-1810,177,29,27,87)
    site.mesh("wiring",x-147,-1958,200,81,44,166)
    site.solid(x,-1901,219,350,210,238)
    site.light(x,-1620,290,393,490):SetSpecularScale(0)
    local heading=site.label(x,-1786,293,90,18,title)
    heading:SetTextRenderColor({R=247,G=197,B=93,A=255})
    for i=1,8 do
        local row=site.label(x,-1786,288-i*17,90,13,"")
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
    local y = a.Y-86000+1795
    return math.abs(a.X-470000-p.x)<=152 and y>=0 and y<=245 and math.abs(a.Z-202)<85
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

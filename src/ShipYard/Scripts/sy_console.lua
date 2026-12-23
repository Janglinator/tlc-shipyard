local S = require("sy_state")
local C = {}

function C.new(site, x, title, draw, press)
    site.panels = site.panels or {}
    local p = {x=x, draw=draw, press=press, rows={}, previous={}}
    table.insert(site.panels,p)
    local part = site.part
    site.light(x,-1630,298,390,660)
    part(x,-1825,125,124,62,50,"steel",true)
    part(x,-1825,232,288,48,186,"dark",true)
    part(x,-1825,332,295,57,12,"trim")
    part(x,-1798,302,276,4,36,"glass")
    site.label(x,-1794,293,90,19,title)
    for i=1,8 do
        p.rows[i] = site.label(x,-1795,286-i*17,90,13,"")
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

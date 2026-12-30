-- SM_MonitorA is fitted by its *case* bounds. Its inset MI_ScreenA
-- quad is at Y=180.63 on a case spanning -26.20..186.58 cm.
local L={width=288.74/345.64,height=194.51/217.18}
local function offset(depth)
    return depth*(180.63-80.19)/212.78+.15 -- 1.5 mm clear of the glass
end
function L.glass(center,depth) return center+offset(depth) end
function L.center(plane,depth) return plane-offset(depth) end

-- UTextRenderComponent measures the scaled string in local Y. Reset
-- the last squeeze before measuring the next value in the same cell.
function L.write(t,text,width)
    t:K2_SetText(FText(text))
    if width and text~="" and t.GetTextLocalSize then
        t:SetXScale(1)
        local w=t:GetTextLocalSize().Y
        if w>width then t:SetXScale(width/w) end
    end
end
return L

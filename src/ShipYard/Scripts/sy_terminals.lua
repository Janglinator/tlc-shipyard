local S = require("sy_state")
local C = require("sy_console")
local Y = require("sy_yard")
local intro = require("sy_intro")
local boat = require("sy_boat")
local T = {}
local cost = {{"AlloyFrame",2},{"ConnectorPorts",3},{"FilteringSystem",1},{"StorageCylinder",1}}
local names = {"Alloy Frames","Connector Ports","Filtering System","Storage Cylinder"}

function T.skill()
    local id = "DA_Skill_Engineering_SUDiesel_Small"
    local skill = StaticFindObject("/Game/Data/Assets/Skill/Modules/"..id.."."..id)
    if not skill:IsValid() then return false,"Skill unavailable" end
    local learned = FindFirstOf("VoyagePlayerState"):HasSkill(skill)
    return learned,skill.Name:ToString().."   "..(learned and "OK" or skill.Unlock.Cost.." SP")
end

local function parts()
    local lines, complete = {}, true
    for i,r in ipairs(S.quote(cost)) do
        local lack = math.max(0,r.need-r.have)
        if lack>0 then complete = false end
        lines[i] = names[i].."   "..r.have.."/"..r.need..(lack>0 and "   need "..lack or "")
    end
    return lines, complete
end

local pin
function T.pin(warning)
    local hud = FindFirstOf("BP_VoyageIngameHud_C")
    if not hud:IsValid() or not hud:IsInViewport() then return end
    local canvas = hud.CanvasPanel_0
    if not canvas:IsValid() then return end
    if pin and (not pin:IsValid() or pin:GetParent():GetAddress()~=canvas:GetAddress()) then pin=nil end
    if not warning and S.read("Pinned")~=1 then
        if pin then pin:SetVisibility(1) end
        return
    end
    if not pin then
        local text = StaticConstructObject(StaticFindObject("/Script/UMG.TextBlock"),canvas:GetOuter(),FName("ShipYardParts"))
        local slot = canvas:AddChildToCanvas(text)
        slot:SetAnchors({Minimum={X=1,Y=0},Maximum={X=1,Y=0}})
        slot:SetPosition({X=-360,Y=82})
        slot:SetAutoSize(true)
        local font = text.Font
        font.Size=15
        text:SetFont(font)
        text:SetShadowOffset({X=2,Y=2})
        text:SetShadowColorAndOpacity({R=0,G=0,B=0,A=1})
        pin = text
    end
    pin:SetVisibility(3)
    pin:SetText(FText(warning or "DIESEL MK I     /     F9 hide\n"..table.concat(parts(),"\n")))
end

local function eligible()
    if S.read("Level")~=1 then return nil,"Restore yard power" end
    local status,b = Y.berth()
    if not b then return nil,status end
    if S.read(S.hull(b))~=0 then return nil,"Already fitted" end
    if not T.skill() then return nil,"Learn skill first" end
    local _,complete = parts()
    if not complete then return nil,"Bring missing parts" end
    return b
end

function T.build(site,install)
    C.new(site,-1550,C.quay,"YARD OPERATIONS",function()
        local on = S.read("Level")==1
        local stage = S.read("Intro")
        return {on and "Level 1   /   Powered" or "Level 0   /   Offline",
            on and "Diagnostics + Diesel Mk I" or "West stair   /   green duct",
            site.blocked and "CHECK LANE" or "", "Back in Service",({[0]="Activate Beacon 49",[1]="Active",[2]="Complete",[3]="F6   Accept again"})[stage],
            "","Refits at Ship Engineering"}
    end,function(key)
        if key==6 and S.read("Intro")==3 then
            return intro.resume() and "Introduction active" or "Check Beacon 49"
        end
    end)
    local quote, panel
    local function draw()
        local b = boat()
        local status,ready = Y.berth()
        local installed = b and S.read(S.hull(b))==1
        local _,skill = T.skill()
        if quote and (not ready or quote~=S.hull(ready) or not C.near(FindFirstOf("PlayerController"):K2_GetPawn(),panel)) then quote=nil end
        local title = installed and "Diesel Mk I   /   2500 L" or "Diesel   2000 > 2500 L"
        local list = installed and {"","Service complete","Internal tank online",""} or parts()
        local action = "F6 Quote   F7 Pin   F8 Cancel"
        if S.read("Level")~=1 then action="Restore power   F7 Pin"
        elseif S.read("Intro")==1 then action="F6 Diagnostic   F7 Pin"
        elseif installed then action="Installed"
        elseif quote then action="F6 Confirm   F8 Cancel" end
        return {status,title,skill,list[1],list[2],list[3],list[4],action}
    end
    panel = C.new(site,1210,C.quay,"SHIP ENGINEERING",draw,function(key,time)
        if key==8 then quote=nil return "Canceled" end
        if key==7 then
            quote=nil
            local b = boat()
            if b and S.read(S.hull(b))==1 then return "Already fitted" end
            S.set("Pinned",S.read("Pinned")==1 and 0 or 1)
            return S.read("Pinned")==1 and "Pinned to HUD" or "List hidden"
        end
        if key~=6 then return end
        if S.read("Level")~=1 then return "Restore yard power" end
        local status,ready = Y.berth()
        if not ready then quote=nil return status end
        if S.read("Intro")==1 then
            quote=nil
            return intro.diagnose() and "Diagnostic complete" or "Diagnostic unavailable"
        end
        local b,reason = eligible()
        if not b then quote=nil return reason end
        if not quote then quote=S.hull(b) return "F6 Confirm   F8 Cancel" end
        local token = quote
        quote=nil
        if not install then return "Service unavailable" end
        return install(b,token,cost,function()
            local active,why = eligible()
            if not active then return false,why end
            return S.hull(active)==token and C.near(FindFirstOf("PlayerController"):K2_GetPawn(),panel),"Recheck berth"
        end,site,time)
    end)
end
return T

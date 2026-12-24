-- Reticle interaction. No UI capture or movement changes. The actual
-- electrical socket remains under Voyage's native cable interaction.
local C=require("sy_console")
local P=require("sy_inlet")
local S=require("sy_state")
local U={}
local text,previous
local function prompt(value)
    if text and not text:IsValid() then text=nil end
    if not value then
        if text and previous then text:SetVisibility(1) end
        previous=nil
        return
    end
    local hud=FindFirstOf("BP_VoyageIngameHud_C")
    if not hud:IsValid() or not hud:IsInViewport() then return end
    local canvas=hud.CanvasPanel_0
    if not canvas:IsValid() then return end
    if not text or text:GetParent():GetAddress()~=canvas:GetAddress() then
        text=StaticConstructObject(StaticFindObject("/Script/UMG.TextBlock"),canvas:GetOuter(),FName("YardAction"))
        local slot=canvas:AddChildToCanvas(text)
        slot:SetAnchors({Minimum={X=.5,Y=.5},Maximum={X=.5,Y=.5}})
        slot:SetAlignment({X=.5,Y=0})
        slot:SetPosition({X=0,Y=77})
        slot:SetAutoSize(true)
        local font=text.Font
        font.Size=15
        text:SetFont(font)
        text:SetShadowOffset({X=2,Y=2})
        text:SetShadowColorAndOpacity({R=0,G=0,B=0,A=1})
        previous=nil
    end
    if previous~=value then
        text:SetText(FText(value))
        text:SetVisibility(3)
        previous=value
    end
end

local breaker={x=-42,face=-4344,left=152}
local function repairTarget(s,pc,pl)
    local camera=pc.PlayerCameraManager
    local eye,r=camera:GetCameraLocation(),camera:GetCameraRotation()
    local yaw=math.rad(r.Yaw)
    if math.sin(yaw)>-.1 then return end
    local function aiming(x,y,z,w,h)
        local d=(86000+y-eye.Y)/math.sin(yaw)
        if d<0 or d>255 then return false end
        local tx,tz=eye.X+d*math.cos(yaw),eye.Z+d*math.tan(math.rad(r.Pitch))
        if math.abs(tx-470000-x)>w or math.abs(tz-z)>h then return false end
        local k=StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
        return not k:LineTraceSingleByProfile(pl,eye,{X=tx,Y=86000+y,Z=tz},
            FName("BlockAll"),false,{},0,{},true,{},{},0)
    end
    if C.near(pl,s.carriage) and S.read("Rail")==0 and aiming(0,C.quay,230,155,103) then
        return "E   Repair carriage",s.carriage
    end
    if C.near(pl,s.switch) and S.read("Switch")==0 and aiming(-380,C.room,230,155,103) then
        return "E   Repair switchboard",s.switch
    end
    if s.released and C.near(pl,breaker) and aiming(-42,-4344,262,30,42) then return "E   Throw breaker" end
end

function U.check(s,pc,pl,time,use)
    local detector=pl.InteractiveDetectorPointerComponent
    if not s or not s.last or pc.bShowMouseCursor or not pc.PlayerCameraManager:IsValid()
        or not detector or not detector:IsValid() or not detector.bAllowInteract
        or math.abs(pl:K2_GetActorLocation().Z-202)>85 then return prompt(nil) end
    local label=C.focus(s,pl)
    if label then
        if use then C.use(s,pl,time) end
    elseif not s.online then
        local p
        label,p=repairTarget(s,pc,pl)
        if use and label then
            if p then
                local message=p.press()
                if message then p.message,p.untilTime=message,time+3 end
                C.refresh(s,time)
            else P.throw(s) end
        end
    end
    prompt(label)
end
function U.clear() prompt(nil) end
return U

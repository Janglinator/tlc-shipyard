-- Reticle interaction. No UI capture or movement changes. The actual
-- electrical socket remains under Voyage's native cable interaction.
local C=require("sy_console")
local U={}
local text,previous,owner
local function prompt(value)
    if text and (not text:IsValid() or text:GetClass():GetFName():ToString()~="TextBlock") then text=nil end
    if not value then
        if text and previous then text:SetVisibility(1) end
        previous=nil
        return
    end
    local hud=FindFirstOf("BP_VoyageIngameHud_C")
    if not hud:IsValid() or not hud:IsInViewport() then return end
    local canvas=hud.CanvasPanel_0
    if not canvas:IsValid() then return end
    if not text or owner~=canvas:GetAddress() then
        owner=canvas:GetAddress()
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

U.prompt=prompt
function U.check(s,pc,pl,time,use)
    local detector=pl.InteractiveDetectorPointerComponent
    if not s or not s.last or pc.bShowMouseCursor or not pc.PlayerCameraManager:IsValid()
        or not detector or not detector:IsValid() or not detector.bAllowInteract
        or math.abs(pl:K2_GetActorLocation().Z-202)>85 then return prompt(nil) end
    local label=C.focus(s,pl)
    if use and label then
        C.use(s,pl,time)
        label=C.focus(s,pl)
    end
    prompt(label)
end
function U.clear() prompt(nil) end
function U.reset() text,previous,owner=nil,nil,nil end
return U

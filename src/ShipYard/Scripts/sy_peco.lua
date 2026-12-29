local boat=require("sy_boat")
local pages=require("sy_engineering")
local cabinet=require("sy_cabinet")
local E={}
local heading="SHIPYARD / ENGINEERING"
local function class(obj) return obj:GetClass():GetFName():ToString() end
local function valid(obj) return obj and obj:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local owner,hull,screen,active,cursor,panel
local function install(t)
    local b=t:GetAttachParentActor()
    if not valid(b) or class(b)~="BP_Boat_Barge_C" or not t:GetOuter():GetFullName():find("TestBoat_LevelInstance",1,true)
        or #t.TerminalDynamicCommands~=0 or (valid(owner) and owner:GetAttachParentActor()==b) then return end
    local launch=StaticFindObject("/Game/Data/Terminal/Actions/Default/BP_Cmd_App_Launch.BP_Cmd_App_Launch_C")
    local message=StaticFindObject("/Game/Data/Terminal/Apps/BP_Terminal_Message_App.BP_Terminal_Message_App_C")
    if not valid(launch) or not valid(message) then return end
    local action=StaticConstructObject(launch,t)
    local app=StaticConstructObject(message,action)
    app.TextLines={FText(heading),FText("Vessel systems")}
    app.CloseAfterFinished=false
    app["Tick Interval"]=.03
    action.AppObject=app
    t.TerminalDynamicCommands={{CommandName=FName("Engineering"),CommandLabel=FText("Engineering"),
        Description=FText("Vessel systems and appearance"),Priority=0,Action=action}}
    owner=t
end

RegisterBeginPlayPreHook(function(param)
    local t=param:get()
    if class(t)=="BP_Module_Terminal_C" then
        local ok,why=pcall(install,t)
        if not ok then print("[ShipYard] PECO unavailable "..tostring(why).."\n") end
    end
end)

local function host(b)
    if not b or not valid(owner) or owner:GetAttachParentActor()~=b then return end
    local w=owner.VoyageModuleWidget:GetWidget()
    if valid(w) and w:GetTerminalSource()==owner and valid(w.SystemAppLayerWidget)
        and valid(w.SystemAppLayerWidget:FindIcon(FName("Engineering"))) then return w end
end

function E.sync(ready)
    local b=ready and boat() or nil
    if not same(b,hull) then cursor,hull={},b end
    local w=host(b)
    if not same(w,screen) and (w or screen) then active=nil cursor.review,cursor.selecting=nil,nil end
    screen=w
    cursor.fallback=not screen
    panel=b and (not screen or require("sy_state").read("Level")>=4)
    cabinet.sync(panel and b or nil,screen and "machines" or nil)
end

local function dialog(w)
    if not w:HasDialog() or w:GetNumAppLayer()~=1 or not w:TerminalHasPower() then return end
    local layer=w:GetAppLayer(0)
    if not valid(layer) then return end
    local app=layer:GetAppObject()
    local d=w:GetTopDialog()
    if valid(app) and class(app)=="BP_Terminal_Message_App_C" and #app.TextLines==2
        and app.TextLines[1]:ToString()==heading and app.CurrentLine>=2 and valid(d)
        and class(d)=="WBP_PecoMessageDialog_C" then return d end
end

local keys={
    {"left"," < Page ","Left","Gamepad_DPad_Left"},
    {"right"," Page > ","Right","Gamepad_DPad_Right"},
    {"up"," Up ","Up","Gamepad_DPad_Up"},
    {"down"," Down ","Down","Gamepad_DPad_Down"},
    -- PECO treats Space as Confirm, which dismisses the native dialog.
    {"apply"," X   Set ","X","Gamepad_FaceButton_Left"},
    {"back",nil,"Escape","Gamepad_FaceButton_Right"}
}

-- Append only to the clone's footer. PECO owns the original OK action and focus.
local function buttons(d)
    local row=d.Window.PromptRow
    local result={dialog=d}
    for i,k in ipairs(keys) do
        if not k[2] then break end
        local a=StaticConstructObject(StaticFindObject("/Script/UMG.Button"),d.Window:GetOuter())
        local label=StaticConstructObject(StaticFindObject("/Script/UMG.TextBlock"),d.Window:GetOuter())
        label:SetFont(d.LinesTB.Font)
        label:SetText(FText(k[2]))
        label:SetVisibility(4)
        a:SetBackgroundColor({R=.04,G=.04,B=.04,A=1})
        a:SetContent(label)
        row:AddChildToHorizontalBox(a)
        result[i]={button=a}
        if k[1]=="apply" then result.apply=a end
    end
    return result
end

local function input(pc,ui)
    local action
    for i,k in ipairs(keys) do
        local btn=ui[i]
        local pressed=btn and valid(btn.button) and btn.button:IsPressed()
        if (pressed and not btn.down) or pc:WasInputKeyJustPressed({KeyName=FName(k[3])})
            or pc:WasInputKeyJustPressed({KeyName=FName(k[4])}) then action=k[1] end
        if btn then btn.down=pressed end
    end
    return action
end

local function view(action) return pages.render(hull,cursor,action) end

function E.frame(pc,player,pressed,time)
    if not valid(hull) then return end
    if panel then
        -- The UE4SS E callback still consumes a hit before shore controls.
        -- Dispatch once from the game frame for both keyboard and controller.
        local interact=not pressed and (pc:WasInputKeyJustPressed({KeyName=FName("E")})
            or pc:WasInputKeyJustPressed({KeyName=FName("Gamepad_FaceButton_Left")}))
        local handled,near=cabinet.frame(pc,player,interact,view)
        if not screen then
            if not near then cursor.review,cursor.selecting=nil,nil end
            return handled
        end
        if handled then return true end
    end
    if pressed or not screen then return end
    local d=valid(screen) and screen.HasFocus and pc:HasCameraWidgetFocus() and dialog(screen)
    if not d then
        cursor.review,cursor.selecting=nil,nil
        return
    end
    if not active or not same(active.dialog,d) then
        cursor.review,cursor.selecting=nil,nil
        active=buttons(d)
    end
    if active.last==time then return end
    active.last=time
    local action=input(pc,active)
    if action=="back" then
        d:HandleNavigationInputK2(1)
        active=nil
        return
    end
    if not action and active.next and time<active.next then return end
    active.next=time+.2
    local title,status,body,fraction=view(action)
    -- Plumbing and Fittings now only report the installations made in Build.
    active.apply:SetVisibility((cursor.page==5 or cursor.page==6) and 1 or 0)
    d.Window:SetTitle(FText(title))
    d.Window:SetStatus(FText(status))
    d.ProgressBar:SetPercent(fraction)
    d.LinesTB:SetText(FText(body))
end
return E

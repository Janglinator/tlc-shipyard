-- Exercise the same input dispatch as the game frame, including the native
-- dialog boundary. The rendered T09 run checks the game's own key handling.
local function identity(v) return v end
local function yes() return true end
local function object(kind)
    local o={IsValid=yes,GetAddress=identity}
    function o:GetClass() return self end
    function o:GetFName() return self end
    function o:ToString() return kind end
    return o
end
local function noop() end
local boat=object("BP_Boat_Barge_C")
local terminal=object("BP_Module_Terminal_C")
local parent=boat
function terminal:GetAttachParentActor() return parent end
function terminal:GetOuter() return self end
function terminal:GetFullName() return "TestBoat_LevelInstance" end
terminal.TerminalDynamicCommands={}
local app=object("BP_Terminal_Message_App_C")
app.CurrentLine=2
local row={}
function row:AddChildToHorizontalBox(b) table.insert(self,b) end
local dialog=object("WBP_PecoMessageDialog_C")
dialog.Window={PromptRow=row,SetTitle=noop,SetStatus=noop,GetOuter=identity}
dialog.LinesTB={SetText=noop}
dialog.ProgressBar={SetPercent=noop}
local w=object()
w.SystemAppLayerWidget={IsValid=yes,FindIcon=function() return app end}
w.HasFocus=true
w.HasDialog=yes
w.TerminalHasPower=yes
function w:GetTerminalSource() return terminal end
function w:GetNumAppLayer() return 1 end
function w:GetAppLayer() return self end
function w:GetAppObject() return app end
function w:GetTopDialog() return dialog end
terminal.VoyageModuleWidget={GetWidget=function() return w end}
local key,actions,hook,cabinet=nil,{},nil,nil
local pc={HasCameraWidgetFocus=yes}
function pc:WasInputKeyJustPressed(k) return k.KeyName==key end
function dialog:HandleNavigationInputK2(n)
    assert(n==1)
    table.insert(actions,"close")
end
local deps={
    sy_boat=function()return boat end,
    sy_state={read=function()return 3 end},
    sy_cabinet={sync=function(b)cabinet=b end,frame=function(_,_,pressed,view)
        assert(cabinet==boat)
        view()
        if pressed then table.insert(actions,"cabinet") end
        return true,true
    end},
    sy_engineering={render=function(b,cursor,action)
        assert(b==boat and cursor.fallback==(cabinet~=nil))
        if action then table.insert(actions,action) end
        return "","", "",0
    end}
}
local function construct(kind)
    if kind:ToString():find("Message_App") then return app end
    local b=object()
    b.SetFont,b.SetText,b.SetVisibility=noop,noop,noop
    b.SetBackgroundColor,b.SetContent=noop,noop
    function b:IsPressed()return self.pressed end
    return b
end
local env=setmetatable({FText=object,FName=identity,StaticFindObject=object,
    StaticConstructObject=construct,RegisterBeginPlayPreHook=function(f) hook=f end,
    require=function(n)return assert(deps[n])end},{__index=_G})
local peco=assert(loadfile("src/ShipYard/Scripts/sy_peco.lua","t",env))()
hook({get=function()return terminal end})
assert(#terminal.TerminalDynamicCommands==1)
peco.sync(true)
local time=0
local function press(k,callback)
    key=k
    time=time+0.04
    peco.frame(pc,{},callback or false,time)
end
press("SpaceBar") -- PECO consumes this as Confirm. Never apply a setting.
assert(#actions==0 and #row==5)
press("X")
press("Gamepad_FaceButton_Left")
press("Gamepad_DPad_Left")
press("Gamepad_DPad_Right")
press("Gamepad_DPad_Up")
press("Gamepad_DPad_Down")
row[5].pressed=true
press(nil)
press(nil)
row[5].pressed=false
press(nil)
w.HasFocus=false
press("X")
w.HasFocus=true
press("Gamepad_FaceButton_Right")
assert(table.concat(actions,",")=="apply,apply,left,right,up,down,apply,close")
app.TextLines={object("native"),object("dialog")}
press("X")
assert(#actions==8)
parent=nil
peco.sync(true)
press("E",true) -- UE4SS callback and the following frame represent one press.
press("E")
press("Gamepad_FaceButton_Left")
assert(#actions==10 and actions[9]=="cabinet" and actions[10]=="cabinet")
parent=boat
w.HasFocus=true
app.TextLines={object("SHIPYARD / ENGINEERING"),object("Vessel systems")}
peco.sync(true)
press("Up")
assert(actions[11]=="up")
print("PECO keys, pad, held click, native focus, Back and fallback dispatch passed")

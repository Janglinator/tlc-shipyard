-- Extend only the Build tab in the player's central menu. The fabricators
-- on workbenches use the same classes. Never publish these paid fittings
-- as inventory items or add them to the game's recipe or favorites data.
local Menu={}
local current
local function valid(v) return v and v:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local function class(v) return v:GetClass():GetFName():ToString() end
local function active(pc)
    local overlay=pc:GetPlayerFocusWidget()
    if not valid(overlay) or class(overlay)~="BP_VoyageOverlayMenuWidget_C" then return end
    local center=overlay:GetCurrentChildWidget()
    if not valid(center) or class(center)~="BP_VoyageCentralWidget_C" then return end
    local screen=center.WBP_Fabricator_Screen
    if not valid(screen) or not screen.bShowBuildable then return end
    local tab=screen:GetParent()
    local switch=valid(tab) and tab:GetParent()
    if not valid(switch) or not same(switch:GetActiveWidget(),tab) then return end
    return screen.PatternSelectionWidget,screen
end

local function remove(w)
    if valid(w) then w:RemoveFromParent() end
end
local function restoreRoot(ui)
    if ui.rootVisibility and valid(ui.root) then ui.root:SetVisibility(ui.rootVisibility) end
    ui.rootVisibility=nil
end
function Menu.clear()
    local ui=current
    current=nil
    if not ui then return end
    restoreRoot(ui)
    if ui.previous and valid(ui.details) then ui.details:SetVisibility(ui.previous) end
    remove(ui.info)
    remove(ui.jump)
    remove(ui.list)
end

local function rgb(r,g,b) return {R=r,G=g,B=b,A=1} end
local amber,light,dark=rgb(1,.45,.12),rgb(.86,.9,.94),rgb(.027,.035,.043)
local function draw(pc,ui,rows)
    local browser=ui.browser
    local rail=browser.GroupRail
    local root=browser.NavigationContainerRootPanel
    local tree=browser:GetOuter()
    local lib=StaticFindObject("/Script/UMG.Default__WidgetBlueprintLibrary")
    local function widget(name)
        return StaticConstructObject(StaticFindObject("/Script/UMG."..name),tree)
    end
    local function button(content)
        local btn=widget("Button")
        btn:SetBackgroundColor(dark)
        local style=btn.WidgetStyle
        for _,n in ipairs({"Normal","Hovered","Pressed","Disabled"}) do style[n].OutlineSettings.Width=0 end
        btn:SetStyle(style)
        btn:SetContent(content)
        content:SetVisibility(3)
        local slot=content.Slot
        slot:SetPadding({Left=0,Top=0,Right=0,Bottom=0})
        slot:SetHorizontalAlignment(0)
        slot:SetVerticalAlignment(0)
        return btn
    end
    local entry=lib:Create(pc,browser.GroupEntryClass,pc)
    entry:SetText(FText("Shipyard"),0)
    ui.entry=entry
    ui.jump=button(entry)
    rail:AddChildToVerticalBox(ui.jump)
    ui.all=rail:GetChildAt(1)
    ui.root=root
    ui.scroll=root:GetParent()
    ui.list=widget("VerticalBox")
    ui.scroll:AddChild(ui.list)
    local function label(text,color)
        local t=widget("TextBlock")
        t:SetFont(entry.MainTB.Font)
        t:SetText(FText(text))
        t:SetColorAndOpacity({SpecifiedColor=color,ColorUseRule=0})
        return t
    end
    local container=ui.screen.DetailsContainer
    if valid(container) and valid(ui.screen.DetailsWidget) then
        ui.details=ui.screen.DetailsWidget
        -- Equipment on the preview pawn can extend behind the text.
        ui.info=widget("Border")
        ui.info:SetBrushColor({R=.01,G=.01,B=.01,A=.96})
        ui.info:SetPadding({Left=15,Top=9,Right=15,Bottom=9})
        local content=widget("VerticalBox")
        ui.info:SetContent(content)
        ui.info:SetVisibility(1)
        container:AddChildToVerticalBox(ui.info)
        local function detail(value,color)
            local block=label(value,color)
            block:SetAutoWrapText(true)
            content:AddChildToVerticalBox(block):SetPadding({Top=10,Bottom=4,Left=5,Right=6})
            return block
        end
        detail("SHIPYARD",amber)
        ui.title=detail("",light)
        ui.body=detail("",rgb(.68,.73,.78))
        ui.action=detail("",rgb(.34,.84,.8))
    end
    local group,panel
    for _,item in ipairs(rows) do
        if group~=item.group then
            group=item.group
            local category=lib:Create(pc,browser.PatternItemCategoryClass,pc)
            ui.list:AddChildToVerticalBox(category)
            -- Make the storage link visible even before a tile has focus.
            local heading=group..(item.kind=="tap" and " / Integrated storage" or "")
            category.CategoryTB:SetText(FText("Shipyard / "..heading))
            panel=category.NavigationContainerRootPanel
            ui.groups[group]=category
        end
        local cell=widget("SizeBox")
        cell:SetWidthOverride(284)
        cell:SetHeightOverride(78)
        local row=widget("HorizontalBox")
        local btn=button(row)
        if not ui.info then btn:SetToolTipText(FText(item.description)) end
        cell:SetContent(btn)
        btn.Slot:SetPadding({Left=0,Top=2,Right=4,Bottom=2})
        panel:AddChild(cell)
        local icon=StaticFindObject("/Game/Data/Assets/"..item.icon.."."..item.icon:match("[^/]+$"))
        if valid(icon) and valid(icon.Icon) then
            local box=widget("SizeBox")
            box:SetWidthOverride(62) box:SetHeightOverride(62)
            local image=widget("Image")
            image:SetBrushFromTexture(icon.Icon,false)
            box:SetContent(image)
            local slot=row:AddChildToHorizontalBox(box)
            slot:SetVerticalAlignment(2)
            slot:SetPadding({Left=3,Right=5})
        end
        local info=widget("VerticalBox")
        row:AddChildToHorizontalBox(info):SetVerticalAlignment(2)
        info:AddChildToVerticalBox(label(item.name,light))
        info:AddChildToVerticalBox(label(item.caption,item.locked and amber or rgb(.34,.84,.8)))
        ui.tiles[#ui.tiles+1]={cell=cell,button=btn,item=item,
            terms=("shipyard "..group.." "..item.name.." "..item.caption.." "..item.description):lower()}
    end
end

local function filter(ui,term,all,available)
    restoreRoot(ui)
    ui.down=nil
    local groups={}
    local count=0
    for _,t in ipairs(ui.tiles) do
        local match=(not available or not t.item.locked) and t.terms:find(term,1,true)~=nil
        if match then count=count+1 end
        local show=all and match
        t.cell:SetVisibility(show and 4 or 1)
        if show then groups[t.item.group]=true end
        t.shown=show
    end
    for name,w in pairs(ui.groups) do w:SetVisibility(groups[name] and 0 or 1) end
    ui.entry:SetSubText(FText(tostring(count)))
    local any=all and count>0
    ui.list:SetVisibility(any and 4 or 1)
    ui.term,ui.allSelected,ui.available=term,all,available
    ui.checkEmpty=any and term~="" and 2 or nil
end

-- Observe the actual UMG buttons on the active browser. A click arms on
-- press, commits on release and cancels if dragged outside the button.
local function clicked(ui,btn)
    if btn:IsPressed() then
        if ui.down~=btn then ui.pointer=btn:IsHovered() end
        ui.down=btn
    elseif ui.down==btn then
        ui.down=nil
        return btn:IsHovered() or (not ui.pointer and btn:HasAnyUserFocus())
    end
end
local function describe(ui,item)
    if not ui.info or ui.selected==item then return end
    ui.selected=item
    if item then
        ui.previous=ui.previous or ui.details:GetVisibility()
        ui.details:SetVisibility(1)
        ui.title:SetText(FText(item.name.."  /  "..item.caption))
        ui.body:SetText(FText(item.description))
        ui.action:SetText(FText(item.locked and "Installed" or "Select to aim on your ship"))
        ui.info:SetVisibility(3)
    else
        ui.info:SetVisibility(1)
        ui.details:SetVisibility(ui.previous)
        ui.previous=nil
    end
end
local function jump(ui)
    local w=ui.browser
    if ui.term~="" then w:SetSearchFilter(FText("")) end
    for _=1,8 do
        if ui.all:GetVisualStateMask() & 1~=0 or not w:StepGroup(-1) then break end
    end
    -- A group switch or clearing search can change the scroll range on
    -- the next Slate layout pass. Wait for our rows to be measured.
    ui.jumping=3
end
function Menu.frame(pc,b,choices)
    local browser,screen=active(pc)
    if not valid(browser) or not b then Menu.clear() return end
    local ui=current
    if not ui or not same(browser,ui.browser) or b~=ui.b or
        (ui.jump and (not valid(ui.jump) or not valid(ui.all) or not valid(ui.list)
            or not same(ui.jump:GetParent(),browser.GroupRail) or not same(ui.list:GetParent(),ui.scroll))) then
        Menu.clear()
        if not valid(browser.GroupRail) or browser.GroupRail:GetChildrenCount()<2
            or not valid(browser.NavigationContainerRootPanel) then return end
        local rows=choices(b)
        ui={b=b,browser=browser,screen=screen,tiles={},groups={}}
        current=ui
        if #rows>0 then draw(pc,ui,rows) end
    end
    if not ui.jump then return end
    local term=browser:GetSearchFilter():ToString():lower()
    local all=ui.all:GetVisualStateMask() & 1~=0
    local available=browser:GetFilterOnlyAvailable()
    if term~=ui.term or all~=ui.allSelected or available~=ui.available then filter(ui,term,all,available) end
    if ui.jumping then
        ui.jumping=ui.jumping-1
        if ui.jumping==0 then ui.scroll:ScrollToEnd() ui.jumping=nil end
    end
    if ui.checkEmpty then
        ui.checkEmpty=ui.checkEmpty-1
        if ui.checkEmpty==0 then
            ui.checkEmpty=nil
            -- An empty vanilla list otherwise fills the whole viewport.
            if ui.root:GetDesiredSize().Y<1 then
                ui.rootVisibility=ui.root:GetVisibility()
                ui.root:SetVisibility(1)
            end
        end
    end
    if clicked(ui,ui.jump) then jump(ui) return end
    local selected
    for _,t in ipairs(ui.tiles) do
        if t.shown then
            local pointer=t.button:IsHovered()
            local hover=pointer or t.button:HasAnyUserFocus()
            -- The last focused tile may retain gamepad focus while the
            -- pointer moves to another row. Describe the pointed item.
            if pointer or (hover and not selected) then selected=t.item end
            if hover~=t.hover then
                t.button:SetBackgroundColor(hover and rgb(.3,.095,.02) or dark)
                t.hover=hover
            end
            if clicked(ui,t.button) then return t.item end
        end
    end
    describe(ui,selected)
end
return Menu

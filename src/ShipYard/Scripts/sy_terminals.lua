local S = require("sy_state")
local C = require("sy_console")
local Y = require("sy_yard")
local intro = require("sy_intro")
local boat = require("sy_boat")
local D = require("sy_storage")
local K = require("sy_catalog")
local F = require("sy_fit")
local P = require("sy_preview")
local flow = require("sy_flow")
local reel = require("sy_reel")
local recipes = require("sy_recipes")
local machines = require("sy_machines")
local trunk=require("sy_trunk")
local wireless=require("sy_wireless")
local handling=require("sy_handling")
local cargo=require("sy_cargo_order")
local T = {}
local names = {Plastic="Plastic", AlloyFrame="Frame", ConnectorPorts="Ports", FilteringSystem="Filter",
    StorageCylinder="Cylinder", AdvancedAlloyMesh="Alloy mesh", BatteryCell="Cell",
    LogicChip="Logic", NanoFabricMesh="Nano", StorageMatrix="Matrix",
    CompressionPump="Pump", CoolingRadiator="Cooler", PowerCore="Core",
    IsotopeStabilizer="Stabilizer", MagneticCoil="Coil", SolarCells="Solar",
    TurbineBlade="Blade", DisplayScreen="Screen"}

function T.skill(r) return K.skill(r or K.list[1]) end

-- Pin IDs are permanent, independent of when a group becomes visible.
local groups={
    {name="Storage",level=0,catalog=K},
    {name="High flow",level=2,catalog=K,service=flow},
    {name="Hose reels",level=4,catalog=K,service=reel},
    {name="Machinery",level=4,catalog=recipes,service=machines},
    {name="Trunk",level=5,catalog=trunk,service=trunk},
    {name="Wireless",level=6,catalog=wireless,service=wireless},
    {name="Handling",level=3,catalog=handling,service=handling},
    {name="Cargo",level=1,catalog=cargo,service=cargo}
}
local pages={}
for _,g in ipairs(groups) do
    local svc=g.service
    local quote=svc and not svc.mark and svc.quote or g.catalog.quote
    g.first=#pages+1
    for i,r in ipairs(g.catalog.list) do
        pages[#pages+1]={level=g.level,resource=r,service=svc,quote=quote,group=g,row=i}
    end
end
local function page(index)
    local p=pages[index]
    if p then return p.resource,p.service,p.quote end
end
local function turn(index,step,level)
    repeat index=(index-1+step)%#pages+1 until pages[index].level<=level
    return index
end

local function title(q)
    if q.title then return q.title end
    if q.kind=="flow" then return q.resource.label.." High flow" end
    if q.kind=="reel" then return q.resource.label.." reels" end
    return q.resource.label.." Mk "..K.marks[q.mark]
end

local function rating(r,mark)
    local rates={}
    for id,amount in pairs(r.outputs) do
        local value=amount*recipes.speed[mark]
        rates[#rates+1]=id=="Battery" and ("%g W"):format(value) or id.." "..("%g"):format(value)
    end
    table.sort(rates)
    return table.concat(rates," + ")..(r.generator and "" or " L/h")
end

-- Three lines on the cabinet, full native part names on the pinned list.
local function parts(q,hud)
    local lines, complete = {}, true
    for i,r in ipairs(S.quote(q.cost)) do
        local lack = math.max(0,r.need-r.have)
        if lack>0 then complete = false end
        if hud then
            lines[i] = r.item.Name:ToString().."   "..r.have.."/"..r.need..(lack>0 and "   need "..lack or "")
        else
            local row = (i+1)//2
            local counts = math.min(r.have,r.need).."/"..r.need
            lines[row] = (lines[row] and lines[row].."   " or "")..(names[r.id] or r.id).." "..counts
        end
    end
    return lines, complete
end

local pin,pinOwner
local function pinnedMark(service)
    -- M1 pinned Diesel I without a mark. Original cargo pins numbered
    -- the four named marks 1 to 4. Both must work with the ship unloaded.
    local mark=math.max(1,S.read("PinnedMark"))
    if service==cargo and S.read("PinnedCargoV2")==0 then return cargo.legacy(mark) end
    return mark
end
function T.pin(warning)
    local hud = FindFirstOf("BP_VoyageIngameHud_C")
    if not hud:IsValid() or not hud:IsInViewport() then return end
    local canvas = hud.CanvasPanel_0
    if not canvas:IsValid() then return end
    if pin and (pinOwner~=canvas:GetAddress() or not pin:IsValid()
        or pin:GetClass():GetFName():ToString()~="TextBlock") then pin=nil end
    if not warning then
        local r,service,getQuote = page(S.read("Pinned"))
        if not r then
            if pin then pin:SetVisibility(1) end
            return
        end
        local mark=pinnedMark(service)
        local q = mark and getQuote(r,mark)
        if not q then
            if pin then pin:SetVisibility(1) end
            return
        end
        local list = parts(q,true)
        warning = title(q).."   /   Pinned\n"..table.concat(list,"\n")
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
        pin,pinOwner=text,canvas:GetAddress()
    end
    pin:SetVisibility(3)
    pin:SetText(FText(warning))
end

function T.build(site,install)
    require("sy_levels").panel(site,C,intro)
    local pinnedIndex=S.read("Pinned")
    local pinnedPage=pages[pinnedIndex]
    local index = pinnedPage and pinnedPage.level<=S.read("Level") and pinnedIndex or 1
    local quote, panel
    local function cancel()
        if quote and quote.fit then P.clear(site) end
        quote=nil
    end
    local function near()
        return C.near(FindFirstOf("PlayerController"):K2_GetPawn(),panel)
    end
    local function selection()
        local status,ready,reading=Y.berth()
        local b=ready or boat()
        local r,service,getQuote=page(index)
        local getMark=service and service.mark or (not service and D.mark)
        local mark=getMark and b and getMark(b,r) or 0
        local q=getQuote(r,mark+1)
        if quote and (not ready or S.hull(ready)~=quote.hull or not q
            or quote.q.resource~=r or quote.q.kind~=q.kind or quote.q.mark~=q.mark
            or (service and not service.mark and service.owned(ready,r))) then cancel() end
        return status,ready,r,mark,q,b,service,reading
    end
    local function draw(nav)
        local status,b,r,mark,q,ship,service,reading=selection()
        nav.reading,nav.berth=reading,status
        nav.status,nav.ready,nav.ship,nav.review=status,b,ship,quote~=nil
        local level=nav.level
        if level==0 then
            nav.offline,nav.ready,nav.status=true,false,"MAINS OFFLINE"
            local wh=S.read("Charge")
            local function channel(i,label,key)
                local ok=S.read(key)==1
                nav.groups[i]={label,false,true,ok and "Ready" or "Offline",ok}
            end
            channel(1,"Rivet","Rail")
            channel(3,"Engineering","Engineering")
            channel(5,"Switch","Switch")
            nav.title="Power"
            nav.items={{"Starter bank",false,true},{wh.." / 1000 Wh",false,true},
                [4]={"Interlock",false,true},[5]={site.released and "Released" or "Locked",false,true}}
            return {"02   /   Ship Engineering","","Local control",
                S.read("Engineering")==1 and "Standby" or "Offline","","","Service bus isolated",actions={}}
        end
        local diag=level>0 and S.read("Intro")==1
        local pinned=S.read("Pinned")==index
        local fit=quote and quote.fit
        local what=fit and "mount" or "resource"
        local actions={}
        -- Reuse the arrows for station selection only in the preview layer.
        if not quote or fit then
            actions.prev={4,"PREV","Previous "..what}
            actions.next={5,"NEXT","Next "..what}
        end
        local pinAction=pinned and {7,"UNPIN","Unpin parts list"} or {7,"PIN LIST","Pin parts to HUD"}
        if pinned or (q and ship) then actions.left=pinAction end
        if diag and b then actions.right={6,"DIAGNOSE","Run free diagnostic"} end
        if service then
            if not q then
                if service==cargo then
                    local kg=cargo.capacity(mark)
                    return {r.label,kg and "Capacity limit" or "Check hold",kg and kg.." kg" or "",
                        r.hint,"","",status,actions=actions}
                end
                if service==machines then
                    return {r.label.." Mk "..K.marks[mark],"Fully upgraded",rating(r,mark),
                        "PECO > Machinery","","",status,actions=actions}
                end
                return {r.label,"Installed",r.installed or "",r.hint or "","","",status,actions=actions}
            end
            local rows={title(q),actions=actions}
            if service==machines then
                rows[2]=("Yard L%d    %g%% rated output"):format(q.level,recipes.speed[q.mark]*100)
                rows[3]=rating(r,q.mark)
            elseif service.mark then
                rows[2]="Yard L"..q.level.."    "..q.rate
                rows[3]=q.hint
            elseif q.kind=="reel" then
                rows[2]=q.rate.."   /   Converts both taps"
                rows[3]=quote and "Disconnect both taps first" or "High flow + 1 clear mounted tap"
            else
                rows[2]=q.rate.." shared   /   in and out"
                rows[3]="L2 fixed tap   /   L3 two movable"
            end
            if ship and not service.mark and service.owned(ship,r) then
                if not pinned then actions.left=nil end
                if q.kind=="reel" then
                    return {title(q),q.rate.."   /   Installed on both taps","PECO > Plumbing",
                        "E to grab   /   Q to drop","Loose ends retract","Connected ends stay in place",
                        "Shared branch limit applies",actions=actions}
                end
                rows[4]="Installed"
                rows[5]="Original ports unchanged"
                rows[6]="PECO > Plumbing"
                rows[7]=level<3 and "Yard L3 to move both taps" or "Move taps aboard ship"
                return rows
            end
            local list,enough=parts(q)
            rows[4],rows[5],rows[6],rows[7]=list[1],list[2],list[3],status
            if not b then return rows end
            if diag then rows[7]="Run the free diagnostic first" return rows end
            local ok,why=service.allowed(b,r,q)
            rows[7]=why or (not enough and "Bring missing parts") or "Ready to install"
            if quote then
                actions.right={8,"CANCEL","Cancel quote"}
                if ok and enough then actions.left={6,"INSTALL","Pay and fit "..title(q)} end
            elseif ok then
                actions.right={6,"REVIEW","Review "..title(q)}
            end
            return rows
        end
        if not q then
            return {r.label.." Mk "..K.marks[mark],"Storage   /   "..index.." of "..#K.list,
                "",K.format(r,K.capacity(r,mark)),"Fully upgraded","",status,actions=actions}
        end
        local list,enough=parts(q)
        local learned,skill=K.skill(r)
        local ok,why=K.allowed(q,mark,level,learned,enough)
        local effect=K.format(r,q.before).."  >  "..K.format(r,q.total)
        local rows={title(q),"Storage   "..index.."/"..#K.list.."     "..effect.."     Yard L"..q.level,
            skill,list[1],list[2],list[3],status,actions=actions}
        if not b then return rows end
        if level==0 then rows[7]="Restore yard power"
        elseif diag then rows[7]="Run the free diagnostic first"
        elseif quote then
            local order=title(q)
            local blocked=fit and fit.blocked
            if fit then
                P.show(site,b,fit,r.label)
                rows[1]=fit.name
                rows[2]=order.."    /    "..effect
                rows[3]=blocked and "Mount blocked" or fit.compact and "Compact fitting" or "Full fitting"
                rows[7]=blocked or why or "Check the outline on deck"
            else
                rows[3]="Review parts   /   Current sockets"
                rows[7]=why or "Ready to install"
            end
            -- Confirmation deliberately sits opposite Review. A repeat
            -- press at the same reticle position only cancels the quote.
            actions.right={8,"CANCEL","Cancel quote"}
            if blocked then actions.left={6,"RECHECK","Recheck mount"}
            elseif ok then actions.left={6,"INSTALL","Pay and fit "..order}
            else actions.left=pinAction end
        else
            if not ok then rows[7]=why end
            if level>=q.level and learned then
                actions.right={6,"REVIEW","Review "..title(q)}
            end
        end
        return rows
    end
    -- Side glass only selects a page. Keep permanent pin numbers and
    -- the existing payment path independent of the visible menu order.
    local last,order={},{1,2,7,8,3,4,5,6}
    local function board()
        local nav={level=S.read("Level"),groups={},items={}}
        local rows=draw(nav)
        local current=pages[index]
        rows.nav=nav
        if nav.offline then return rows end
        for i,id in ipairs(order) do
            local g=groups[id]
            local unlocked=nav.level>=g.level
            local selected=g==current.group
            nav.groups[i]={g.name,selected,unlocked,not unlocked and "L"..g.level or ""}
            if unlocked and not quote and not selected then
                rows.actions["group"..i]={100+(last[g] or g.first),g.name,"Browse "..g.name}
            end
        end
        for i,r in ipairs(current.group.catalog.list) do
            nav.items[i]={r.label,i==current.row,true}
            if not quote and i~=current.row then
                rows.actions["item"..i]={100+current.group.first+i-1,r.label,"Select "..r.label}
            end
        end
        nav.title=current.group.name
        return rows
    end
    panel = C.new(site,1450,C.quay,"SHIP ENGINEERING",board,function(key,time)
        if key==8 then cancel() return end
        local status,b,r,mark,q,_,service=selection()
        if key>100 then
            local target=pages[key-100]
            if target and not quote and target.level<=S.read("Level") then
                last[pages[index].group]=index
                index=key-100
            end
            return
        end
        if key==4 or key==5 then
            local step=key==5 and 1 or -1
            if quote and quote.fit then
                quote.fit=F.preview(site,b,r,(quote.fit.index-1+step)%22+1)
            else
                cancel()
                last[pages[index].group]=index
                index=turn(index,step,S.read("Level"))
            end
            return
        end
        if key==7 then
            if S.read("Pinned")==index then S.set("Pinned",0) return "List hidden" end
            if not q then return "Fully upgraded" end
            if not boat() then return status end
            if service==cargo then S.set("PinnedCargoV2",1) end
            S.set("PinnedMark",q.mark or 0)
            S.set("Pinned",index)
            return "Pinned to HUD"
        end
        if key~=6 then return end
        if S.read("Level")==0 then return "Restore yard power" end
        if not b then return status end
        if S.read("Intro")==1 then
            cancel()
            return intro.diagnose() and "Diagnostic complete" or "Diagnostic unavailable"
        end
        if not q then return "Fully upgraded" end
        local _,enough=parts(q)
        if service then
            local ok,why=service.allowed(b,r,q)
            if not ok then return why end
            if not quote then
                quote={hull=S.hull(b),q=q}
                return
            end
            if not enough then return "Bring missing parts" end
            cancel()
            local msg=service.buy(b,r,near,site,time,q)
            -- A pinned four-tier order can still be ahead of the purchased stage.
            if S.read("Pinned")==index and (service~=cargo or q.mark>=(pinnedMark(service) or 0))
                and ((service.mark and service.mark(b,r)==q.mark)
                or (not service.mark and service.owned(b,r))) then S.set("Pinned",0) end
            return msg
        end
        local learned=K.skill(r)
        -- Allow inspection before crafting. The second press requires every
        -- part and rechecks the original station inside the transaction.
        local ok,why=K.allowed(q,mark,S.read("Level"),learned,not quote or enough)
        if not ok and not (quote and quote.fit and quote.fit.blocked) then return why end
        if not quote then
            local fit
            if mark==0 and r.stock==0 then fit=F.preview(site,b,r) end
            quote={hull=S.hull(b),q=q,fit=fit}
            return
        end
        if quote.fit then
            local previous=quote.fit
            local current=F.scan(b,previous.index)
            quote.fit=current
            if current.blocked then return current.blocked end
            if previous.blocked or previous.compact~=current.compact then
                return "Fit changed   /   Check outline"
            end
        end
        if not ok then return why end
        local order=quote
        cancel()
        if not install then return "Service unavailable" end
        local msg=install(b,order.q,order.fit,near,site,time)
        if S.read("Pinned")==index and D.mark(b,r)==q.mark then S.set("Pinned",0) end
        return msg
    end,true,true)
end
return T

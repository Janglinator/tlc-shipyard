local S = require("sy_state")
local C = require("sy_console")
local Y = require("sy_yard")
local intro = require("sy_intro")
local boat = require("sy_boat")
local D = require("sy_storage")
local K = require("sy_catalog")
local F = require("sy_fit")
local P = require("sy_preview")
local T = {}
local names = {AlloyFrame="Frame", ConnectorPorts="Ports", FilteringSystem="Filter",
    StorageCylinder="Cylinder", AdvancedAlloyMesh="Alloy mesh", BatteryCell="Cell",
    LogicChip="Logic", NanoFabricMesh="Nano", StorageMatrix="Matrix"}

function T.skill(r) return K.skill(r or K.list[1]) end

local function title(q)
    return q.resource.label.." Mk "..K.marks[q.mark]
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
            lines[row] = (lines[row] and lines[row].."   " or "")..names[r.id].." "..counts
        end
    end
    return lines, complete
end

local pin,pinOwner
function T.pin(warning)
    local hud = FindFirstOf("BP_VoyageIngameHud_C")
    if not hud:IsValid() or not hud:IsInViewport() then return end
    local canvas = hud.CanvasPanel_0
    if not canvas:IsValid() then return end
    if pin and (pinOwner~=canvas:GetAddress() or not pin:IsValid()
        or pin:GetClass():GetFName():ToString()~="TextBlock") then pin=nil end
    if not warning then
        local r = K.list[S.read("Pinned")]
        if not r then
            if pin then pin:SetVisibility(1) end
            return
        end
        -- M1 pinned Diesel I without a separate mark. Keep the bill readable
        -- while the ship is out of streaming range.
        local q = K.quote(r,math.max(1,S.read("PinnedMark")))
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
    local index = K.list[S.read("Pinned")] and S.read("Pinned") or 1
    local quote, panel
    local function cancel()
        if quote and quote.fit then P.clear(site) end
        quote=nil
    end
    local function near()
        return C.near(FindFirstOf("PlayerController"):K2_GetPawn(),panel)
    end
    local function selection()
        local status,ready=Y.berth()
        local b=ready or boat()
        local r=K.list[index]
        local mark=b and D.mark(b,r) or 0
        if quote and (not ready or S.hull(ready)~=quote.hull or quote.q.mark~=mark+1
            or quote.q.resource~=r) then cancel() end
        return status,ready,r,mark,K.quote(r,mark+1),b
    end
    local function draw()
        local status,b,r,mark,q,ship=selection()
        local level=S.read("Level")
        if level==0 and S.read("Engineering")==0 then
            return {"Engineering link offline","","Use the repair tool","on cabinet 02 to the left","",
                "4 Iron   2 Copper   2 Plastic","",actions={}}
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
    panel = C.new(site,1210,C.quay,"SHIP ENGINEERING",draw,function(key,time)
        if key==8 then cancel() return end
        local status,b,r,mark,q=selection()
        if key==4 or key==5 then
            local step=key==5 and 1 or -1
            if quote and quote.fit then
                quote.fit=F.preview(site,b,r,(quote.fit.index-1+step)%22+1)
            else
                cancel()
                index=(index-1+step)%#K.list+1
            end
            return
        end
        if key==7 then
            if S.read("Pinned")==index then S.set("Pinned",0) return "List hidden" end
            if not q then return "Fully upgraded" end
            if not boat() then return status end
            S.set("PinnedMark",q.mark)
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
    end,true)
end
return T

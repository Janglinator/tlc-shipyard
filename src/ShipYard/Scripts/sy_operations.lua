-- The six amber segments over Operations show installed yard levels.
-- Selecting a plan moves a separate cursor. It never lights a segment.
local G=require("sy_geometry")
local L=require("sy_letter")
local audio=require("sy_audio")
local amber={R=255,G=199,B=107,A=255}
local aqua={R=105,G=235,B=246,A=255}
local white={R=230,G=239,B=243,A=255}
local dim={R=136,G=165,B=187,A=255}
local green={R=142,G=243,B=178,A=255}
local red={R=255,G=76,B=64,A=255}

local function trim(s,x,face)
    local lit={R=.76,G=.255,B=.01,A=1}
    local slate={R=.009,G=.06,B=.083,A=1}
    local path="/Game/ModulesAnimations/Common/Materials/FakeEmissive_Inst.FakeEmissive_Inst"
    local glow=StaticFindObject(path)
    if not glow:IsValid() then glow=LoadAsset(path) end
    local material
    local function bar(r,dx,z,w,h,y,unlit,depth)
        local c=r.mark(dx,y or 0,z,w,depth or .08,h,G.rot(),unlit and slate or lit)
        if not unlit and glow and glow:IsValid() then
            if not material then
                material=c:CreateDynamicMaterialInstance(0,glow,FName("None"))
                material:SetVectorParameterValue(FName("Color"),lit)
            end
            c:SetMaterial(0,material)
        end
    end
    local frame=s.rig()
    frame.move(x,face-.08,0,G.rot())
    bar(frame,0,406,370,44,130,true,2)
    -- Matte strips behind the readouts keep the overhead lamp reflection
    -- off the quest count and the confirmation line on the center glass.
    bar(frame,0,497,330,29,120,true)
    bar(frame,0,169,270,21,0,true)
    bar(frame,0,312,270,1)
    bar(frame,0,183,270,1)
    local pads={}
    for _,d in ipairs({-1,1}) do
        bar(frame,d*258,406,138,3,131)
        bar(frame,d*302,312,182,1)
        local pad=s.rig()
        bar(pad,0,0,106,26,0,true)
        pad.move(x+d*79,face-.08,149,G.rot())
        pads[d<0 and "left" or "right"]=pad.actor
    end
    local meters={}
    for i=1,6 do
        local dx=(i-3.5)*56
        bar(frame,dx,584,50,33,120,true)
        local fuse=s.rig()
        bar(fuse,0,0,46,28)
        fuse.move(x+dx,face+120.1,584,G.rot())
        meters[i]=fuse.actor
    end
    local rail=s.rig()
    bar(rail,0,0,182,21,-.08,true)
    bar(rail,-91,0,3,21)
    local cursor=s.rig()
    bar(cursor,0,0,44,2)
    local current,target,installed
    local function move()
        rail.move(x-302,face,312-current*27,G.rot())
        cursor.move(x+(current-3.5)*56,face+120.1,530,G.rot())
    end
    function s.operationsFrame(player,_,dt)
        if current==target then return end
        local at=player:K2_GetActorLocation()
        if math.abs(at.X-470000-x)>1200 or math.abs(at.Y-86000-face)>1200 then current=target
        else
            current=target+(current-target)*math.exp(-24*dt)
            if math.abs(current-target)<.003 then current=target end
        end
        move()
    end
    return pads,function(level,focus)
        if installed~=level then
            installed=level
            for i,a in ipairs(meters) do a:SetActorHiddenInGame(i>level) end
        end
        target=focus
        if not current then current=focus move() end
    end
end

return function(s,p,title)
    local x,face=p.x,p.face
    local pads,selectPlan=trim(s,x,face)
    local mix=audio(s.actors[1])
    function p.feedback(key)
        mix.play("select",G.at(x,face,245),
            "Audio/SFX/World/Systems/Sys_Device_Gen/SW_Sys_Gen_Button_Metal_On_01",
            .23,key==6 and 1 or key==8 and .8 or 1.2,1500)
    end
    local function label(dx,z,size,text,color,align,y)
        local t=s.label(x+dx,y or face,z-size*.44,90,size,text)
        t:SetTextRenderColor(color)
        if align then t:SetHorizontalAlignment(align) end
        return t
    end
    local function field(dx,z,size,align,y,width)
        local t=label(dx,z,size,"",white,align,y)
        local previous,ink
        return function(text,color)
            if text~=previous then previous=text L.write(t,text,width or 174) end
            if color~=ink then ink=color t:SetTextRenderColor(color) end
        end
    end
    label(0,406,29,title,white,nil,face+131.07)
    label(-302,332,16,"LEVELS",amber)
    local head=field(0,640,23,nil,face+120,315)
    local limit=field(0,497,17,nil,face+120,315)
    local list=field(302,332,16)
    local values,unlocks={},{}
    p.buttons,p.left,p.right,p.reach={},425,425,515
    for i=1,6 do
        label((i-3.5)*56,549,16,"0"..i,white,nil,face+120)
        local z=312-i*27
        local b={x=-302,z=z,half=99,height=12.5}
        p.buttons["level"..i]=b
        local id=field(-377,z,14)
        local name=field(-351,z,14,0,nil,130)
        function b.paint(action,hot)
            id("0"..i,b.done and green or dim)
            name(b.name,hot and action and aqua or b.selected and amber or b.paused and dim or white)
        end
        unlocks[i]=field(216,z,14,0)
    end
    for _,key in ipairs({"left","right"}) do
        local b={x=key=="left" and -79 or 79,z=149,half=54,height=14}
        p.buttons[key]=b
        local text=field(b.x,b.z,14,nil,nil,100)
        local visible
        function b.paint(action,hot)
            if visible~=(action~=nil) then
                visible=action~=nil
                pads[key]:SetActorHiddenInGame(not visible)
            end
            local word=action and action[2] or ""
            text(hot and action and "> "..word.." <" or word,hot and amber or aqua)
        end
    end
    p.rows[1]=label(0,332,16,"",amber)
    p.rows[2]=label(0,292,15,"",aqua)
    for i=1,4 do
        local z=291-i*23
        p.rows[2+i]=label(-128,z,15,"",white,0)
        p.widths[2+i]=162
        values[i]=field(128,z,15,2,nil,86)
    end
    p.rows[7]=label(0,168,14,"",amber)
    function p.update(r)
        selectPlan(r.level,r.target)
        head(r.blocked and "CHECK LANE" or r.level==0 and "MAINS OFFLINE" or "YARD   /   LEVEL "..r.level,
            r.blocked and amber or r.level==0 and red or white)
        limit(("QUESTS    %d / 4       LIMIT    L%d"):format(r.count,r.cap),amber)
        list("L"..r.target.."   /   UNLOCKS",amber)
        for i,w in ipairs(r.levels) do
            local b=p.buttons["level"..i]
            b.name,b.done,b.selected,b.paused=w[1],i<=r.level,i==r.target,r.review
            unlocks[i](r.unlocks[i] or "",white)
        end
        r[1],r[2]=r.title,r.rule
        for i,item in ipairs(r.data) do
            r[2+i]=item[1]
            values[i](item[2],item[3] and green or r.quests and amber or red)
        end
    end
end

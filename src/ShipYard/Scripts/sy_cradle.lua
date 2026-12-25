-- Cosmetic collars belong to the native fixture, with no collision or
-- separate saved actor. Never add components to a player's own storage.
local kit=require("sy_kit")
local S=require("sy_state")
local F=require("sy_fit")
local C={}
local rendered={}

local function create(a,parts)
    local function add(id,x,y,z,l,w,h)
        local path="/Game/"..kit[id].."."..kit[id]:match("[^/]+$")
        local m=StaticFindObject(path)
        if not m:IsValid() then m=LoadAsset(path) end
        assert(m:IsValid())
        local bb=m:GetBoundingBox()
        local lo,hi=bb.Min,bb.Max
        local sx,sy,sz=l/(hi.X-lo.X),w/(hi.Y-lo.Y),h/(hi.Z-lo.Z)
        local xf={Translation={X=x-(hi.X+lo.X)*sx/2,Y=y-(hi.Y+lo.Y)*sy/2,Z=z-(hi.Z+lo.Z)*sz/2},
            Rotation={X=0,Y=0,Z=0,W=1},Scale3D={X=sx,Y=sy,Z=sz}}
        local c=a:AddComponentByClass(StaticFindObject("/Script/Engine.StaticMeshComponent"),false,xf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        assert(c:SetStaticMesh(m))
        parts[#parts+1]=c
    end
    add("deck",0,0,2,95,90,6)
    for _,sign in ipairs({-1,1}) do
        add("beam",sign*41,0,8,10,88,10)
        add("yellow",sign*41,0,14,11,82,4)
    end
end
local function hideKey(b,r) return S.hull(b,r.id)..".HideTrim" end
function C.hidden(b,r) return S.read(hideKey(b,r))~=0 end

function C.refresh(b,r,a,f,ctx,change)
    local key=hideKey(b,r)
    local item=rendered[key]
    if not item or not item.actor:IsValid() or item.actor~=a then
        item={actor=a,parts={}}
        rendered[key]=item
    end
    if item.failed then return "Collar unavailable" end
    local hide=change
    if hide==nil then hide=C.hidden(b,r) end
    local blocked
    if not hide then blocked=F.obstruction(ctx(),f,48,46,8,8,{b,a}) end
    local visible=not hide and not blocked
    if visible and #item.parts==0 then
        local ok,err=pcall(create,a,item.parts)
        if not ok then
            for _,part in ipairs(item.parts) do part:SetVisibility(false,false) end
            item.failed=true
            error(err)
        end
    end
    if change~=nil and not blocked then S.set(key,hide and 1 or 0) end
    if visible~=item.visible then
        for _,part in ipairs(item.parts) do part:SetVisibility(visible,false) end
        item.visible=visible
    end
    item.blocked=blocked
    return blocked
end

function C.status(b,r)
    if C.hidden(b,r) then return "Hidden" end
    local item=rendered[hideKey(b,r)]
    return item and (item.failed and "Unavailable" or item.blocked or (item.visible and "On")) or "Checking"
end

function C.page(b,v,action,lines,storage,armor)
    local choices={}
    for _,r in ipairs(lines) do
        local f=F.decode(S.read(S.hull(b,r.id)..".Mount"))
        if f and not f.compact then choices[#choices+1]={r=r,f=f} end
    end
    if armor and armor.fitted(b) then choices[#choices+1]={armor=true} end
    local n=#choices
    if n==0 then return "No optional collars fitted.\nCompact mounts leave trim off.",0 end
    local index=v.trim or 1
    if action=="up" or action=="down" then
        index=index+(action=="up" and -1 or 1)
        v.notice=nil
    end
    index=(index-1)%(n+2)+1
    v.trim=index
    if action=="apply" then
        local space
        local function ctx() space=space or F.space(b) return space end
        v.notice=nil
        for i,x in ipairs(choices) do
            if index>n or index==i then
                local why
                if x.armor then
                    local hide=index==n+1 or (index==i and not armor.hidden(b))
                    why=armor.change(b,hide,ctx)
                else
                    local a=storage.resolve(b,x.r)
                    local hide=index==n+1 or (index==i and not C.hidden(b,x.r))
                    if not a then why="Check fixture"
                    else why=C.refresh(b,x.r,a,x.f,ctx,hide) end
                    if why then why=x.f.name.." / "..why end
                end
                v.notice=v.notice or why
            end
        end
    end
    local rows={"TRIM       Up / Down to choose    Set to change"}
    local start=math.min(math.max(1,index-3),math.max(1,n-4))
    for i=start,math.min(n+2,start+6) do
        local x=choices[i]
        local label=x and x.armor and ("%-14s %s"):format("Armor plates",armor.status(b))
            or x and ("%-14s %s"):format(x.r.label,C.status(b,x.r))
            or (i==n+1 and "Hide all optional visuals" or "Restore all optional visuals")
        rows[#rows+1]=(index==i and "> " or "  ")..label
    end
    rows[#rows+1]=v.notice or "Only appearance changes. Systems stay active."
    return table.concat(rows,"\n"),index/(n+2)
end
return C

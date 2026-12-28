-- The native module remains the saved store. Its shell and suspension
-- sit below the sole. Only the original hose target comes up to the wall.
local kit=require("sy_kit")
local S=require("sy_state")
local F=require("sy_fit")
local C={}
local rendered={}
local function hideKey(b,r) return S.hull(b,r.id)..".HideTrim" end
function C.hidden(b,r) return S.read(hideKey(b,r))~=0 end

local function create(a,parts,p)
    local function component(xf,m)
        local c=a:AddComponentByClass(StaticFindObject("/Script/Engine.StaticMeshComponent"),false,xf,false)
        c:SetMobility(2)
        c:SetCollisionEnabled(0)
        assert(c:SetStaticMesh(m))
        return c
    end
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
        return component(xf,m)
    end

    -- Socket bezels have no collision. They stay visible when cosmetic
    -- tank bodies are hidden, just like the factory hose endpoints.
    add("steel",p.X-10,p.Y,p.Z,12,34,34)
    add("yellow",p.X-3,p.Y+15,p.Z,3,2,34)
    parts[#parts+1]=add("deck",0,0,-3,82,82,6)
    for _,sign in ipairs({-1,1}) do
        parts[#parts+1]=add("beam",sign*39,0,52,4,15,110)
    end

    -- The fitting came off the tank. Leave a matching, mesh-only cap
    -- under the grating without registering a second cable endpoint.
    local src=a.ModuleComponent.Sockets[1].mesh
    local top=a.RootComponent.StaticMesh:GetBoundingBox().Max.Z
    local half=math.sqrt(.5)
    local cap=component({Translation={X=0,Y=0,Z=top},Scale3D={X=1,Y=1,Z=1},
        Rotation={X=half,Y=0,Z=0,W=half}},src.StaticMesh)
    parts[#parts+1]=cap
    for i=0,src:GetNumMaterials()-1 do cap:SetMaterial(i,src:GetMaterial(i)) end
end

local function visible(item,on)
    item.actor.RootComponent:SetVisibility(on,false)
    local label=item.actor.StaticMesh1
    if label and label:IsValid() then label:SetVisibility(on,false) end
    for _,part in ipairs(item.parts) do part:SetVisibility(on,false) end
    item.visible=on
end

function C.ready(a,r)
    local item=rendered[r.id]
    if not item or not item.actor:IsValid() or item.actor~=a then return false end
    local p,f=a.RootComponent.RelativeLocation,item.fit
    return a.RootComponent:GetCollisionEnabled()==0 and math.abs(p.X-f.x)<1
        and math.abs(p.Y-f.y)<1 and math.abs(p.Z-f.z)<1
end

function C.mount(b,r,a,f)
    local zero={Pitch=0,Yaw=0,Roll=0}
    local body=a.RootComponent
    local socket=a.ModuleComponent.Sockets[1]
    body:K2_SetRelativeLocationAndRotation({X=f.x,Y=f.y,Z=f.z},zero,false,{},true)
    local p={X=f.port.x-f.x,Y=f.port.y-f.y,Z=f.port.z-f.z}
    local m=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local facing=m:ComposeRotators({Pitch=0,Yaw=-90,Roll=0},{Pitch=90,Yaw=0,Roll=0})
    socket:K2_SetRelativeLocationAndRotation(p,facing,false,{},true)
    local item=rendered[r.id]
    if not item or not item.actor:IsValid() or item.actor~=a then
        item={actor=a,parts={},fit=f}
        rendered[r.id]=item
        local ok,err=pcall(create,a,item.parts,p)
        if not ok then print("[ShipYard] Tank trim unavailable: "..tostring(err).."\n") end
    end
    visible(item,not C.hidden(b,r))
end

function C.status(b,r)
    if C.hidden(b,r) then return "Hidden" end
    return "On"
end

function C.page(b,v,action,lines,storage,armor)
    local choices={}
    for _,r in ipairs(lines) do
        if S.read(S.hull(b,r.id)..".Mount")~=0 then choices[#choices+1]={r=r} end
    end
    if armor and armor.fitted(b) then choices[#choices+1]={armor=true} end
    local n=#choices
    if n==0 then return "No optional tank or armor visuals fitted.",0 end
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
                    else
                        S.set(hideKey(b,x.r),hide and 1 or 0)
                        local item=rendered[x.r.id]
                        if item and item.actor==a then visible(item,not hide) end
                    end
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

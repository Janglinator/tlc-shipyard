-- A reusable, yard-owned wireframe. Never parent preview actors to the
-- vessel, where they could enter attachment queries or the saved build.
local G=require("sy_geometry")
local P={}

local function make(site)
    local p={edges={},actors={}}
    local function register(a,c)
        a:SetActorEnableCollision(false)
        c:SetCollisionEnabled(0)
        c:SetCastShadow(false)
        a:SetActorHiddenInGame(true)
        p.actors[#p.actors+1]=a
    end
    for i=1,12 do
        local a=site.part(0,0,0,1,1,1,"trim",false)
        register(a,a.StaticMeshComponent)
        p.edges[i]=a
    end
    -- Keep a single caption facing the viewer to avoid mirrored text.
    do
        local text=site.label(0,0,0,0,13,"")
        register(text:GetOwner(),text)
        p.text=text
    end
    site.fitPreview=p
    return p
end

function P.clear(site)
    local p=site.fitPreview
    if p and p.visible then
        for _,a in ipairs(p.actors) do
            if a:IsValid() and not a:IsActorBeingDestroyed() then a:SetActorHiddenInGame(true) end
        end
        p.visible=false
    end
end

function P.show(site,b,fit,label)
    if not fit or not fit.x or not b or not b:IsValid() or b:IsActorBeingDestroyed() then
        return P.clear(site)
    end
    local p=site.fitPreview or make(site)
    local mathlib=StaticFindObject("/Script/Engine.Default__KismetMathLibrary")
    local transform,rotation=b:GetTransform(),b:K2_GetActorRotation()
    local height=fit.height or 170
    local function move(a,x,y,z,r)
        local pos=mathlib:TransformLocation(transform,{X=fit.x+x,Y=fit.y+y,Z=fit.z+z})
        a:K2_SetActorLocationAndRotation(pos,r or rotation,false,{},true)
        if not p.visible then a:SetActorHiddenInGame(false) end
    end
    local i=0
    local function edge(x,y,z,l,w,h)
        i=i+1
        local a=p.edges[i]
        if p.height~=height then a:SetActorScale3D({X=l/100,Y=w/100,Z=h/100}) end
        move(a,x,y,z)
    end
    -- The outer edge follows the surveyed 100 cm square down to the deck.
    local status=fit.blocked and "Blocked" or fit.compact and "Compact" or "Full"
    local caption=(label or "Mount").."  /  "..status
    for _,side in ipairs({-1,1}) do
        for _,z in ipairs({2,height-2}) do
            edge(0,48*side,z,100,4,4)
            edge(48*side,0,z,4,92,4)
        end
        for _,x in ipairs({-48,48}) do edge(x,48*side,height/2,4,4,height-8) end
    end
    do
        local camera=FindFirstOf('PlayerController'):K2_GetPawn():K2_GetActorLocation()
        local side=mathlib:InverseTransformLocation(transform,camera).Y<fit.y and -1 or 1
        local text=p.text
        if p.caption~=caption then
            text:K2_SetText(FText(caption))
            text:SetTextRenderColor(fit.blocked and {R=255,G=105,B=75,A=255} or {R=110,G=240,B=235,A=255})
        end
        move(text:GetOwner(),0,side*49,height+8,mathlib:ComposeRotators(G.rot(side*90),rotation))
    end
    p.visible,p.caption,p.height=true,caption,height
end

return P

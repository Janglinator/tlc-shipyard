-- Cosmetic collars belong to the native fixture, with no collision or
-- separate saved actor. Never add components to a player's own storage.
local kit=require("sy_kit")
local rendered={}

local function trim(a,key)
    if rendered[key] and rendered[key]:IsValid() and rendered[key]:GetOwner()==a then return end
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
        return c
    end
    rendered[key]=add("deck",0,0,2,95,90,6)
    for _,sign in ipairs({-1,1}) do
        add("beam",sign*41,0,8,10,88,10)
        add("yellow",sign*41,0,14,11,82,4)
    end
end
return trim

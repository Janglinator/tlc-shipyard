local G = require("sy_geometry")
local boat = require("sy_boat")
local Y = {}
local site, token, previous

function Y.build(s)
    local part = s.part
    for _, side in ipairs({-1,1}) do
        local function box(x,y,z,l,w,h,col,solid,rot,shape)
            return part(x,y*side,z,l,w,h,col,solid,rot,shape)
        end
        box(0,1600,-100,5000,800,400,"deck",true)
        box(0,1216,101,5000,28,2,"trim")
        box(0,1960,156,5000,14,110,"steel",true)
        for x=-2400,2400,400 do
            box(x,1215,0,90,28,180,"dark")
            box(x,1960,180,22,24,165,"trim")
            box(x,1960,-410,100,80,1000,"steel",true)
        end
        -- An open ramp beyond each end descends 1.8 m below the waterline.
        for _, dir in ipairs({-1,1}) do
            box(2900*dir,1420,-60,850,320,35,"deck",true,G.rot(0,dir*19.3))
            box(2900*dir,1572,-40,850,12,5,"trim",false,G.rot(0,dir*19.3))
            for d=4800,14800,2500 do
                box(dir*d,1450,-475,100,100,1250,"steel",true,nil,"Cylinder")
                box(dir*d,1450,95,104,104,45,"trim",false,nil,"Cylinder")
                box(dir*d,1450,163,80,80,28,side==1 and "green" or "red")
                s.light(dir*d,1450*side,206,315,420,true)
            end
            box(2350*dir,1690,524,52,55,850,"steel",true)
            box(2350*dir,1690,725,60,565,165,"dark")
            s.signs[#s.signs+1] = s.label(2384*dir,side*1690,702,dir==1 and 0 or 180,23,"SHIPYARD")
            s.light(2350*dir,1650*side,442,630,1600,true)
        end
        -- Open-sided workshops with deep ribs, fascia and a clear overhead lane.
        for x=-2000,2000,500 do
            box(x,1900,400,50,55,600,"steel",true)
            box(x,1620,685,46,680,54,"ivory")
            box(x,1820,600,36,32,230,"trim",false,G.rot(0,0,-side*43))
        end
        box(0,1640,730,4250,720,48,"steel",true)
        box(0,1300,690,4210,48,70,"trim")
        box(0,1300,810,3150,42,140,"dark")
        s.label(0,1275*side,784,-90*side,80,side==-1 and "01    /    SERVICE HALL" or "02    /    PUMP HOUSE")
        s.signs[#s.signs+1] = s.label(0,1272*side,625,-90*side,53,"APPROACH")
        if side == 1 then
            for x=-1600,1600,800 do
                box(x,1730,350,330,330,500,"ivory",true,nil,"Cylinder")
                for _,z in ipairs({145,488}) do box(x,1730,z,338,338,31,"steel",false,nil,"Cylinder") end
            end
        end
    end
end

local function nearby(p, radius)
    return (p.X-470000)^2+(p.Y-86000)^2 < radius^2
end

function Y.berth()
    local b = boat()
    if not b then return "MAIN SHIP REQUIRED" end
    local p = b:K2_GetActorLocation()
    if math.abs(p.X-470000)>1450 or math.abs(p.Y-86000)>300 or math.abs(p.Z)>850 then
        return "CENTER MAIN SHIP"
    end
    if math.abs(math.sin(math.rad(b:K2_GetActorRotation().Yaw))) > .13 then return "ALIGN EAST / WEST" end
    if not b.AnchorsDropped then return "LOWER ANCHORS" end
    local count = 0
    for _, a in ipairs(FindAllOf("VoyageAnchorComponent") or {}) do
        local owner = a:GetOwner()
        if owner:IsValid() and owner:GetAttachParentActor() == b and a.AnchorDropped then count = count+1 end
    end
    if count < 2 then return "WAIT FOR ANCHORS" end
    local v = b:GetVelocity()
    if v.X*v.X + v.Y*v.Y > 45*45 then return "WAIT FOR SHIP" end
    return "READY", b
end

-- Warn about blocking objects ahead. Skip contacts on the player's own vessel.
function Y.blocked(player)
    local k = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local b = boat()
    local ignore = {}
    if b then
        b:GetAttachedActors(ignore,true,true)
        for i, ref in ipairs(ignore) do ignore[i] = ref:get() end
        ignore[#ignore+1] = b
    end
    return k:BoxTraceSingleByProfile(player,G.at(-15500,0,0),G.at(15500,0,0),
        {X=25,Y=1000,Z=145},G.rot(),FName("TrashSpawner"),false,ignore,0,{},true,{},{},0)
end

function Y.update(worldId,player)
    if worldId ~= token or (site and (not site.world:IsValid() or site.world:GetAddress() ~= player:GetWorld():GetAddress()
        or not site.actors[1]:IsValid())) then site, previous, token = nil, nil, worldId end
    local pos = player:K2_GetActorLocation()
    if site and not nearby(pos,90000) then site.remove() site = nil end
    if not site and nearby(pos,75000) then
        local candidate = G.new(player:GetWorld())
        local ok, err = pcall(Y.build,candidate)
        if not ok then candidate.remove() error(err) end
        site, previous = candidate, nil
    end
    if not site then return end
    local status = Y.berth()
    if Y.blocked(player) then status = status .. "  /  CHECK LANE" end
    if status ~= previous then
        for _,sign in ipairs(site.signs) do sign:K2_SetText(FText(status)) end
        previous = status
    end
    return site
end

return Y

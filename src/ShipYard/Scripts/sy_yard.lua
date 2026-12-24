local G = require("sy_geometry")
local hangar = require("sy_hangar")
local boat = require("sy_boat")
local gates = require("sy_gates")
local salvage = require("sy_salvage")
local Y = {}
local site, token, retryAt

local function nearby(p, radius)
    return (p.X-470000)^2+(p.Y-86000)^2 < radius^2
end

function Y.berth()
    local b = boat()
    if not b then return "MAIN SHIP REQUIRED" end
    local p = b:K2_GetActorLocation()
    if math.abs(p.X-470000)>2700 or math.abs(p.Y-86000)>1000 or math.abs(p.Z)>850 then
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
        {X=25,Y=1820,Z=145},G.rot(),FName("TrashSpawner"),false,ignore,0,{},true,{},{},0)
end

local function assemble(s,install)
    salvage.plan(s)
    gates(s)
    hangar.build(s)
    install(s)
    s.flush()
    s.ready = true
end

function Y.update(worldId,player,install)
    local world = player:GetWorld()
    if worldId~=token or (site and (not site.world:IsValid()
        or site.world:GetAddress()~=world:GetAddress())) then
        if site and site.stopAnimation then site.stopAnimation() end
        site, token, retryAt = nil, worldId, nil
    end
    local pos = player:K2_GetActorLocation()
    if site and (not site.actors[1]:IsValid() or not nearby(pos,site.ready and 90000 or 150000)) then
        site.remove()
        site = nil
    end
    if not site then
        if not nearby(pos,135000) or (retryAt and os.clock()<retryAt) then return end
        site = G.new(world)
    end
    if not site.ready then
        local inRange = nearby(pos,75000)
        local ok,err
        if inRange then
            ok,err = pcall(assemble,site,install)
        else
            ok,err = pcall(site.prepare)
        end
        if not ok then
            site.remove()
            site,retryAt = nil,os.clock()+10
            error(err)
        end
        if not inRange then return end
    end
    site.blocked = Y.blocked(player)
    local signal = site.blocked and "stop" or (Y.berth()=="READY" and "ready" or "approach")
    if signal ~= site.signal then
        local color = signal=="stop" and {R=1,G=.025,B=.01,A=1}
            or signal=="ready" and {R=.03,G=1,B=.35,A=1} or {R=1,G=.46,B=.08,A=1}
        for _,lamp in ipairs(site.beacons) do lamp:SetLightColor(color,false) end
        site.signal = signal
    end
    return site
end

return Y

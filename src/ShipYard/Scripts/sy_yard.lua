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

-- Support points of the stock barge at the waterline and gunwale.
-- A rectangle around the bow would reject a tapered nose beside a
-- quay. Anchors, loose leads and player equipment are not the hull.
local hull={
    {-2172,560},{-2146,740},{-1106,760},{509,760},
    {1484,740},{1537,720},{1795,560},{1986,300},{2055,0}
}
-- One measurement for the work interlock and Rivet's guidance glass.
-- Positive clearances mean both ends / sides are within the work area.
local halfLength,halfWidth=4830,2030
local function measure(p,yaw)
    local x,y=p.X-470000,p.Y-86000
    local reading={x=x,y=y,yaw=yaw,gate=halfLength,quay=halfWidth}
    if math.abs(p.Z)>850 or math.abs(x)>halfLength or math.abs(y)>halfWidth then
        reading.outside="HULL OUTSIDE BAY"
    end
    local a=math.rad(yaw)
    local c,s=math.cos(a),math.sin(a)
    -- A hull exactly on a threshold must fit in both travel directions.
    if math.abs(c)<1e-12 then c=0 end
    if math.abs(s)<1e-12 then s=0 end
    -- Project both sides onto the 96 x 40 m basin. Allow 30 cm at the
    -- edge for rolling in place, without making heading a separate gate.
    for _,v in ipairs(hull) do
        local f,r=v[1],v[2]
        local gate=halfLength-(math.abs(x+c*f)+math.abs(s*r))
        local quay=halfWidth-(math.abs(y+s*f)+math.abs(c*r))
        if not reading.outside and (gate<0 or quay<0) then
            reading.outside=f>0 and "BOW OUTSIDE BAY" or "STERN OUTSIDE BAY"
        end
        if gate<reading.gate then
            reading.gate,reading.gateSide=gate,x+c*f<0 and -1 or 1
        end
        if quay<reading.quay then
            reading.quay,reading.quaySide=quay,y+s*f<0 and -1 or 1
        end
    end
    return reading
end

Y.envelope={length=halfLength,width=halfWidth,points=hull}

function Y.berth()
    local b = boat()
    if not b then return "MAIN SHIP REQUIRED" end
    local r=measure(b:K2_GetActorLocation(),b:K2_GetActorRotation().Yaw)
    if r.outside then return r.outside,nil,r end
    if not b.AnchorsDropped then return "LOWER ANCHORS",nil,r end
    local count = 0
    for _, a in ipairs(FindAllOf("VoyageAnchorComponent") or {}) do
        local owner = a:GetOwner()
        if owner:IsValid() and owner:GetAttachParentActor() == b and a.AnchorDropped then count = count+1 end
    end
    if count < 2 then return "WAIT FOR ANCHORS",nil,r end
    local v = b:GetVelocity()
    if v.X*v.X + v.Y*v.Y > 45*45 then return "WAIT FOR SHIP",nil,r end
    return "READY", b,r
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

-- The first actor holds the yard's mesh batches for its entire lifetime.
-- Native addresses (even a valid light handle) can be reused after travel.
local function live(s,world)
    local holder=s.actors[1]
    return s.world:IsValid() and s.world:GetAddress()==world:GetAddress()
        and holder:IsValid() and holder:GetFName():ToString()==s.holderName
end

function Y.update(worldId,player,install)
    local world = player:GetWorld()
    if worldId~=token or (site and not live(site,world)) then
        -- Unreal owns teardown on travel. Only stop effects and destroy
        -- actors when streaming out of a yard in the current world.
        site, token, retryAt = nil, worldId, nil
    end
    local pos = player:K2_GetActorLocation()
    if site and not nearby(pos,site.ready and 90000 or 150000) then
        site.remove()
        site = nil
    end
    if not site then
        if not nearby(pos,135000) or (retryAt and os.clock()<retryAt) then return end
        site = G.new(world)
        site.holderName=site.actors[1]:GetFName():ToString()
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

-- Transient positional SFX. The game supplies the recordings, spatial
-- panning and SFX bus. Apply distance gain exactly once, at the listener.
local G=require("sy_geometry")

local function asset(name)
    local path="/Game/"..name.."."..name:match("[^/]+$")
    local a=StaticFindObject(path)
    if not a or not a:IsValid() then a=LoadAsset(path) end
    if a and a:IsValid() then return a end
end

local function level(pc,at,gain,range)
    if not pc or not pc:IsValid() or not pc.PlayerCameraManager:IsValid() then return 0 end
    local p=pc.PlayerCameraManager:GetCameraLocation()
    local dist=math.sqrt((at.X-p.X)^2+(at.Y-p.Y)^2+(at.Z-p.Z)^2)
    -- Full level across the service counter, then ease out to silence.
    local t=math.min(1,math.max(0,(dist/(range or 7500)-.16)/.84))
    return gain*(1-t*t*(3-2*t))
end

return function(anchor)
    local api=StaticFindObject("/Script/Engine.Default__GameplayStatics")
    local pc=FindFirstOf("PlayerController")
    local space
    local voices,names={},{}
    local mix={voices=voices}

    -- Auto-destroyed one-shots can leave a handle whose address has
    -- since been reused. Never adjust a different sound at that address.
    function mix.current(id)
        local c=voices[id]
        if c and c:IsValid() and c:GetFName():ToString()==names[id] and c:IsPlaying() then return c end
        voices[id],names[id]=nil,nil
    end

    function mix.stop(id,immediate)
        local c=mix.current(id)
        voices[id],names[id]=nil,nil
        if c then
            if immediate then c:Stop() else c:FadeOut(.075,0,0) end
        end
    end

    function mix.clear()
        for id in pairs(voices) do mix.stop(id,true) end
    end

    function mix.play(id,at,name,gain,pitch,range)
        mix.stop(id)
        local volume=level(pc,at,gain,range)
        if volume<=0 or not anchor:IsValid() then return false end
        if not space or not space:IsValid() then
            space=asset("Audio/Shares/Attenuations/Aten_Gen/SAT_Gen_DirectionalOnly")
        end
        local sound=asset(name)
        if not sound then return false end
        local c=api:SpawnSoundAtLocation(anchor,sound,at,G.rot(),volume,pitch or 1,0,space,nil,true)
        if not c or not c:IsValid() then return false end
        voices[id],names[id]=c,c:GetFName():ToString()
        return true
    end

    function mix.track(id,at,gain,pitch,range)
        local c=mix.current(id)
        if not c then return false end
        local volume=level(pc,at,gain,range)
        if volume<=0 then mix.stop(id) return false end
        c:K2_SetWorldLocation(at,false,{},true)
        c:SetVolumeMultiplier(volume)
        if pitch then c:SetPitchMultiplier(pitch) end
        return true
    end
    return mix
end

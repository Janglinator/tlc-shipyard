-- Exercise positional tracking and stale auto-destroyed one-shot handles.
local function yes() return true end
local function at(x) return {X=x,Y=0,Z=0} end
local ear={IsValid=yes,GetCameraLocation=function() return at(0) end}
local listener={IsValid=yes,PlayerCameraManager=ear}
local api={IsValid=yes}
function api:SpawnSoundAtLocation(_,_,pos,_,volume,pitch,_,space,_,auto)
    assert(auto and space:IsValid())
    return {IsValid=yes,name="Audio_1",playing=true,volume=volume,pitch=pitch,pos=pos,
        GetFName=function(c) return {ToString=function() return c.name end} end,
        IsPlaying=function(c) return c.playing end,
        FadeOut=function(c) c.faded=true end,Stop=function(c) c.playing=false end,
        K2_SetWorldLocation=function(c,v) c.pos=v end,
        SetVolumeMultiplier=function(c,v) c.volume=v end,
        SetPitchMultiplier=function(c,v) c.pitch=v end}
end
local env=setmetatable({
    require=function() return {rot=function() end} end,
    FindFirstOf=function() return listener end,StaticFindObject=function() return api end
},{__index=_G})
local sound=assert(loadfile("src/ShipYard/Scripts/sy_audio.lua","t",env))()
local mix=sound(api)
assert(not mix.play("rail",at(7500),"Audio/test",1))
assert(mix.play("rail",at(0),"Audio/test",.6,.9))
local c=mix.current("rail")
assert(c.volume==.6 and c.pitch==.9 and mix.track("rail",at(4350),.6,1.12))
assert(math.abs(c.volume-.3)<.001 and c.pitch==1.12 and c.pos.X==4350)
assert(not mix.track("rail",at(7501),.6,1.12) and c.faded)
assert(mix.play("arm",at(0),"Audio/test",.4))
local other=mix.current("arm")
other.name="Audio_2"
assert(not mix.track("arm",at(100),1,1) and other.pos.X==0)
assert(mix.play("roller",at(0),"Audio/test",.5))
local roller=mix.current("roller")
mix.clear()
assert(other.playing and not other.faded and not roller.playing and not next(mix.voices))
print("Checked single attenuation, follow, range fade, recycled components and shutdown")

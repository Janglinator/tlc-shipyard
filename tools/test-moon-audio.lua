-- Native playback and range attenuation have their own sy_audio test.
-- Exercise the moving shutter, both handoffs and the interlock here.
local pool={boat={offset=0},math={},shell={}}
function pool.boat:GetTransform() return self.offset end
function pool.math:TransformLocation(offset,p) p.X=p.X+offset return p end
local mix={voices={}}
local voices=mix.voices
local opened,played=0,0
function mix.stop(id) voices[id]=nil end
function mix.clear() for id in pairs(voices) do mix.stop(id) end end
function mix.play(id,at,path,gain,pitch,range)
    played=played+1
    assert(path:match("^Audio/SFX/") and gain>0 and pitch>0 and range>0)
    voices[id]={path=path,at=at,gain=gain,pitch=pitch}
    return true
end
function mix.track(id,at,gain,pitch)
    local v=voices[id]
    if not v then return false end
    v.at,v.gain,v.pitch=at,gain,pitch
    return true
end
local env=setmetatable({require=function(name)
    if name=="sy_moon_shaft" then return {x=10,y=50,rx=150,ry=120} end
    assert(name=="sy_audio")
    return function(anchor)
        assert(anchor==pool.shell)
        opened=opened+1
        return mix
    end
end},{__index=_G})
local audio=assert(loadfile("src/ShipYard/Scripts/sy_moon_audio.lua","t",env))()
local function tick(t) audio.update(pool,t) assert(pool.audio) end
local function hearing(id,part) assert(voices[id] and voices[id].path:find(part)) end

for _,start in ipairs({0,1}) do
    audio.build(pool)
    for i=1,10 do tick(start) end
    assert(opened==0 and played==0)
    audio.remove(pool)
end
audio.build(pool)
tick(0)
tick(.02)
hearing("release","Hydraulics")
hearing("drive","Blast_Open")
local start=voices.drive.pitch
tick(.23)
assert(played==2 and voices.drive.pitch>start and voices.drive.at.X==85)
tick(.45)
tick(.47)
hearing(1,"Impact")
hearing("drive","Moving_02")
hearing("release","OpenStart")
tick(.87)
tick(.9)
assert(not voices.drive and not voices.release)
hearing(2,"OpenStop")
tick(1)
hearing(3,"Ladder_Metal")
assert(voices[3].at.Y==-60)
pool.boat.offset=420
for i=1,20 do tick(1) end
assert(voices[3].at.X==430 and played==7)

tick(.97)
assert(not next(voices))
tick(.90)
tick(.88)
hearing(3,"Ladder_Metal")
hearing("drive","Moving_01")
hearing("release","CloseStart")
tick(.48)
tick(.45)
hearing(2,"CloseStop")
hearing("drive","Blast_Close")
tick(0)
hearing(1,"Blast_Close_Stop")
assert(not voices.drive and not voices.release and played==14)

-- A player steps onto a moving cover. Reverse the motor without
-- falsely triggering either end-stop or releasing a seated latch.
tick(.04)
tick(.46)
tick(.5)
tick(.76)
tick(.75)
hearing("drive","Moving_01")
assert(not voices.release and not voices[1] and not voices[2])
audio.remove(pool)
assert(not next(voices) and not pool.audio)
audio.update(pool,.6)
assert(not next(voices))
print("Moonpool sounds follow both strokes, reversals, terminal tails and teardown")

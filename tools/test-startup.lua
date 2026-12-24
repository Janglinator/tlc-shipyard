-- Check the commissioning sequence at the audio and light boundaries.
-- Run with Lua 5.4 from the repository root. No game or profile needed.
local function noop() end
local function valid() return true end
local calls,live,pitch={},{},0
local mix={}
function mix.play(id) calls[id]=(calls[id] or 0)+1 live[id]=true end
function mix.track(id,_,gain,multiplier)
    assert(gain>0 and multiplier>=pitch)
    pitch=multiplier
    return live[id]
end
function mix.stop(id) live[id]=nil end
function mix.clear() live={} end
local G={at=function(x) return {X=x} end,rot=noop}
local function component()
    return {IsValid=valid,SetLightColor=noop,SetSpecularScale=noop,SetCastShadow=noop,
        GetOwner=function(self) return self end,SetActorHiddenInGame=noop,
        SetIntensity=function(self,v) self.value=v end,
        K2_SetActorLocation=function(self,p) self.x=p.X end,
        SetActorScale3D=function(self,p) self.width=100*p.X end,
        SetVectorParameterValue=noop,CreateDynamicMaterialInstance=function(self) return self end}
end
local env=setmetatable({StaticFindObject=component,FName=tostring,
    require=function(name)
        if name=="sy_geometry" then return G end
        if name=="sy_audio" then return function() return mix end end
        error(name)
    end},{__index=_G})
local startup=assert(loadfile("src/ShipYard/Scripts/sy_startup.lua","t",env))()
local hall=assert(loadfile("src/ShipYard/Scripts/sy_powerhall.lua","t",env))()
local s={actors={},mesh=noop,label=noop,solid=noop,light=component}
function s.moving() return nil,function(x) s.index=x end end
function s.part()
    s.fill=component()
    s.fill.StaticMeshComponent=component()
    return s.fill
end
startup(s)
hall.build(s)
s.online=false
local function tick(frame,wh,feeding)
    s.feeding,s.wired=feeding,feeding
    s.indicate(true,wh,false)
    s.powerFrame(frame/60,1/60)
    assert(math.abs(s.fill.x-.5*s.fill.width+465)<.001)
    assert(math.abs(s.fill.x+.5*s.fill.width-s.index)<.001)
end
tick(0,225,false)
assert(s.needle==225 and not next(calls))
for i=1,300 do tick(i,225+math.floor(i/8)*6,true) end
assert(calls.charge==1 and live.charge and pitch>1)
for i=301,380 do tick(i,447,false) end
assert(not live.charge and s.needle==447)
for i=381,1200 do tick(i,math.min(1000,447+math.floor((i-380)/8)*6),true) end
assert(calls.charge==2 and not live.charge and calls.full==1 and pitch>1.7 and s.needle==1000)

local near,far=component(),component()
s.circuit(near,0,-4000,530,100)
s.circuit(far,4000,1000,2720,100)
s.last=21
s.energize({})
s.online=true
for i=0,300 do
    s.powerFrame(21+i/60,1/60)
    if i==60 then assert(near.value>40 and far.value<20) end
end
assert(near.value>99 and far.value>99)
s.stopPower()
assert(not next(live))
local restored={actors={},last=0}
startup(restored)
restored.energize({})
for i=0,300 do restored.powerFrame(i/60,1/60) end
for i=1,6 do assert(calls[i]==1) end
print("Checked lit fill, charging pitch, disconnect, full relay, staggered lights and six startup cues")

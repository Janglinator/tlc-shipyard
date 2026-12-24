-- Idle acting for the lead carriage. Angles in degrees, distances in cm.
-- Each envelope anticipates, holds and releases on the same game clock
-- as the cue list. No scheduled callbacks survive a change of job.
local I={}
local function ease(x)
    x=math.min(1,math.max(0,x))
    return x*x*x*(10+x*(-15+6*x))
end
local function beat(t,a,b,c,d)
    return ease((t-a)/(b-a))*(1-ease((t-c)/(d-c)))
end

-- Lift the inspection lamp in a wide arc, waggle twice, wink, then fold.
local function wave(t)
    local up=beat(t,.10,.77,2.05,2.87)
    local wag=beat(t,.68,.94,.94,1.27)+.78*beat(t,1.29,1.55,1.55,1.90)
    local hop=beat(t,0,.54,1.90,2.85)
    return {z=76*hop+18*wag,bank=3*up-2*wag,roll=16*up-7*wag,
        wave=48*up+26*wag,raise=54*up+47*wag,light=up+.65*wag,
        pitch=7*hop-14*beat(t,1.83,2.06,2.10,2.49),shut=beat(t,1.84,1.98,2,2.18)}
end

-- The socket appears to stick twice. Rivet watches it break free and
-- looks back at the operator as if the whole thing was intentional.
local function ratchet(t)
    local watch=beat(t,0,.63,2.34,3.04)
    local lift=beat(t,.24,.88,2.20,3.08)
    local jam=beat(t,.83,.99,1,1.19)+beat(t,1.25,1.41,1.43,1.62)
    local release=beat(t,1.71,1.99,2,2.56)
    return {z=61*lift+48*release,focus=watch,yaw=-60,pitch=-4,roll=-18*watch+24*release,
        bank=-3*lift+4*release,shut=.34*watch+.55*release,
        out=55*lift+10*jam+39*release,elbow=90*lift+34*release,
        turn=-18*lift-16*jam-40*release,curl=18*lift+16*jam+35*release}
end

-- A cautious double take, then a sideways slide for a second opinion.
local function peek(t,side)
    local first=beat(t,0,.31,.35,.70)
    local slide=beat(t,.64,1.46,2.34,3.35)
    local lean=beat(t,.54,1.25,2.12,2.73)
    local bounce=beat(t,1.35,1.55,1.60,2)
    return {x=side*(154*slide+8*bounce),z=25*first+124*slide-20*bounce,
        bank=side*(-3*lean+5*bounce+2*beat(t,2.36,2.78,2.88,3.32)),
        yaw=side*(32*first+43*lean-55*slide),pitch=10*first-11*lean,
        roll=side*(12*first-23*lean),shut=.55*beat(t,1.43,1.76,2.03,2.27),
        out=42*lean,raise=27*lean,wave=27*lean}
end

-- Two pressure hitches, a compressed pause, then the relief valve lets go.
local function sneeze(t)
    local inhale=beat(t,0,.53,.55,.87)+1.6*beat(t,.79,1.40,1.53,1.91)
    local blast=beat(t,1.48,1.82,2.03,2.44)
    local recoil=beat(t,1.85,2.17,2.20,2.94)
    return {z=93*inhale+59*recoil,bank=-2*inhale+4*blast-3*recoil,
        pitch=22*inhale-47*blast+14*recoil,roll=-8*inhale+15*blast,
        raise=19*inhale+9*blast,wave=16*inhale+60*blast,
        out=64*blast,elbow=44*inhale-22*blast,curl=12*inhale-29*blast,
        shut=.27*inhale+.98*beat(t,1.46,1.63,2.02,2.31)+.6*beat(t,2.37,2.50,2.52,2.72)}
end

-- Nods off halfway through a lift. The catch snaps home and both tools
-- fly up. A slow, measured return follows the embarrassed glance.
local function doze(t,side)
    local sleepy=beat(t,.18,1.72,2.07,2.43)
    local nod=beat(t,.38,.77,.80,1.13)
    local jolt=beat(t,2.05,2.50,2.57,3.64)
    local scan=beat(t,2.49,2.78,2.79,3.11)-beat(t,2.91,3.22,3.23,3.61)
    return {z=65*beat(t,0,.52,.57,1.80)+176*jolt,
        focus=sleepy,yaw=0,pitch=-61,nod=-13*nod+28*jolt,
        roll=side*(21*sleepy-10*jolt),bank=3*sleepy-3*jolt,glance=side*31*scan,
        raise=49*jolt,wave=53*jolt,out=54*jolt,elbow=69*jolt,curl=27*jolt-22*sleepy,
        shut=.32*nod+sleepy}
end

-- A temperamental lamp flickers. Follow its rise, peer at it, give the
-- joint a brisk shake, then look away once the light holds steady.
local function lamp(t)
    local inspect=beat(t,.14,.76,2.73,3.39)
    local sweep=beat(t,.36,1.16,2.23,3.27)
    local tap=beat(t,1.40,1.56,1.58,1.83)+beat(t,1.84,2.01,2.02,2.27)
    local glow=beat(t,0,.10,.19,.32)+beat(t,.70,.86,.88,1.05)+beat(t,2.05,2.19,2.86,3.32)
    return {z=42*sweep,focus=inspect,yaw=54,pitch=-37+27*sweep+17*tap,
        roll=17*inspect-21*tap,raise=54*sweep+22*tap,wave=43*sweep+21*tap,
        light=2.2*glow,shut=.48*beat(t,.90,1.21,1.86,2.19)+beat(t,2.19,2.30,2.33,2.54)}
end

local shows={
    {"wave",2.92,wave,{{0,"lift"},{.21,"flip"},{.75,"peek"},{1.37,"click"},{1.89,"blink"},{2.22,"fold"}}},
    {"ratchet",3.19,ratchet,{{.08,"peek"},{.38,"flip"},{.91,"ratchet"},{1.35,"ratchet"},{1.84,"rattle"},{2.52,"fold"}}},
    {"peek",3.40,peek,{{.03,"peek"},{.68,"slide"},{1.45,"brake"},{1.72,"blink"},{2.51,"slide"},{3.26,"brake"}}},
    {"sneeze",3.03,sneeze,{{.10,"lift"},{.87,"lift"},{1.48,"blink"},{1.67,"hiss"},{1.89,"rattle"},{2.48,"blink"}}},
    {"doze",3.77,doze,{{.03,"lift"},{.72,"droop"},{1.54,"dip"},{2.14,"snap"},{2.64,"peek"},{3.06,"peek"},{3.42,"fold"}}},
    {"lamp",3.46,lamp,{{.04,"click"},{.42,"flip"},{.80,"click"},{1.53,"ratchet"},{1.98,"ratchet"},{2.14,"click"},{2.92,"fold"}}}
}

-- A private shuffle bag avoids disturbing the game's random stream.
local function random(d)
    d.seed=d.seed*16807%2147483647
    return d.seed/2147483647
end
local function choose(d)
    local bag=d.bag
    if #bag==0 then
        for i=1,#shows do bag[i]=shows[i] end
    end
    local i=1+math.floor(random(d)*#bag)
    if not d.previous then i=1
    elseif bag[i]==d.previous then i=i%#bag+1 end
    d.previous=table.remove(bag,i)
    d.side=random(d)<.5 and -1 or 1
    return d.previous
end

local function stop(d)
    d.show,d.gesture,d.nextShow,d.cue=nil,nil,nil,nil
end

function I.sample(d,time,near)
    if not near then stop(d) return end
    if not d.seed then
        d.seed=math.floor(time*100000)%2147483646+1
        d.bag={}
    end
    if not d.show then
        d.nextShow=d.nextShow or time+3
        if time<d.nextShow then return end
        d.show=choose(d)
        d.gesture,d.started,d.beat=d.show[1],time,1
    end
    local t=time-d.started
    if t>=d.show[2] then
        stop(d)
        d.nextShow=time+2.8+1.6*random(d)
        return
    end
    -- Skip expired cues after a hitch. A paused game cannot repeat a beat.
    local cues=d.show[4]
    while cues[d.beat] and cues[d.beat][1]<=t do
        local cue=cues[d.beat]
        if t-cue[1]<.14 then d.cue=cue[2] end
        d.beat=d.beat+1
    end
    return d.show[3](t,d.side)
end

-- The job owns translation and gaze immediately. The free joints ease
-- back to their service positions even if interrupted halfway through.
function I.apply(d,time,g)
    if d.phase~="idle" then stop(d) end
    if g then
        d.release=nil
        d.flair=g
    elseif d.flair then
        d.release=d.release or time
        local w=1-ease((time-d.release)/.45)
        if w==0 then d.flair=nil
        else
            g={}
            for name,v in pairs(d.flair) do g[name]=v*w end
            if d.flair.focus then g.yaw,g.pitch=d.flair.yaw,d.flair.pitch end
        end
    end
    d.wave=g and g.wave or 0
    d.curl=g and g.curl or 0
    d.turn=g and g.turn or 0
    d.out=g and g.out or 0
    d.elbow=g and g.elbow or 0
    d.light=g and g.light or 0
    d.boom=d.neutralBoom+(g and g.raise and -g.raise or 0)
    if g then d.lens=math.max(.06,d.lens*(1-(g.shut or 0))) end
    return g
end
return I

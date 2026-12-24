-- Deterministic poses in seconds. This module has no game or save access.
local M={}
M.__index=M
local function clamp(t) return math.min(1,math.max(0,t)) end
local function ease(t)
    t=clamp(t)
    return t*t*(3-2*t)
end
local function lerp(a,b,t) return a+(b-a)*t end
function M.new()
    return setmetatable({phase="offline",slide=0,look=0,angle=-57,bend=-58,reach=0,arc=false,lens=0},M)
end
function M:resume()
    self.phase="idle"
    self.angle,self.bend=24,-68
end
function M:start(kind,time,target)
    self.phase,self.since,self.target=kind,time,target or 1
    self.from=self.slide
    self.initial,self.wrist=self.angle,self.bend
    self.short=false
end
function M:step(time,heading,look,clear)
    if self.phase=="offline" then return self end
    if self.phase=="idle" and heading and heading~=self.heading then
        self:start("inspect",time,heading)
    elseif (self.phase=="install" or self.phase=="inspect") and not heading then
        self:start("retract",time)
    end
    self.heading=heading
    local age=time-(self.since or time)
    local phase=self.phase
    self.arc,self.reach,self.lens=false,0,1
    local aim=math.max(-1,math.min(1,look))
    if phase=="wake" then
        self.lens=age<1.1 and (.52+.47*math.sin(28*age)) or 1
        self.angle=lerp(self.initial,24,ease(age/1.3))
        self.bend=lerp(self.wrist,-68,ease(age/1.3))
        if age>=4 or (age>=1.4 and not heading) then self.phase="idle"
        elseif age>=1.4 then self:start("inspect",time,heading) end
    elseif phase=="inspect" then
        local sweep=math.sin(math.pi*clamp(age/2.6))
        self.slide=lerp(self.from,0,ease(age/2.6))+self.target*76*sweep
        self.angle=24-23*sweep
        self.bend=-68+45*sweep
        aim=lerp(aim,self.target*math.sin(age*2),sweep)
        if age>=2.6 then self.phase="idle" end
    elseif phase=="install" then
        if not clear then self.short=true end
        local lift=ease(age/1.15)
        local extend=ease((age-.65)/.85)*(1-ease((age-3.2)/.65))
        self.slide=lerp(self.from,82*self.target,lift)
        self.reach=self.short and 0 or extend
        self.angle=lerp(self.initial,9,lift)-extend*15
        self.bend=lerp(self.wrist,-36,lift)+extend*(26+6*math.sin(11*age))
        self.arc=age>=1.5 and age<3.15
        aim=self.target*.74
        if age>=4.95 then self.slide=0 self:resume()
        elseif age>=3.85 then self:start("retract",self.since+3.85) end
    elseif phase=="retract" then
        local t=ease(age/1.1)
        self.slide=self.from*(1-t)
        self.angle=lerp(self.initial,24,t)
        self.bend=lerp(self.wrist,-68,t)
        if age>=1.1 then self.phase="idle" end
    else
        self.slide,self.angle,self.bend=0,24,-68
    end
    local dt=math.max(0,time-(self.last or time))
    self.last=time
    self.look=lerp(self.look,aim,1-math.exp(-4*dt))
    return self
end
return M

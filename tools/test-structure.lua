local paid,slot,obstruction,fail=false,0,nil,false
local created,removed=0,0
local S={check=function()return true end,hull=function()return "Step"end,
    read=function()return slot end,set=function(k,n)assert(k=="Step" and not fail) slot=n end}
local a
local step={build=function()
        created=created+1
        a={on=true,IsValid=function()return true end}
        return a
    end,
    visible=function(actor,on)actor.on=on return true end,
    remove=function(actor)actor.on=false removed=removed+1 return true end,
    blocker=function()return obstruction end}
local K={list={{stock=0}}}
local F=assert(loadfile("src/ShipYard/Scripts/sy_fit.lua"))()
local game={HasPendingSaveGame=function(self)return self.saving end}
local hit,blocked
local deps={sy_step=step,sy_fit=F,sy_policy={},sy_state=S,sy_catalog=K,
    sy_boat=function()return "ship" end,
    sy_mount={fixtureBlocked=function(_,_,w,h,d)
        assert(w==40 and h==19 and d==45)
        return blocked
    end,target=function(h,pc,ignore)
        assert(h=="ship" and pc==game)
        assert(ignore==(slot~=0 and a or nil))
        return hit,"No hull"
    end},
    sy_storage={resolve=function()return nil end,mark=function()return paid and 1 or 0 end}}
local env=setmetatable({require=function(n)return deps[n]end,
    FindFirstOf=function()return game end},{__index=_G})
local function reload()return loadfile("src/ShipYard/Scripts/sy_structure.lua","t",env)()end
local H=reload()
local function aim(i)
    hit=F.station(i)
    hit.x,hit.pitch=hit.x+23,90
    return H.target("ship",game)
end
assert(not H.entitled("ship") and not aim(3) and not H.place("ship",{}))
paid=true
blocked=true
assert(not aim(3) and not H.place("ship",hit))
blocked=false
assert(H.page("ship",{},"apply",K.list):find("Build") and not H.place("shore",{}))
assert(slot==0 and created==0)
local m=aim(3)
assert(m.index==3 and m.old==0 and m.x==F.station(3).x)
hit.pitch=0
assert(not H.target("ship",game))
hit.pitch,hit.z=90,hit.z+30
assert(not H.target("ship",game))
hit.z,hit.y=hit.z-30,0
assert(not H.target("ship",game))
hit=nil
assert(not H.place("ship",m))
aim(4)
assert(not H.place("ship",m))
aim(3)
game.saving=true
assert(not H.place("ship",m))
game.saving=false
assert(H.place("ship",m) and not H.place("ship",m))
assert(slot==3 and created==1 and a.on)
H=reload()
H.sync("ship")
H.sync("ship")
assert(created==2 and a.on)
assert(H.location("ship")==3 and not aim(4))
local stow=aim(3)
obstruction="Workbench"
local ok,msg=H.place("ship",stow)
assert(not ok and msg:find("Port 3 / Workbench") and a.on)
obstruction=nil
assert(H.page("ship",{},"apply",K.list):find("stow"))
assert(slot==3 and removed==0)
fail=true
assert(not H.place("ship",stow))
assert(a.on and slot==3)
fail=false
assert(H.place("ship",stow) and not H.place("ship",stow))
assert(not a.on and slot==0 and removed==1)
H.sync("ship")
assert(created==2 and removed==1)
fail=true
assert(not H.place("ship",aim(12)) and created==3 and removed==2 and slot==0)
print("Service step Build placement, support, eligibility, rollback, stow and reload passed")

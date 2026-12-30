-- Exercise the starter on fake native components. No save or game required.
local data,save,fault,starts={Switch=1,Rail=1,Engineering=0,Charge=990,Level=0},false,false,0
local state={
    read=function(k) return data[k] or 0 end,
    set=function(k,v)
        assert(not fault,"Write rejected")
        data[k]=v
    end
}
local function yes() return true end
local function no() return false end
local room={IsValid=yes,GetAddress=function() return 1 end}
local pl={K2_GetActorLocation=function() return {X=470000,Y=86000,Z=202} end}
local actor={IsValid=yes,IsActorBeingDestroyed=no,GetWorld=function() return room end,
    K2_GetActorLocation=function() return {X=469958,Y=81555,Z=100} end,
    DestructibleObjectComponent={}}
local function cell(wh)
    return {IsValid=yes,GetOwner=function() return actor end,GetAddress=function(self) return self end,
        GetShareableResourceAmount=function() return wh end,GetResourceAmount=function() return wh end,
        RemoveResource=function(self,_,n,mode)
            self.requests=(self.requests or 0)+1
            -- This player's efficiency halves ordinary consumption.
            wh=wh-n*((mode==0 or self.partial) and .5 or 1)
            self.mode=mode
            return true
        end,
        ForceAddResource=function(_,_,n) wh=wh+n end}
end
local a,b=cell(3),cell(50)
local x={Port={ResourceType=0},IsValid=yes,IsSocketConnected=yes,
    GetReachableModules=function(_,list)
        list[1]={get=function() return a end}
        list[2]={get=function() return b end}
    end}
local cable={IsValid=yes,IsActorBeingDestroyed=no,IsConnected=yes,ForcedFlow=0,
    CachedSocketA=x,CachedSocketB={IsValid=yes,GetAddress=function()return 4 end}}
x.GetAddress=function() return 3 end
x.ConnectionCable={get=function()return cable end}
local lever={IsValid=yes,IsActorBeingDestroyed=no,GetAddress=function() return 2 end,
    IsOn=function(l) return l.on end,ToggleInteract=function(l,v) l.live=v end,
    SetValue=function(l,v,instant)
        assert(not l.IsLocked and v==0 and instant)
        l.on=false
    end,
    TurnOFF=function(l) l.lowering=true end,TurnON=function(l) l.on=true end}
actor.ModuleComponent={IsValid=yes,Sockets={x},SetReceiveResourcesState=function(_,v) assert(not v) end}
actor.ChildActor_Lever={IsValid=yes,ChildActor=lever}
local env=setmetatable({
    require=function(id)
        if id=="sy_state" then return state end
        if id=="sy_repair" then return {update=function()end} end
    end,
    FindFirstOf=function() return {IsValid=yes,HasPendingSaveGame=function() return save end} end,
    FindAllOf=function() return {actor} end
},{__index=_G})
local inlet=assert(loadfile("src/ShipYard/Scripts/sy_inlet.lua","t",env))()
local function yard() return {world=room,animate=function() starts=starts+1 end} end
local s=yard()
local t=0
local function tick() t=t+.12 inlet.update(s,pl,t,.12) end
save=true
tick()
assert(data.Charge==990)
save=false
tick()
assert(data.Charge==990 and not s.released,"Engineering interlock")
assert(cable.ForcedFlow==0)
data.Engineering=1
tick()
assert(data.Charge==996 and a:GetResourceAmount()==0 and b:GetResourceAmount()==47)
assert(cable.ForcedFlow==50,"Flow into A")
assert(not lever.on and not lever.live)
x.IsSocketConnected=no
tick()
assert(not s.feeding and data.Charge==996)
assert(cable.ForcedFlow==0,"Release the disconnected cable")
x.IsSocketConnected=yes
fault=true
assert(not pcall(tick))
fault=false
tick()
assert(s.feedFault and data.Charge==996 and b:GetResourceAmount()==47)
s=yard()
lever.on=true
tick()
tick()
assert(data.Charge==1000 and b:GetResourceAmount()==43)
assert(cable.ForcedFlow==0)
assert(lever.lowering and not s.released and data.Level==0)
for i=1,3 do tick() end
assert(not lever.on and lever.IsLocked and not s.released and data.Level==0)
tick()
assert(s.released and lever.live)
actor.ChildActor_Lever.IsValid=no
tick()
assert(not s.released and not lever.on)
actor.ChildActor_Lever.IsValid=yes
tick()
assert(s.released and lever.live)
lever:TurnON()
tick()
tick()
assert(data.Level==1 and starts==1 and not lever.live and b:GetResourceAmount()==43)
assert(a.mode==2 and b.mode==2,"Use transfer even on a character with efficiency perks")
print("Checked upstream debits, save guard, disconnect, rollback, stale lever, streaming and one startup")

-- A streamed outlet can restore its saved target after the initial lock.
s=yard()
data.Level,data.Charge,lever.on=0,381,false
x.IsSocketConnected=no
for i=1,6 do tick() end
assert(lever.IsLocked)
lever.on=true
tick()
assert(not lever.on and lever.IsLocked and not lever.live and data.Charge==381)
x.IsSocketConnected=yes

-- A bad supplier must not disable a replacement behind the same extender.
s=yard()
data.Level,data.Charge,lever.on=0,0,false
a,b=cell(1500),cell(2400)
a.partial,b.partial=true,true
tick()
tick()
assert(data.Charge==0 and a:GetResourceAmount()==1500 and b:GetResourceAmount()==2400)
assert(s.refused and not s.feedFault and a.requests==1 and b.requests==1)
assert(cable.ForcedFlow==0)
cable.CachedSocketA,cable.CachedSocketB=cable.CachedSocketB,cable.CachedSocketA
b=cell(1050)
tick()
assert(data.Charge==6 and b:GetResourceAmount()==1044 and a.requests==1)
assert(cable.ForcedFlow==-50,"Flow into B")
save=true
tick()
assert(cable.ForcedFlow==0 and data.Charge==6)
save=false
cable.ForcedFlow=12
x.IsSocketConnected=no
tick()
assert(not s.refused and not s.feeding)
a.partial=false
x.IsSocketConnected=yes
for i=1,180 do tick() end
assert(data.Charge==1000 and a:GetResourceAmount()==506 and b:GetResourceAmount()==1044)
assert(s.released and not s.feedFault and not s.feeding)
assert(cable.ForcedFlow==12,"Preserve foreign overrides")
print("Checked partial refunds, supplier replacement, reconnection and 1 kWh cap")

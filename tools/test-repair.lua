-- Native repair ownership and save migration without any Voyage assets.
local flags,actors,spawns,damage={},{},0,0
local function yes() return true end
local function nop() end
local function at(x,y,z) return {X=x,Y=y,Z=z} end
local world={GetAddress=function() return 42 end}
local function item(id,title)
    return {Name=title,IsValid=yes,GetClass=nop,GetAddress=function(self) return self end,
        GetFName=function() return {ToString=function() return id end} end}
end
local stock=item("array","Communications Array")
local function module(p,hp)
    local c={ItemAsset=stock,IsValid=yes,hp=hp,GetDurability=function(self) return self.hp end,
        GetMaxDurability=function() return 100 end,IsBroken=function(self) return self.hp==0 end,
        Repair=function(self,n) self.hp=self.hp+n end}
    local d={Health=hp,TakeDamage=function(self,n,forced)
        assert(forced and n==100)
        damage=damage+1
        self.Health=0
        c.hp=0
    end}
    local function component(name)
        local part={GetFName=function() return {ToString=function() return name end} end,
            SetHiddenInGame=function(self,hidden,propagate)
                assert(not propagate,"Keep child effects active")
                self.hidden=hidden
            end}
        return {get=function() return part end}
    end
    local mesh,smoke,sparks=component("StaticMesh"),component("SmokeDamageFX"),component("Sparks")
    return {ModuleComponent=c,DestructibleObjectComponent=d,IsValid=yes,
        mesh=mesh:get(),smoke=smoke:get(),sparks=sparks:get(),
        IsActorBeingDestroyed=function(self) return self.destroyed end,
        K2_DestroyActor=function(self) self.destroyed=true end,
        SetActorScale3D=function(self,v) self.scale=v end,
        K2_GetComponentsByClass=function(_,class)
            if class.id=="/Script/Niagara.NiagaraComponent" then return {smoke,sparks} end
            assert(class.id=="/Script/Engine.MeshComponent")
            return {mesh}
        end,
        GetWorld=function() return world end,K2_GetActorLocation=function() return p end}
end
function world:SpawnActor(_,p)
    spawns=spawns+1
    local a=module(p,0)
    actors[#actors+1]=a
    return a
end
local deps={sy_geometry={at=at,rot=nop},sy_state={
    set=function(k,v) flags[k]=v end,read=function(k) return flags[k] or 0 end}}
local env=setmetatable({require=function(n) return assert(deps[n]) end,
    FName=tostring,FText=tostring,
    StaticConstructObject=function(_,owner,id,mask,_,_,_,template)
        assert(owner.ModuleComponent.ItemAsset==stock and template==stock and mask==0x40)
        return item(id,template.Name)
    end,
    FindAllOf=function() return actors end,StaticFindObject=function(id) return {IsValid=yes,id=id} end},{__index=_G})
local r=assert(loadfile("src/ShipYard/Scripts/sy_repair.lua","t",env))()
local motion=assert(loadfile("src/ShipYard/Scripts/sy_motion.lua","t",
    setmetatable({require=function() return {} end},{__index=_G})))()
local outlet=module({},100)
local function yard(online)
    local s={actors={},world=world,inlet=outlet,motion=motion.new(),mesh=nop,part=nop,solid=nop,
        label=function(x) assert(x==917,"Legacy quay label") end,
        light=function() return {SetLightColor=nop,SetIntensity=nop,SetSpecularScale=nop} end}
    r.build(s)
    r.update(s,online)
    local actor=s.drives.Rail.actor
    return s,actor and actor.ModuleComponent,s.drives.Engineering.actor.ModuleComponent
end
local unrelated=module(at(530,-2730,100),100)
actors={unrelated}
local s,a,b=yard(false)
assert(spawns==2 and damage==1 and not flags.Switch and not flags.Rail)
assert(a.ItemAsset.Name=="Rivet" and b.ItemAsset.Name=="Ship Engineering")
assert(unrelated.ModuleComponent.ItemAsset.Name=="Communications Array")
local head=s.drives.Rail.actor
assert(head.mesh.hidden and not s.drives.Engineering.actor.mesh.hidden)
assert(head.smoke.hidden and not head.sparks.hidden and not s.drives.Engineering.actor.smoke.hidden)
local spark=s.drives.Rail.fault
local p,scale=head:K2_GetActorLocation(),head.scale
-- Vanilla wrench volume measured relative to the actor's floor pivot.
assert(math.abs(p.X+9.7*scale.X-spark.X)<60*scale.X)
assert(math.abs(p.Z+124.74*scale.Z-spark.Z)<125*scale.Z)
assert(math.abs(p.Y+58.87*scale.Y-spark.Y)<12,"Sparks miss the front of the target")
assert((spark.Y+2030)^2+(spark.Z-267)^2<200^2 and not s.drives.Rail.ready)
a:Repair(31.25)
b:Repair(100)
outlet.ModuleComponent:Repair(5)
r.update(s,false)
assert(flags.Engineering==1 and not flags.Rail and not flags.Switch)
s,a,b=yard(false)
assert(spawns==2 and damage==1 and a.hp==31.25 and b.hp==100)
actors={}
s,a,b=yard(false)
assert(spawns==4 and a.hp==31.25 and b.hp==100 and not flags.Switch)
assert(a.ItemAsset.Name=="Rivet" and b.ItemAsset.Name=="Ship Engineering")
a:Repair(68.75)
outlet.ModuleComponent:Repair(95)
r.update(s,false)
assert(damage==1 and flags.Rail==1 and flags.Switch==1 and flags.Engineering==1)
assert(s.drives.Rail.ready)
head=s.drives.Rail.actor
r.update(s,true)
assert(head.destroyed and not s.drives.Rail.actor and spawns==4)
r.update(s,true)
assert(spawns==4,"Recreated a hanging wrench target after startup")
assert(unrelated.bCollectable==nil)
-- A streamed old pedestal may be ahead of the last saved progress.
local old=module(at(430,-2730,100),51)
actors,flags={old,unrelated},{RailProgress=2500,Switch=1}
s,a,b=yard(false)
assert(old.destroyed and not unrelated.destroyed and a.hp==51 and not flags.Rail)
old=module(at(430,-2730,100),100)
actors={old}
s,a,b=yard(false)
assert(old.destroyed and a.hp==100 and flags.Rail==1)
-- Both old receipts still count. An already commissioned yard owes nothing.
actors,flags={},{Switch=1,Rail=1}
s,a,b=yard(false)
assert(a.hp==100 and b.hp==0 and damage==1)
old=module(at(430,-2730,100),0)
actors,flags={old},{}
s,a,b=yard(true)
assert(old.destroyed and not a and b.hp==100 and damage==1 and not next(flags))

-- Broken, paused, repaired. A single spark source should shut down the
-- instant the wrench finishes or the player leaves the area.
local bursts,zaps,level=0,0,0
local last
local api={IsValid=yes,SpawnSystemAtLocation=function(_,_,_,pos)
    assert(pos==spark and (not last or last.stopped))
    bursts=bursts+1
    last={IsValid=yes,Deactivate=function(self) self.stopped=true end}
    return last
end}
local sound={voices={},play=function(_,pos)
    assert(pos==spark)
    zaps=zaps+1
end}
local fxEnv=setmetatable({
    require=function(n) if n=="sy_audio" then return function() return sound end end return deps[n] end,
    StaticFindObject=function() return api end
},{__index=_G})
local fx=assert(loadfile("src/ShipYard/Scripts/sy_rivetfx.lua","t",fxEnv))()({
    trails=function() return nop end,
    light=function() return {IsValid=yes,SetLightColor=nop,GetOwner=function()
        return {K2_SetActorLocation=nop}
    end,SetIntensity=function(_,v) level=v end} end
},api)
fx.update(1,"offline",nil,spark)
assert(level>0 and bursts==1 and zaps==1)
fx.update(1,"offline",nil,spark)
assert(bursts==1)
fx.update(1.18,"offline",nil,spark)
assert(level==0 and not fx.failed)
fx.update(1.26,"offline",nil,spark)
assert(level>0 and bursts==2 and zaps==2)
fx.update(1.27,"offline")
fx.update(5,"offline")
assert(not fx.failed and last.stopped and level==0 and bursts==2)
print("Checked Rivet wrench range, sparking, startup clearance, progress, streaming and old saves")

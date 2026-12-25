-- Native repair ownership and save migration without any Voyage assets.
local flags,actors,spawns,damage={},{},0,0
local function yes() return true end
local function no() return false end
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
    return {ModuleComponent=c,DestructibleObjectComponent=d,IsValid=yes,IsActorBeingDestroyed=no,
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
    FindAllOf=function() return actors end,StaticFindObject=function() return {IsValid=yes} end},{__index=_G})
local r=assert(loadfile("src/ShipYard/Scripts/sy_repair.lua","t",env))()
local outlet=module({},100)
local function yard(online)
    local s={actors={},world=world,inlet=outlet,mesh=nop,part=nop,solid=nop,label=nop,
        light=function() return {SetLightColor=nop,SetIntensity=nop} end}
    r.build(s)
    r.update(s,online)
    return s,s.drives.Rail.actor.ModuleComponent,s.drives.Engineering.actor.ModuleComponent
end
local unrelated=module(at(530,-2730,100),100)
actors={unrelated}
local s,a,b=yard(false)
assert(spawns==2 and damage==1 and not flags.Switch and not flags.Rail)
assert(a.ItemAsset.Name=="Rivet" and b.ItemAsset.Name=="Ship Engineering")
assert(unrelated.ModuleComponent.ItemAsset.Name=="Communications Array")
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
assert(unrelated.bCollectable==nil)
-- Both old receipts still count. An already commissioned yard owes nothing.
actors,flags={},{Switch=1,Rail=1}
s,a,b=yard(false)
assert(a.hp==100 and b.hp==0 and damage==1)
actors,flags={},{}
s,a,b=yard(true)
assert(a.hp==100 and b.hp==100 and damage==1 and not next(flags))
print("Checked native damage once, partial repair, streaming, unrelated equipment and older saves")

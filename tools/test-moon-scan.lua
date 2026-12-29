-- A live mineral sweep with a moving origin, waves, streaming and depletion.
package.path="src/ShipYard/Scripts/?.lua;"..package.path
local shaft=require("sy_moon_shaft")
local function valid(self) return not self.invalid end
local locator={IsValid=valid}
function locator:IsLocationInWater(p) return not p.dry end
local class={IsValid=valid}
local env=setmetatable({
    StaticFindObject=function(path)
        assert(path:find("BP_Mineable_Ore.BP_Mineable_Ore_C",1,true))
        return class
    end,
    FindFirstOf=function(id) assert(id=="VoyageLocatorSubsystem") return locator end
},{__index=_G})
local scan=assert(loadfile("src/ShipYard/Scripts/sy_moon_scan.lua","t",env))()
local origin={X=-20000,Y=1900,Z=-40}
local boat={IsValid=valid,yaw=90}
function boat:GetTransform() return self end
function boat:K2_GetActorRotation() return {Yaw=self.yaw,Pitch=-11,Roll=17} end
local range=500
local pool={scope={range=range},boat=boat,clock={},math={}}
function pool.math:TransformLocation(t,localPoint)
    assert(t==boat and localPoint.X==shaft.x and localPoint.Y==shaft.y and localPoint.Z==shaft.level)
    return origin
end
local calls,actors=0,{}
function pool.clock:GetAllActorsOfClass(world,key,list)
    assert(world==boat and key==class)
    calls=calls+1
    for i,a in ipairs(actors) do list[i]={get=function() return a end} end
end
local function add(id,x,y,z)
    local item={IsValid=valid}
    function item:GetFName() return {ToString=function() return id end} end
    local a={IsValid=valid,Item=item,RemainingChunks=2,p={X=origin.X+x*100,Y=origin.Y+y*100,Z=z*100}}
    function a:IsActorBeingDestroyed() return self.despawning end
    function a:K2_GetActorLocation() return self.p end
    actors[#actors+1]=a
    return a
end
local function near(a,b) assert(math.abs(a-b)<.00001) end
local ore="DA_ItemLoot_Trash_Ore_"
add(ore.."Quantum_Crystal_Large",0,range,-52)
local copper=add(ore.."CopperLarge",-3,4,-12.5)
add(ore.."Iron",0,range+.01,-23)
add(ore.."Gold",1,2,1)
add(ore.."Titanium",1,2,-5).p.dry=true
add(ore.."Iron",1,2,-5).invalid=true
add(ore.."Chromite",1,2,-5).despawning=true
add(ore.."Cobalt",1,2,-5).bDestroyed=true
add(ore.."Graphite",1,2,-5).RemainingChunks=0
add(ore.."MarkerStone_A",1,2,-5)
add("DA_ItemLoot_Trash_Rock",1,2,-5)
local list,status=scan.read(pool,40)
assert(not status and #list==2 and list[1].name=="Copper" and list[2].name=="Quantum Crystal")
near(list[1].x,4) near(list[1].y,3) near(list[1].range,5) near(list[1].depth,12.5)
near(list[2].x,range)
for i=1,59 do assert(scan.read(pool,40+i/60)==list) end
assert(calls==1)
boat.yaw=0
origin.Z=55
list=scan.read(pool,41)
near(list[1].x,-3) near(list[1].y,4) near(list[1].depth,12.5)
copper.RemainingChunks=0
assert(#scan.read(pool,42)==1)
actors={}
list,status=scan.read(pool,43)
assert(not status and #list==0 and calls==4)
for i=20,1,-1 do add(ore.."Rutile",i,0,-13) end
list=scan.read(pool,44)
assert(#list==12 and list[1].range==1 and list[12].range==12)
locator.bLoadingInProgress=true
list,status=scan.read(pool,45)
assert(status=="OFFLINE" and #list==0)
locator.bLoadingInProgress=false
list,status=scan.read(pool,0)
assert(not status and #list==12)
print("Moonpool mineral range, heading, depth, depletion and sweep cache passed")

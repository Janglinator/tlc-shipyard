-- Only the first placement belongs to ShipYard. Voyage owns the loose
-- actors, physics, drops, inventories and persistence from then on.
local G = require("sy_geometry")
local S = require("sy_state")
local salvage = {}
local metal = "Loot/New/Metal/DA_ItemLoot_"
local tech = "Loot/New/Tech/DA_ItemLoot_Tech_"
local shop = "Loot/New/TrashTrash/DA_ItemLoot_TrashTrash"
local food = "MaterialsFood/Level3/DA_Material_Food_"

-- Asset, clearance box half extents, spawn pivot above the supporting face.
local stock = {
    case = {metal.."CrateLarge",56,56,55,3},
    crate = {metal.."CrateSmall",47,47,43,3},
    pipe = {metal.."Trash_Metal_Cylinder_01",30,93,32,29},
    scrap = {metal.."Trash_Metal_Stack_01",34,96,39,3},
    desk = {shop.."20",119,60,52,11},
    chair = {shop.."11",55,55,68,4},
    computer = {tech.."12",42,43,50,3},
    monitor = {tech.."04",49,48,42,3},
    circuitry = {tech.."16",24,27,20,3},
    iron = {"Materials/DA_Material_Iron",20,20,12,6},
    plastic = {"Materials/DA_Material_Plastic",20,20,12,6},
    copper = {"Materials/DA_Material_Copper",20,20,12,6},
    battery = {"Consumables/DA_Consumable_Battery",13,13,15,3},
    hormone = {food.."Human_Growth_Hormone",17,17,14,10},
    nutrient = {food.."Nanite_Nutrient",17,17,14,10},
    growth = {"HumanGrow/Food/DA_Food_Endura-Growth",20,20,29,3},
    book = {"HumanGrow/Memories/DA_Memory_Books_FirstAid",26,34,12,3},
    crayon = {"HumanGrow/Memories/DA_Memory_Crayon",24,22,12,3}
}

-- Permanent save key, stock, local X/Y, floor height, optional yaw. Never reuse a key.
-- Leave the waterfront, stair landings, main aisles and roof clear.
local finds = {
    {"FreightA","case",4490,-2880,100},
    {"FreightB","crate",4368,-2905,100,7},
    {"FreightC","crate",4480,-3000,100,-6},
    {"Offcut","iron",4360,-3010,100,31},
    {"ReclaimA","scrap",4520,-4230,100},
    {"ReclaimB","pipe",4430,-4270,100},
    {"ReclaimC","pipe",4360,-4200,100,-5},
    {"ReclaimD","copper",4320,-4050,100,27},
    {"IntakeA","case",4530,4340,100},
    {"IntakeB","scrap",4405,4290,100},
    {"IntakeC","crate",4548,4200,100,-9},
    {"IntakeD","plastic",4410,4145,100},
    {"OfficeA","desk",4380,2850,100},
    {"OfficeB","chair",4300,2980,100,166},
    {"OfficeC","monitor",4520,2970,100,-63},
    {"OfficeD","computer",4555,2850,100,94},
    {"PumpA","pipe",-1610,3300,100},
    {"PumpB","scrap",-1510,3340,100},
    {"PumpC","iron",-1435,3240,100,11},
    {"ElectricA","computer",-1630,-3210,100,-53},
    {"ElectricB","circuitry",-1530,-3240,100,-12},
    {"ElectricC","battery",-1500,-3175,100},
    {"GalleryA","desk",1300,-3340,785},
    {"GalleryB","chair",1225,-3480,785,-14},
    {"GalleryC","monitor",1525,-3360,785,40},
    {"GalleryD","plastic",1410,-3480,785,-18},
    {"BridgeA","crate",-1320,3410,785,-12},
    {"BridgeB","case",-1440,3410,785},
    {"BridgeC","circuitry",-1340,3520,785,23},
    {"BridgeD","copper",-1450,3510,785},
    -- These benches and the chocked tug are permanent, never loot parents.
    {"InfirmaryA","book",-4235,-3270,190,168},
    {"InfirmaryB","hormone",-4140,-3295,190},
    {"InfirmaryC","battery",-4085,-3250,190},
    {"StoresA","growth",-4055,3260,190,155},
    {"StoresB","nutrient",-4130,3290,190},
    {"Workshop","crayon",1200,4330,205,24}
}

local function place(site,player,k,misc,row,key)
    local item = stock[row[2]]
    local x,y,z = row[3],row[4],row[5]
    -- A player build, dropped item or character may already occupy the spot.
    local h = z+item[4]+2
    if k:BoxTraceSingleByProfile(player,G.at(x,y,h),G.at(x,y,h+.2),
        {X=item[2],Y=item[3],Z=item[4]},G.rot(row[6]),FName("BlockAll"),false,{},0,{},false,{},{},0)
        then return false end
    local path = "/Game/Data/Assets/"..item[1].."."..item[1]:match("[^/]+$")
    local asset = StaticFindObject(path)
    if not asset:IsValid() then asset = LoadAsset(path) end
    assert(asset:IsValid(),"missing item "..path)
    local soft = k:Conv_ObjectToSoftObjectReference(asset)
    local half = math.rad(row[6] or 0)/2
    local xf = {Translation=G.at(x,y,z+item[5]),Scale3D={X=1,Y=1,Z=1},
        Rotation={X=0,Y=0,Z=math.sin(half),W=math.cos(half)}}
    -- Claim before calling native code. If a call partially succeeds, replaying
    -- it could duplicate loot. Never infer collection by scanning for actors.
    S.set(key,1)
    local result = misc:SpawnActorForItem(site.world,soft,xf,{ItemCount=1},
        {bSimulatePhysics=true,bAwake=true,bResolveOverlaps=false,bForceAutoCollect=false,AutoCollectRadius=0})
    assert(result and #result==1 and result[1]:get():IsValid(),"unexpected spawn result")
    return true
end

function salvage.update(site,player)
    if site.stocked then return end
    local p = player:K2_GetActorLocation()
    if (p.X-470000)^2+(p.Y-86000)^2 > 12000^2 then return end
    local game = FindFirstOf("VoyageGameStateSubsystem")
    if not game:IsValid() or game:HasPendingSaveGame() then return end
    local now = StaticFindObject("/Script/Engine.Default__GameplayStatics"):GetTimeSeconds(player)
    if site.nextStock and now<site.nextStock then return end
    site.nextStock = now+10
    local k = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    local misc = StaticFindObject("/Script/Voyage.Default__VoyageMiscBlueprintFunctionLibrary")
    if not k:IsValid() or not misc:IsValid() then return end
    local complete = true
    for _,row in ipairs(finds) do
        local key = "Salvage."..row[1]
        if S.read(key)==0 then
            local ok,placed = pcall(place,site,player,k,misc,row,key)
            if not ok then
                print("[ShipYard] "..key..": "..tostring(placed).."\n")
            elseif not placed then
                complete = false
            end
        end
    end
    site.stocked = complete
end

return salvage

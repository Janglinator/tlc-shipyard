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
    crayon = {"HumanGrow/Memories/DA_Memory_Crayon",24,22,12,3},
    -- Fixed utility modules use the same native spawn and save path as
    -- loose cargo. Clearance is measured about the collision center.
    heal = {"Modules/DA_Item_Module_Heal_Station",55,40,120,0,fixed=true,dy=-8},
    checkpoint = {"Modules/DA_Item_Module_Clonebay",40,41,114,0,fixed=true,dy=-45},
    recycler = {"Modules/DA_Item_Module_Recycler",312,100,150,1,fixed=true,dx=-79},
    bank = {"Modules/DA_Item_Module_MediumBattery",64,60,102,4,fixed=true,dy=-10},
    solar = {"Modules/DA_Item_Module_PoleSolarPanel",190,190,235,0,fixed=true},
    turbine = {"Modules/DA_Item_Module_WindTurbineMedium",114,114,370,0,fixed=true}
}

-- Keep each placement alongside the room that supports it. Never reuse a
-- published key. Old worlds keep their original items, even when moved.
function salvage.plan(site)
    local seen = {}
    site.finds = {}
    function site.find(id,kind,x,y,floor,yaw)
        assert(stock[kind] and not seen[id:lower()],"Bad placement "..id)
        seen[id:lower()] = true
        site.finds[#site.finds+1] = {id,kind,x,y,floor,yaw}
    end
end

local function place(site,player,k,misc,row,key)
    local item = stock[row[2]]
    local x,y,z = row[3],row[4],row[5]
    -- A player build, dropped item or character may already occupy the spot.
    local h = z+item[4]+2
    local u,v = x+(item.dx or 0),y+(item.dy or 0)
    if k:BoxTraceSingleByProfile(player,G.at(u,v,h),G.at(u,v,h+.2),
        {X=item[2],Y=item[3],Z=item[4]},G.rot(row[6]),FName("BlockAll"),false,{},0,{},false,{},{},0)
        then return false end
    -- Check the actual support. A loose desk can be removed or blocked.
    -- Do not create a computer over empty air or on a shelf one level down.
    if not k:LineTraceSingleByProfile(player,G.at(x,y,z+12),G.at(x,y,z-12),
        FName("BlockAll"),false,{},0,{},true,{},{},0) then return false end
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
        {bSimulatePhysics=not item.fixed,bAwake=not item.fixed,bResolveOverlaps=false,bForceAutoCollect=false,AutoCollectRadius=0})
    assert(result and #result==1 and result[1]:get():IsValid(),"unexpected spawn result")
    local a = result[1]:get()
    if item.fixed then
        local c = a.ModuleComponent
        assert(c:IsValid() and c:GetItemData():GetFName():ToString()==asset:GetFName():ToString(),"unexpected utility")
        if row[2]=="bank" then
            c:ForceAddResource(0,750)
        elseif row[2]=="solar" or row[2]=="turbine" then
            local d = a.DestructibleObjectComponent
            local fraction = y>0 and .78 or .84
            d:TakeDamage(d.Health*fraction,true)
        end
    end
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
    local pending,issued = {},0
    for _,row in ipairs(site.finds) do
        local key = "Salvage."..row[1]
        if S.read(key)==0 then
            if issued>=16 then
                pending[#pending+1]=row
            else
                local ok,placed = pcall(place,site,player,k,misc,row,key)
                if not ok then
                    print("[ShipYard] "..key..": "..tostring(placed).."\n")
                elseif not placed then
                    pending[#pending+1]=row
                else
                    issued=issued+1
                end
            end
        end
    end
    if issued>=16 then site.nextStock=now+.35 end
    site.finds=pending
    site.stocked=#pending==0
end

return salvage

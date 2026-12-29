-- Ship-up dive survey. Query the current world's native actor class index
-- once per sweep. Only numbers and names survive the sweep, never ore actors.
local shaft=require("sy_moon_shaft")
local scan={}
local oreClass="/Game/Blueprints/Interactives/Destructibles/BP_Mineable_Ore.BP_Mineable_Ore_C"

local function valid(v) return v and v:IsValid() end

local function mineral(a)
    -- BP_Mineable_Rock inherits the ore class. Ignore ordinary stones and
    -- non-resource markers. Large and small deposits have the same legend.
    local item=a.Item
    if not valid(item) then return end
    local id=item:GetFName():ToString():match("^DA_ItemLoot_Trash_Ore_(.+)$")
    if not id or id:lower():find("markerstone",1,true) then return end
    return (id:gsub("_?Large$",""):gsub("_"," "))
end

local function nearer(a,b)
    if a.range~=b.range then return a.range<b.range end
    if a.depth~=b.depth then return a.depth<b.depth end
    if a.x~=b.x then return a.x<b.x end
    return a.y<b.y
end

local function sweep(pool)
    local range=pool.scope.range
    local boat=pool.boat
    local class=StaticFindObject(oreClass)
    local locator=FindFirstOf("VoyageLocatorSubsystem")
    if not valid(boat) or not valid(class) or not valid(locator) or locator.bLoadingInProgress then
        return {},"OFFLINE"
    end
    local origin=pool.math:TransformLocation(boat:GetTransform(),{X=shaft.x,Y=shaft.y,Z=shaft.level})
    local yaw=math.rad(boat:K2_GetActorRotation().Yaw)
    local c,s=math.cos(yaw),math.sin(yaw)
    local actors,contacts={},{}
    pool.clock:GetAllActorsOfClass(boat,class,actors)
    for _,ref in ipairs(actors) do
        local a=ref:get()
        if valid(a) and not a:IsActorBeingDestroyed() and not a.bDestroyed and a.RemainingChunks>0 then
            local p=a:K2_GetActorLocation()
            local dx,dy=(p.X-origin.X)/100,(p.Y-origin.Y)/100
            local r2=dx*dx+dy*dy
            -- Measure depth below mean sea level, independently of the
            -- lowered pool surface. Use the live water test for dry caves.
            if r2<=range^2 and p.Z<0 and locator:IsLocationInWater(p) then
                local label=mineral(a)
                if label then
                    contacts[#contacts+1]={name=label,x=dx*c+dy*s,y=dy*c-dx*s,
                        range=math.sqrt(r2),depth=-p.Z/100}
                end
            end
        end
    end
    table.sort(contacts,nearer)
    for i=#contacts,13,-1 do contacts[i]=nil end
    return contacts
end

function scan.read(pool,time)
    local last=pool.survey
    if not last or time<last.time or time-last.time>=1 then
        local ok,contacts,status=pcall(sweep,pool)
        if not ok then
            if not last or not last.failed then print("[ShipYard] Dive survey unavailable / "..tostring(contacts).."\n") end
            contacts,status={},"OFFLINE"
        end
        last={contacts=contacts,status=status,time=time,failed=not ok}
        pool.survey=last
    end
    return last.contacts,last.status
end

return scan

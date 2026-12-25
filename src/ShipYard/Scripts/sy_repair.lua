-- The native wrench owns targeting, time, energy, materials and effects.
-- These are the two field service cabinets used at navigation arrays.
-- They have no quest owner. Only the yard's own repair flags change.
local G=require("sy_geometry")
local S=require("sy_state")
local R={}
local path="/Game/Blueprints/Props/BP_DamagedPart_Module_Navigation_Array.BP_DamagedPart_Module_Navigation_Array_C"
local kind="BP_DamagedPart_Module_Navigation_Array_C"
local drives={{"Rail",430,"01   RIVET","Rivet"},{"Engineering",917,"02   ENGINEERING","Ship Engineering"}}
local function durable(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed() and a.ModuleComponent:IsValid()
end

function R.build(s)
    s.drives={}
    for _,row in ipairs(drives) do
        local key,x,title,display=table.unpack(row)
        -- A recessed trunk returns the back of each pedestal to the wall.
        -- Keep collision and lettering behind the wrench target.
        s.mesh("gearbox",x,-2840,182,113,223,143)
        s.mesh("beam",x,-2851,283,98,251,81)
        s.mesh("wiring",x,-2784,308,82,99,110)
        s.mesh("beam",x,-2905,403,88,162,164)
        s.part(x,-2815,456,228,33,49,"dark",true)
        for _,dx in ipairs({-96,96}) do
            s.mesh("lamp",x+dx,-2797,456,15,14,36,90)
        end
        s.solid(x,-2855,241,110,240,278)
        s.label(x,-2796,448,90,19,title)
        local lamp=s.light(x,-2540,364,382,0,true)
        s.drives[key]={x=x,lamp=lamp,display=display}
    end
end

-- Both wrench prompts read ItemAsset.Name. The installed asset is also
-- used by every real navigation array, so give just this actor a transient
-- copy. The template keeps the stock recipe, tool targeting and costs.
local function label(a,part,key)
    local c=a.ModuleComponent
    local item=c.ItemAsset
    local id="ShipYard"..key
    if not item or not item:IsValid() or item:GetFName():ToString()==id then return end
    local copy=StaticConstructObject(item:GetClass(),a,FName(id),0x40,0,false,false,item)
    if copy and copy:IsValid() and copy:GetAddress()~=item:GetAddress() then
        copy.Name=FText(part.display)
        c.ItemAsset=copy
    end
end

local function bind(s,part,key,paid)
    if durable(part.actor) then return part.actor end
    local p=G.at(part.x,-2730,100)
    -- Some versions stream a damaged part back, others only retain the
    -- room outlet. Reuse exact local matches before creating a pedestal.
    local a
    for _,v in ipairs(FindAllOf(kind) or {}) do
        if durable(v) and v:GetWorld():GetAddress()==s.world:GetAddress() then
            local q=v:K2_GetActorLocation()
            if math.abs(q.X-p.X)<8 and math.abs(q.Y-p.Y)<8 and math.abs(q.Z-p.Z)<8 then
                a=v
                break
            end
        end
    end
    if not a then
        local cls=StaticFindObject(path)
        if not cls:IsValid() then cls=LoadAsset(path) end
        assert(cls and cls:IsValid(),"Service cabinet unavailable")
        a=s.world:SpawnActor(cls,p,G.rot())
        assert(durable(a),"Service cabinet placement failed")
    end
    a.bCollectable=false
    a.DestructibleObjectComponent.bIsDestructible=false
    s.actors[#s.actors+1]=a
    label(a,part,key)
    local c=a.ModuleComponent
    local health=paid and c:GetMaxDurability() or S.read(key.."Progress")/100
    if health>c:GetDurability() then c:Repair(health-c:GetDurability()) end
    part.actor=a
    return a
end

local function complete(c)
    local max=c:GetMaxDurability()
    return max>0 and c:GetDurability()>=max and not c:IsBroken()
end

function R.update(s,online)
    for _,row in ipairs(drives) do
        local key=row[1]
        local part=s.drives[key]
        local paid=online or S.read(key)==1
        local a=bind(s,part,key,paid)
        if not paid then
            local c=a.ModuleComponent
            if complete(c) then
                S.set(key,1)
                paid=true
            else
                local health=math.floor(c:GetDurability()*100)
                if health~=S.read(key.."Progress") then S.set(key.."Progress",health) end
            end
        end
        if part.ready~=paid then
            part.ready=paid
            part.lamp:SetLightColor(paid and {R=.21,G=.93,B=.68,A=1} or {R=1,G=.76,B=.47,A=1},false)
            part.lamp:SetIntensity(paid and 430 or 650)
        end
    end

    -- A stock outlet spawns healthy. Damage it exactly once, including
    -- outlets in old, untouched M2 saves. Never reset a repair on reload.
    if not online and S.read("Switch")==0 and durable(s.inlet) then
        local c=s.inlet.ModuleComponent
        if S.read("BreakerDamage")==0 then
            local d=s.inlet.DestructibleObjectComponent
            if d.Health>0 then d:TakeDamage(d.Health,true) end
            if not c:IsBroken() then return end
            S.set("BreakerDamage",1)
        elseif complete(c) then
            S.set("Switch",1)
        end
    end
end
return R

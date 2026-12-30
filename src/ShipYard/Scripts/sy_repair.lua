-- The native wrench owns targeting, time, energy and materials. The
-- independent modules have no quest owner. Only yard flags change.
local G=require("sy_geometry")
local S=require("sy_state")
local R={}
local path="/Game/Blueprints/Props/BP_DamagedPart_Module_Navigation_Array.BP_DamagedPart_Module_Navigation_Array_C"
local kind="BP_DamagedPart_Module_Navigation_Array_C"
local oldCabinet=G.at(430,-2730,100)
local function durable(a)
    return a and a:IsValid() and not a:IsActorBeingDestroyed() and a.ModuleComponent:IsValid()
end

function R.build(s)
    local m,x=s.motion,917
    -- The lowered head is stationary until startup. Centre the stock
    -- wrench volume (pivot offset +10,+26,+125) on the optical housing.
    s.drives={
        Rail={display="Rivet",at=G.at(m.x-16,m.y+38,m.z-225),
            fault=G.at(m.x-18,m.y+157,m.z-160)},
        Engineering={display="Ship Engineering",at=G.at(x,-2730,100),
            lamp=s.light(x,-2540,364,382,0,true)}
    }
    s.drives.Engineering.lamp:SetSpecularScale(0)
    -- Only Engineering has a wall cabinet.
    s.mesh("gearbox",x,-2840,182,113,223,143)
    s.mesh("beam",x,-2851,283,98,251,81)
    s.mesh("wiring",x,-2784,308,82,99,110)
    s.mesh("beam",x,-2905,403,88,162,164)
    s.part(x,-2815,456,228,33,49,"dark",true)
    for _,dx in ipairs({-96,96}) do
        s.mesh("lamp",x+dx,-2797,456,15,14,36,90)
    end
    s.solid(x,-2855,241,110,240,278)
    s.label(x,-2798.35,448,90,19,"02   ENGINEERING")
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

local function near(p,q)
    return math.abs(q.X-p.X)<8 and math.abs(q.Y-p.Y)<8 and math.abs(q.Z-p.Z)<8
end

local function complete(c)
    local max=c:GetMaxDurability()
    return max>0 and c:GetDurability()>=max and not c:IsBroken()
end

local function record(c,key)
    if complete(c) then S.set(key,1) return true end
    local health=math.floor(c:GetDurability()*100)
    if health~=S.read(key.."Progress") then S.set(key.."Progress",health) end
    return false
end

local function bind(s,part,key,online)
    if durable(part.actor) then return part.actor end
    local p=part.at
    -- Reuse streamed modules. Retire the old quay station only after
    -- crediting any progress newer than the saved Rail receipt.
    local a
    for _,v in ipairs(FindAllOf(kind) or {}) do
        if durable(v) and v:GetWorld():GetAddress()==s.world:GetAddress() then
            local q=v:K2_GetActorLocation()
            if near(p,q) then
                a=v
            elseif key=="Rail" and near(oldCabinet,q) then
                local c=v.ModuleComponent
                if not online and S.read(key)==0 and c:GetDurability()*100>S.read(key.."Progress") then
                    record(c,key)
                end
                v:K2_DestroyActor()
            end
        end
    end
    if key=="Rail" and online then return a end
    if not a then
        local cls=StaticFindObject(path)
        if not cls:IsValid() then cls=LoadAsset(path) end
        assert(cls and cls:IsValid(),"Service cabinet unavailable")
        a=s.world:SpawnActor(cls,p,G.rot())
        assert(durable(a),"Service cabinet placement failed")
    end
    a.bCollectable=false
    a.DestructibleObjectComponent.bIsDestructible=false
    if key=="Rail" then
        -- Keep native collision, interaction and sparks. Hide the casing
        -- and the ground-level smoke plume that would fill the walkway.
        a:SetActorScale3D({X=1.62,Y=1.86,Z=.82})
        for _,v in ipairs(a:K2_GetComponentsByClass(StaticFindObject("/Script/Engine.MeshComponent"))) do
            v:get():SetHiddenInGame(true,false)
        end
        for _,v in ipairs(a:K2_GetComponentsByClass(StaticFindObject("/Script/Niagara.NiagaraComponent"))) do
            local fx=v:get()
            if fx:GetFName():ToString()=="SmokeDamageFX" then fx:SetHiddenInGame(true,false) end
        end
    end
    s.actors[#s.actors+1]=a
    label(a,part,key)
    local c=a.ModuleComponent
    local paid=online or S.read(key)==1
    local health=paid and c:GetMaxDurability() or S.read(key.."Progress")/100
    if health>c:GetDurability() then c:Repair(health-c:GetDurability()) end
    part.actor=a
    return a
end

function R.update(s,online)
    for key,part in pairs(s.drives) do
        if not part.retired then
            local a=bind(s,part,key,online)
            if key=="Rail" and online then
                -- No collision left hovering over the quay at wake-up.
                if a then a:K2_DestroyActor() end
                part.retired,part.actor,part.ready=true,nil,true
            else
                local paid=online or S.read(key)==1 or record(a.ModuleComponent,key)
                if part.lamp and part.ready~=paid then
                    part.lamp:SetLightColor(paid and {R=.21,G=.93,B=.68,A=1} or {R=1,G=.76,B=.47,A=1},false)
                    part.lamp:SetIntensity(paid and 430 or 650)
                end
                part.ready=paid
            end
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

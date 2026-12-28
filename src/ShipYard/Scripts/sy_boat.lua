-- Cache the locator name only. Always resolve it in the current world.
local last
local function resolve(locators,id)
    local comp=locators:GetLocatorComponent(id)
    if not comp:IsValid() then return end
    local actor=comp:GetOwner()
    if actor:IsValid() and actor:GetClass():GetFName():ToString()=="BP_Boat_Barge_C"
        and actor:GetActorEnableCollision() and not actor:IsActorBeingDestroyed() then
        return actor
    end
end

return function()
    local locators=FindFirstOf("VoyageLocatorSubsystem")
    if last then
        local b=resolve(locators,last)
        if b then return b end
        last=nil
    end
    for k in pairs(locators:GetLocatorProgress()) do
        local id=k:get():ToString()
        if id:find("_PLAYER_MAINBOAT_",1,true) then
            local b=resolve(locators,id)
            if b then last=id return b end
        end
    end
end

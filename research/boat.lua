local function mainBoat()
    local locators = FindFirstOf("VoyageLocatorSubsystem")
    for k in pairs(locators:GetLocatorProgress()) do
        local id = k:get():ToString()
        if id:find("_PLAYER_MAINBOAT_", 1, true) then
            local comp = locators:GetLocatorComponent(id)
            if comp:IsValid() then
                local actor = comp:GetOwner()
                if actor:IsValid() and actor:GetClass():GetFName():ToString() == "BP_Boat_Barge_C"
                    and actor:GetActorEnableCollision() and not actor:IsActorBeingDestroyed() then
                    return actor
                end
            end
        end
    end
end

return mainBoat

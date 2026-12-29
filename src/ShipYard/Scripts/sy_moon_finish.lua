-- Station wear is projected from the world. The game supplies alternate
-- trim finishes for moving meshes. Apply those to this room's components
-- once, leaving shared meshes, the ship and stationary instances untouched.
local finish={}
local deco="Decorations/Materials/"
local paint=deco.."MI_Deco_Int_PaintedMetal_Trim_Paint_"
local metal=deco.."MI_Deco_Int_PaintedMetal_Trim_Gray_ObjectSpace"
local steel=deco.."MI_Trim_Titanium_ObjectSpace"
local replace={
    MI_Deco_Int_PaintedMetal_Trim_Paint_Yellow2=paint.."Yellow4_ObjectSpace",
    MI_Deco_Ext_PaintedMetal_Trim_Paint_Yellow=deco.."MI_Deco_Ext_PaintedMetal_Trim_Paint_Yellow_LocalSpace",
    MI_Deco_Ext_PaintedMetal_Trim_Paint=paint.."Red_NoneWorld",
    MI_Deco_Ext_PaintedMetal_Trim_Gray=metal,
    MI_Deco_Int_PaintedMetal_Trim_Gray=metal,
    MI_Deco_Int_PaintedMetal_Trim_Paint_OffWhite=metal,
    MI_Deco_Ext_Concrete_Trim=steel,
    MI_Industrial_Red=paint.."Orange_NoneWorld",
    MI_Industrial_Dark=metal,
    MI_Walkway_UnderStructure=steel,
    MI_Walkway_RailingA="Walkways_and_Supports/Materials/MI_Walkway_RailingA_Moving",
    MI_CeilingTrim="Floor_System/Materials/MI_CeilingTrim_Secondary_ObjectSpace",
    MI_FloorTrim="Floor_System/Materials/MI_CeilingTrim_Secondary_ObjectSpace"
}

function finish.new()
    local materials={}
    return function(component,id)
        for slot=0,component:GetNumMaterials()-1 do
            local source=component:GetMaterial(slot)
            local name=source and source:IsValid() and source:GetFName():ToString()
            local key=replace[name]
            if name=="WorldGridMaterial" and (id=="gearbox" or id=="generator") then key=metal end
            if key then
                if materials[key]==nil then
                    local path="/Game/AssetSets/CoreModularPieces/"..key.."."..key:match("[^/]+$")
                    local v=StaticFindObject(path)
                    if not v:IsValid() then v=LoadAsset(path) end
                    -- Missing cosmetic variants must not disable the passage.
                    materials[key]=v and v:IsValid() and v or false
                end
                if materials[key] then component:SetMaterial(slot,materials[key]) end
            end
        end
    end
end
return finish

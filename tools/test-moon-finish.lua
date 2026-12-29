-- Keep the room independent of the stock mesh defaults and other ships.
local function material(name)
    return {IsValid=function() return name~=nil end,
        GetFName=function() return {ToString=function() return name end} end}
end
local function mesh(...)
    local m={slots={...}}
    function m:GetNumMaterials() return #self.slots end
    function m:GetMaterial(slot) return self.slots[slot+1] end
    function m:SetMaterial(slot,mat) assert(mat:IsValid()) self.slots[slot+1]=mat end
    return m
end
local loads=0
local env=setmetatable({
    StaticFindObject=function() return material(nil) end,
    LoadAsset=function(path)
        loads=loads+1
        local name=assert(path:match("^/Game/AssetSets/CoreModularPieces/.+/Materials/([^/]+)%.%1$"))
        if name=="MI_Walkway_RailingA_Moving" then return material(nil) end
        return material(name)
    end
},{__index=_G})
local finish=assert(loadfile("src/ShipYard/Scripts/sy_moon_finish.lua","t",env))()
local apply=finish.new()
local yellow=material("MI_Deco_Int_PaintedMetal_Trim_Paint_Yellow2")
local steel=material("MI_Deco_Ext_PaintedMetal_Trim_Gray")
local lamp=material("MI_BaseLightMat_Masked_03")
local grid=material("WorldGridMaterial")
local panel,stock,other=mesh(yellow,steel,lamp),mesh(yellow,steel,lamp),mesh(yellow,steel)
apply(panel,"panel")
apply(other,"panel")
assert(panel.slots[1]:GetFName():ToString():match("Yellow%d*_ObjectSpace$"))
assert(panel.slots[2]:GetFName():ToString():match("Gray_ObjectSpace$"))
assert(panel.slots[3]==lamp and stock.slots[1]==yellow and stock.slots[2]==steel)
assert(other.slots[1]==panel.slots[1] and loads==2)
-- An unavailable variant keeps its stock finish without repeated loads.
local railing=material("MI_Walkway_RailingA")
local rail=mesh(railing,grid)
apply(rail,"rail")
apply(rail,"rail")
assert(rail.slots[1]==railing and rail.slots[2]==grid and loads==3)
local gearbox=mesh(grid)
apply(gearbox,"gearbox")
assert(gearbox.slots[1]==panel.slots[2])
finish.new()(stock,"panel")
assert(stock.slots[1]~=panel.slots[1] and loads==5)
print("Moonpool object-space wear, material slot isolation and cache lifetime passed")

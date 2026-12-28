-- Per game hour at Mk II. Native storage units are litres and Wh.
-- Ordered IDs are permanent (shore pins 28..36 and cabinet positions).
local R={speed={.5,1,2},list={},byId={}}
local function row(id,label,inputs,outputs,parts,source)
    local r={id=id,label=label,inputs=inputs,outputs=outputs,parts=parts,source=source,
        generator=outputs.Battery~=nil,index=#R.list+1}
    R.list[r.index]=r
    R.byId[id]=r
end
-- Part counts are individual payments for Mk I, II and III in display order.
row("Desal","Desalination",{Salt=10000,Battery=8000},{Fresh=10000},
    {{"AlloyFrame",3,4,6},{"CompressionPump",1,1,2},{"ConnectorPorts",3,5,7},
     {"FilteringSystem",1,1,1}})
row("Rain","Rain collector",{},{Fresh=1000},
    {{"ConnectorPorts",3,4,6},{"FilteringSystem",1,1,1},{"StorageCylinder",2,3,4}},"rain")
row("Air","Oxygen compressor",{Battery=10000},{Oxygen=20000},
    {{"AdvancedAlloyMesh",1,1,1},{"AlloyFrame",4,6,9},{"ConnectorPorts",4,6,9},
     {"CoolingRadiator",1,1,1},{"FilteringSystem",1,1,1},{"PowerCore",1,1,1}})
row("Exhaust","Exhaust capture",{},{CO2=1000},
    {{"AlloyFrame",2,3,5},{"ConnectorPorts",4,5,7},{"CoolingRadiator",1,1,1},
     {"FilteringSystem",1,1,1},{"StorageCylinder",2,3,4}},"exhaust")
row("Heat","Waste heat",{},{Battery=300},
    {{"AlloyFrame",3,5,8},{"ConnectorPorts",4,6,9},{"CoolingRadiator",1,1,2},
     {"MagneticCoil",2,2,3}},"heat")
row("Refine","Oil refinery",{Oil=20000,Battery=60000},{Diesel=10000,Petrol=3600},
    {{"AdvancedAlloyMesh",3,3,4},{"AlloyFrame",12,16,24},{"CompressionPump",6,8,12},
     {"ConnectorPorts",7,10,15},{"IsotopeStabilizer",1,1,2},{"StorageMatrix",1,1,2}})
row("React","Sabatier",{Fresh=5000,CO2=60000,Battery=60000},{Oxygen=120000,Methane=60000},
    {{"AlloyFrame",19,26,40},{"ConnectorPorts",12,17,26},{"IsotopeStabilizer",1,1,2},
     {"NanoFabricMesh",6,8,12},{"PowerCore",1,1,2},{"StorageMatrix",1,1,2}})
row("Solar","Solar roof",{},{Battery=10000},
    {{"AlloyFrame",4,6,9},{"ConnectorPorts",2,3,4},{"LogicChip",1,1,1},
     {"MagneticCoil",1,1,1},{"SolarCells",2,2,4}},"sun")
row("Wind","Compact wind",{},{Battery=10000},
    {{"AdvancedAlloyMesh",1,1,1},{"AlloyFrame",4,6,9},{"ConnectorPorts",2,3,5},
     {"LogicChip",1,1,1},{"TurbineBlade",2,3,4}},"wind")

function R.quote(r,mark)
    if not R.speed[mark] then return end
    local cost={}
    for _,part in ipairs(r.parts) do
        cost[#cost+1]={part[1],part[mark+1]}
    end
    return {kind="machine",resource=r,mark=mark,level=mark+3,cost=cost}
end
function R.amount(rate,mark,seconds,availability)
    return rate*R.speed[mark]*(seconds/3600)*(availability or 1)
end
return R

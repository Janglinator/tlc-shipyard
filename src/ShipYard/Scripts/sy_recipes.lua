-- Per game hour at Mk II. Native storage units are litres and Wh.
-- Ordered IDs are permanent (shore pins 28..36 and cabinet positions).
local R={speed={.5,1,2},list={},byId={}}
local function row(id,label,inputs,outputs,parts,source)
    local r={id=id,label=label,inputs=inputs,outputs=outputs,parts=parts,source=source,
        generator=outputs.Battery~=nil,index=#R.list+1}
    R.list[r.index]=r
    R.byId[id]=r
end
row("Desal","Desalination",{Salt=10000,Battery=8000},{Fresh=10000},
    {AlloyFrame=2,ConnectorPorts=3,FilteringSystem=1,CompressionPump=1})
row("Rain","Rain collector",{},{Fresh=1000},
    {ConnectorPorts=2,FilteringSystem=1,StorageCylinder=1},"rain")
row("Air","Oxygen compressor",{Battery=10000},{Oxygen=20000},
    {AlloyFrame=3,ConnectorPorts=2,CoolingRadiator=1,FilteringSystem=1,AdvancedAlloyMesh=1,PowerCore=1})
row("Exhaust","Exhaust capture",{},{CO2=1000},
    {AlloyFrame=2,ConnectorPorts=2,CoolingRadiator=1,FilteringSystem=1,StorageCylinder=1},"exhaust")
row("Heat","Waste heat",{},{Battery=300},
    {AlloyFrame=3,ConnectorPorts=2,CoolingRadiator=2,MagneticCoil=1,PowerCore=1},"heat")
row("Refine","Oil refinery",{Oil=20000,Battery=60000},{Diesel=10000,Petrol=3600},
    {AlloyFrame=8,ConnectorPorts=4,AdvancedAlloyMesh=6,CompressionPump=4,PowerCore=1,IsotopeStabilizer=1})
row("React","Sabatier",{Fresh=5000,CO2=60000,Battery=60000},{Oxygen=120000,Methane=60000},
    {AlloyFrame=10,ConnectorPorts=8,StorageCylinder=6,NanoFabricMesh=5,PowerCore=2,IsotopeStabilizer=2})
row("Solar","Solar roof",{},{Battery=10000},
    {AlloyFrame=3,ConnectorPorts=1,LogicChip=1,SolarCells=2,MagneticCoil=1},"sun")
row("Wind","Compact wind",{},{Battery=10000},
    {AlloyFrame=3,ConnectorPorts=2,LogicChip=1,TurbineBlade=2,AdvancedAlloyMesh=1},"wind")

function R.quote(r,mark)
    if not R.speed[mark] then return end
    local cost={}
    local multiplier=({1.5,2,3})[mark]
    for id,count in pairs(r.parts) do
        cost[#cost+1]={id,math.ceil(count*multiplier)}
    end
    table.sort(cost,function(a,b)return a[1]<b[1]end)
    return {kind="machine",resource=r,mark=mark,level=mark+3,cost=cost}
end
function R.amount(rate,mark,seconds,availability)
    return rate*R.speed[mark]*(seconds/3600)*(availability or 1)
end
return R

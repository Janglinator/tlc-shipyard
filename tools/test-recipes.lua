local R=assert(loadfile("src/ShipYard/Scripts/sy_recipes.lua"))()
-- Pin order, displayed components and the individual Mk I / II / III payments.
local expected={
    {"Desal",{"AlloyFrame","CompressionPump","ConnectorPorts","FilteringSystem"},
        {3,1,3,1},{4,1,5,1},{6,2,7,1}},
    {"Rain",{"ConnectorPorts","FilteringSystem","StorageCylinder"},
        {3,1,2},{4,1,3},{6,1,4}},
    {"Air",{"AdvancedAlloyMesh","AlloyFrame","ConnectorPorts","CoolingRadiator","FilteringSystem","PowerCore"},
        {1,4,4,1,1,1},{1,6,6,1,1,1},{1,9,9,1,1,1}},
    {"Exhaust",{"AlloyFrame","ConnectorPorts","CoolingRadiator","FilteringSystem","StorageCylinder"},
        {2,4,1,1,2},{3,5,1,1,3},{5,7,1,1,4}},
    {"Heat",{"AlloyFrame","ConnectorPorts","CoolingRadiator","MagneticCoil"},
        {3,4,1,2},{5,6,1,2},{8,9,2,3}},
    {"Refine",{"AdvancedAlloyMesh","AlloyFrame","CompressionPump","ConnectorPorts","IsotopeStabilizer","StorageMatrix"},
        {3,12,6,7,1,1},{3,16,8,10,1,1},{4,24,12,15,2,2}},
    {"React",{"AlloyFrame","ConnectorPorts","IsotopeStabilizer","NanoFabricMesh","PowerCore","StorageMatrix"},
        {19,12,1,6,1,1},{26,17,1,8,1,1},{40,26,2,12,2,2}},
    {"Solar",{"AlloyFrame","ConnectorPorts","LogicChip","MagneticCoil","SolarCells"},
        {4,2,1,1,2},{6,3,1,1,2},{9,4,1,1,4}},
    {"Wind",{"AdvancedAlloyMesh","AlloyFrame","ConnectorPorts","LogicChip","TurbineBlade"},
        {1,4,2,1,2},{1,6,3,1,3},{1,9,5,1,4}}
}
for i,r in ipairs(R.list) do
    local id,parts=expected[i][1],expected[i][2]
    assert(r.id==id and R.byId[id]==r and r.index==i)
    local prev=0
    for m=1,3 do
        local q=R.quote(r,m)
        local bill=0
        assert(q.level==m+3 and #q.cost==#parts and #q.cost<=6)
        for j,part in ipairs(q.cost) do
            assert(part[1]==parts[j] and part[2]==expected[i][2+m][j],id.." mark "..m.." wrong "..part[1])
            assert(math.type(part[2])=="integer" and part[2]>0)
            bill=bill+part[2]
        end
        assert(bill>prev and bill<=113)
        prev=bill
        for _,rate in pairs(r.outputs) do
            assert(math.abs(R.amount(rate,m,60)-rate*({.5,1,2})[m]/60)<1e-7)
            assert(R.amount(rate,m,60,0)==0)
        end
    end
    assert(not R.quote(r,4))
end
assert(#R.list==9)
print("Nine hourly references, 27 shore bills and zero availability checked")

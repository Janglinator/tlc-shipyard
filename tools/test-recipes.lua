local R=assert(loadfile("src/ShipYard/Scripts/sy_recipes.lua"))()
local counts={7,4,9,7,9,24,33,8,9}
local seen={}
for i,r in ipairs(R.list) do
    assert(not seen[r.id] and R.byId[r.id]==r and r.index==i)
    seen[r.id]=true
    local prev=0
    for m=1,3 do
        local q=R.quote(r,m)
        local bill=0
        assert(q.level==m+3 and #q.cost<=6)
        for _,part in ipairs(q.cost) do
            assert(math.type(part[2])=="integer" and part[2]>0)
            bill=bill+part[2]
        end
        assert(bill>prev and bill>=counts[i]*1.5 and bill<=121)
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

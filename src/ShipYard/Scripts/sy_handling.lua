-- One-time shore orders. Row order is the permanent pin order (39 onward).
-- The running gear is part of the hull. Its live settings are derived from
-- these flags on sync, never by writing to an engine during payment.
local S=require("sy_state")
local boat=require("sy_boat")
local H={list={},byId={}}

local function row(id,label,level,rate,hint,cost)
    local r={id=id,label=label,level=level,rate=rate,hint=hint,cost=cost,installed=rate}
    H.list[#H.list+1]=r
    H.byId[id]=r
end
row("Injection","Fuel injection",3,"-15% diesel","Diesel engine only",
    {{"AlloyFrame",3},{"CompressionPump",2},{"FilteringSystem",1},{"LogicChip",1},{"ConnectorPorts",2}})
row("Motors","Efficient motors",3,"-15% power","Electric propulsion only",
    {{"AlloyFrame",3},{"MagneticCoil",4},{"CoolingRadiator",2},{"LogicChip",1},{"Copper",2}})
row("Propellers","Advanced propellers",5,"~12% faster","Forward top speed only",
    {{"AlloyFrame",6},{"TurbineBlade",8},{"AdvancedAlloyMesh",4},{"CoolingRadiator",2}})
row("Transmission","Transmission",4,"+20% launch","~25% faster reverse",
    {{"AlloyFrame",4},{"AdvancedAlloyMesh",2},{"LogicChip",3},{"CompressionPump",2},{"CoolingRadiator",2}})

local function key(b,r)
    return S.hull(b,"Handling."..(type(r)=="string" and r or r.id))
end
function H.mark(b,r) return S.read(key(b,r)) end
function H.quote(r,mark)
    if mark~=1 or H.byId[r.id]~=r then return end
    return {kind="handling",level=r.level,resource=r,mark=1,title=r.label,
        rate=r.rate,hint=r.hint,cost=r.cost}
end
function H.allowed(b,r,q)
    if not b or not q or q.kind~="handling" or q.resource~=r or q.mark~=1
        or H.byId[r.id]~=r or H.mark(b,r)~=0 then return false,"Refresh order" end
    if S.read("Level")<r.level then return false,"Needs yard level "..r.level end
    return require("sy_drive").supported(b,r.id)
end
function H.buy(b,r,near,site,time,q)
    local ok,why=S.buy(key(b,r),r.cost,function()
        if boat()~=b or not near() or select(2,require("sy_yard").berth())~=b then
            return false,"Recheck berth"
        end
        return H.allowed(b,r,q)
    end)
    if not ok then return why end
    site.animate(time,b,b)
    return r.label.." installed"
end
return H

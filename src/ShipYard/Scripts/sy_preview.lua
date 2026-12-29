-- Body centres below the machinery-room sole and native hose outlets on
-- the workshop bulkhead. Existing paid IDs stay bound to their original
-- journal entries. Only new installations use the 100-series mount codes.
local F=require("sy_fit")
local P={}
local lanes={Petrol=1,Oil=2,Fresh=3,Salt=4,Oxygen=5,Methane=6,CO2=7}

-- The stock diesel shell starts at Y=-229 and the battery at Y=309.
-- Leave room for both and for the 82 cm wide suspension plates.
local mounts={{-405,-185},{-405,180},{-491,-185},{-491,180},{-405,265},{-491,265},{-577,-185}}

function P.layout(r,code)
    local i=lanes[r.id]
    if not i then return end
    local legacy=code and F.decode(code)
    if code and not legacy and code~=100+i then return end
    return {index=100+i,x=mounts[i][1],y=mounts[i][2],z=-446,legacy=legacy}
end

function P.check(b,r)
    local f=P.layout(r)
    if not f then return false,"Unknown tank" end
    -- Reserve the complete panel once. Later tanks fill their own capped
    -- positions even when the neighbouring sockets have hoses attached.
    local S=require("sy_state")
    f.route=S.read(S.hull(b,"Trunk")..".Route")
    if f.route==0 then
        local route,why=require("sy_trunk_fit").workshop(b)
        if not route then return false,why end
        f.route=route
    end
    return true,nil,f
end
return P

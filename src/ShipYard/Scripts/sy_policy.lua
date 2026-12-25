-- This module only describes a hypothetical return to stock. No inventory,
-- vessel or save writes are permitted as part of a functional removal check.
local policy={}
function policy.inspect(stock,amount,links,dependencies)
    local report={allowed=false,refund=0,links=links,dependencies=dependencies}
    if not amount or amount<0 or not stock or stock<0 then
        report.reason="Check storage"
        return report
    end
    report.excess=math.max(0,amount-stock)
    report.reason="Removal unavailable"
    if report.excess>0 then report.reason="Above stock capacity"
    elseif links and links>0 then report.reason="Live connections"
    elseif dependencies and dependencies>0 then report.reason="Installed dependencies" end
    return report
end
return policy

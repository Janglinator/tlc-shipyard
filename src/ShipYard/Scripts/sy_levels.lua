local S=require("sy_state")
local L={}
local quests={
    {"CU5_5_WayofFluids","MOSES Field Reserve","Warehouse Alpha"},
    {"CU8_Player_Portal","Local Transfer Gate","Lazarus"},
    {"CU4_Gyro_Lost_Blueprints","Salvage Gyro","Service towers"},
    {"CU5_Dumpster","Ugly Work","MCV silos"}
}
local works={
    "Service bay", "Control room", "Pipe shop + Mk II",
    "Machine shop", "Gallery + Mk III", "Assembly + Mk IV"
}
local prices={[2]={2,3,1,1},[3]={4,5,4,1},[4]={8,8,4,2},[5]={12,12,8,4},[6]={20,16,12,6}}
local parts={"AlloyFrame","ConnectorPorts","StorageCylinder","LogicChip"}
local names={"Alloy Frame","Connector Ports","Storage Cylinder","Logic Chip"}

function L.cost(target)
    local cost={}
    for i,n in ipairs(prices[target]) do cost[i]={parts[i],n} end
    return cost
end

function L.credit(pc)
    local q=FindFirstOf("VoyageQuestSubsystem")
    local n,done=0,{}
    for i,r in ipairs(quests) do
        local a=q:GetQuestByPrimaryAssetId({PrimaryAssetType={Name=FName("Quest")},
            PrimaryAssetName=FName("DA_Quest_"..r[1])})
        done[i]=a:IsValid() and q:IsQuestsCompletedIdGameProgress(pc,a)
        if done[i] then n=n+1 end
    end
    return n,done
end

function L.purchase(target,near)
    if not prices[target] then return false,"Invalid expansion" end
    return S.buy("Level",L.cost(target),function()
        if not near() then return false,"Return to Yard Operations" end
        return target<=2+L.credit(FindFirstOf("PlayerController")),"Complete more challenges"
    end,nil,nil,target-1,target)
end

function L.panel(site,C,intro)
    local panel,quote
    local page=1
    local function near() return C.near(FindFirstOf("PlayerController"):K2_GetPawn(),panel) end
    local function draw()
        local level=S.read("Level")
        local n,done=L.credit(FindFirstOf("PlayerController"))
        local cap=2+n
        if quote and (not near() or quote~=level+1 or quote>cap) then quote=nil end
        local head="Level "..level.."   /   Limit "..cap
        local nextJob=level==6 and "Final assembly online" or ("L"..(level+1).."   "..works[level+1])
        local status=site.blocked and "CHECK LANE" or (level==0 and "West stairs / green duct" or nextJob)
        local actions={left={7,"QUESTS","View challenges"}}
        if page>1 then
            local rows={page==2 and "Challenges" or "Locations",n.." / 4 complete",
                nil,nil,nil,nil,nextJob,actions=actions}
            for i,r in ipairs(quests) do rows[i+2]=(done[i] and "OK   " or "--   ")..r[page] end
            actions.left={8,"BACK","Back to yard status"}
            actions.right=page==2 and {7,"LOCATIONS","Find challenges"} or {7,"STATUS","View yard status"}
            return rows
        end
        if S.read("Intro")==3 then
            actions.right={6,"RESUME","Resume Back in Service"}
            return {head,status,"","Back in Service","","","Introduction dismissed",actions=actions}
        end
        if level==0 or level==6 then
            return {head,status,"",level==0 and "Repair 01, 02 and 03" or "All marks available",
                level==0 and "Charge and throw switch" or "Visit Ship Engineering","",n.." / 4 complete",actions=actions}
        end
        local rows={head,status,actions=actions}
        local ready=true
        for i,r in ipairs(S.quote(L.cost(level+1))) do
            if r.have<r.need then ready=false end
            rows[2+i]=names[i].."   "..r.have.." / "..r.need
        end
        rows[7]=level>=cap and "Need "..(level-1).." quests / have "..n or (ready and "Ready" or "Bring missing parts")
        if quote then
            rows[1]="Level "..level.."  >  Level "..quote
            rows[7]=ready and "Confirm expansion" or "Bring missing parts"
            if ready then actions.left={6,"UPGRADE","Pay for yard level "..quote}
            else actions.left=nil end
            actions.right={8,"CANCEL","Cancel quote"}
        elseif level<cap then actions.right={6,"REVIEW","Review yard level "..(level+1)} end
        return rows
    end
    panel=C.new(site,-1550,C.quay,"YARD OPERATIONS",draw,function(key)
        if key==8 then page,quote=1,nil return "Back" end
        if key==7 then page,quote=page%3+1,nil return end
        if key~=6 or page~=1 then return end
        if S.read("Intro")==3 then
            quote=nil
            return intro.resume() and "Introduction active" or "Check Beacon 49"
        end
        local target=S.read("Level")+1
        if target==1 then return "Restore power first" end
        if target>6 then return "Fully restored" end
        if target>2+L.credit(FindFirstOf("PlayerController")) then quote=nil return "Check challenges" end
        if quote~=target then quote=target return end
        quote=nil
        local ok,why=L.purchase(target,near)
        return ok and ("Level "..target.." restored") or why
    end,true)
end
return L

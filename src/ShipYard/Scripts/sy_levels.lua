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
        if page>1 then
            local rows={head,n.." / 4 challenges",nil,nil,nil,nil,nextJob,"F7 Next   F8 Back"}
            for i,r in ipairs(quests) do rows[i+2]=(done[i] and "OK   " or "--   ")..r[page] end
            return rows
        end
        if S.read("Intro")==3 then return {head,status,"Back in Service","F6 Accept again","","","","F7 Challenges"} end
        if level==0 or level==6 then
            return {head,status,level==0 and "Repair 01 + 02" or "All marks available",
                level==0 and "Throw breaker 03" or "Visit Ship Engineering","","",n.." / 4 complete","F7 Challenges"}
        end
        local rows={head,status}
        local ready=true
        for i,r in ipairs(S.quote(L.cost(level+1))) do
            if r.have<r.need then ready=false end
            rows[2+i]=names[i].."   "..r.have.." / "..r.need
        end
        rows[7]=level>=cap and "Need "..(level-1).." quests / have "..n or (ready and "Ready" or "Bring missing parts")
        rows[8]=quote and "F6 Buy   F8 Cancel" or "F6 Quote   F7 Challenges"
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
        if target>2+L.credit(FindFirstOf("PlayerController")) then quote=nil return "F7 Check challenges" end
        if quote~=target then quote=target return "F6 Buy   F8 Cancel" end
        quote=nil
        local ok,why=L.purchase(target,near)
        return ok and ("Level "..target.." restored") or why
    end)
end
return L

local S=require("sy_state")
local cargo=require("sy_cargo_order")
local L={}
local quests={
    {"CU5_5_WayofFluids","MOSES Field Reserve","Warehouse Alpha"},
    {"CU8_Player_Portal","Local Transfer Gate","Lazarus"},
    {"CU4_Gyro_Lost_Blueprints","Salvage Gyro","Service towers"},
    {"CU5_Dumpster","Ugly Work","MCV silos"}
}
local function hold(level)
    return cargo.list[1].label.." "..cargo.label(level)
end
-- Show the incremental gains even on future and previously bought levels.
local works={
    {"Service bay","Rivet","Hull diagnostic","Tanks Mk I",hold(1),"Fixed connections","Step with new tank"},
    {"Control room",hold(2),"Reserve settings","High flow","Wall socket per store","Moonpool + services","Dive sonar I / II"},
    {"Pipe shop","Tanks Mk II",hold(3),"Fuel injection","Efficient motors","Reinforced hull"},
    {"Machine shop",hold(4),"Machines I   50%","20 m line reels","Transmission","Advanced stabilizer","Dive sonar Mk III"},
    {"Gallery","Tanks Mk III",hold(5),"Machines II   100%","Universal trunk","Advanced propellers","Composite armor"},
    {"Assembly hall","Tanks Mk IV",hold(6),"Repeat +400 kg","Machines III   200%","Wireless power"}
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
    local panel,quote,target
    local page=1
    local function near() return C.near(FindFirstOf("PlayerController"):K2_GetPawn(),panel) end
    local function draw()
        local level=S.read("Level")
        local n,done=L.credit(FindFirstOf("PlayerController"))
        local cap=2+n
        local paused=S.read("Intro")==3
        if quote and (paused or not near() or quote~=level+1 or quote>cap) then quote=nil end
        target=target or math.min(level+1,6)
        local a,work={},works[target]
        local r={actions=a,level=level,target=target,review=quote,blocked=site.blocked,
            cap=cap,count=n,levels=works,unlocks={table.unpack(work,2)},data={}}
        if not quote then
            for i=1,6 do
                if i~=target or page~=1 then
                    a["level"..i]={10+i,works[i][1],"Inspect level "..i}
                end
            end
        end
        if page>1 then
            r.quests=true
            r.title=page==2 and "QUALIFYING QUESTS" or "QUEST LOCATIONS"
            r.rule="Completed   "..n.." / 4     Limit   L"..cap
            for i,q in ipairs(quests) do
                r.data[i]={q[page],done[i] and "Done" or "Open",done[i]}
            end
            r[7]=target<3 and "No quests required" or ("Level "..target.." requires "..(target-2).." of 4")
            a.left={8,"BACK","Back to level "..target}
            a.right=page==2 and {7,"LOCATIONS","Find challenges"} or {7,"STATUS","View yard status"}
            return r
        end
        r.title=quote and "CONFIRM   /   LEVEL "..quote or ("L"..target.."   /   "..work[1]:upper())
        a.left={7,"QUESTS","View challenges"}
        if target==1 then
            r.rule="Commissioning"
            for i,v in ipairs({{"Rivet","Rail"},{"Engineering","Engineering"},{"Switch","Switch"}}) do
                local ready=level>0 or S.read(v[2])==1
                r.data[i]={v[1],level>0 and "Online" or ready and "Ready" or "Offline",ready}
            end
            local wh=S.read("Charge")
            r.data[4]={"Starter",wh.." / 1000 Wh",level>0 or wh>=1000}
            r[7]=level>0 and "Bay online" or "Mains offline"
        else
            local ready=true
            local needed=target-2
            local requirement=needed==0 and "No quests" or needed==1 and "1 quest" or (needed.." quests")
            r.rule="Requires   L"..(target-1).."     /     "..requirement
            if target<=level then
                for i,need in ipairs(prices[target]) do r.data[i]={names[i],need.." paid",true} end
            else
                for i,line in ipairs(S.quote(L.cost(target))) do
                    local enough=line.have>=line.need
                    if not enough then ready=false end
                    r.data[i]={names[i],line.have.." / "..line.need,enough}
                end
            end
            if target<=level then r[7]="Level restored"
            elseif target~=level+1 then r[7]="Requires level "..(target-1)
            elseif target>cap then r[7]="Quest credit   "..n.." / "..needed
            else
                r[7]=ready and (quote and "Confirm expansion" or "Ready for review") or "Missing parts"
                if quote then
                    a.left=ready and {6,"UPGRADE","Pay for yard level "..quote} or nil
                    a.right={8,"CANCEL","Cancel quote"}
                else
                    a.right={6,"REVIEW","Review yard level "..target}
                end
            end
        end
        if paused then
            r[7]="Back in Service   /   Paused"
            a.right={9,"RESUME","Resume Back in Service"}
        end
        return r
    end
    panel=C.new(site,site.operationsX,C.quay,"YARD OPERATIONS",draw,function(key)
        if key==8 then page,quote=1,nil return end
        if key==7 then page,quote=page%3+1,nil return end
        if key==9 and S.read("Intro")==3 then
            return intro.resume() and "Introduction active" or "Check Beacon 49"
        end
        if key>=11 and key<=16 and not quote then target,page=key-10,1 return end
        if key~=6 or page~=1 or target<2 or target~=S.read("Level")+1 then return end
        if target>2+L.credit(FindFirstOf("PlayerController")) then quote=nil return "Quest credit changed" end
        if quote~=target then quote=target return end
        quote=nil
        local ok,why=L.purchase(target,near)
        if not ok then return why end
        local restored=target
        target=nil
        return "Level "..restored.." restored"
    end,true,"operations")
end
return L

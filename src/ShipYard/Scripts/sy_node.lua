-- One optional nine-port panel per Universal trunk. It has no inventory
-- of its own and never borrows a branch tap or changes either fixed bank.
local S=require("sy_state")
local K=require("sy_catalog")
local D=require("sy_storage")
local M=require("sy_mount")
local F=require("sy_trunk_fit")
local flow=require("sy_flow")
local boat=require("sy_boat")
local N={}
local function key(b) return S.hull(b,"Trunk") end
function N.owned(b)
    return b~=nil and S.read("Level")>=5 and S.read(key(b))==1
end
function N.mount(b)
    if not b then return end
    return M.read(S.read,key(b)..".Node")
end

local function overlap(m,f,x,y,z)
    return M.panelOverlap(m,56,69,f,x,y,z)
end
function N.reserved(b,m,x,y,z)
    return overlap(N.mount(b),m,x or 14,y or 14,z or 14)
end
local function clear(b,m)
    local index=S.read(key(b)..".Route")
    for n=1,2 do
        local f=F.site(index,n)
        if f and overlap(m,f,f.legacy and 56 or 8,56,69) then return false,"Keep trunk clear" end
        if overlap(m,require("sy_cargo_ports").site(b,n),8,32,42) then return false,"Keep cargo hatch clear" end
    end
    if overlap(m,require("sy_cabinet").site(b),8,68,57) then return false,"Keep controls clear" end
    if require("sy_gauges").reserved(b,m,56,69) then return false,"Keep storage display clear" end
    if overlap(m,require("sy_wireless").mount(b),14,14,14) then return false,"Keep transmitter clear" end
    for _,r in ipairs(K.list) do
        if flow.owned(b,r) then
            for j=1,2 do
                local _,tap=flow.tap(b,r,j)
                if overlap(m,tap,14,14,14) then return false,"Keep wall sockets clear" end
            end
        end
    end
    return true
end

local function check(b,m,commit)
    if not b or b~=boat() then return false,"Aim at the main ship" end
    if not N.owned(b) then return false,"Requires Universal trunk" end
    if not S.check() or FindFirstOf("VoyageGameStateSubsystem"):HasPendingSaveGame() then
        return false,"Saving / Retry later"
    end
    local prior=N.mount(b)
    if prior and require("sy_service").time(b)<30 then return false,"Waiting for saved cables" end
    local stores={}
    if prior or commit then
        for i,r in ipairs(K.list) do
            if r.stock>0 or D.mark(b,r)>0 then
                local a=D.resolve(b,r)
                if not a then return false,"Check "..r.label.." storage" end
                if prior then
                    local v=flow.bank(b,a,r,"Node")
                    if not v then return false,"Waiting for node sockets" end
                    if v:IsSocketConnectedOrHasCable() then return false,"Disconnect "..r.label.." first" end
                end
                stores[i]=a
            end
        end
    end
    local test=commit and M.clear or M.free
    local ok,why=test(b,m,nil,56,69)
    if ok then ok,why=clear(b,m) end
    return ok,why,stores,prior
end
function N.check(b,m)
    local survey <close> = require("sy_fit").beginSync(true)
    local ok,why=check(b,m,false)
    return ok,why
end

local function install(b,m,stores,created,moving)
    for i,a in pairs(stores) do
        local slot=F.slot(m,i,3)
        local v=flow.bank(b,a,K.list[i],"Node",slot,created)
        if moving then flow.position(b,v,slot,true) end
    end
    F.syncNode(b,m,stores)
end

function N.place(b,m)
    local ok,why,stores,prior=check(b,m,true)
    if not ok then return false,why end
    local created={}
    local prefix=key(b)..".Node"
    local function apply()
        install(b,m,stores,created,prior)
        M.write(S.set,prefix,m)
    end
    if not pcall(apply) then
        flow.undoBanks(created)
        if prior then
            install(b,prior,stores,nil,true)
            M.write(S.set,prefix,prior)
        else
            F.syncNode(nil)
            S.set(prefix..".x",0)
        end
        return false,"Node placement canceled"
    end
    return true,"Universal node fitted"
end

function N.sync(b,stores)
    if not N.owned(b) then F.syncNode(nil) return end
    if not stores then return end -- hull registry still streaming
    local m=N.mount(b)
    if not m then F.syncNode(nil) return end
    install(b,m,stores)
end
return N

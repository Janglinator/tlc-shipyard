-- Run from the repository root with Lua 5.4. Emit one JSON object per
-- purchase, plus the three native repairs and one example repeat order.
-- Only quote functions run. Never create a vessel or a payment journal.
local modules={sy_state={},sy_boat={},sy_storage={},sy_mount={},sy_trunk_fit={},sy_cycle={}}
local env=setmetatable({require=function(id) return assert(modules[id],id) end},{__index=_G})
local function read(name)
    local id="sy_"..name
    modules[id]=assert(loadfile("src/ShipYard/Scripts/"..id..".lua","t",env))()
    return modules[id]
end
local cargo=read("cargo_order")
local moon=read("moon_order")
local levels,catalog,recipes=read("levels"),read("catalog"),read("recipes")
local reel=read("reel")
local flow,trunk,wireless,handling=read("flow"),read("trunk"),read("wireless"),read("handling")

-- Only string-keyed objects and scalar values. Keep the dump stable
-- regardless of VM hash order. Reject control characters in labels.
local function json(value)
    if type(value)=="string" then
        assert(not value:find("%c"),"Unexpected control character")
        return '"'..value:gsub('\\','\\\\'):gsub('"','\\"')..'"'
    end
    if type(value)=="number" or type(value)=="boolean" then return tostring(value) end
    local entries={}
    for k,v in pairs(value) do
        assert(type(k)=="string")
        entries[#entries+1]=json(k)..":"..json(v)
    end
    table.sort(entries)
    return "{"..table.concat(entries,",").."}"
end

local function emit(group,id,name,q,row)
    row=row or {}
    row.group,row.id,row.name=group,id,name
    row.tier,row.level=q.mark or 1,q.level
    row.rate,row.hint=q.rate,q.hint
    if q.total then row.before,row.total,row.gain=q.before,q.total,q.total-q.before end
    row.cost={}
    for _,part in ipairs(q.cost) do
        local item,n=table.unpack(part)
        assert(math.type(n)=="integer" and n>0)
        row.cost[item]=(row.cost[item] or 0)+n
    end
    assert(next(row.cost))
    print(json(row))
end

-- Native wrench recipes, outside the quote catalog. See README, Power and
-- repairs, and the two native template checks in docs/m2.md (SY-211).
local array={level=1,cost={{"Iron",4},{"Copper",2},{"Plastic",2}}}
emit("Repair","Rail","Rivet",array)
emit("Repair","Engineering","Ship Engineering",array)
emit("Repair","Switch","Power switch",{level=1,cost={{"Iron",4}}})
for level=2,6 do
    emit("Yard","Level","Yard level",{level=level,mark=level,cost=levels.cost(level)})
end

-- As in sy_storage.resolve, the factory battery and diesel tank count.
-- 'tanks' lists only additional storage orders needed on a stock ship.
local function tanks(inputs,outputs)
    local required={}
    for _,r in ipairs(catalog.list) do
        if (inputs[r.id] or outputs[r.id]) and r.stock==0 then required[r.id]=1 end
    end
    return required
end
for _,r in ipairs(catalog.list) do
    for mark=1,#catalog.marks do
        emit("Tank",r.id,r.label,catalog.quote(r,mark),
            {stock=r.stock,unit=r.unit,skill=r.skill})
    end
    local required=tanks({[r.id]=true},{})
    emit("Flow",r.id,r.label.." high flow",flow.quote(r),{tanks=required})
    emit("Reel",r.id,r.label.." hose reels",reel.quote(r),{tanks=required,flow=r.id})
end
for _,service in ipairs({trunk,wireless}) do
    local r=service.list[1]
    emit("Distribution",r.id,r.label,service.quote(r,1))
end
for _,r in ipairs(handling.list) do
    emit("Handling",r.id,r.label,handling.quote(r,1))
end
local hold=cargo.list[1]
for mark=1,7 do
    emit("Cargo",hold.id,mark==7 and "Cargo expansion" or hold.label,
        cargo.quote(hold,mark),{repeatable=mark==7})
end
for _,r in ipairs(moon.list) do
    for mark=1,r.id=="Sonar" and 3 or 1 do
        local q=moon.quote(r,mark)
        emit("Moonpool",r.id,q.title,q,{range=r.id=="Sonar" and moon.range(mark) or nil})
    end
end

-- Nameplate amounts per game hour at full source availability. All
-- capacities and rates use native units (litres, or Wh for Battery).
local function rates(parts,mark)
    local result={}
    for id,n in pairs(parts) do result[id]=recipes.amount(n,mark,3600) end
    return result
end
for _,r in ipairs(recipes.list) do
    for mark,speed in ipairs(recipes.speed) do
        emit("Machine",r.id,r.label,recipes.quote(r,mark),{
            inputs=rates(r.inputs,mark),outputs=rates(r.outputs,mark),
            source=r.source,speed=speed,tanks=tanks(r.inputs,r.outputs)
        })
    end
end

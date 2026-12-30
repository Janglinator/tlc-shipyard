-- The station liner samples its wear in world space. Give the moving
-- hull painted sheets with physical, recessed seams on both faces instead.
local trim={medX=-1999,medY=16}

function trim.liner(bar,x,y,z,length,depth,height,yaw)
    local athwart=math.abs(yaw)==90
    local function sheet(offset,dz,w,d,h,finish)
        if athwart then bar(x,y+offset,z+dz,d,w,h,finish)
        else bar(x+offset,y,z+dz,w,d,h,finish) end
    end
    sheet(0,0,length,depth-1,height,"rubber")
    local count=math.ceil(length/250)
    local bay=length/count
    for i=1,count do
        local at=bay*(i-.5)-length/2
        sheet(at,height/4,bay-.8,depth,height/2-.8,"porcelain")
        sheet(at,-height/4,bay-.8,depth,height/2-.8,"mist")
    end
    -- Match the narrow red boot stripe over the lower deck skirting.
    sheet(0,-height/2+42,length-.5,depth+.5,19,"oxide")
end

-- One service frame carries the drum, both banks of cylinders and the
-- fairlead. Bring the mounts into the wall at Y 625 and stop short of
-- the sliding cover. The bottle stems continue into the overhead beam.
local function winch(part,bar)
    bar(-1745,622,-244,350,10,198,"enamel")
    part("beam",-1745,606,-339,363,42,12)
    bar(-1745,602,-218,364,52,254)
    bar(-1745,612,-237,153,14,137,"steel")
    part("beam",-1745,608,-182,155,29,15)
    part("winch",-1745,596,-228,119,37,70,180)
    part("pipe",-1745,596,-228,157,13,13)
    part("pipe",-1745,592,-287,137,12,12)
    for side=-1,1,2 do
        local x=-1745+side*63
        -- Bearing cheeks carry the axle into the backplate and fairlead.
        part("girder",x,600,-237,114,39,13,0,90)
        bar(x,603,-228,10,37,53,"steel")
        part("coupler",x+side*11,596,-228,9,24,24)
        bar(x,603,-286,16,41,27,"enamel")
        part("coupler",x-side*10,592,-287,7,18,18)
        for _,d in ipairs({102,147}) do
            x=-1745+side*d
            part("tank",x,603,-254,36,36,130)
            part("lid",x,603,-180,36,36,18)
            part("foot",x,603,-327,36,36,16)
            part("pipe",x,603,-133,81,9,9,0,90)
        end
    end
end

-- Pressure bottles in the port recess. A common sill seats the feet and
-- carries the load back to the wall. The stems meet the overhead header
-- between its collars. Leave the centre of the recess clear to walk in.
local function bottles(part,bar)
    local x,y=-1334,-595
    bar(x,-623,-250,283,8,225,"enamel")
    part("beam",x,-596,-363,284,62,18)
    part("pipe",x,y,-147,251,17,17)
    for side=-1,1,2 do
        local u=x+side*122
        part("coupler",u,y,-147,13,26,26)
        part("girder",u,-605,-245,221,45,14,0,90)
    end
    for i=1,4 do
        local u=x+(i-2.5)*56
        part("foot",u,y,-345,45,45,21)
        part("tank",u,y,-264,45,45,144)
        part("lid",u,y,-182,45,45,22)
        part("pipe",u,y,-161,29,11,11,0,90)
    end
    bar(x,-596,-253,285,64,240)
end

-- Shallow steel locker doors sit above the kick rail. The backing plate,
-- casing and collision extents all follow the same wall orientation.
local function locker(part,bar,x,y,yaw)
    local dx=yaw==-90 and 1 or 0
    local dy=yaw==180 and -1 or 0
    local function plate(offset,w,d,color)
        bar(x+dx*offset,y+dy*offset,-247,dx==1 and d or w,dx==1 and w or d,212,color)
    end
    plate(2,121,8,"enamel")
    part("panel",x+dx*16,y+dy*16,-247,118,24,209,yaw)
    plate(14,121,32)
end

-- Use the recessed service wings beside the stock stairs. The aft walk
-- must stay clear of panels so the starboard wing is accessible at anchor.
function trim.build(part,bar,light,pool,asset)
    local wallX,centerY=trim.medX,trim.medY
    for _,y in ipairs({-470,-348}) do locker(part,bar,wallX,y,-90) end
    if pool.med then
        require("sy_moon_med").build(pool,part,bar,asset,wallX,centerY)
    else
        -- Keep the wider vent back from the turn onto the aft walk.
        bar(wallX+2,-24,-249,8,140,147,"steel")
        part("vent",wallX+17,-24,-249,26,134,138)
        bar(wallX+14,-24,-249,33,137,140)
    end

    -- Paired risers, strapped into the port bulkhead at the collars.
    for _,x in ipairs({-1848,-1780}) do
        part("pipe",x,-599,-244,304,35,35,0,90)
        for _,z in ipairs({-340,-159}) do
            bar(x,-616,z,46,24,22,"steel")
            part("coupler",x,-599,z,18,44,44,0,90)
        end
        bar(x,-603,-244,46,53,304)
    end
    bar(-1654,-623,-244,66,8,123,"enamel")
    part("box",-1654,-607,-244,57,27,114)
    bar(-1654,-610,-244,67,36,124)
    bottles(part,bar)
    for _,x in ipairs({-1393,-1271}) do locker(part,bar,x,-357,180) end
    bar(-1127,-491,-247,8,135,143,"steel")
    part("vent",-1142,-491,-247,26,130,138,180)
    bar(-1140,-491,-247,33,137,145)

    winch(part,bar)
    -- Starboard. Move the gearbox and yellow hatch out of the pool lane.
    -- The overhead feed terminates inside both uprights.
    -- Enclose the stock line turning through the stair-side deckhead.
    bar(-1156,312,-114,90,78,65,"steel")
    bar(-1156,312,-114,90,78,65)
    for _,y in ipairs({300,608}) do bar(-1136,y,-248,27,26,294) end
    bar(-1140,454,-135,28,321,28)
    bar(-1128,454,-242,10,247,130,"enamel")
    bar(-1138,454,-242,31,237,119)
    part("gearbox",-1138,454,-242,237,31,119,90)
    part("pipe",-1140,454,-135,320,19,19,90)
    for side=-1,1,2 do
        part("coupler",-1140,454+side*141,-135,22,27,27,90)
        part("girder",-1136,454+side*154,-248,293,22,24,0,90)
    end
    bar(-1331,284,-256,157,8,232,"enamel")
    part("panel",-1331,298,-256,154,24,225)
    bar(-1331,296,-256,154,31,226)
    -- Match the neighbouring service bay lights and keep the deckhead
    -- clear of the sightline between the two wings.
    part("strip",-1334,-472,-98,154,55,12)
    part("strip",-1766,0,-98,157,55,12)
    part("light",-1745,320,-100,190,70,15)
    part("strip",-1340,454,-98,154,55,12)
    part("strip",-1780,-416,-98,154,55,12)
    -- Keep the overhead hotspot off the sonar glass.
    light(-1766,-26,-173,435,720,1,.83,.66):SetSpecularScale(.01)
    light(-1745,320,-167,400,610,.69,.9,1)
    light(-1780,-416,-178,375,440,1,.85,.68)
    light(-1334,-472,-178,345,470,.74,.91,1)
    light(-1340,454,-178,345,470,.74,.91,1)
end
return trim

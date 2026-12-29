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
end

-- One service frame carries the drum, both banks of cylinders and the
-- fairlead. Bring the mounts into the wall at Y 625 and stop short of
-- the sliding cover. The bottle stems continue into the overhead beam.
local function winch(part,bar)
    bar(-1745,622,-244,350,10,198,"enamel")
    part("beam",-1745,606,-339,363,42,12)
    bar(-1745,602,-231,352,50,224)
    bar(-1745,612,-237,153,14,137,"steel")
    part("beam",-1745,608,-182,155,29,15)
    part("winch",-1745,596,-228,119,37,70,180)
    part("pipe",-1745,596,-228,161,13,13)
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

-- Use the recessed service wings beside the stock stairs. The aft walk
-- must stay clear of panels so the starboard wing is accessible at anchor.
function trim.build(part,bar,light,pool,asset)
    local wallX,centerY=trim.medX,trim.medY
    for _,y in ipairs({-470,-350}) do
        bar(wallX+2,y,-256,8,121,232,"enamel")
        part("panel",wallX+16,y,-256,118,24,225,-90)
        bar(wallX+14,y,-256,31,118,226)
    end
    if pool.med then
        require("sy_moon_med").build(pool,part,bar,asset,wallX,centerY)
    else
        -- Keep the wider vent back from the turn onto the aft walk.
        bar(wallX+2,-24,-249,8,140,147,"steel")
        part("vent",wallX+17,-24,-249,26,134,138)
        bar(wallX+14,-24,-249,33,137,140)
    end

    -- Port returns meet a continuous foot plate and penetrate the deckhead.
    bar(-1766,-603,-389,312,48,16,"steel")
    for i=0,2 do
        local x=-1890+i*124
        bar(x,-603,-241,45,46,302)
        part("pipe",x,-603,-237,294,38,38,0,90)
        for _,z in ipairs({-350,-160}) do part("coupler",x,-603,z,18,45,45,0,90) end
    end

    winch(part,bar)
    -- Starboard. Move the gearbox and yellow hatch out of the pool lane.
    -- The overhead feed terminates inside both uprights.
    -- Enclose the stock line turning through the stair-side deckhead.
    bar(-1156,312,-114,90,78,65,"steel")
    bar(-1156,312,-114,90,78,65)
    for _,y in ipairs({300,608}) do bar(-1135,y,-248,26,24,294) end
    bar(-1140,454,-135,22,318,23)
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
    -- Port. Keep the output housing below the feed hose and clear of
    -- the last cylinder of the exposed drive.
    bar(-1165,-491,-388,97,166,19,"enamel")
    part("generator",-1165,-491,-282,158,93,196,90)
    bar(-1165,-491,-282,93,164,196)
    part("beam",-1139,-491,-110,195,39,27,90)
    part("hose",-1140,-491,-141,185,35,83,90)
    bar(-1140,-491,-141,36,185,83)
    part("strip",-1766,0,-98,157,55,12)
    part("light",-1745,320,-100,190,70,15)
    part("strip",-1340,454,-98,154,55,12)
    part("strip",-1780,-416,-98,154,55,12)
    -- Keep the overhead hotspot off the sonar glass.
    light(-1766,-26,-173,435,720,1,.83,.66):SetSpecularScale(.01)
    light(-1745,320,-167,400,610,.69,.9,1)
    light(-1780,-416,-250,400,450,1,.62,.36)
    light(-1340,454,-178,345,470,.74,.91,1)
end
return trim

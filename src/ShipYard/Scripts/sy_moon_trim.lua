-- The station liner samples its wear in world space. Give the moving
-- hull painted sheets with physical, recessed seams on both faces instead.
local trim={}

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
-- fairlead. Bring the mounts into the wall at Y 553 and stop short of
-- the sliding cover. The bottle stems continue into the overhead beam.
local function winch(part,bar)
    bar(-1766,550,-244,350,10,198,"enamel")
    part("beam",-1766,534,-339,363,42,12)
    bar(-1766,534,-231,352,42,224)
    bar(-1766,540,-237,153,14,137,"steel")
    part("beam",-1766,536,-182,155,29,15)
    part("winch",-1766,524,-228,119,37,70,180)
    part("pipe",-1766,524,-228,161,13,13)
    part("pipe",-1766,520,-287,137,12,12)
    for side=-1,1,2 do
        local x=-1766+side*63
        -- Bearing cheeks carry the axle into the backplate and fairlead.
        part("girder",x,528,-237,114,39,13,0,90)
        bar(x,531,-228,10,37,53,"steel")
        part("coupler",x+side*11,524,-228,9,24,24)
        bar(x,531,-286,16,41,27,"enamel")
        part("coupler",x-side*10,520,-287,7,18,18)
        for _,d in ipairs({102,147}) do
            x=-1766+side*d
            part("tank",x,531,-254,36,36,130)
            part("lid",x,531,-180,36,36,18)
            part("foot",x,531,-327,36,36,16)
            part("pipe",x,531,-133,81,9,9,0,90)
        end
    end
end

function trim.build(part,bar,light)
    -- Aft wall, inner face X -1978. The vent, relay and doors each
    -- overlap a mounting flange, even at the recessed panel joints.
    for _,y in ipairs({-435,-275,320}) do
        bar(-1976,y,-256,8,158,232,"enamel")
        part("panel",-1962,y,-256,154,24,225,-90)
    end
    bar(-1976,-28,-249,8,147,147,"steel")
    part("vent",-1961,-28,-249,26,138,138)
    bar(-1976,82,-256,8,48,103,"enamel")
    part("box",-1960,82,-256,43,31,98,-90)

    -- Port returns meet a continuous foot plate and penetrate the deckhead.
    bar(-1766,-531,-389,312,48,16,"steel")
    for i=0,2 do
        local x=-1890+i*124
        bar(x,-531,-244,38,38,285)
        part("pipe",x,-531,-237,294,38,38,0,90)
        for _,z in ipairs({-350,-160}) do part("coupler",x,-531,z,18,45,45,0,90) end
    end

    winch(part,bar)
    -- Fore wall, X -1551. Terminate the feed inside both uprights.
    -- Keep the space beside the companionway free for the anchor lever.
    bar(-1554,320,-242,10,247,130,"enamel")
    bar(-1564,320,-242,31,237,119)
    part("gearbox",-1564,320,-242,237,31,119,90)
    part("pipe",-1566,320,-135,320,19,19,90)
    for side=-1,1,2 do
        part("coupler",-1566,320+side*141,-135,22,27,27,90)
        part("girder",-1562,320+side*154,-248,293,22,24,0,90)
    end
    bar(-1591,-375,-388,97,180,19,"enamel")
    part("generator",-1591,-375,-282,174,93,196,90)
    bar(-1591,-375,-282,93,174,196)
    part("beam",-1565,-374,-110,257,39,27,90)
    part("hose",-1566,-374,-141,245,35,83,90)

    part("strip",-1766,0,-98,157,55,12)
    part("light",-1766,320,-100,190,70,15)
    light(-1766,-26,-173,435,720,1,.83,.66)
    light(-1766,320,-167,400,610,.69,.9,1)
    light(-1766,-373,-257,330,450,1,.62,.36)
end
return trim

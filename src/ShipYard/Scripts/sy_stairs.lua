-- Mirrored fire stairs. Distances across the quay are positive on both
-- sides until they are passed to the site. The first turn meets the gallery.
local G = require("sy_geometry")
local rise, run = 685, 1100
local slope = math.sqrt(run*run + rise*rise)
local angle = math.deg(math.atan(rise/run))
local edges = {-1,1}

local function flight(s,side,index)
    local outgoing = index%2==0
    local x = outgoing and 2750 or 3450
    local direction = outgoing and side or -side
    local y,z = side*3550,100+(index+.5)*rise
    local rot = G.rot(90*direction,angle)

    -- The top face of the ramp starts and ends flush with the landings.
    -- Offset along the slope normal so increasing thickness never makes a
    -- lip at either end. A small overlap closes seams for moving capsules.
    local half = 21
    s.solid(x,y+direction*half*rise/slope,z-half*run/slope,slope+10,694,2*half,rot)
    s.mesh("beam",x,y,z-35,slope+20,63,47,rot)
    for step=1,30 do
        local t = (step-.5)/30-.5
        s.mesh("step",x,y+direction*t*run,z+t*rise-10,654,49,20,direction>0 and 180 or 0)
    end
    for _,edge in ipairs(edges) do
        local post = x+edge*320
        s.mesh("girder",post,y,z-29,slope+28,50,63,rot)
        -- Pole meshes run along local Z. Both rails terminate at posts.
        for _,h in ipairs({58,119}) do
            s.mesh("pole",post,y,z+h,10,10,slope+6,G.rot(90*direction,angle-90))
        end
        for j=-3,3 do
            s.mesh("pole",post,y+direction*run*j/6,z+rise*j/6+53,11,11,135)
        end
        s.solid(post,y,z+39,slope+12,45,145,rot)
    end
end

local function rail(s,x,y,z,length,alongX)
    local n=math.ceil(length/400)
    for i=1,n do
        local d=((i-.5)/n-.5)*length
        s.mesh("rail",x+(alongX and d or 0),y+(alongX and 0 or d),z+61,
            16,length/n,126,alongX and 90 or 0)
    end
    s.solid(x,y,z+61,alongX and length or 16,alongX and 16 or length,126)
end

local function landing(s,side,index)
    local outer = index%2==1
    local y = side*(outer and 4325 or 2800)
    local depth = outer and 450 or 400
    local z = 100+index*rise
    local left = index==1 and 2200 or 2400
    local length = 3800-left
    local x = left+length/2
    local back = side*(outer and 4515 or 2635)
    local lip = side*(outer and 4100 or 3000)
    for i=1,4 do
        s.mesh("grate",left+(i-.5)*length/4,y,z-9,length/4,depth,18)
    end
    for _,v in ipairs({back,lip}) do
        s.mesh("girder",x,v,z-45,length,64,58)
    end
    for _,u in ipairs({2435,3100,3765}) do
        s.mesh("beam",u,y,z-40,depth,74,52,90)
    end
    s.solid(x,y,z-37,length,depth,74)
    rail(s,x,back,z,length,true)
    rail(s,3784,y,z,depth,false)
    if index==1 then
        -- Leave the west end open for the short bridge from the gallery.
        rail(s,2320,lip,z,240,true)
    else
        rail(s,2416,y,z,depth,false)
    end

    -- Each turn has a sign panel bolted to the rear railing. A task light
    -- is recessed into the underside of its front girder.
    local facing = outer and -side or side
    local function board(u,text)
        s.mesh("wall",u,back,z+73,490,26,98)
        s.label(u,back+facing*16,z+59,90*facing,35,text)
    end
    board(2750,index==1 and "GALLERY" or "0"..index)
    board(3450,"ROOF  /  05")
    s.mesh("strip",3100,lip,z-80,276,51,19)
    s.solid(3100,lip,z-80,276,51,19)
    s.light(3100,lip,z-126,1010,4700,true)
end

return function(s,side)
    -- Two rows of uninterrupted columns carry the landing crossbeams
    -- and tie the deck to the rim of the opening in the roof.
    for _,x in ipairs({2435,3765}) do
        for _,v in ipairs({2635,3000,4100,4515}) do
            s.mesh("girder",x,side*v,1800,3400,67,67,G.rot(0,90))
            s.solid(x,side*v,1800,67,67,3400)
            s.mesh("yellow",x,side*v,147,78,78,94)
        end
    end
    for index=0,4 do
        flight(s,side,index)
        if index>0 then landing(s,side,index) end
    end
    -- A lit lintel spans the two channel-facing columns. Keep the path
    -- below it free even when the main switch is open.
    s.mesh("girder",3100,2635*side,506,1380,63,146)
    s.mesh("wall",3100,2606*side,503,1310,37,129)
    s.solid(3100,2623*side,506,1380,89,146)
    s.label(3100,2584*side,472,-90*side,64,"ROOF ACCESS")
    s.mesh("strip",2750,2635*side,425,354,53,22)
    s.light(2750,2635*side,356,760,3100,true)

    -- Close the well on three sides, leaving only the top flight open.
    -- The beams bear on the columns and carry the guardrails around
    -- the 14 x 15 m cutout, including the edge opposite the last turn.
    for _,x in ipairs({2435,3765}) do
        s.mesh("girder",x,3350*side,3488,1500,65,74,90)
        s.solid(x,3350*side,3488,65,1500,74)
        rail(s,x,3350*side,3525,1500,false)
    end
    s.mesh("girder",3100,2635*side,3488,1400,65,74)
    s.solid(3100,2635*side,3488,1400,65,74)
    rail(s,3100,2635*side,3525,1400,true)
    rail(s,3450,4110*side,3525,700,true)
    s.mesh("wall",3100,2635*side,3598,712,26,98)
    s.label(3100,2618*side,3580,-90*side,42,side<0 and "SERVICE HALL" or "PUMP HOUSE")
end

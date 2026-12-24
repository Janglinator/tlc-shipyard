local G=require("sy_geometry")
local sides={-1,1}
local H=3525

local function slab(s,x1,x2,y1,y2)
    local dx,dy=x2-x1,y2-y1
    local nx,ny=math.ceil(dx/1600),math.ceil(dy/1600)
    local w,d=dx/nx,dy/ny
    for i=1,nx do
        for j=1,ny do
            local x,y=x1+w*(i-.5),y1+d*(j-.5)
            s.mesh("floor",x,y,H-18,w+.5,d+.5,36)
            s.mesh("ceiling",x,y,H-62,w+.5,d+.5,90,G.rot(0,0,180))
        end
    end
    s.pad((x1+x2)/2,(y1+y2)/2,H-53,dx,dy,106)
end

local function parapet(s,x,y,length,alongX)
    local n=math.ceil(length/400)
    local w=length/n
    for i=1,n do
        local off=(i-.5)*w-length/2
        local u,v=x+(alongX and off or 0),y+(alongX and 0 or off)
        s.mesh("girder",u,v,H+14,w+1,60,47,alongX and 0 or 90)
        s.mesh("rail",u,v,H+92,23,w,130,alongX and 90 or 0)
    end
    s.solid(x,y,H+78,alongX and length or 46,alongX and 46 or length,156)
end

-- Keep a single continuous build surface between both sets of access stairs.
return function(s)
    local m=s.mesh
    slab(s,-5240,2400,-4800,4800)
    slab(s,2400,3800,-2600,2600)
    slab(s,2400,3800,-4800,-4100)
    slab(s,2400,3800,4100,4800)
    slab(s,3800,5240,-4800,4800)
    for _,v in ipairs(sides) do
        parapet(s,0,v*4740,10400,true)
        parapet(s,v*5180,0,9480,false)
        m("yellow",0,v*2230,H+1,4490,19,4)
        m("yellow",v*2230,0,H+1,19,4490,4)
        for i=-2,2 do
            m("beam",i*900,v*2270,H+1,671,23,5)
            m("beam",v*2270,i*900,H+1,671,23,5,90)
        end
        -- Low plinths tie the starter array and collector cabinet to the deck.
        for row=0,1 do
            for i=0,3 do
                local x,y=-4470+row*855,v*(1220+i*739)
                m("deck",x,y,H+35,803,680,76)
                m("girder",x,y,H+117,506,155,119)
                m("solar",x,y,H+186,765,653,64,G.rot(0,0,v*10))
                s.solid(x,y,H+135,773,657,270)
            end
        end
        m("power",-3130,v*1220,H+118,170,150,250,90)
        s.solid(-3130,v*1220,H+125,170,150,250)
        -- The red tanks rise over the projecting hangar ends.
        for _,dir in ipairs(sides) do
            local x,y=dir*4700,4240*v
            m("foot",x,y,H+145,521,520,305)
            m("tank",x,y,H+397,471,472,232)
            m("lid",x,y,H+569,474,474,139)
            s.solid(x,y,H+318,477,477,637)
            m("stanchion",dir*5080,v*4620,H+127,92,92,263)
            m("aerial",dir*5080,v*4620,H+444,74,74,408)
            m("lamp",dir*5080,v*4620,H+641,68,96,101,dir>0 and 0 or 180)
            s.solid(dir*5080,v*4620,H+345,94,94,690)
        end
        m("wall",v*4430,0,H+153,1320,69,310,90)
        m("yellow",v*4430,0,H+303,1357,90,36,90)
        s.label(v*4388,0,H+176,v<0 and 0 or 180,82,"POWER DECK")
        s.label(v*4388,0,H+68,v<0 and 0 or 180,45,"BUILD INSIDE YELLOW LINES")
        s.solid(v*4430,0,H+165,80,1350,330)
    end
end

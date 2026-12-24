-- Auxiliary end effectors. The contact point is the shared pivot, with
-- the wrist centre 148 cm behind it on local -Y.
local G=require("sy_geometry")
local axial=G.rot(90,-90) -- pole runs along Z, pipe fittings along X

local function impact(s,body)
    -- Air motor with an underslung receiver and a fixed nose bearing.
    body.add("coupler",0,-131,0,34,76,76,90)
    body.add("generator",0,-98,0,77,66,76)
    body.add("pipe",0,-98,-39,59,29,29,90)
    for _,y in ipairs({-119,-77}) do
        body.add("coupler",0,y,-39,12,36,36,90)
    end
    body.add("coupler",0,-68,0,19,82,82,90)

    -- One off-centre yellow index makes the rotation of the drive drum
    -- readable from the side, even when the socket is against the hull.
    local rotor=s.rig()
    rotor.add("gears",0,-54,0,17,70,70,90)
    rotor.add("pipe",0,-42,0,22,49,49,90)
    rotor.add("yellow",0,-41,24,12,20,7)
    rotor.add("pole",0,-26,0,21,21,32,axial)
    rotor.add("coupler",0,-8,0,16,33,33,90)
    return rotor
end

local function hammer(body)
    -- A broad, twin-guide press. The outside rods tie the back of the
    -- die to its cylinder block either side of the polished central ram.
    body.add("coupler",0,-132,0,32,78,78,90)
    body.add("gearbox",0,-103,0,96,57,70)
    body.add("coupler",0,-77,0,18,60,60,90)
    body.add("pole",0,-56,0,40,40,54,axial)
    for _,x in ipairs({-36,36}) do
        body.add("coupler",x,-76,0,20,22,22,90)
        body.add("pole",x,-52,0,13,13,48,axial)
    end
    body.add("trim",0,-24,0,104,31,73)
    for _,y in ipairs({-33,-15}) do
        body.add("yellow",0,y,0,108,7,77)
    end
    body.add("steel",0,-6,0,98,12,69)
end

return function(s,kind)
    local body=s.rig()
    local rotor
    if kind=="impact" then
        rotor=impact(s,body)
    else
        assert(kind=="hammer","Unknown Rivet tool")
        hammer(body)
    end

    local model={}
    function model.move(x,y,z,dir,spin,torque)
        local yaw=dir==-1 and 180 or 0
        body.move(x,y,z,G.rot(yaw,torque))
        -- Unreal pitch turns the local X/Z plane around the spindle.
        if rotor then rotor.move(x,y,z,G.rot(yaw,spin)) end
    end
    return model
end

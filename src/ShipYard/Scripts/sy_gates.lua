-- Shutters clear permanently with commissioning. All passageways span
-- their local X axis. Keep the slot at standing eye height for a sightline.
local G = require("sy_geometry")
local red = {R=1,G=.022,B=.007,A=1}
local green = {R=.06,G=1,B=.37,A=1}

return function(s)
    local doors = {}
    function s.gate(x,y,z,width,height,yaw,inside)
        local turn = G.rot(yaw)
        local function point(dx,dy)
            if yaw==90 then return x-dy,y+dx end
            return x+dx,y+dy
        end
        local door = {parts={},lamps={},inside=inside}
        doors[#doors+1] = door
        local function shutter(id,u,h,w,d,t)
            local a,move = s.moving(id,w,d,t)
            local px,py = point(u,0)
            move(px,py,z+h,turn)
            door.parts[#door.parts+1] = a
        end
        -- Slatted upper panel, kick plate, two stiles and the sill.
        shutter("steel",0,72,width,27,144)
        shutter("yellow",0,17,width,32,23)
        shutter("girder",0,142,width,37,15)
        shutter("steel",0,(height+204)/2,width,27,height-204)
        shutter("girder",0,207,width,37,17)
        for _,sign in ipairs({-1,1}) do
            shutter("steel",sign*.39*width,175,.22*width,26,60)
            local u,v=point(sign*(width/2-9),0)
            s.mesh("beam",u,v,z+height/2,height,55,22,G.rot(yaw,90))
            s.solid(u,v,z+height/2,22,55,height,turn)
            u,v=point(0,sign*37)
            s.mesh("lamp",u,v,z+height-9,27,108,28,yaw+sign*90)
            local a,b=point(0,sign*72)
            door.lamps[#door.lamps+1]=s.light(a,b,z+height-30,335,980)
        end
        s.mesh("girder",x,y,z+height,width+20,78,48,yaw)
        s.solid(x,y,z+height,width+20,78,48,turn)
        local seal=s.part(x,y,z+height/2,width,35,height,"dark",true,turn)
        seal:SetActorHiddenInGame(true)
        door.seal=seal
    end
    local last
    function s.shutters(online,player)
        if last==online then return end
        for _,door in ipairs(doors) do
            -- A save from the old, open gallery may load inside a new room
            -- with no other exit. Release that one shutter for this visit.
            local open = online or (door.inside and door.inside(player:K2_GetActorLocation())) or false
            door.seal:SetActorEnableCollision(not open)
            for _,a in ipairs(door.parts) do a:SetActorHiddenInGame(open) end
            for _,lamp in ipairs(door.lamps) do lamp:SetLightColor(open and green or red,false) end
        end
        last=online
    end
end

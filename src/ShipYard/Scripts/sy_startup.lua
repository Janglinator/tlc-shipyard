-- Presentation only. The inlet owns the debit, interlocks and level change.
local G=require("sy_geometry")
local audio=require("sy_audio")
local systems="Audio/SFX/World/Systems/"
local socket=G.at(42,-4370,225)
local bus=G.at(0,-4410,425)
local whine=systems.."Sys_Portals/SW_Sys_Portal_Activation_Buzz_01_Loop"
local charged=systems.."Sys_Outlets/SW_Sys_Outlet_Power_On_01"
-- The breaker closes, twin machines run up on either side of the player,
-- and the main drives pick up the load farther out in the service hall.
local cues={
    {0,    socket, "Sys_Doors/SW_Sys_Door_Gen_Sml_CloseStop_01", .65,.74},
    {.16,  bus,    "Sys_Outlets/SW_Sys_Outlet_Power_On_Big_01",  .96,.94},
    {.63,  G.at(-1430,-4350,335),"Sys_Recycler/SW_Sys_Recycler_Power_TurnOn_02",.60,.78},
    {1.17, G.at(1430,-4350,335),"Sys_Fabricator/SW_Sys_Fabricator_Power_TurnOn_01",.58,.83},
    {1.80, G.at(0,-2400,816),"Sys_Doors/SW_Sys_Door_Blast_Open_Start_03",.67,.91},
    {3.04, G.at(0,2400,1150),"Sys_Refiners/SW_Sys_Refiner_Large_Steam_Outlet_01",.66,.85}
}

-- Two uneven attempts to strike, then a soft rise. Keep enough emergency
-- lighting to read controls and stagger the banks across the building.
local function ramp(t,a,b)
    local u=math.max(0,math.min(1,(t-a)/(b-a)))
    return u*u*(3-2*u)
end
local function voltage(t)
    return .16+.39*ramp(t,0,.14)-.36*ramp(t,.14,.28)
        +.68*ramp(t,.39,.66)-.38*ramp(t,.68,.81)+.51*ramp(t,.86,1.24)
end

return function(s)
    local banks={}
    for i=1,6 do banks[i]={} end
    function s.circuit(lamp,x,y,z,power)
        local i
        if y< -3400 and math.abs(x)<1800 and z<730 then
            i=x==0 and 1 or x<0 and 2 or 3
        else
            i=3+(y>0 and 1 or 0)+(math.abs(x)>2900 and 1 or 0)+(z>2350 and 1 or 0)
        end
        local bank=banks[i]
        bank[#bank+1]={lamp,power}
    end

    local fixtures,started,nextCue
    function s.energize(materials)
        s.circuit=nil
        -- The initial build of a restored save goes straight to steady light.
        if s.online==false then
            fixtures,started,nextCue=materials,s.last,1
        else
            banks=nil
        end
    end
    local function light(t)
        for i,bank in ipairs(banks) do
            local gain=voltage(t-(i-1)*.54)
            if gain~=bank.last then
                bank.last=gain
                for _,lamp in ipairs(bank) do lamp[1]:SetIntensity(lamp[2]*gain) end
            end
        end
        for i,mat in ipairs(fixtures) do
            mat:SetScalarParameterValue(FName("emission"),2800*voltage(t-.81*(i-1)))
        end
        if t>=4 then fixtures,banks=nil,nil end
    end

    local mix,reading,delivery,retry,failed
    local function sound(time,t)
        if not mix then mix=audio(s.actors[1]) end
        if delivery and not s.online and s.wired and s.feeding and time-delivery<.4
            and s.gauge<1000 then
            local p=s.needle*.001
            local gain,pitch=.44+.22*p,.57+1.16*p
            if not mix.track("charge",bus,gain,pitch,3500) and (not retry or time>=retry) then
                mix.play("charge",bus,whine,gain,pitch,3500)
                retry=time+.3
            end
        elseif delivery then
            mix.stop("charge")
            if s.gauge==1000 and not s.online then
                mix.play("full",socket,charged,.68,1.16,3500)
            end
            delivery,retry=nil,nil
        end
        if not t then return end
        while cues[nextCue] and t>=cues[nextCue][1] do
            local at,pos,name,gain,pitch=table.unpack(cues[nextCue])
            if t-at<.32 then mix.play(nextCue,pos,systems..name,gain,pitch,10500) end
            nextCue=nextCue+1
        end
    end

    function s.stopPower()
        if mix then mix.clear() end
    end

    function s.powerFrame(time,dt)
        -- Sound follows fresh deliveries, not residual pointer travel. A
        -- final multi-frame step to 1 kWh must latch exactly once.
        if s.gauge and reading and s.gauge>reading and s.feeding then delivery=time end
        reading=s.gauge
        if s.needle and s.needle~=s.gauge then
            s.needle=math.min(s.gauge,s.needle+dt*math.max(55,(s.gauge-s.needle)*10))
            s.pointer(s.needle)
        end
        local t=started and time-started
        if t and banks then light(t) end
        if not failed and (delivery or t) then
            local ok,err=pcall(sound,time,t)
            if not ok then
                failed=true
                pcall(s.stopPower)
                print("[ShipYard] Starter audio paused: "..tostring(err).."\n")
            end
        end
        if t and t>=4 then started=nil end
    end
end

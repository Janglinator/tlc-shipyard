-- T11/T12. Check the actual native configuration writes, separate from
-- the resulting consumption and speeds measured on the water.
local actors={}
local function hull()
    return {marks={},AnchorsDropped=false,
        GetActorForwardVector=function() return {X=0,Y=-1,Z=0} end,
        GetVelocity=function(b) return {X=1234,Y=-b.speed,Z=350} end,
        speed=0}
end
local function attach(b,class)
    local a={owner=b,IsValid=function(self) return not self.invalid end,
        IsActorBeingDestroyed=function(self) return self.destroying end,
        GetOwner=function(self) return self.owner end,
        GetAttachParentActor=function(self) return self.owner end}
    local list=actors[class] or {}
    list[#list+1]=a
    actors[class]=list
    return a
end
local function engine(b,kind,fuel,rate)
    local a=attach(b,"BP_Module_Engine_"..kind.."_C")
    local item={FuelType=fuel,FuelConsumption=rate}
    a.ModuleEngineComponent={Consumption={item},IsValid=a.IsValid,GetOwner=function() return a end}
    return item,a
end
local function rotor(b)
    local r=attach(b,"BP_Module_BoatRotor_C")
    r.RotationSpeed,r.Power=1140,7
    r.GetAttachParentActor=function() return "rudder" end
    return r
end
local H={mark=function(b,id) return b.marks[id] or 0 end}
local env=setmetatable({
    FindAllOf=function(class) return assert(actors[class],class) end,
    require=function(name) assert(name=="sy_handling") return H end
},{__index=_G})
local D=assert(loadfile("src/ShipYard/Scripts/sy_drive.lua","t",env))()
local function close(a,b) assert(math.abs(a-b)<1e-6,("%g vs %g"):format(a,b)) end

local other,b=hull(),hull()
local foreign=engine(other,"Diesel",16,5000)
local aux=engine(other,"Electric",0,10000)
local spare=rotor(other)
local fuel,diesel=engine(b,"Diesel",16,5000)
local power,motor=engine(b,"Electric",0,10000)
local r=rotor(b)
local function costs(litres,watts)
    close(fuel.FuelConsumption,litres)
    close(power.FuelConsumption,watts)
    close(foreign.FuelConsumption,5000)
    close(aux.FuelConsumption,10000)
    close(spare.Power,7)
end
local function run(speed,multiplier)
    b.speed=speed
    for i=1,3 do
        D.sync(b)
        D.frame(b)
        close(r.Power,7*multiplier)
    end
end

-- Stock, single-fuel components only. Ignore wrong ownership, a changed
-- native rate or fuel, teardown, extra consumers and altered rotors.
assert(not D.supported(b,"Unknown"))
fuel.FuelConsumption=4000
assert(not D.supported(b,"Injection"))
fuel.FuelConsumption=5000
power.FuelType=16
assert(not D.supported(b,"Motors"))
power.FuelType=0
motor.ModuleEngineComponent.Consumption[2]=fuel
assert(not D.supported(b,"Motors"))
motor.ModuleEngineComponent.Consumption[2]=nil
diesel.destroying,motor.invalid=true,true
assert(not D.supported(b,"Motors") and not D.supported(b,"Injection"))
diesel.destroying,motor.invalid=false,false
r.Power=8
assert(not D.supported(b,"Transmission") and not D.supported(b,"Propellers"))
r.Power=7
for _,id in ipairs({"Injection","Motors","Propellers","Transmission"}) do
    assert(D.supported(b,id))
end
run(0,1)
costs(5000,10000)
b.marks.Injection=1
run(0,1)
costs(4250,10000)
D.sync(nil)
costs(5000,10000)
b.marks={Motors=1}
run(0,1)
costs(5000,8500)
b.marks.Injection,b.marks.Propellers=1,1
run(0,1)
run(850,1)
run(920,1.1125)
run(1000,1.225)
assert(D.supported(b,"Transmission")) -- second sale with a tuned rotor
r.bReversing=true
run(-700,1)
r.bReversing=false
costs(4250,8500)

D.sync(nil)
b.marks={Transmission=1}
run(0,1.2)
run(400,1.2)
run(600,1.1)
run(800,1)
run(1000,1)
costs(5000,10000)
b.marks={Injection=1,Motors=1,Propellers=1,Transmission=1}
run(0,1.2)
run(820,1)
run(1000,1.225)
r.RotationSpeed=570
run(920*(.5^.6),1.1125)
r.RotationSpeed=-1140
run(-400,1)
r.bReversing=true
run(-400,1.37)
b.AnchorsDropped=true
run(-400,1)
b.AnchorsDropped=false
r.RotationSpeed=0
run(-400,1)
r.RotationSpeed,r.bReversing=1140,false
run(0,1.2)
costs(4250,8500)

-- Switching vessels restores only our own writes. A later native or
-- third-party adjustment must survive release.
D.sync(other)
D.frame(other)
close(r.Power,7)
costs(5000,10000)
run(0,1.2)
r.Power,power.FuelConsumption=9,8200
D.frame(b)
D.sync(nil)
close(r.Power,9)
costs(5000,8200)
r.Power,power.FuelConsumption=7,10000

-- If hardware changes owner while the same hull stays active, release
-- its modifiers and pick up the replacement without a world reload.
run(0,1.2)
diesel.owner,r.owner=other,other
local replacement=engine(b,"Diesel",16,5000)
local replacementRotor=rotor(b)
for i=1,2 do D.sync(b) D.frame(b) end
costs(5000,8500)
close(r.Power,7)
close(replacement.FuelConsumption,4250)
close(replacementRotor.Power,8.4)
D.sync(nil)
costs(5000,10000)
close(replacement.FuelConsumption,5000)
close(replacementRotor.Power,7)
print("Checked drive preflight, fuel rates, launch, forward cap, reverse, anchor, replacement and release")

-- Screen-space bearings and readout lifetime, independent of Unreal rendering.
package.path="src/ShipYard/Scripts/?.lua;"..package.path
local list,status,calls={},nil,0
local scan={range=300}
function scan.read(pool,t)
    calls=calls+1
    pool.survey={time=t}
    return list,status
end
local env=setmetatable({
    FText=function(v) return v end
},{__index=_G})
function env.require(id)
    if id=="sy_letter" then return assert(loadfile("src/ShipYard/Scripts/sy_letter.lua","t",env))() end
    assert(id=="sy_moon_scan") return scan
end
local scope=assert(loadfile("src/ShipYard/Scripts/sy_moon_scope.lua","t",env))()
local function field()
    local t={writes=0}
    function t:K2_SetText() self.writes=self.writes+1 end
    function t:K2_SetRelativeLocation(p) self.location=p end
    function t:SetRelativeScale3D(v) self.scale=v end
    function t:SetVisibility(b) self.visible=b end
    return {text=t}
end
local d={range=300,count=field(),status=field(),gate=field(),rows={},marks={},ping=field().text}
for i=1,4 do
    d.rows[i]={name=field(),fix=field()}
    d.marks[i]=field().text
end
local pool={scope=d,gate={status="SEALED"}}
scope.update(pool,0)
pool.pass={wet=true}
scope.update(pool,1)
assert(calls==0)
pool.pass.wet=false
list={{name="Gold",x=100,y=0,range=100,depth=23},
      {name="Silver",x=100,y=1,range=100,depth=33},
      {name="Copper",x=0,y=-200,range=200,depth=51}}
scope.update(pool,2)
assert(d.marks[1].visible and not d.marks[2].visible and d.marks[3].visible)
assert(d.marks[1].location.Z>d.marks[3].location.Z and d.marks[3].location.Y<d.marks[1].location.Y)
assert(d.rows[1].fix.value=="000 deg   100 m   23 m deep")
assert(d.rows[2].name.value:find("Silver") and d.rows[3].fix.value:find("^270 deg"))
pool.gate.status="OPENING"
scope.update(pool,2.01)
assert(d.rows[1].name.text.writes==1 and d.gate.value=="OPENING")
list={}
scope.update(pool,3)
assert(d.rows[1].name.value=="" and not d.marks[1].visible and d.status.value=="No mineral returns")
list,status={},"OFFLINE"
scope.update(pool,4)
assert(d.count.value=="OFFLINE" and not d.ping.visible)
print("Moonpool sonar readout, bearings and contact expiry passed")

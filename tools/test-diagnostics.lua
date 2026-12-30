-- Render the three maintenance monitors with the actual console code.
local function noop() end
local marks={Rail=0,Engineering=0,Switch=0,Level=0,Charge=0}
local deps={
    sy_state={read=function(key)return assert(marks[key])end},
    sy_yard={},sy_inlet={},sy_repair={build=noop},sy_rivet={build=noop},
    sy_powerhall={build=noop},sy_restoration=noop
}
local env=setmetatable({
    require=function(id)return assert(deps[id],id)end,
    FText=tostring
},{__index=_G})
local function loadModule(module)
    deps[module]=assert(loadfile("src/ShipYard/Scripts/"..module..".lua","t",env))()
    return deps[module]
end
local glass={}
local function mesh(id,x,y,z,width,depth,height)
    if id~="console" then return end
    -- Independently project the inset screen quad from SM_MonitorA.
    glass[x]={y=y+depth*(180.63-80.19)/212.78,z=z,
        w=width*144.37/345.64,h=height*97.255/217.18}
end
local function label(x,y,z,yaw,size)
    return {
        x=x,y=y,z=z,size=size,scale=1,
        SetXScale=function(self,value) self.scale=value end,
        GetTextLocalSize=function(self) return {Y=#self.value*size*.55*self.scale} end,
        K2_SetText=function(self,value) self.value=value end,
        SetTextRenderColor=function(self,color) self.ink=assert(color) end,
        SetHorizontalAlignment=function(self,align) self.align=align end
    }
end
local site={mesh=mesh,solid=noop,restore=noop,label=label,
    light=function()return {SetSpecularScale=noop}end}
loadModule("sy_letter")
local C=loadModule("sy_console")
loadModule("sy_service").build(site)
local starter,rivet,yard=table.unpack(site.panels)
local function check(p,index,name,expected)
    local key,value=p.rows[index],p.rows[index+4]
    local screen=glass[p.x]
    for _,t in ipairs({key,value}) do
        assert(math.abs(t.y-screen.y-.15)<.001,"Caption floating off glass")
        assert(math.abs(t.x-p.x)<screen.w-15 and math.abs(t.z-screen.z)<screen.h-15)
    end
    assert(key.x+key:GetTextLocalSize().Y+7<value.x-value:GetTextLocalSize().Y)
    assert(key.value==name and value.value==expected,tostring(value.value).." / "..expected)
    assert(key.align==0 and value.align==2 and key.ink.B>200)
    if expected=="Offline" or expected=="Fault" or expected=="Declined" then
        assert(value.ink.R>230 and value.ink.G<100)
    elseif expected=="Online" then assert(value.ink.G>value.ink.R)
    elseif expected=="Ready" then assert(value.ink.G>100 and value.ink.B<100) end
end
C.refresh(site,0)
check(rivet,1,"01  Rivet","Offline")
check(yard,2,"02  Engineering","Offline")
check(starter,1,"Inlet","Offline")
site.inlet,site.wired=true,true
marks.Rail=1
C.refresh(site,1)
check(yard,1,"01  Rivet","Ready")
check(starter,2,"Transfer","Interlocked")
marks.Engineering,marks.Switch=1,1
C.refresh(site,2)
check(starter,2,"Transfer","No supply")
site.refused={}
C.refresh(site,3)
check(starter,2,"Transfer","Declined")
site.feedFault=true
C.refresh(site,4)
check(starter,2,"Transfer","Fault")
site.feedFault,site.refused,site.feeding=false,nil,true
marks.Charge=567
C.refresh(site,5)
check(starter,2,"Transfer","Charging")
check(starter,3,"Bank","567 / 1000 Wh")
site.wired,site.feeding=false,false
C.refresh(site,6)
check(starter,2,"Transfer","Idle")
check(starter,3,"Bank","567 / 1000 Wh")
check(starter,4,"Breaker","Locked")
marks.Charge,site.released=1000,true
C.refresh(site,7)
check(starter,2,"Transfer","Isolated")
check(starter,4,"Breaker","Released")
marks.Level,site.released=1,false
C.refresh(site,8)
check(rivet,1,"01  Rivet","Online")
check(rivet,2,"Rail lock","Released")
check(yard,3,"03  Switch","Online")
check(starter,4,"Breaker","Closed")
-- A wide reading must shrink to fit its cell, then restore normal type.
local t=starter.rows[7]
deps.sy_letter.write(t,string.rep("W",60),103)
assert(t.scale<1 and math.abs(t:GetTextLocalSize().Y-103)<.001)
deps.sy_letter.write(t,"Open",103)
assert(t.scale==1)
print("Checked three service monitors, fault colors, startup interlock and bank feedback")

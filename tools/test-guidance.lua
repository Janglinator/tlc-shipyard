-- Feed the same readings to the actual work interlock and instrument.
-- Record mesh locations and the text presented on the dedicated glass.
local function noop() end
local function yes() return true end
local boat={AnchorsDropped=true,IsValid=yes}
local pos={X=470000,Y=86000,Z=330}
local yaw=0
function boat:K2_GetActorLocation() return pos end
function boat:K2_GetActorRotation() return {Yaw=yaw} end
function boat:GetVelocity() return {X=self.speed or 0,Y=0} end
function boat:GetAttachParentActor()return boat end
local anchor={AnchorDropped=true,GetOwner=function()return boat end}
local current=boat
local modules={
    sy_geometry={rot=function(y,p)return p or 0 end},sy_audio=function()return {} end,
    sy_boat=function()return current end,sy_hangar={},sy_gates={},sy_salvage={}
}
local env=setmetatable({
    require=function(n)return assert(modules[n],n)end,
    FText=tostring,FName=tostring,StaticFindObject=function()return boat end,
    FindAllOf=function()return {anchor,anchor}end
},{__index=_G})
local function load(name)
    modules[name]=assert(loadfile("src/ShipYard/Scripts/"..name..".lua","t",env))()
    return modules[name]
end
local Y=load("sy_yard")
local text,rigs={},{}
local site={solid=noop,light=function()return {SetLightColor=noop,SetSpecularScale=noop}end,actors={}}
local monitors={}
function site.mesh(id,x,y,z,w,d,h)
    if id=="console" then
        monitors[#monitors+1]={x=x,y=y+d*100.44/212.78,z=z,w=w*.835,h=h*.895}
    end
end
function site.rig()
    local r={actor={}}
    function r.actor:SetActorHiddenInGame(v)r.hidden=v end
    function r.actor:SetActorScale3D(v)r.scale=v.X assert(v.X==v.Z)end
    function r.move(x,y,z,rotation)r.x,r.y,r.z,r.angle=x,y,z,rotation end
    function r.mark(_,_,_,w,_,h,_,color)
        if color.G==.013 then rigs[w>h and "quay" or "gate"]=r end
        if w==25 and h==20 then rigs.hull=r end
        if h==1.5 and w>300 then rigs.plan=r end
        return {CreateDynamicMaterialInstance=function()return {SetVectorParameterValue=noop}end,SetMaterial=noop}
    end
    return r
end
function site.label(x,y,z,_,size)
    if z<370 or z>440 then
        local found=false
        for _,m in ipairs(monitors) do
            if math.abs(x-m.x)<m.w/2-8 and math.abs(z+size*.44-m.z)+size/2<m.h/2-6 then
                assert(math.abs(y-m.y-.15)<.001)
                found=true
            end
        end
        assert(found,"Label outside inset screen")
    end
    return {SetHorizontalAlignment=noop,SetTextRenderColor=noop,K2_SetText=function(_,caption)
        text[x.."/"..math.floor(z+.5)]=caption
    end}
end
load("sy_letter")
local panel={x=0,face=-2710,rows={},widths={}}
load("sy_refit")(site,panel,"SHIP ENGINEERING")
local function show(x,y,a,offline)
    pos.X,pos.Y,yaw=470000+x,86000+y,a
    local status,b,r=Y.berth()
    panel.update({actions={},nav={reading=r,ready=not offline and b,berth=status,offline=offline,
        groups={},items={},level=6,review=true}})
    site.refitFrame(boat,2,.02)
    local h=rigs.hull
    if not h.hidden then
        assert(h.angle==-yaw and rigs.plan.scale==h.scale)
        assert(math.abs(h.x-x*h.scale/29)<.001 and math.abs(h.z-580+y*h.scale/29)<.001)
        assert((Y.envelope.length-math.min(0,r.gate))*h.scale/29<=189.001)
        assert((Y.envelope.width-math.min(0,r.quay))*h.scale/29<=80.001)
        assert(rigs.gate.hidden==(r.gate>=0) and rigs.quay.hidden==(r.quay>=0))
    end
    return text["0/475"]
end
assert(show(0,0,0,true)=="MAINS OFFLINE")
assert(show(175,-50,24)=="CALIBRATED   /   READY")
boat.speed=90
assert(show(0,0,0)=="WAIT FOR SHIP")
boat.speed=0
boat.AnchorsDropped=false
assert(show(0,0,180)=="LOWER ANCHORS")
for _,d in ipairs({-1,1}) do
    local angle=d==1 and 0 or 180
    assert(show(2776*d,0,angle)=="BOW OUTSIDE BAY" and rigs.gate.x*d>0)
    assert(show(-3800*d,0,angle)=="STERN OUTSIDE BAY" and rigs.gate.x*d<0)
    assert(show(0,1271*d,angle)=="STERN OUTSIDE BAY" and (rigs.quay.z-580)*d<0)
    for a=-180,180,5 do show(d*9800,6100,a) end
end
assert(show(13000,0,0)=="OUT OF RANGE" and rigs.hull.hidden and rigs.gate.hidden and rigs.quay.hidden)
current=nil
assert(show(0,0,0)=="NO SHIP" and rigs.hull.hidden)
print("Checked shared berth geometry, both gate and quay warnings, orientation, scaling and clear states")

-- Run against the production appearance list and a fake collision surface.
local base="src/ShipYard/Scripts/"
local prefs={}
local S={hull=function(b,id)return b.key.."."..id end,read=function(k)return prefs[k] or 0 end}
function S.set(k,v)
    assert(k:match("%.HideArmor$") or k:match("%.HideTrim$"))
    prefs[k]=v
end
local H={mark=function(b,id) assert(id=="Armor") return b.paid end}
local function yes() return true end
local mesh={IsValid=yes,GetBoundingBox=function()
    return {Min={X=-1,Y=-1,Z=-1},Max={X=1,Y=1,Z=1}}
end}
local components,holders={},{}
local function component()
    local c={SetMobility=yes,SetStaticMesh=yes}
    function c:SetCollisionEnabled(value) assert(value==0) self.noCollision=true end
    function c:SetVisibility(value) self.visible=value end
    components[#components+1]=c
    return c
end
local world={}
function world:SpawnActor()
    local a={IsValid=yes,StaticMeshComponent=component(),pieces={}}
    function a:SetActorEnableCollision(value) assert(not value) end
    function a:K2_AttachToComponent(parent) self.b=parent return true end
    function a:GetAttachParentActor()return self.b end
    function a:K2_DestroyActor() self.gone=true end
    function a:IsActorBeingDestroyed()return self.gone end
    function a:SetActorHiddenInGame(value) self.hidden=value end
    function a:AddComponentByClass(_,_,tf)
        local pos,half=tf.Translation,tf.Scale3D
        assert(pos.X-half.X>=200 and pos.X+half.X<=1000)
        assert(math.abs(pos.Y)-half.Y>=746 and math.abs(pos.Y)+half.Y<=765)
        assert(pos.Z-half.Z>=4 and pos.Z+half.Z<=82)
        self.pieces[#self.pieces+1]=tf
        return component()
    end
    holders[#holders+1]=a
    return a
end
local function boat(id)
    local b={key=id,paid=0,paint=57,GetWorld=function() return world end,
        K2_GetActorLocation=yes,K2_GetActorRotation=yes}
    b.RootComponent=b
    return b
end
local obstruction,offset=nil,0
local fit=assert(loadfile(base.."sy_fit.lua"))()
function fit.space(b)
    local function identity(_,_,point) return point end
    local function trace(_,_,p,q,_,_,_,_,hit)
        assert(p.Y*q.Y>0 and math.abs(p.Y)>749 and math.abs(q.Y)<749)
        hit.Component={get=function()return {GetOwner=function()return b end}end}
        hit.ImpactPoint={Y=p.Y>0 and 749+offset or -749}
        return true
    end
    return {b=b,math={TransformLocation=identity,InverseTransformLocation=identity},
        k={LineTraceSingleByProfile=trace}}
end
function fit.obstruction(_,f) if f.y>700 then return obstruction end end
local deps={sy_kit={deck="x",beam="x",yellow="x",steel="x"},sy_state=S,sy_fit=fit,sy_handling=H}
local env=setmetatable({require=function(id)return assert(deps[id])end,
    StaticFindObject=function()return mesh end,FName=function(s)return s end},{__index=_G})
local function load(id)return assert(loadfile(base..id..".lua","t",env))() end
local C,A=load("sy_cradle"),load("sy_armor")
local b,other=boat("Main"),boat("Other")
local function update()
    for i=1,4 do A.sync(b) end
    assert(b.paint==57 and b.paid==1)
end
local lines={}
local stand={IsValid=yes,AddComponentByClass=component}
local function choose(index)
    return C.page(b,{trim=index},"apply",lines,{resolve=function()return stand end},A)
end
A.sync(b)
assert(#holders==0 and not choose(1):find("Armor plates"))
b.paid=1
update()
local first=holders[1]
assert(first.b==b and #first.pieces==34 and not first.hidden)
assert(A.status(b)=="On" and #holders==1)
obstruction="Crossing cable"
update()
assert(first.hidden and A.status(b):find("Starboard / Crossing cable"))
obstruction=nil
update()
assert(not first.hidden and #holders==1)
assert(choose(1):find("Hidden") and first.gone)
A=load("sy_armor")
update()
assert(A.hidden(b) and not A.hidden(other) and #holders==1)
offset=4
assert(choose(1):find("Check hull") and A.hidden(b))
offset=0
update()
assert(#holders==1)
assert(choose(1):find("On") and #holders==2)
lines={{id="Oil",label="Crude oil"}}
prefs["Main.Oil.Mount"]=1
choose(3)
assert(A.hidden(b) and C.hidden(b,lines[1]))
choose(4)
assert(not A.hidden(b) and not C.hidden(b,lines[1]))
choose(2)
assert(A.hidden(b) and not C.hidden(b,lines[1]))
choose(2)
assert(not A.hidden(b) and #holders==4)
other.paid=1
A.sync(other)
assert(holders[4].gone and holders[5].b==other)
A.sync(nil)
assert(holders[5].gone and b.paint==57 and b.paid==1)
for _,c in ipairs(components) do assert(c.noCollision) end
print("Armor plate contact, clearance, cable, hide/restore, hull, collision and reload passed")

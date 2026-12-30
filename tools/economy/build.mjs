// Run in the repository root. Optionally supply the output of orders.lua
// as a file if the Lua interpreter is on another machine.
import {execFileSync} from 'node:child_process'
import {readFileSync, writeFileSync, mkdirSync} from 'node:fs'
import assert from 'node:assert/strict'

const read = file => readFileSync(file, 'utf8')
const {build, kg, parts, equipment, roof} = JSON.parse(read('tools/economy/vanilla.json'))
const source = process.argv[2] ? read(process.argv[2]) :
  execFileSync('lua', ['tools/economy/orders.lua'], {encoding:'utf8'})
const orders = source.trim().split(/\r?\n/).map(line => JSON.parse(line))
const materials = Object.keys(kg)
const label = k => k.replace(/([a-z])([A-Z])/g, '$1 $2')
const num = n => n.toLocaleString('en-US', {maximumFractionDigits:3})
const total = bill => Object.values(bill).reduce((a,b) => a+b, 0)
const mass = bill => +Object.entries(bill).reduce((a,[k,n]) => a+kg[k]*n, 0).toFixed(2)
function add(to, bill, times=1) {
  for (const [k,n] of Object.entries(bill)) to[k]=(to[k]||0)+n*times
  return to
}
const sum = bills => bills.reduce((a,b) => add(a,b),{})
function raw(cost) {
  const out={}
  for (const [k,n] of Object.entries(cost)) {
    assert(Number.isSafeInteger(n) && n>0, 'Bad quantity for '+k)
    // All surveyed parts yield exactly one and have only material inputs.
    if (Object.hasOwn(kg,k)) out[k]=(out[k]||0)+n
    else {
      assert(Object.hasOwn(parts,k),'Unsurveyed part '+k)
      add(out,parts[k],n)
    }
  }
  for (const [k,n] of Object.entries(out)) {
    assert(kg[k]>0 && Number.isSafeInteger(n) && n>0, 'Unknown or non-raw input '+k)
  }
  assert(total(out)>0)
  return out
}
for (const item of Object.values(equipment)) item.raw=raw(item.cost)
for (const row of orders) row.raw=raw(row.cost)
const rowFor = (group,id,tier=1) => {
  const matches=orders.filter(r => r.group===group && r.id===id && r.tier===tier)
  assert.equal(matches.length,1,group+' '+id+' '+tier)
  return matches[0]
}

const standard={Diesel:'LargeDieselTank',Battery:'MediumBattery',Petrol:'LargePetrolTank',
  Fresh:'LargeWaterTank',Salt:'LargeWaterTank',Oxygen:'LargeO2tank',Methane:'LargeMethaneTank',
  CO2:'CO2tank_Small',Oil:'LargeOilTank'}
const machines={Desal:'WaterPurifier',Air:'PortableO2Generator',Refine:'DistillationTower',
  React:'O2Generator',Solar:'PoleSolarPaneltier3',Wind:'WindTurbine'}
const alternatives={
  Diesel:['PortableDieselTank','ExtraLargeDieselTank'],Petrol:['PortablePetrolTank','ExtraLargePetrolTank'],
  Battery:['PortableBattery','LargeBattery'],Fresh:['PortableWaterTank'],Oil:['PortableOilTank'],
  Oxygen:['PortableO2tank'],Methane:['PortableMethaneTank'],CO2:['PortableCO2Tank','CO2Tank_Large'],
  Wind:['WindTurbine_Small','WindTurbineMedium'],Solar:['GroundSolarPanel','PoleSolarPanel']
}
const nominal={
  WaterPurifier:'10,000 L salt + 8 kWh → 10,000 L fresh',
  PortableO2Generator:'10 kWh → 20,000 L oxygen',
  DistillationTower:'20,000 L oil + 60 kWh → 10,000 L diesel + 3,600 L petrol + byproducts',
  O2Generator:'5,000 L fresh + 60,000 L CO₂ + 60 kWh → 120,000 L oxygen + 60,000 L methane. Separate water process.',
  Dehumidifier:'4 kWh → 8,000 L fresh',
  Boat_Stabilizer:'8 kW while active'
}
const details={
  Room:'Requires clear space under the aft deck. Both doors open at anchor.',
  Power:'One 500 kW outlet on the ship battery. The extender is a fitting comparison only. Bring your own cable.',
  Med:'Wall unit beside the diving well. No craftable base-game equivalent was included.',
  Sonar:'Tracks loaded submerged deposits. Mk I and II follow the native sonar skills and bills. Mk III adds another 400 m for twice the add-on bill.',
  Desal:'Same 0.8 Wh per litre as the purifier. Requires a salt feed and room for fresh water.',
  Rain:'Full rain above freezing only. The powered dehumidifier is a reference, not a rate match.',
  Air:'Oxygen only. Both use 0.5 Wh per litre.',
  Refine:'Fuel comparison only. The tower also makes plastic and heat. Both fuel stores must have space.',
  React:'The deck reactor treats salt water separately. Integrated gas outputs are coupled and use stored fresh water. Either full tank stops both.',
  Solar:'Peak in full sun. Sun elevation and cloud cover scale delivery. No wear, subject to fit.',
  Wind:'Peak at 60 km/h. Half that wind gives a quarter of rated power. No wear, subject to fit.',
  Exhaust:'Actual diesel exhaust only, up to 0.4 L per litre of diesel. Competing draws can reduce recovery.',
  Heat:'Five units of vented heat per Wh. At 4,550 L/h diesel the measured ceiling was 546 W.',
  Injection:'Full diesel draw fell from 4,550 to 3,867.5 L/h on the test barge.',
  Motors:'Full electric draw fell from 9,100 to 7,735 W on the test barge.',
  Propellers:'Top speed only. The four-upgrade diesel trial finished 300 m at 40.32 vs 35.54 km/h.',
  Transmission:'Launch and reverse. Reverse reached 28.18 vs 22.40 km/h at 40 s in the package test.',
  Hull:'10,000 to 12,500 maximum. Existing missing points persist.',
  Armor:'200 ordinary test damage fell to 160. Direct component damage can bypass armor.',
  Stabilizer:'Works with the running 8 kW stabilizer. Test roll RMS fell from 1.82° to 1.03°.',
  Trunk:'Adds cabin bank A and workshop bank B if needed. Nine sockets per bank access installed stores directly, including factory diesel and power. External leads still required.',
  Wireless:'12 kW shared at 12 m. Full draw 15 kW, zero idle. Eligible unwired devices only.'
}
const roman=['','I','II','III','IV','V','VI','VII']
const units=(n,unit) => unit==='Wh' ? num(n/1000)+' kWh' : num(n)+' '+unit
const rate = bill => Object.entries(bill).map(([k,v]) => k==='Battery' ? units(v,'Wh') :
  units(v,'L')+' '+rowFor('Tank',k).name.toLowerCase().replace('co2','CO₂')).join(' + ')
const cableFor = id => id==='Battery'?'Electricity':['Fresh','Salt'].includes(id)?'Water':
  ['CO2','Oxygen','Methane'].includes(id)?'Gas':'Fuel'
function match(bundle,kind) {
  const bill={}, labels=[], ratings=[]
  for (const [id,n] of Object.entries(bundle)) {
    const item=equipment[id]
    assert(item && !item.disabled && Number.isSafeInteger(n) && n>0,id)
    labels.push((n>1?n+' × ':'')+item.name)
    if (item.capacity) ratings.push(units(item.capacity*n,item.unit))
    else if (nominal[id]) ratings.push(nominal[id]+(id==='Boat_Stabilizer'?'':' per game hour per machine'))
    add(bill,item.raw,n)
  }
  return {bill,kind,name:labels.join(' + '),rating:ratings.join(' + ')}
}
function compare(r) {
  const {group,id,total:capacity,tier}=r
  if (group==='Moonpool') {
    if (id==='Power') return match({Cable_Extender_Electricity:1},'Fitting only')
    if (id!=='Sonar') return
    const ref=match(tier===1?{Scan50:1}:{Scan50:1,DeepScan500:1},
      tier===3?'Highest native range':'Same range')
    ref.rating=(tier===1?equipment.Scan50.range:equipment.DeepScan500.range)+' m range'
    return ref
  }
  if (group==='Repair') {
    const item=id==='Switch'?'RoomOutlet':'Communications_Array_DamagedPart'
    const ref=match({[item]:1},'Wrench repair')
    assert.deepEqual(r.raw,ref.bill)
    return ref
  }
  if (group==='Cargo') {
    if (capacity===100) return match({PlayerBoxMedium:1},'Same capacity')
    if (capacity===250) return match({PlayerBoxLarge:1,PlayerBoxSmall:1},'Same capacity')
    return match({PlayerBoxLarge:capacity/200},'Same capacity')
  }
  if (group==='Tank') {
    const item=standard[id]
    assert.equal(equipment[item].capacity,r.unit)
    r.size=(capacity-r.stock)/r.unit
    return match({[item]:Math.ceil(r.size)},id==='Salt'?'Fresh water proxy':'Standard tanks')
  }
  if (group==='Machine' && machines[id]) {
    r.size=r.speed
    return match({[machines[id]]:Math.ceil(r.speed)},tier===1?'Half utilized':'Rated output')
  }
  if (id==='Rain') return match({Dehumidifier:1},'Different process')
  if (id==='Stabilizer') return match({Boat_Stabilizer:1},'Required original')
  if (group==='Flow') return match({['Cable_Extender_'+cableFor(id)]:1},'Fitting only')
  if (group==='Reel') {
    const cable='Cable_'+cableFor(id)
    return match({[cable]:20/equipment[cable].length},'One 20 m lead')
  }
}
// Pick whole builds that cover the target with the fewest raw units.
// Dynamic program over remaining demand. The final build may overshoot.
function cheapest(ids,need) {
  const memo=new Map()
  function cover(n) {
    if (n<=0) return {cost:0,bundle:{}}
    if (memo.has(n)) return memo.get(n)
    const choices=ids.map(id=>{
      const rest=cover(n-equipment[id].capacity)
      return {cost:total(equipment[id].raw)+rest.cost,bundle:add({...rest.bundle},{[id]:1})}
    })
    const best=choices.sort((a,b)=>a.cost-b.cost || total(a.bundle)-total(b.bundle))[0]
    memo.set(n,best)
    return best
  }
  const {bundle}=cover(need)
  const item=equipment[ids[0]]
  const capacity=Object.entries(bundle).reduce((n,[k,v])=>n+equipment[k].capacity*v,0)
  return match(bundle,'Lowest count surveyed · '+units(capacity,item.unit))
}
function describe(r) {
  switch(r.group) {
    case 'Repair': return ['Wrench · 3 s · 15 Wh','All three repairs and 1 kWh at the wall socket commission the yard.']
    case 'Yard': return ['Level '+r.level+' · '+(r.level-2)+' challenge credits','Shared across ships. Earlier yard levels required.']
    case 'Tank': {
      const unit=equipment[standard[r.id]].unit
      return ['+'+units(r.gain,unit)+' → '+units(r.total,unit)+' total',
        units(r.total-r.stock,unit)+' above stock. '+(r.id==='Salt'?'Native salt skill disabled. Fresh tank used only as a cost proxy.':'Includes the fixed outlet. No free contents.')]
    }
    case 'Cargo': return [r.rate,'Shared cabin and workshop access. Each purchase after VI adds another 400 kg.']
    case 'Machine': return [(rate(r.inputs)||r.source)+' → '+rate(r.outputs)+' per game hour',details[r.id]]
    case 'Flow': return [r.rate+' at L'+r.level,'One wall socket connects directly to the matching integrated store. Disconnect the lead before moving it. A cable extender does not add throughput.']
    case 'Reel': return [r.rate+' per socket','Requires High flow and a mounted socket. The reel moves with the socket. Ordinary leads can also be reused.']
    default: return [r.rate,details[r.id]]
  }
}
const repairs=sum(orders.filter(r=>r.group==='Repair').map(r=>r.raw))
for (const r of orders) {
  rowFor(r.group,r.id,r.tier)
  const marked=['Tank','Cargo','Machine'].includes(r.group)
  r.title=r.group==='Yard'?'Yard level '+r.level:marked?
    (r.group==='Cargo'?'Cargo hold':r.name)+' Mk '+roman[r.tier]:r.name
  if (r.repeatable) r.title+=' (repeat example)'
  const same=orders.filter(s=>s.group===r.group && s.id===r.id && s.tier<=r.tier)
  assert.equal(same.length,r.group==='Yard'?r.tier-1:r.tier)
  r.series=sum(same.map(s=>s.raw))
  const needed=Object.keys(r.tanks||{}).map(id=>rowFor('Tank',id))
  if (r.flow) needed.push(rowFor('Flow',r.flow))
  if (r.group==='Moonpool' && r.id!=='Room') needed.push(rowFor('Moonpool','Room'))
  r.needs=needed.map(s=>s.title)
  r.ship=sum([r.series,...needed.map(s=>s.raw)])
  const access=orders.filter(s=>s.group==='Yard' && s.level<=r.level)
  r.start=r.group==='Repair'?r.raw:r.group==='Yard'?sum([r.series,repairs]):
    sum([r.ship,repairs,...access.map(s=>s.raw)])
  r.ref=compare(r)
  if (alternatives[r.id] && ['Tank','Machine'].includes(r.group)) {
    const first=r.group==='Tank'?standard[r.id]:machines[r.id]
    r.alt=cheapest([first,...alternatives[r.id]],equipment[first].capacity*r.size)
  }
  ;[r.result,r.note]=describe(r)
  assert(r.note && r.result,r.title)
}
const finite=orders.filter(r=>!r.repeatable)
const repeat=orders.find(r=>r.repeatable)
assert.equal(finite.length,110)
assert.equal(orders.length,111)
assert.deepEqual(repeat.raw,match({PlayerBoxLarge:2}).bill)
const stages=Array.from({length:6},(_,i)=>finite.filter(r=>r.level===i+1))
assert.deepEqual(stages.map(a=>a.filter(r=>r.group!=='Repair').reduce((n,r)=>n+total(r.cost),0)),
  [81,210,196,341,658,1001])
const stageBills=stages.map(a=>sum(a.map(r=>r.raw)))
assert.deepEqual(stageBills.map(total),[367,729,803,1311,2749,4359])
const room=rowFor('Moonpool','Room')
const {Scan50,DeepScan500}=equipment
assert.deepEqual(room.raw,{Iron:102,Plastic:78,Copper:12,Fabric:6,Polyurethane:4,Silicon:4,Rubber:6})
for (const tier of [1,2,3]) {
  const sonar=rowFor('Moonpool','Sonar',tier)
  assert.equal(sonar.range,Scan50.range+(tier-1)*(DeepScan500.range-Scan50.range))
  assert.deepEqual(sonar.cost,tier===1?Scan50.cost:add({},DeepScan500.cost,tier-1))
  if (tier<3) assert.deepEqual(sonar.series,sonar.ref.bill)
  assert.deepEqual(sonar.ship,sum([room.raw,sonar.series]))
}
assert.deepEqual(rowFor('Tank','Diesel').raw,{Iron:7,Plastic:7,Copper:6,Fabric:5,Aluminium:2,Polyurethane:2,Rubber:1})
assert.deepEqual(rowFor('Machine','React',3).outputs,{Oxygen:240000,Methane:120000})
const whole=sum(stageBills)
// A stable item count alone can mask a shift from scrap to scarce inputs.
assert.deepEqual(whole,{
  Iron:3149,Plastic:2411,Copper:1416,Fabric:905,Aluminium:604,Titanium:268,
  Rubber:489,Silicon:406,Polyurethane:294,CarbonFiber:191,Glass:121,
  Gold:36,Neutronium:17,PlasmaGel:8,QuantumCrystal:3
})
// Apply the floor to each payment. The matching deck build uses one
// machine at I and II, and two machines at III for twice the output.
for (const id of ['React','Refine']) {
  for (const tier of [1,2,3]) {
    const r=rowFor('Machine',id,tier)
    for (const material of ['Neutronium','Gold','PlasmaGel','CarbonFiber']) {
      assert(r.raw[material]>=r.ref.bill[material],r.title+' below deck cost for '+material)
    }
  }
}
// Native roof damage quotes are per actor. Keep them out of the core path.
for (const {id,count,health,seconds,Wh,perUnit} of roof) {
  const item=equipment[id]
  const bill=add({},raw(perUnit),count)
  orders.push({group:'Roof',title:count+' × '+item.name+' repair',id,level:1,
    raw:bill,series:bill,ship:bill,start:bill,needs:[],ref:match({[id]:count},'Build replacements'),
    result:num(count*item.capacity/1000)+' kW combined peak after repair',
    note:'Optional. Each at '+health+' health showed '+total(perUnit)+' items, '+seconds+' s and '+Wh+' Wh. Actual damage can change this quote.'})
}
assert.equal(total(sum(orders.slice(-2).map(r=>r.raw))),104)
const csvCell=v=>'"'+String(v??'').replaceAll('"','""')+'"'
function csv(name,rows) {
  const data=rows.map(row=>row.map(v=>typeof v==='number'?v:csvCell(v)).join(',')).join('\n')
  writeFileSync('docs/'+name+'.csv','\ufeff'+data+'\n')
}
const vector=b=>[total(b),mass(b),...materials.map(k=>b[k]||0)]
const header=['Raw units','Raw kg',...materials.map(label)]
csv('materials',[
  ['Group','Order','Yard','Scope','Effect',...header,'Line to date','With ship prerequisites',
    'Including yard from scratch','Comparison','Base game','Base units','Lowest count surveyed','Alternative units','Notes'],
  ...orders.map(r=>[r.group,r.title,r.level,r.repeatable?'Repeat':r.group==='Roof'?'Optional roof':'Core',r.result,...vector(r.raw),
    total(r.series),total(r.ship),total(r.start),r.ref?.kind,r.ref?.name,r.ref&&total(r.ref.bill),
    r.alt?.name,r.alt&&total(r.alt.bill),r.note])
])
csv('vanilla',[
  ['Base game','Reference','Capacity or rating','Hourly process',...header],
  ...Object.entries(equipment).map(([id,r])=>[r.name,r.disabled?'Disabled':r.repair?'Repair':'Build',
    r.capacity?units(r.capacity,r.unit):r.range?r.range+' m range':r.length?r.length+' m':'',nominal[id],...vector(r.raw)])
])
mkdirSync('dist',{recursive:true})
const data={build,kg,materials,orders,whole,stageBills}
writeFileSync('dist/ShipYard-Economy.html',read('tools/economy/viewer.html')
  .replace('/*DATA*/',()=>JSON.stringify(data,(k,v)=>k==='cost'?undefined:v).replaceAll('<','\\u003c')))
console.log('Verified',finite.length,'one-time bills + 1 repeat.',total(whole),'raw units,',mass(whole),'kg.')

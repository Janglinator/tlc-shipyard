# What does a refit cost in raw materials?

[SY-503 · #49](https://github.com/Janglinator/tlc-shipyard/issues/49) · [Original analysis · #58](https://github.com/Janglinator/tlc-shipyard/issues/58) · [Raw bills by purchase](materials.csv) · [Base game bills](vanilla.csv) · [Economy tests](economy.md)

**A complete yard and one fully upgraded vessel take 10,318 raw items** before optional roof repairs and repeated cargo purchases. That is 2,219.25 kg of inputs before crafting. The three startup repairs cost 20, the five yard expansions cost 560 and the 102 ship purchases cost 9,738. The yard can be shared. Do not charge it again for another vessel.

**Integrated machines trade materials for deck space.** For six comparable lines, reaching Mk III costs 2,193 items against 896 for two of each deck reference. That is **2.45×** for the same peak primary outputs, before support equipment. The refinery loses byproducts and the integrated reactor couples its outputs. Rain, exhaust and heat have no direct counterpart.

**Cargo is closest to parity.** At Mk I the same 100 kg costs 16 items in the hold or in a StorTite, with different ingredients. From Mk VII onward each 400 kg purchase costs exactly the raw materials for two FortiHolds. At the opposite extreme, 20,000 L of added petrol capacity costs 394 integrated or 62 in one bulk tank.

## What changed in the salvage economy?

This comparison covers the salvage revision before the moonpool was added. The [previous bills](https://github.com/Janglinator/tlc-shipyard/blob/5e453c5/docs/materials.md) multiplied the entire recipe at later marks. The new prices assign parts separately to each tier. Dismantling ordinary boxes and scrap still pays off. Iron and Plastic together supply **5,335 items**, over half the full bill. The cost reduction comes largely from fewer repeated rare-metal components. Unlocks, capacities, machine speeds and resource use stay the same.

| Full build | Previous | Revised | Change |
| --- | ---: | ---: | ---: |
| Iron | 3,026 | 3,026 | 0 |
| Plastic | 2,241 | 2,309 | +68 |
| Copper | 1,383 | 1,383 | 0 |
| Aluminium | 1,116 | 572 | −544 |
| Titanium | 573 | 250 | −323 |
| Gold | 18 | 34 | +16 |
| Neutronium | 9 | 17 | +8 |
| Plasma Gel | 20 | 8 | −12 |
| **All 14 materials** | **11,146** | **9,951** | **−1,195** |

The first diesel order still costs 30. Dive sonar introduces Gold at L2 with Mk I and Quantum Crystal with Mk II. Neutronium and Plasma Gel first appear in the L4 industrial machines. A player who skips both can wait until Mk IV tanks for Neutronium and skip Plasma Gel entirely. See the [individual bills](#recipe-differences-that-change-the-decision) and [level breakdown](#full-campaign-bill).

## Reading the numbers

- **Step** means only the current payment. **Through tier** adds all earlier marks of that line. **With refits** adds any required room, first tanks or branch missing on a stock ship. **From scratch** also adds startup and yard levels through the gate. These last two are standalone paths. Adding them across machines would count shared equipment more than once.
- A **raw item** is a unit of one of the 15 terminal materials in the surveyed recipes. We count Iron and Neutronium equally for volume, with separate columns for scarcity. Kilograms use the material inventory weights. Neither measure predicts hours of scavenging. Parts already in inventory, bonuses, recovered materials, travel, skills, crafting power and labor are outside the gross bills.
- The [purchase sheet](materials.csv) has **one payment per row**. Filter Scope to Core and sum the material columns for the complete build. Optional roof rows cover groups of identical units. Repeat is one example after Mk VI. The [native sheet](vanilla.csv) lists 49 reference bills, including disabled salt equipment, repairs and cable batches. Match on the named item and multiply by the number of units shown.
- For the offline comparison, run `node tools/economy/build.mjs` from the repository root with Lua 5.4 on PATH. Open `dist/ShipYard-Economy.html`. Change cost basis to see each material difference. The optional lowest-count comparison allows excess capacity and assumes the relevant skill, space and placement. It minimizes the number of raw items among the surveyed builds, with fewer pieces of equipment breaking ties.

## Commissioning, repairs and expansion

| Wrench target | Raw materials per unit | Items | Reference |
| --- | --- | ---: | --- |
| Rivet | 4 Iron, 2 Copper, 2 Plastic | 8 | Communications Array repair |
| Ship Engineering | 4 Iron, 2 Copper, 2 Plastic | 8 | Communications Array repair |
| Power switch | 4 Iron | 4 | Outlet repair |

The three full repairs showed 3 seconds and 15 Wh each in the test profile. Budget another **1,000 Wh** delivered to the wall socket, for **1,045 Wh** including the displayed tool use. A 5 m electric cable batch costs 1 Copper and 1 Plastic if needed. The diagnostic, throwing the switch and continued station operation have no further material bill. Repairs plus Diesel Mk I take **50** items in total, specifically 19 Iron, 11 Plastic, 10 Copper, 5 Fabric, 2 Aluminium, 2 Polyurethane and 1 Rubber.

### Optional east roof

Reproduced the [placement damage](../src/ShipYard/Scripts/sy_salvage.lua) on one of each native module and read the equipped wrench at the initial health. These are displayed quotes. Further damage, tool settings or skill changes may alter them.

| Native equipment | Health | Repair per unit | Wrench | New per unit | Peak each |
| --- | --- | --- | --- | ---: | ---: |
| 3 LumiMid | 48/300 | 9 Plastic, 5 Glass, 3 Iron, 2 Aluminium, 1 Copper, 1 Silicon, 1 Fabric = 22 | 5 s, 25 Wh | 26 | 6 kW |
| 2 Cyclone | 88/400 | 7 Iron, 6 Plastic, 3 Fabric, 2 Copper, 1 Silicon = 19 | 4 s, 24 Wh | 24 | 5 kW |

**All five** take 39 Plastic, 23 Iron, 15 Glass, 9 Fabric, 7 Copper, 6 Aluminium and 5 Silicon. That is **104 items**, 123 Wh and 23 seconds shown, versus **126 items** to build replacements. Combined peak is 28 kW under ideal conditions. Restoring them brings the build to **10,422** before additional cargo or wiring. They are independent of startup. No allowance for salvaging the originals is credited.

### Shared yard upgrades

| New yard | Challenge credits | Iron | Plastic | Copper | Fabric | Aluminium | Glass | Silicon | Rubber | Step | Including startup to date |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| L2 | 0 | 8 | 7 | 6 | 3 | 2 | 1 | 2 | 1 | 30 | 50 |
| L3 | 1 | 21 | 13 | 10 | 5 | 2 | 1 | 2 | 4 | 58 | 108 |
| L4 | 2 | 30 | 24 | 16 | 8 | 4 | 2 | 4 | 4 | 92 | 200 |
| L5 | 3 | 52 | 36 | 24 | 12 | 8 | 4 | 8 | 8 | 152 | 352 |
| L6 | 4 | 82 | 56 | 32 | 16 | 12 | 6 | 12 | 12 | 228 | 580 |

The four eligible challenge credits can arrive in any order. No comparable base-game yard purchase exists. [Unlock rules](../src/ShipYard/Scripts/sy_levels.lua).

## Production machinery

Read entries left to right at **L4 / L5 / L6**. Peak inputs and outputs scale together at **50% / 100% / 200%** of the middle rate. Judge the first tier against one whole deck build running half the time, the second against one full build and the third against two full builds. External supply, destination storage and cables are excluded from the machine-only comparisons on both sides.

| Integrated line | Step I / II / III | Through I / II / III | One native reference | Mk III vs two | III with required ship refits | III from scratch |
| --- | ---: | ---: | --- | ---: | ---: | ---: |
| Desalination | 36 / 48 / 70 | 36 / 84 / 154 | 32 Water Purifier | 2.41× | 214 | 794 |
| Rain collector | 26 / 34 / 46 | 26 / 60 / 106 | 18 Dehumidifier, different process | — | 136 | 716 |
| Oxygen compressor | 57 / 73 / 97 | 57 / 130 / 227 | 45 Portable Oxygen Extractor | 2.52× | 282 | 862 |
| Exhaust capture | 44 / 56 / 76 | 44 / 100 / 176 | Engine byproduct | — | 215 | 795 |
| Waste heat | 50 / 66 / 104 | 50 / 116 / 220 | Engine byproduct | — | 220 | 800 |
| Oil refinery | 147 / 187 / 288 | 147 / 334 / 622 | 128 Distillation Tower | 2.43× | 687 | 1,267 |
| Sabatier | 188 / 248 / 392 | 188 / 436 / 828 | 168 Sabatier Reactor | 2.46× | 1,000 | 1,580 |
| Solar roof | 46 / 58 / 82 | 46 / 104 / 186 | 38 LumiMax | 2.45× | 186 | 766 |
| Compact wind | 41 / 56 / 79 | 41 / 97 / 176 | 37 Typhoon | 2.38× | 176 | 756 |

For all nine lines together, **2,695** buys the machinery. Count the seven new Mk I resource stores once (**267**). Stock diesel and battery qualify. Add **580** for the shared yard to reach **3,542** total. These are the minimum tanks for installation. Clear space for the control cabinet and roof mounts is also required. The mod checks for internal stores, with no extra machine skill fee.

### What the premium buys

| Six matched lines together | Paid to date | Whole deck builds | Cost vs whole builds | Cost per rated output vs deck |
| --- | ---: | ---: | ---: | ---: |
| Mk I | 515 | 448 | 1.15× | 2.30× |
| Mk II | 1,185 | 448 | 2.65× | 2.65× |
| Mk III | 2,193 | 896 | 2.45× | 2.45× |

Mk II is the most expensive point per unit of output. Once Mk II is installed, the **additional** Mk III spend across those lines is 1,008 for one more deck set's output, versus 448 to place that set externally. With room on deck, adding those six modules saves 560 items. Mk I wind and solar face even cheaper early competitors. Two Whispers give 5 kW for 22 items and two LumiLites give 6 kW for 24, compared with 41 and 46 respectively for 5 kW integrated.

| Per game hour at Mk II | Input | Primary output | Practical difference |
| --- | --- | --- | --- |
| Desalination | 10,000 L salt, 8 kWh | 10,000 L fresh | Same 0.8 Wh/L as purifier |
| Rain | Full rain above freezing | 1,000 L fresh | No power cost. Powered dehumidifier rates 8,000 L for 4 kWh |
| Oxygen | 10 kWh | 20,000 L O₂ | Same 0.5 Wh/L as extractor |
| Exhaust | Available diesel exhaust | Up to 1,000 L CO₂ | Requires running diesel and available buffer |
| Heat | 1,500 vented heat units at rated output | Up to 300 Wh | Five heat units per Wh, diesel only |
| Refinery | 20,000 L oil, 60 kWh | 10,000 L diesel and 3,600 L petrol | Deck tower also produces plastic and heat |
| Sabatier | 5,000 L fresh, 60,000 L CO₂, 60 kWh | 120,000 L O₂ and 60,000 L methane | Deck machine has separate gas processes and a 36,000 L/h salt-to-fresh process |
| Solar | Full sun | 10 kWh | Scales with sun elevation and clear sky |
| Wind | 60 km/h wind | 10 kWh | At 30 km/h expect 2.5 kWh, calm gives zero |

These are **nominal** rates. Peak comparisons assume unrestricted flow, full durability, space in every output and no skill modifiers. The integrated machines use game time and pause on protected inputs. Neither integrated renewable needs wear repairs. Weather response approximates the deck equipment. No lifetime maintenance saving is priced in. [Configuration and measured cycles](m4.md).

### Recipe differences that change the decision

| Raw material | Two towers | Refinery through III | Two reactors | Sabatier through III |
| --- | ---: | ---: | ---: | ---: |
| Copper | 30 | 64 | 52 | 118 |
| Iron | 40 | 166 | 64 | 196 |
| Plastic | 34 | 136 | 48 | 225 |
| Fabric | 16 | 32 | 30 | 81 |
| Aluminium | 44 | 36 | 40 | 24 |
| Polyurethane | 20 | 60 | 24 | 60 |
| Rubber | 0 | 0 | 8 | 0 |
| Glass | 6 | 0 | 4 | 4 |
| Silicon | 24 | 68 | 28 | 16 |
| Titanium | 28 | 32 | 12 | 24 |
| Carbon Fiber | 6 | 12 | 18 | 64 |
| Plasma Gel | 2 | 4 | 2 | 4 |
| Gold | 4 | 8 | 4 | 8 |
| Neutronium | 2 | 4 | 2 | 4 |
| **Total** | **256** | **622** | **336** | **828** |

**Each industrial payment now covers at least one native machine’s rare ingredients.** A tower and a reactor each cost 1 Neutronium, 2 Gold and 1 Plasma Gel. The integrated refinery and Sabatier each require that combination at Mk I and again at Mk II. Mk III requires two sets in a single payment. Each finished line therefore costs 4 Neutronium, 8 Gold and 4 Plasma Gel, twice the amounts in two deck machines. All 8 Plasma Gel in the full build goes to these two lines.

The integrated Sabatier uses 24 Titanium through Mk III, down from 78, and the refinery uses 32, down from 120. Compared with the matched deck pairs those still cost 12 and 4 extra Titanium, respectively. The largest increases by quantity are Iron and Plastic. Together they account for 421 of the reactor’s 828 items and 302 of the refinery’s 622.

### Sustained delivery

- With only the required Mk I stores full on input and empty on output, the Mk III reactor fills 2,250 L of oxygen in **33.75 game seconds**. The Mk III refinery runs out of its 500 L oil charge in **45 seconds**. Neither needs much time to stall without external flow.
- With Mk IV tanks and 20% battery reserve, a full 66 kWh battery supplies 52.8 kWh. At 3 Wh per litre it processes 17,600 of 20,000 L oil. Finishing needs 7.2 kWh more. Either full fuel destination stops the recipe.
- The Mk III reactor fills 90,000 L O₂ in **22.5 game minutes**, producing 45,000 L methane and using 45 kWh, 3,750 L fresh water and 45,000 L CO₂. With no other flows the oxygen tank fills first. A nominal 2,000 L/h exhaust line covers just **1/60** of the 120,000 L/h CO₂ feed.
- Measured at 4,550 L/h diesel, recovery reached about 1,820 L/h CO₂ and 546 W, below Mk III's 2,000 L/h and 600 W ceilings. At the reduced 3,867.5 L/h draw the corresponding calculated upper bounds fall to 1,547 L/h and 464.1 W. Other draws and a full destination can reduce these further.

## Integrated tanks

Every line is sequential at **L1 / L3 / L5 / L6**. The four marks add **0.25 / 1 / 4 / 10** times the standard tank's capacity **in total above stock**, not per payment. Add 2,000 L to diesel or 6 kWh to battery for the installed total. No other line starts with integrated capacity. The standard cost column is a single complete base tank.

| Line | Standard capacity | Standard cost | Payments I / II / III / IV | Through I / II / III / IV | Deck cost to match IV |
| --- | ---: | ---: | ---: | ---: | --- |
| Diesel | 2,000 L | 30 | 30 / 46 / 108 / 210 | 30 / 76 / 184 / 394 | 62 bulk or 300 |
| Battery | 6 kWh | 34 | 34 / 62 / 142 / 284 | 34 / 96 / 238 / 522 | 132 bulk or 340 |
| Petrol | 2,000 L | 30 | 30 / 46 / 108 / 210 | 30 / 76 / 184 / 394 | 62 bulk or 300 |
| Fresh water | 2,000 L | 30 | 30 / 46 / 126 / 264 | 30 / 76 / 202 / 466 | 300 |
| Salt water | 2,000 L | 30 proxy | 30 / 46 / 126 / 264 | 30 / 76 / 202 / 466 | 300 proxy |
| Oxygen | 9,000 L | 64 | 55 / 112 / 287 / 472 | 55 / 167 / 454 / 926 | 640 |
| Methane | 6,000 L | 48 | 48 / 76 / 195 / 372 | 48 / 124 / 319 / 691 | 480 |
| CO₂ | 6,000 L | 44 | 39 / 72 / 179 / 340 | 39 / 111 / 290 / 630 | 440 |
| Crude oil | 2,000 L | 35 | 35 / 60 / 132 / 277 | 35 / 95 / 227 / 504 | 350 |

- Mk I diesel costs exactly as many items as a standard tank but adds just 500 L. Its bill swaps 3 Iron and 1 Rubber for 2 Copper, 1 Fabric and 1 Plastic. A 500 L barrel costs 18. A fresh, petrol or oil barrel also delivers the first mark's gain for 18.
- At Mk II a full standard unit of extra capacity costs **2.52–2.82×** a new deck unit. At Mk IV the premium falls to **1.31–1.55×** against ten standard modules. Against bulk tanks the ratio is **6.35×** for diesel or petrol and **3.95×** for battery. A bulk fuel tank saves 332 items over a fully upgraded integrated line, but needs 4 Titanium and room on deck. The integrated fuel lines use no Titanium.
- A 12,000 L CO₂ Reactor Tank costs 96 versus 88 for two regular CO₂ Tanks. It saves a placement at the expense of 8 more items including 2 Gold and 1 Neutronium. The 6,000 L standard capacity was measured on this build.
- Salt uses the Water Tank unlock and recipe in the mod. The native Salt Water Tank skill is disabled. The proxy does not imply that a normal fresh tank stores salt. See [skill checks](m2.md#sy-203).
- The largest single payment is Oxygen Mk IV at **472**. Every final tank has 1 Neutronium and 2 Gold in its step. The nine final tanks account for 9 of the build’s 17 Neutronium and 18 of its 34 Gold.

**Example load.** For a target of 12,000 L oxygen, 3,000 L methane and 60 kWh without reserves, keep the stock 6 kWh. Two Oxygen Tanks, one Methane Tank and nine Medium Batteries cost **482** across 12 deck placements. Two Bulk Batteries in place of the nine mediums reduce that to **308** across five placements, with 6 kWh to spare. Oxygen III, Methane II and Battery IV meet the same minimum with zero deck placements for **1,100** plus yard access. This compares capacity only, before filling, travel and balancing losses.

## Cargo hold

| Mark | Yard | Capacity | Payment | Through mark | Base game at same capacity | Base cost |
| --- | ---: | ---: | ---: | ---: | --- | ---: |
| I | 1 | 100 kg | 16 | 16 | StorTite | 16 |
| II | 2 | 250 kg | 20 | 36 | FortiHold + Durapack | 32 |
| III | 3 | 400 kg | 20 | 56 | 2 FortiHolds | 40 |
| IV | 4 | 600 kg | 24 | 80 | 3 FortiHolds | 60 |
| V | 5 | 800 kg | 24 | 104 | 4 FortiHolds | 80 |
| VI | 6 | 1,200 kg | 48 | 152 | 6 FortiHolds | 120 |
| VII example | 6 | 1,600 kg | 40 | 192 | 8 FortiHolds | 160 |

Mk I costs 4 Iron, 6 Plastic, 3 Copper, 1 Fabric and 2 Glass. If only Durapack is available, two cost 24, so the hold saves one third. At 400 kg the premium relative to large chests peaks at 40%. From VI onward the **absolute** difference stays at 32 items. Each further mark adds 400 kg for **16 Iron, 18 Plastic, 2 Copper and 4 Glass**. The hold has two access points and one shared weight limit. Keep separate chests for sorting and extra capacity. [Progression and precision limits](economy.md#integrated-cargo-hold).

## Moonpool and dive services

The [six moonpool orders](economy.md#moonpool) add **367 items (82.6 kg)**. Opening the room at L2 takes 212, including 102 Iron and 78 Plastic. Divers can use it without spending any Aluminium, Titanium or Gold. The services are independent once the room is fitted. The two early sonar purchases also require the corresponding native skills.

| Purchase | Yard | Step | Through tier | With room | From scratch | Base game comparison |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Room | 2 | 212 | 212 | 212 | 262 | No direct equivalent |
| Dive power | 2 | 34 | 34 | 246 | 296 | 2 for an extender alone |
| Heal station | 2 | 36 | 36 | 248 | 298 | No craftable equivalent surveyed |
| Dive sonar Mk I | 2 | 40 | 40 | 252 | 302 | 40 for Scan-50 Sonar at 100 m |
| Dive sonar Mk II | 2 | 15 | 55 | 267 | 317 | 55 with the Deep Scan-500 Add-On at 500 m |
| Dive sonar Mk III | 4 | 30 | 85 | 297 | 497 | 900 m, 400 m beyond the highest native setting |

The 500 kW outlet draws on the ship battery. Budget cable separately at 1 Copper and 1 Plastic per 5 m. The native extender comparison covers only the fitting. It needs an existing power connection.

Mk I and II use the same ingredients and effective ranges as the native sonar and its upgrade. The dive display tracks submerged deposits in the loaded area. Mk II adds 8 Aluminium, 5 Titanium, 1 Iron and 1 Quantum Crystal. Mk III doubles that payment for another 400 m. Buying everything up to Mk II costs 337 items including the room, power outlet and heal station. Count the room once when combining services.

## Plumbing and distribution

| Purchase | Gate | Payment | Total across lines | Capacity or purpose |
| --- | ---: | ---: | ---: | --- |
| Liquid or gas branch, 8 resources | L2 | 38 each | 304 | 2 taps at 10 L/s each |
| Battery branch | L2 | 38 | 38 | 2 taps at 500 kW each |
| Reel conversion, 9 resources | L4 | 40 each | 360 | 20 m per tap |
| Universal trunk | L5 | 156 | 156 | Cabin bank A, workshop bank B if needed and one movable nine-port Universal node. |
| Wireless | L6 | 156 | 156 | 12 m, 12 kW shared at 80% |

- **No separate bill** for Trunk B with the first tank beyond factory diesel and battery, reserve settings at L2 or moving a disconnected tap. Further tanks activate their own sockets on each installed bank. Reserve protection covers mod consumers. Native balancing, manual transfers and engines can still draw from those stores.
- Each L2 branch includes two identical taps connected directly to its matching internal store. Use **Build → Shipyard** to place or move either on the main ship. Compared with a standard 20 L/s hose, one 10 L/s tap is slower. Two taps together add 20 L/s of parallel service while retaining the regular sockets. Each native extender costs 1 Iron and 1 Plastic. It only extends routing.
- A reel also requires the branch and one mounted tap. **78** buys branch and reels together before any missing tank. Two ordinary 20 m cables take **16** items, either 8 Copper and 8 Plastic for electricity or 8 Rubber and 8 Plastic for fluids and gases. Both can be reused. The benefit is access and automatic stowage.
- Both banks connect directly to the installed stores, including factory diesel and power. The quote lists 10 L/s per liquid or gas line and 500 kW for electricity. Bring leads for your equipment. For scale, nine separate 20 m deck leads cost **72** items, or **108** with an extender at both ends of each. Actual lengths vary.
- Wireless delivers 12 kW for 15 kW drawn at full load, no idle fee. A live wired connection takes priority. [Transfer trials](m3.md) · [Trunk and wireless](m4.md).

## Handling and hull

These seven orders improve the existing hull. Use stock behavior as the baseline. Buying a comparable standalone engine or hull attachment is not an option in this comparison.

| Purchase | Yard | Raw items | Test result or intended effect |
| --- | ---: | ---: | --- |
| Fuel injection | 3 | 44 | Diesel 4,550 → 3,867.5 L/h at full throttle |
| Efficient motors | 3 | 64 | Electric 9,100 → 7,735 W at full throttle |
| Reinforced hull | 3 | 51 | 10,000 → 12,500 maximum with existing damage retained |
| Transmission | 4 | 68 | +20% launch tuning, reverse 22.40 → 28.18 km/h at 40 s in package trial |
| Advanced stabilizer | 4 | 102 | Original 8 kW stabilizer required. Test roll RMS 1.82° → 1.03° |
| Advanced propellers | 5 | 80 | About 12% higher forward top speed, no direct efficiency benefit |
| Composite armor | 5 | 108 | 200 → 160 ordinary damage in controlled test. Component damage can bypass it |

The four propulsion orders cost **256**. In [matched 300 m trials](economy.md#matched-voyage-and-alternatives), diesel travel went from 43.64 to 40.74 game seconds and consumption from 137.12 to 108.53 L. Electric travel went from 64.76 to 59.76 seconds. These are combined short runs on the same barge. The 15% reductions apply to engine draw, not total battery consumption. The stock stabilizer's build bill is 16, separate from the 102 upgrade. [Hull and controlled impulse tests](m5.md).

## Full campaign bill

Buy every item at its first eligible level, assuming skills, mounts and challenge progress. Distribution includes all branches, reels, trunk and wireless. L1 includes repairs. No optional roof work or repeat expansions here.

| Yard | Yard work | Tanks | Cargo | Distribution | Machinery | Handling | Moonpool | Stage | Running |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| L1 | 20 | 331 | 16 | 0 | 0 | 0 | 0 | 367 | 367 |
| L2 | 30 | 0 | 20 | 342 | 0 | 0 | 337 | 729 | 1,096 |
| L3 | 58 | 566 | 20 | 0 | 0 | 159 | 0 | 803 | 1,899 |
| L4 | 92 | 0 | 24 | 360 | 635 | 170 | 30 | 1,311 | 3,210 |
| L5 | 152 | 1,403 | 24 | 156 | 826 | 188 | 0 | 2,749 | 5,959 |
| L6 | 228 | 2,693 | 48 | 156 | 1,234 | 0 | 0 | 4,359 | 10,318 |
| **Total** | **580** | **4,993** | **152** | **1,014** | **2,695** | **517** | **367** | **10,318** | |

| Raw material | L1 | L2 | L3 | L4 | L5 | L6 | Total | kg |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Iron | 101 | 228 | 274 | 265 | 860 | 1,421 | 3,149 | 944.7 |
| Plastic | 83 | 189 | 172 | 307 | 646 | 1,014 | 2,411 | 361.65 |
| Copper | 63 | 116 | 109 | 157 | 379 | 592 | 1,416 | 283.2 |
| Aluminium | 28 | 36 | 52 | 158 | 154 | 176 | 604 | 120.8 |
| Fabric | 48 | 58 | 59 | 84 | 258 | 398 | 905 | 90.5 |
| Titanium | 10 | 8 | 22 | 75 | 76 | 77 | 268 | 80.4 |
| Polyurethane | 16 | 8 | 6 | 42 | 96 | 126 | 294 | 58.8 |
| Rubber | 13 | 30 | 47 | 26 | 128 | 245 | 489 | 97.8 |
| Silicon | 2 | 32 | 40 | 114 | 74 | 144 | 406 | 121.8 |
| Carbon Fiber | 0 | 4 | 8 | 36 | 50 | 93 | 191 | 19.1 |
| Glass | 3 | 17 | 14 | 37 | 20 | 30 | 121 | 12.1 |
| Plasma Gel | 0 | 0 | 0 | 2 | 2 | 4 | 8 | 4 |
| Gold | 0 | 2 | 0 | 4 | 4 | 26 | 36 | 14.4 |
| Neutronium | 0 | 0 | 0 | 2 | 2 | 13 | 17 | 8.5 |
| Quantum Crystal | 0 | 1 | 0 | 2 | 0 | 0 | 3 | 1.5 |

**Where to test balance first.** L6 alone consumes 42.2% of the raw bill. L5 and L6 together consume 68.9%. L6 needs 1,421 Iron and 1,014 Plastic, but only 77 Titanium. For an optional campaign run, time the first Mk II industrial machine, note the first material that stalls a Mk IV tank, and compare time to acquire one bulk tank against clearing the same deck space. Log actual duty cycle and which input or output stopped the machine. These checks distinguish a shortage of materials from a shortage of storage. [Campaign checklist](../planning/fieldwork.md).

## Evidence and reproducibility

Steam build **27464364**, ShipYard [SY-503 salvage revision](https://github.com/Janglinator/tlc-shipyard/issues/49) and [SY-519 moonpool](https://github.com/Janglinator/tlc-shipyard/issues/65). The [Lua exporter](../tools/economy/orders.lua) calls the actual price and rate functions without applying orders. Native repairs are recorded separately. The [calculator](../tools/economy/build.mjs) reconciles the 107 upgrade orders to the 2,487-piece [fixture](../tools/test-economy.lua), checks six stage totals and the full material breakdown, verifies rare ingredients per industrial payment and compares each repeat with two FortiHolds.

The [native observations](../tools/economy/vanilla.json) contain numerical inputs for this build. In a disposable profile with ShipYard inactive, read item Components and CraftAmount, follow part inputs to material leaves and record material Weight. All 20 surveyed subassemblies yielded one per craft and contained raw inputs only. The four cable batches yielded 5 m. The two native commissioning templates use RepairComponents. Roof quotes come from the in-game wrench at the listed damage, not from multiplying construction costs by missing health.

Read the primary storage limit on placed native modules, weight limits on chest inventories, rated generation and runtime process speeds and resource maps on the reference machines. Compare with [M4 trials](m4.md) for actual production. The native snapshot is build-specific. Recheck it when the game changes. On a machine with a separate Lua host, write the exporter output as UTF-8 JSON lines and pass its path to `node tools/economy/build.mjs <path>`. The build rewrites both CSVs and creates a standalone offline comparison. Narrative and observed rates need review after balance changes. No save, game installation or network access is needed to recalculate.

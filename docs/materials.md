# What does a refit cost in raw materials?

[SY-512 · #58](https://github.com/Janglinator/tlc-shipyard/issues/58) · [Raw bills by purchase](materials.csv) · [Base game bills](vanilla.csv) · [Earlier economy tests](economy.md)

**A complete yard and one fully upgraded vessel take 11,146 raw items** before optional roof repairs and repeated cargo purchases. That is 2,394.75 kg of inputs before crafting. The three startup repairs cost 20, the five yard expansions cost 560 and the 96 ship purchases cost 10,566. The yard can be shared. Do not charge it again for another vessel.

**The largest premium buys machinery without a deck footprint.** For six comparable lines, reaching Mk III costs 2,874 items against 896 for two of each deck reference. That is **3.21×** for the same peak primary outputs, before support equipment. The refinery loses byproducts and the integrated reactor couples its outputs. Rain, exhaust and heat have no direct counterpart.

**Cargo is closest to parity.** At Mk I the same 100 kg costs 16 items in the hold or in a StorTite, with different ingredients. From Mk VII onward each 400 kg purchase costs exactly the raw materials for two FortiHolds. At the opposite extreme, 20,000 L of added petrol capacity costs 476 integrated or 62 in one bulk tank.

## Reading the numbers

- **Step** means only the current payment. **Through tier** adds all earlier marks of that line. **With refits** adds any required first tanks or branch missing on a stock ship. **From scratch** also adds startup and yard levels through the gate. These last two are standalone paths. Adding them across machines would count shared equipment more than once.
- A **raw item** is a unit of one of the 14 terminal materials in the surveyed recipes. We count Iron and Neutronium equally for volume, with separate columns for scarcity. Kilograms use the material inventory weights. Neither measure predicts hours of scavenging. Parts already in inventory, bonuses, recovered materials, travel, skills, crafting power and labor are outside the gross bills.
- The [purchase sheet](materials.csv) has **one payment per row**. Filter Scope to Core and sum the material columns for the complete build. Optional roof rows cover groups of identical units. Repeat is one example after Mk VI. The [native sheet](vanilla.csv) lists 47 reference bills, including disabled salt equipment, repairs and cable batches. Match on the named item and multiply by the number of units shown.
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

**All five** take 39 Plastic, 23 Iron, 15 Glass, 9 Fabric, 7 Copper, 6 Aluminium and 5 Silicon. That is **104 items**, 123 Wh and 23 seconds shown, versus **126 items** to build replacements. Combined peak is 28 kW under ideal conditions. Restoring them brings the build to **11,250** before additional cargo or wiring. They are independent of startup. No allowance for salvaging the originals is credited.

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
| Desalination | 56 / 64 / 96 | 56 / 120 / 216 | 32 Water Purifier | 3.38× | 284 | 864 |
| Rain collector | 32 / 36 / 54 | 32 / 68 / 122 | 18 Dehumidifier, different process | — | 156 | 736 |
| Oxygen compressor | 82 / 90 / 135 | 82 / 172 / 307 | 45 Portable Oxygen Extractor | 3.41× | 375 | 955 |
| Exhaust capture | 56 / 64 / 96 | 56 / 120 / 216 | Engine byproduct | — | 264 | 844 |
| Waste heat | 82 / 96 / 144 | 82 / 178 / 322 | Engine byproduct | — | 322 | 902 |
| Oil refinery | 189 / 240 / 360 | 189 / 429 / 789 | 128 Distillation Tower | 3.08× | 862 | 1,442 |
| Sabatier | 246 / 324 / 486 | 246 / 570 / 1,056 | 168 Sabatier Reactor | 3.14× | 1,258 | 1,838 |
| Solar roof | 68 / 76 / 114 | 68 / 144 / 258 | 38 LumiMax | 3.39× | 258 | 838 |
| Compact wind | 63 / 74 / 111 | 63 / 137 / 248 | 37 Typhoon | 3.35× | 248 | 828 |

For all nine lines together, **3,534** buys the machinery. Count the seven new Mk I resource stores once (**309**). Stock diesel and battery qualify. Add **580** for the shared yard to reach **4,423** total. These are the minimum tanks for installation. Clear space for the control cabinet and roof mounts is also required. The mod checks for internal stores, with no extra machine skill fee.

### What the premium buys

| Six matched lines together | Paid to date | Whole deck builds | Cost vs whole builds | Cost per rated output vs deck |
| --- | ---: | ---: | ---: | ---: |
| Mk I | 704 | 448 | 1.57× | 3.14× |
| Mk II | 1,572 | 448 | 3.51× | 3.51× |
| Mk III | 2,874 | 896 | 3.21× | 3.21× |

Mk II is the most expensive point per unit of output. Once Mk II is installed, the **additional** Mk III spend across those lines is 1,302 for one more deck set's output, versus 448 to place that set externally. With room on deck, adding those six modules saves 854 items. Mk I wind and solar face even cheaper early competitors. Two Whispers give 5 kW for 22 items and two LumiLites give 6 kW for 24, compared with 63 and 68 respectively for 5 kW integrated.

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
| Copper | 30 | 66 | 52 | 130 |
| Iron | 40 | 195 | 64 | 280 |
| Plastic | 34 | 130 | 48 | 182 |
| Fabric | 16 | 26 | 30 | 85 |
| Aluminium | 44 | 120 | 40 | 78 |
| Polyurethane | 20 | 66 | 24 | 92 |
| Rubber | 0 | 0 | 8 | 39 |
| Glass | 6 | 7 | 4 | 13 |
| Silicon | 24 | 52 | 28 | 0 |
| Titanium | 28 | 120 | 12 | 78 |
| Carbon Fiber | 6 | 0 | 18 | 66 |
| Plasma Gel | 2 | 7 | 2 | 13 |
| Gold | 4 | 0 | 4 | 0 |
| Neutronium | 2 | 0 | 2 | 0 |
| **Total** | **256** | **789** | **336** | **1,056** |

An integrated reactor avoids all 4 Gold and 2 Neutronium in a matched pair but needs **11 more Plasma Gel and 66 more Titanium**. The refinery avoids the same Gold and Neutronium while adding 5 Plasma Gel and 92 Titanium. All 20 Plasma Gel in the complete upgrade path goes to these two lines. This creates a route around one rare-material constraint at the machine counter. Buying Mk IV tanks introduces it again.

### Sustained delivery

- With only the required Mk I stores full on input and empty on output, the Mk III reactor fills 2,250 L of oxygen in **33.75 game seconds**. The Mk III refinery runs out of its 500 L oil charge in **45 seconds**. Neither needs much time to stall without external flow.
- With Mk IV tanks and 20% battery reserve, a full 66 kWh battery supplies 52.8 kWh. At 3 Wh per litre it processes 17,600 of 20,000 L oil. Finishing needs 7.2 kWh more. Either full fuel destination stops the recipe.
- The Mk III reactor fills 90,000 L O₂ in **22.5 game minutes**, producing 45,000 L methane and using 45 kWh, 3,750 L fresh water and 45,000 L CO₂. With no other flows the oxygen tank fills first. A nominal 2,000 L/h exhaust line covers just **1/60** of the 120,000 L/h CO₂ feed.
- Measured at 4,550 L/h diesel, recovery reached about 1,820 L/h CO₂ and 546 W, below Mk III's 2,000 L/h and 600 W ceilings. At the reduced 3,867.5 L/h draw the corresponding calculated upper bounds fall to 1,547 L/h and 464.1 W. Other draws and a full destination can reduce these further.

## Integrated tanks

Every line is sequential at **L1 / L3 / L5 / L6**. The four marks add **0.25 / 1 / 4 / 10** times the standard tank's capacity **in total above stock**, not per payment. Add 2,000 L to diesel or 6 kWh to battery for the installed total. No other line starts with integrated capacity. The standard cost column is a single complete base tank.

| Line | Standard capacity | Standard cost | Payments I / II / III / IV | Through I / II / III / IV | Deck cost to match IV |
| --- | ---: | ---: | ---: | ---: | --- |
| Diesel | 2,000 L | 30 | 30 / 58 / 110 / 218 | 30 / 88 / 198 / 416 | 62 bulk or 300 |
| Battery | 6 kWh | 34 | 38 / 74 / 142 / 282 | 38 / 112 / 254 / 536 | 132 bulk or 340 |
| Petrol | 2,000 L | 30 | 34 / 66 / 126 / 250 | 34 / 100 / 226 / 476 | 62 bulk or 300 |
| Fresh water | 2,000 L | 30 | 34 / 66 / 126 / 250 | 34 / 100 / 226 / 476 | 300 |
| Salt water | 2,000 L | 30 proxy | 34 / 66 / 126 / 250 | 34 / 100 / 226 / 476 | 300 proxy |
| Oxygen | 9,000 L | 64 | 68 / 134 / 262 / 522 | 68 / 202 / 464 / 986 | 640 |
| Methane | 6,000 L | 48 | 52 / 102 / 198 / 394 | 52 / 154 / 352 / 746 | 480 |
| CO₂ | 6,000 L | 44 | 48 / 94 / 182 / 362 | 48 / 142 / 324 / 686 | 440 |
| Crude oil | 2,000 L | 35 | 39 / 76 / 146 / 290 | 39 / 115 / 261 / 551 | 350 |

- Mk I diesel costs exactly as many items as a standard tank but adds just 500 L. Its bill swaps 3 Iron and 1 Rubber for 2 Copper, 1 Fabric and 1 Plastic. A 500 L barrel costs 18. A fresh, petrol or oil barrel also delivers the first mark's gain for 18.
- At Mk II a full standard unit of extra capacity costs **2.93–3.33×** a new deck unit. At Mk IV the premium falls to **1.39–1.59×** against ten standard modules. Compare with bulk instead and diesel costs **6.71×**, petrol **7.68×** and battery **4.06×**. Bulk requires the unlock and physical room.
- A 12,000 L CO₂ Reactor Tank costs 96 versus 88 for two regular CO₂ Tanks. It saves a placement at the expense of 8 more items including 2 Gold and 1 Neutronium. The 6,000 L standard capacity was measured on this build.
- Salt uses the Water Tank unlock and recipe in the mod. The native Salt Water Tank skill is disabled. The proxy does not imply that a normal fresh tank stores salt. See [skill checks](m2.md#sy-203).
- The largest single payment is Oxygen Mk IV at **522**. Every final tank has 1 Neutronium and 2 Gold in its step. No other core order consumes either one.

**Example load.** For a target of 12,000 L oxygen, 3,000 L methane and 60 kWh without reserves, keep the stock 6 kWh. Two Oxygen Tanks, one Methane Tank and nine Medium Batteries cost **482** across 12 deck placements. Two Bulk Batteries in place of the nine mediums reduce that to **308** across five placements, with 6 kWh to spare. Oxygen III, Methane II and Battery IV meet the same minimum with zero deck placements for **1,154** plus yard access. This compares capacity only, before filling, travel and balancing losses.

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

## Plumbing and distribution

| Purchase | Gate | Payment | Total across lines | Capacity or purpose |
| --- | ---: | ---: | ---: | --- |
| Liquid or gas branch, 8 resources | L2 | 38 each | 304 | 10 L/s per tap |
| Battery branch | L2 | 38 | 38 | 500 kW per tap |
| Reel conversion, 9 resources | L4 | 40 each | 360 | 20 m per tap |
| Universal trunk | L5 | 156 | 156 | 8 × 10 L/s and 500 kW on independent lines |
| Wireless | L6 | 156 | 156 | 12 m, 12 kW shared at 80% |

- **No separate bill** for the fixed port with each tank, reserve settings at L2, or movement and the second tap for an owned branch at L3. Reserve protection covers mod consumers. Native balancing, manual transfers and engines can still draw from those stores.
- One branch needs that resource's internal tank. Compared with a standard 20 L/s hose, one 10 L/s tap is slower. Two taps together add 20 L/s of parallel service while retaining the regular sockets. Each native extender costs 1 Iron and 1 Plastic. It only extends routing.
- A reel also requires the branch and one mounted tap. **78** buys branch and reels together before any missing tank. Two ordinary 20 m cables take **16** items, either 8 Copper and 8 Plastic for electricity or 8 Rubber and 8 Plastic for fluids and gases. Both can be reused. The benefit is access and automatic stowage.
- For scale, nine independent 20 m deck leads cost **72** items, or **108** with an extender at both ends of each. Actual lengths vary. The trunk spans fixed endpoints, still needs attachment leads and does not replace all their functions. Wireless delivers 12 kW for 15 kW drawn at full load, no idle fee. A live wired connection takes priority. [Transfer trials](m3.md) · [Trunk and wireless](m4.md).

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

| Yard | Yard work | Tanks | Cargo | Distribution | Machinery | Handling | Stage | Running |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| L1 | 20 | 377 | 16 | 0 | 0 | 0 | 413 | 413 |
| L2 | 30 | 0 | 20 | 342 | 0 | 0 | 392 | 805 |
| L3 | 58 | 736 | 20 | 0 | 0 | 159 | 973 | 1,778 |
| L4 | 92 | 0 | 24 | 360 | 874 | 170 | 1,520 | 3,298 |
| L5 | 152 | 1,418 | 24 | 156 | 1,064 | 188 | 3,002 | 6,300 |
| L6 | 228 | 2,818 | 48 | 156 | 1,596 | 0 | 4,846 | 11,146 |
| **Total** | **580** | **5,349** | **152** | **1,014** | **3,534** | **517** | **11,146** | |

| Raw material | L1 | L2 | L3 | L4 | L5 | L6 | Total | kg |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Iron | 124 | 107 | 305 | 311 | 816 | 1,363 | 3,026 | 907.8 |
| Plastic | 90 | 87 | 189 | 313 | 610 | 952 | 2,241 | 336.15 |
| Copper | 65 | 83 | 103 | 177 | 379 | 576 | 1,383 | 276.6 |
| Aluminium | 32 | 20 | 100 | 204 | 298 | 462 | 1,116 | 223.2 |
| Fabric | 49 | 44 | 88 | 94 | 290 | 461 | 1,026 | 102.6 |
| Titanium | 14 | 0 | 34 | 111 | 168 | 246 | 573 | 171.9 |
| Polyurethane | 16 | 0 | 38 | 62 | 158 | 230 | 504 | 100.8 |
| Rubber | 18 | 19 | 48 | 37 | 104 | 212 | 438 | 87.6 |
| Silicon | 2 | 20 | 44 | 122 | 82 | 166 | 436 | 130.8 |
| Carbon Fiber | 0 | 0 | 8 | 36 | 54 | 85 | 183 | 18.3 |
| Glass | 3 | 12 | 16 | 48 | 37 | 57 | 173 | 17.3 |
| Plasma Gel | 0 | 0 | 0 | 5 | 6 | 9 | 20 | 10 |
| Gold | 0 | 0 | 0 | 0 | 0 | 18 | 18 | 7.2 |
| Neutronium | 0 | 0 | 0 | 0 | 0 | 9 | 9 | 4.5 |

**Where to test balance first.** L6 alone consumes 43.5% of the raw bill. L5 and L6 together consume 70.4%. For a campaign run, time the first Mk II industrial machine, note the first material that stalls a Mk IV tank, and compare time to acquire one bulk tank against clearing the same deck space. Log actual duty cycle and which input or output stopped the machine. These checks distinguish a shortage of materials from a shortage of storage. [Campaign checklist](../planning/fieldwork.md).

## Evidence and reproducibility

Steam build **27464364**, ShipYard gameplay revision **e2cddf1**. The [Lua exporter](../tools/economy/orders.lua) calls the actual price and rate functions without applying orders. Native repairs are recorded separately. The [calculator](../tools/economy/build.mjs) reconciles the 101 upgrade orders to the earlier 2,543-piece [fixture](../tools/test-economy.lua), checks all six stage totals and verifies the repeat against two FortiHolds.

The [native observations](../tools/economy/vanilla.json) contain numerical inputs for this build. In a disposable profile with ShipYard inactive, read item Components and CraftAmount, follow part inputs to material leaves and record material Weight. All 18 surveyed subassemblies yielded one per craft and contained raw inputs only. The four cable batches yielded 5 m. The two native commissioning templates use RepairComponents. Roof quotes come from the in-game wrench at the listed damage, not from multiplying construction costs by missing health.

Read the primary storage limit on placed native modules, weight limits on chest inventories, rated generation and runtime process speeds and resource maps on the reference machines. Compare with [M4 trials](m4.md) for actual production. The native snapshot is build-specific. Recheck it when the game changes. On a machine with a separate Lua host, write the exporter output as UTF-8 JSON lines and pass its path to `node tools/economy/build.mjs <path>`. The build rewrites both CSVs and creates a standalone offline comparison. Narrative and observed rates need review after balance changes. No save, game installation or network access is needed to recalculate.

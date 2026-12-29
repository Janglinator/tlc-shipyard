# M5 economy check

For a material-by-material comparison with base-game builds, see the [raw material analysis](materials.md), [purchase costs](materials.csv) and [native references](vanilla.csv). A piece is one item handed to the terminal. Its raw cost counts every material needed to craft it.

[Issue #49](https://github.com/Janglinator/tlc-shipyard/issues/49) · [T07–T12](../planning/playtests.md#t07) · [Field checks](m5.md)

The first diesel refit costs **seven parts**. After commissioning, buying every upgrade through Cargo Mk VI on one ship costs **2,487 pieces in 107 orders**. Each optional [cargo expansion](#integrated-cargo-hold) adds 400 kg for another 10 pieces. Compare runs at the same number of expansions.

The [tank](../balance.md#tank-parts-by-mark) and [machine](../systems.md#machine-parts-by-mark) tables show what to bring. Revised prices favor common salvage and retain the native industrial machines’ Neutronium, Gold and Plasma Gel requirements. The [full material comparison](materials.md#full-campaign-bill) includes startup repairs and the six [moonpool orders](#moonpool) for a total of **10,318 raw items**.

| Purchases after commissioning | Previous pieces | Revised pieces | Change |
| --- | ---: | ---: | ---: |
| 36 tank orders | 1,221 | 1,183 | −38 |
| 27 machine orders | 728 | 589 | −139 |
| 38 other orders, including yard expansions | 594 | 594 | 0 |
| Salvage revision before moonpool (101) | 2,543 | 2,366 | −177 |
| Moonpool room and services (6) | 0 | 121 | +121 |
| **Current total (107)** | **2,543** | **2,487** | **−56** |

## Parts at first eligibility

| Yard | Quests | Expansion | Tanks | Distribution | Machines | Handling | Cargo | Moonpool | Stage | Cumulative |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 0 | 0 | 77 | 0 | 0 | 0 | 4 | 0 | 81 | 81 |
| 2 | 0 | 7 | 0 | 81 | 0 | 0 | 5 | 117 | 210 | 291 |
| 3 | 1 | 14 | 135 | 0 | 0 | 42 | 5 | 0 | 196 | 487 |
| 4 | 2 | 22 | 0 | 144 | 136 | 29 | 6 | 4 | 341 | 828 |
| 5 | 3 | 36 | 333 | 59 | 182 | 42 | 6 | 0 | 658 | 1,486 |
| 6 | 4 | 54 | 638 | 26 | 271 | 0 | 12 | 0 | 1,001 | 2,487 |
| **Total** | | **133** | **1,183** | **310** | **589** | **113** | **38** | **121** | **2,487** | |

Count each physical unit in a bill once, regardless of weight, rarity or crafting ingredients. Distribution includes nine branches, nine reel conversions, the trunk and wireless power. Exclude commissioning, electricity, skills, cables, ordinary construction and operating inputs. Facility expansions cost 133 pieces once per world. The other 2,354 pieces cover one vessel.

The original M5 audit counted 2,505 pieces in 95 orders. The [first cargo build](m5.md#sy-507) added four orders totaling 94 pieces, bringing that build to 2,599 pieces in 99 orders. The [revised progression](https://github.com/Janglinator/tlc-shipyard/issues/54) replaced those four bills with six totaling 38 pieces before repeat purchases.

## Moonpool

[SY-519 · #65](https://github.com/Janglinator/tlc-shipyard/issues/65) adds six purchases. The room opens at yard level 2 with no challenge credits. Buy the room first, then choose any of the three service lines. Each sonar mark requires the previous one. The first two also require the corresponding native sonar skills.

| Purchase | Yard | Pieces | Terminal payment |
| --- | ---: | ---: | --- |
| Room | 2 | 82 | 28 Alloy Frames, 24 Iron, 16 Plastic, 6 Storage Cylinders, 6 Connector Ports, 2 Compression Pumps |
| Dive power | 2 | 19 | 2 Alloy Frames, 3 Connector Ports, 8 Copper, 6 Plastic |
| Heal station | 2 | 6 | 2 Alloy Frames, 1 Logic Chip, 1 Filtering System, 2 Magnetic Coils |
| Dive sonar Mk I (100 m) | 2 | 8 | 2 Alloy Frames, 1 Battery Cell, 1 Display Screen, 1 Connector Port, 1 Logic Chip, 1 Data Storage Chip, 1 Power Core |
| Dive sonar Mk II (500 m) | 2 | 2 | 1 Advanced Alloy Mesh, 1 Reactive Core |
| Dive sonar Mk III (900 m) | 4 | 4 | 2 Advanced Alloy Meshes, 2 Reactive Cores |

The room alone takes [212 raw items](materials.md#moonpool-and-dive-services). Iron and Plastic account for 180 of them. The optional services add 155 more items, including all three Quantum Crystals in the finished build. The power socket uses the stock ship battery. Cable length is a separate player choice.

## Integrated cargo hold

Learn **Durapack** and choose **Cargo → Cargo hold** at Ship Engineering. Both hatches open one inventory with one weight limit. Purchase the marks in order. Each adds empty space and keeps the current load.

| Mark | Yard | Total | Gain | Chest comparison | Bill for this step |
| --- | ---: | ---: | ---: | --- | --- |
| I | 1 | 100 kg | 100 kg | Two small chests | 2 Alloy Frames, 1 Display Screen, 1 Connector Port |
| II | 2 | 250 kg | 150 kg | One large and one small | 3 Alloy Frames, 1 Display Screen, 1 Connector Port |
| III | 3 | 400 kg | 150 kg | Two large chests | 3 Alloy Frames, 1 Display Screen, 1 Connector Port |
| IV | 4 | 600 kg | 200 kg | Three large chests | 4 Alloy Frames, 1 Display Screen, 1 Connector Port |
| V | 5 | 800 kg | 200 kg | Four large chests | 4 Alloy Frames, 1 Display Screen, 1 Connector Port |
| VI | 6 | 1,200 kg | 400 kg | Six large chests | 8 Alloy Frames, 2 Display Screens, 2 Connector Ports |
| Each expansion | 6 | Previous total + 400 kg | 400 kg | Two more large chests | 8 Alloy Frames, 2 Display Screens |

On Steam build 27464364 a 50 kg Durapack costs 2 Alloy Frames and 1 Display Screen. A 200 kg FortiHold costs 4 Alloy Frames and 1 Display Screen. Mk I doubles the smaller chest’s capacity for one extra Connector Port. Each expansion after Mk VI costs the parts for exactly two FortiHolds. For example, two expansions bring the shared limit to 2,000 kg for 16 additional Alloy Frames and 4 additional Display Screens.

The [cargo order fixture](../tools/test-cargo-orders.lua) checks legacy marks, gates, bills, repeated orders, duplicate confirmation and recovery after an interrupted installation. The only expansion ceiling comes from the game's numeric precision. The last exact consecutive step is 268,435,200 kg. The terminal stops offering purchases before a 400 kg gain would round to a different amount.

## Reasons to keep deck equipment

- **Levels 1–2.** A first tank adds a quarter of the matching [deck capacity](../balance.md#total-capacity-on-the-ship). For the first 500 L of diesel, carry seven finished parts costing 30 raw items. A deck barrel with the same capacity costs 18 raw items. The integrated tank provides a fixed outlet and qualifies for an optional high-flow branch.
- **Levels 3–4.** At Mk II, added tank capacity reaches one deck unit. The first [integrated machines](m4.md#sy-401--deck-comparisons) run at half of reference throughput. A player targeting 12,000 L of oxygen still lacks 3,000 L at maximum level 4 storage.
- **Levels 5–6.** Production reaches one then two reference units. A dedicated overflow tank still helps when only one product of a paired recipe is used. The largest order is [Oxygen Mk IV](../balance.md#worked-quotes) at 113 pieces.

### Carrying trials

**Revised Oxygen Mk IV.** On an isolated copy of Steam build 27464364, the harness simulated berth approval and supplied parts. With Mk III installed, a bill missing Alloy Frames blocked payment. The complete 113-piece bill added 100.35 kg to a 99.6 kg inventory. One confirmation removed that load and increased capacity from 36,000 to 90,000 L with 850 L still aboard. The duplicate returned *Order changed*. After reload the character carried 99.6 kg, the tank held 850 / 90,000 L and all 101 purchases available before the moonpool persisted, including the yard expansions and Cargo Mk VI.

**Repeat at the berth.** With the ship anchored and the yard reporting ready, the same character walked to the 21.5 m threshold twice under scripted input. At 96.30 kg the walk took 4.38 s (21.65 m). With the full bill, 196.65 kg, the walk took 5.64 s (21.52 m). The order fit in one trip below the 200 kg display limit. A single payment, duplicate refusal and reload again left 850 / 90,000 L. This measures a short walk with supplied parts. Gathering, crafting and boarding remain untimed.

**Earlier bills.** The [M2 loaded walk](m2.md#sy-201) covered 21.9 m in 4.42 seconds after supplying the old 121-piece order. In the original M5 loaded walk, adding all 121 pieces raised an established character's calculated weight from 96.3 to 204.7. The display capped at 200. Scripted movement over 21.5 m took 6.15 seconds. One confirmation debited 108.4 weight, a duplicate charged nothing, and the original 850 L survived marks II through IV and reloaded at 850 / 90,000 L. The two walks used different characters and starting loads.

### Sustaining Sabatier production

Start Sabatier with empty gas outputs, full inputs, 20% battery reserve, no other consumers, no external flow and the highest available marks. The **oxygen tank fills first** at all three levels. These are ideal game-time limits computed from rates. A discrete cycle can pause just short of the limit.

| Yard | O₂ at limit | Methane at limit | Electricity used | Time until full |
| ---: | ---: | ---: | ---: | ---: |
| 4 | 9,000 L | 4,500 L | 4.5 kWh | 9 min |
| 5 | 36,000 L | 18,000 L | 18 kWh | 18 min |
| 6 | 90,000 L | 45,000 L | 45 kWh | 22.5 min |

At level 6 the reactor needs 120,000 L/h of CO₂ while running. Even the nominal 2,000 L/h exhaust recovery ceiling supplies at most one sixtieth of that demand. Collect CO₂ beforehand or bring another source. The revised prices leave these rates unchanged. Level 6 accounts for 40% of finished pieces, so time spent gathering the last bills deserves separate attention in a campaign.

## Reproduction and limits

Run `lua tools/test-economy.lua` from the repository root with Lua 5.4. The [fixture](../tools/test-economy.lua) uses the real quote functions, expansion gates and payment journal with a simulated inventory. It grants exact parts and marks quest credit in the order Salvage Gyro, Ugly Work, Local Transfer Gate, MOSES. The [levels fixture](../tools/test-levels.lua) checks all 24 credit permutations and a returning world. Those permutations test counting rules independently of which routes the game allows. Eligibility assumes known skills, available mounts and ordinary prerequisites. The fixture measures bills and throughput limits. Human travel time, choices to remove equipment and progression from a fresh campaign require observation in play.

## Matched voyage and alternatives

[Campaign checklist](../planning/fieldwork.md) · [Optional event log](field-notes.md) · [Choice test](../tools/test-choices.lua)

On the packaged M5 scripts from 9d40756, reload the same late level 6 barge before every trial. Start anchored about 5 m west of the yard center, heading east within 1°, five boosters per engine, seven diesel tanks holding 12,414.49 L. Use native full throttle on one engine, lift anchors, reset initial linear velocity and rotor speed, and record the first crossing 300 m east of the start at 2× simulation. In the upgraded trials set just the four propulsion marks on the disposable copy and allow them to synchronize. No changes to cargo or hull marks. Ambient conditions are live. These trials isolate the package's handling effects from player skill and hauling time.

| Engine and marks | Game seconds | Finish km/h | Engine rate | Whole diesel network used |
| --- | ---: | ---: | ---: | ---: |
| Diesel, stock | 43.64 | 35.54 | 4,550 L/h | 137.12 L |
| Diesel, four orders | 40.74 | 40.32 | 3,867.5 L/h | 108.53 L |
| Electric, four orders | 59.76 | 26.32 | 7,735 W | 0 L |
| Electric, stock | 64.76 | 23.25 | 9,100 W | 0 L |
| Diesel, stock repeat | 43.71 | 35.98 | 4,550 L/h | 137.12 L |

The diesel run saved 2.90 seconds and 28.59 L against the first baseline. Electric propulsion saved 5 seconds. The 15% coefficient reduction combines with less time underway. Net battery change also includes other consumers and generation. Use engine readings for the motor comparison. Do not extrapolate these brief runs to storm travel or price payback.

### Choosing when to clear the deck

The fixture checks 259 combinations across all six yard levels for the [capacity target](../balance.md#balance-checks) of 12,000 L oxygen, 3,000 L methane and 60 kWh. Use the standard Oxygen Tank (15 pieces), Methane Tank (11) and Medium Battery (8). Assume all skills, enough space and no travel draw. Compare the fewest deck units, then the cheapest parts bill at that count. Include previous marks and required deck units from stock. Exclude yard expansions, salvage and operating reserves. A piece count measures neither rarity nor time spent gathering.

| Level | Deck modules needed | Parts | Oxygen / Methane / Battery |
| --- | ---: | ---: | --- |
| 1–2 | 12 | 113 | Stock on all three lines |
| 3–4 | 9 | 171 | II / II / II |
| 5 | 5 | 234 | III / II / III |
| 6 | 0 | 260 | III / II / IV |

At level 6 a mixed solution costs 163 pieces for Battery IV and three external tanks. Clearing those last three slots costs another 97 pieces. Maxing all three lines costs 507 pieces. Record which spaces actually matter and whether the extra plumbing is worth the cost. Separately, a full Mk IV battery with a 20% reserve powers refining 17,600 of 20,000 L crude with no other loads or generation. Processing the rest needs 7.2 kWh. These estimates use reference values.

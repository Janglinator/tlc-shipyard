# ShipYard · Storage balance

[Shipyard](README.md) · [Eligibility and payment](progression.md) · [Ship systems](systems.md)

[Ship Engineering](progression.md#carry-craft-and-confirm) charges separately for each tank and mark. The [revised prices](docs/economy.md) favor Iron and Plastic for large tanks, limit repeated Titanium and Aluminium costs and retain a Storage Matrix on every Mk IV order. Installed marks, capacity and contents carry over.

## Integrated cargo hold

Buy one [hold](README.md#integrated-cargo-hold) per main vessel. Both hatches share the same limit. Each purchase increases the allowance for ordinary items while keeping the current load. On Steam build 27464364, a Durapack holds 50 kg and a FortiHold holds 200 kg.

| Mark | Yard | Added capacity | Total capacity | Parts this step |
| --- | ---: | ---: | ---: | ---: |
| I | 1 | 100 kg | 100 kg | 4 |
| II | 2 | 150 kg | 250 kg | 5 |
| III | 3 | 150 kg | 400 kg | 5 |
| IV | 4 | 200 kg | 600 kg | 6 |
| V | 5 | 200 kg | 800 kg | 6 |
| VI | 6 | 400 kg | 1,200 kg | 12 |
| Each expansion | 6 | 400 kg | Previous total + 400 kg | 10 |

Mk I holds two small chests’ worth of supplies. At Mk II a single large chest still adds 80% more capacity, a useful buffer on a long salvage run. After Mk VI, one expansion adds the capacity of two large chests at the [same materials cost](docs/economy.md#integrated-cargo-hold). Players can free deck space with a return trip to the yard or build chests at sea for immediate storage and sorting.

Compare similar hauls with nearby crafting enabled and disabled. Record the first chest removed, peak cargo weight, trips saved between decks and how often the ship returns for an expansion.

## Prices and capacity gains

One unit is the capacity of a standard deck module for that resource. Buy marks in order. The [parts table](#tank-parts-by-mark) lists the entire payment for each step. The first tank type beyond factory diesel and power includes Trunk B. Further tanks activate their own sockets on the same panel. The tank shell uses space below the floor and adds no capacity of its own. Count only the paid capacity in the table. Your deck equipment stays in place.

| Purchase | Yard level | Gain | Total extra space above stock |
| --- | ---: | ---: | ---: |
| Mk I | 1 | ¼ unit | ¼ unit |
| Mk II | 3 | ¾ unit | 1 unit |
| Mk III | 5 | 3 units | 4 units |
| Mk IV | 6 | 6 units | 10 units |

At levels 1–2, Mk I buys a fixed outlet and a small buffer. For example, the same 30 raw items buy either 500 L of integrated diesel capacity or 2,000 L on deck. After one [qualifying challenge](progression.md#how-challenges-work), Mk II brings the total extra space to one deck unit. Three and four challenges allow the largest gains. A deck tank still adds capacity immediately at sea.

## Total capacity on the ship

Totals include the existing [stock hull](https://thelastcaretaker.wiki.gg/wiki/Boat) and exclude attached storage. A dash means there is no integrated tank yet. An upgrade increases empty space. The absolute amount of fluid or charge remains identical. Display that amount on the gauge and let external modules continue to balance normally.

| System | Reference unit | Stock | Mk I | Mk II | Mk III | Mk IV |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Diesel (L) | 2,000 | 2,000 | 2,500 | 4,000 | 10,000 | 22,000 |
| Battery (kWh) | 6 | 6 | 7.5 | 12 | 30 | 66 |
| Petrol (L) | 2,000 | — | 500 | 2,000 | 8,000 | 20,000 |
| Fresh water (L) | 2,000 | — | 500 | 2,000 | 8,000 | 20,000 |
| Salt water (L) | 2,000 | — | 500 | 2,000 | 8,000 | 20,000 |
| Oxygen (L) | 9,000 | — | 2,250 | 9,000 | 36,000 | 90,000 |
| Methane (L) | 6,000 | — | 1,500 | 6,000 | 24,000 | 60,000 |
| CO₂ (L) | 6,000 | — | 1,500 | 6,000 | 24,000 | 60,000 |
| Crude oil (L) | 2,000 | — | 500 | 2,000 | 8,000 | 20,000 |

## Tank parts by mark

Carry the Alloy Frames, Connector Ports and other parts on the same row. A dash means zero. **Pieces** counts the finished parts handed over at the terminal. **Raw items** counts the ingredients to craft them from scratch. Resources sharing a price still require separate purchases. See the [catalog](src/ShipYard/Scripts/sy_catalog.lua) and [material breakdown](docs/materials.csv).

| Purchase | Alloy Frames | Connector Ports | Other parts | Pieces | Raw items |
| --- | ---: | ---: | --- | ---: | ---: |
| Diesel or petrol Mk I | 2 | 3 | 1 × Filtering System, 1 × Storage Cylinder | 7 | 30 |
| Diesel or petrol Mk II | 3 | 4 | 1 × Logic Chip, 3 × Storage Cylinder | 11 | 46 |
| Diesel or petrol Mk III | 8 | 8 | 1 × Magnetic Coil, 9 × Storage Cylinder | 26 | 108 |
| Diesel or petrol Mk IV | 16 | 16 | 18 × Storage Cylinder, 1 × Storage Matrix | 51 | 210 |
| Battery Mk I | 2 | 3 | 2 × Battery Cell, 1 × Logic Chip | 8 | 34 |
| Battery Mk II | 4 | 6 | 4 × Battery Cell, 1 × Logic Chip | 15 | 62 |
| Battery Mk III | 10 | 12 | 8 × Battery Cell, 1 × Logic Chip, 2 × Magnetic Coil | 33 | 142 |
| Battery Mk IV | 21 | 24 | 16 × Battery Cell, 1 × Logic Chip, 3 × Magnetic Coil, 1 × Storage Matrix | 66 | 284 |
| Fresh or salt water Mk I | 2 | 3 | 1 × Filtering System, 1 × Storage Cylinder | 7 | 30 |
| Fresh or salt water Mk II | 3 | 4 | 1 × Logic Chip, 3 × Storage Cylinder | 11 | 46 |
| Fresh or salt water Mk III | 9 | 8 | 3 × Filtering System, 10 × Storage Cylinder | 30 | 126 |
| Fresh or salt water Mk IV | 18 | 18 | 5 × Filtering System, 20 × Storage Cylinder, 1 × Storage Matrix | 62 | 264 |
| Oxygen Mk I | 5 | 3 | 1 × Advanced Alloy Mesh, 1 × Filtering System, 3 × Storage Cylinder | 13 | 55 |
| Oxygen Mk II | 10 | 5 | 2 × Advanced Alloy Mesh, 1 × Logic Chip, 9 × Storage Cylinder | 27 | 112 |
| Oxygen Mk III | 27 | 10 | 3 × Advanced Alloy Mesh, 3 × Filtering System, 1 × Nano Fabric Mesh, 25 × Storage Cylinder | 69 | 287 |
| Oxygen Mk IV | 45 | 20 | 4 × Advanced Alloy Mesh, 5 × Filtering System, 38 × Storage Cylinder, 1 × Storage Matrix | 113 | 472 |
| Methane Mk I | 3 | 3 | 2 × Advanced Alloy Mesh, 1 × Filtering System, 2 × Storage Cylinder | 11 | 48 |
| Methane Mk II | 6 | 5 | 2 × Advanced Alloy Mesh, 1 × Logic Chip, 4 × Storage Cylinder | 18 | 76 |
| Methane Mk III | 17 | 10 | 3 × Advanced Alloy Mesh, 3 × Filtering System, 1 × Nano Fabric Mesh, 12 × Storage Cylinder | 46 | 195 |
| Methane Mk IV | 34 | 20 | 4 × Advanced Alloy Mesh, 5 × Filtering System, 24 × Storage Cylinder, 1 × Storage Matrix | 88 | 372 |
| CO₂ Mk I | 3 | 3 | 1 × Advanced Alloy Mesh, 1 × Filtering System, 1 × Storage Cylinder | 9 | 39 |
| CO₂ Mk II | 6 | 5 | 2 × Advanced Alloy Mesh, 1 × Logic Chip, 3 × Storage Cylinder | 17 | 72 |
| CO₂ Mk III | 17 | 10 | 3 × Advanced Alloy Mesh, 3 × Filtering System, 1 × Nano Fabric Mesh, 8 × Storage Cylinder | 42 | 179 |
| CO₂ Mk IV | 34 | 20 | 4 × Advanced Alloy Mesh, 5 × Filtering System, 16 × Storage Cylinder, 1 × Storage Matrix | 80 | 340 |
| Crude oil Mk I | 2 | 3 | 1 × Advanced Alloy Mesh, 1 × Filtering System, 1 × Storage Cylinder | 8 | 35 |
| Crude oil Mk II | 4 | 4 | 2 × Advanced Alloy Mesh, 1 × Logic Chip, 3 × Storage Cylinder | 14 | 60 |
| Crude oil Mk III | 9 | 8 | 2 × Advanced Alloy Mesh, 3 × Filtering System, 9 × Storage Cylinder | 31 | 132 |
| Crude oil Mk IV | 18 | 18 | 3 × Advanced Alloy Mesh, 4 × Filtering System, 21 × Storage Cylinder, 1 × Storage Matrix | 65 | 277 |

**Verified unlocks.** Use the [standard skills](docs/m2.md#sy-203). The separate Salt Water Tank skill is disabled on build 27464364. Use Water Tank for both water types. Keep their purchases independent.

**Reference values.** The [native survey](docs/vanilla.csv) on Steam build 27464364 confirmed the standard capacities, including 6,000 L for CO₂. The native Diesel Tank uses two cylinders and two Connector Ports. Diesel Mk I uses one cylinder and three Connector Ports. See the [raw material analysis](docs/materials.md#integrated-tanks) for comparisons with barrels and bulk tanks.

## Worked quotes

- **Diesel Mk I** costs 2 Alloy Frames, 3 Connector Ports, 1 Filtering System and 1 Storage Cylinder. A boat with 850 L in a 2,000 L tank leaves with 850 L in a 2,500 L tank.
- **Diesel Mk II** costs 3 Alloy Frames, 4 Connector Ports, 3 Storage Cylinders and 1 Logic Chip. Capacity increases from 2,500 L to 4,000 L.
- **Oxygen Mk III** adds 27,000 L. Its 69 pieces include 3 Advanced Alloy Mesh and 1 Nano Fabric Mesh.
- **Oxygen Mk IV** adds another 54,000 L. This is the largest single payment at 113 pieces, including 1 Storage Matrix. From stock, all four oxygen purchases together cost 222 pieces or 926 raw items.

## Balance checks

| Trial | What to observe |
| --- | --- |
| First visit | Can a new character repair the yard in around 3–5 minutes with common salvage and afford a first mark around the normal skill unlock? |
| Early voyage | Does the player prefer a deck tank for bulk storage while finding the fixed outlet worth buying? Count the storage modules still on deck. |
| Midgame | When less clutter becomes a reward, do extra tanks and deck machines still help with demand? Test the same route and production load with and without integrated equipment. |
| Rocket supply run | [Reported launch readings](https://thelastcaretakergame.org/calculator/resources) are 12,000 L oxygen, 3,000 L methane and 60 kWh. Even Mk II oxygen still needs help. A full Mk IV battery leaves just 6 kWh above that load before travel and reserves. Verify in the target build. |
| Late game | Time gathering parts separately from carrying them to the terminal. Test stacked upgrades, especially compression on deck and internal gas tanks. Include the cost of the yard expansions when judging total effort. |

Record the game build, recipe unlocks, spare parts, travel time, deck equipment displaced and the reason for each return visit. Change one variable between runs. All capacity and timing targets still need playtesting.

# ShipYard · Storage balance

[Shipyard](README.md) · [Eligibility and payment](progression.md) · [Ship systems](systems.md)

**Agreed starting values.** Preserve the original parts bill for each of the eight existing refit lines. Include a ninth line for optional saltwater storage using the Water Tank recipe. The capacity curve and prices below are the starting balance for playtesting.

## Integrated cargo hold

Buy one [hold](README.md#integrated-cargo-hold) per main vessel. Both hatches share the same limit. Each purchase increases the allowance for ordinary items while keeping the current load. On Steam build 27464364, a Durapack holds 50 kg and a FortiHold holds 200 kg.

| Mark | Yard | Added capacity | Total capacity | Parts this step |
| --- | ---: | ---: | ---: | ---: |
| I | 1 | 100 kg | 100 kg | 4 |
| I+ | 2 | 150 kg | 250 kg | 5 |
| II | 3 | 150 kg | 400 kg | 5 |
| II+ | 4 | 200 kg | 600 kg | 6 |
| III | 5 | 200 kg | 800 kg | 6 |
| IV | 6 | 400 kg | 1,200 kg | 12 |
| Each expansion | 6 | 400 kg | Previous total + 400 kg | 10 |

Mk I holds two small chests’ worth of supplies. At Mk I+ a single large chest still adds 80% more capacity, a useful buffer on a long salvage run. After Mk IV, one expansion adds the capacity of two large chests at the [same materials cost](docs/economy.md#integrated-cargo-hold). Players can free deck space with a return trip to the yard or build chests at sea for immediate storage and sorting.

Compare similar hauls with nearby crafting enabled and disabled. Record the first chest removed, peak cargo weight, trips saved between decks and how often the ship returns for an expansion.

## Prices and capacity gains

For tanks and batteries, one capacity unit is the space in a standard deck module of that resource. One recipe is the corresponding list of loose parts below. Buy marks sequentially for each resource. Pay the listed recipe multiple plus one fitting each time. Actual modules stay on the ship.

| Purchase | Starting price | Additional fitting | Yard level | Gain | Total extra space above stock |
| --- | ---: | --- | ---: | ---: | ---: |
| Mk I | 1 recipe | 1 Connector Ports | 1 | ¼ unit | ¼ unit |
| Mk II | 2 recipes | 1 Logic Chip | 3 | ¾ unit | 1 unit |
| Mk III | 4 recipes | 1 Nano Mesh | 5 | 3 units | 4 units |
| Mk IV | 8 recipes | 1 Storage Matrix | 6 | 6 units | 10 units |

**Why this curve?** At levels 1–2, a deck tank offers four times the incremental capacity of a first refit for fewer parts. The player buys integrated storage early for access to fixed outlets and a small buffer. The first challenge opens a path to a full module of extra space. Large gains arrive after three and four completions in the [six-level progression](progression.md).

Keep the original end capacity and total cost of 15 recipes plus four fittings. If Mk I feels too small to buy, test ½ unit before reducing the price. Measure how long players keep deck tanks and why they decide to remove them.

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

## Parts for one recipe

Multiply only the parts row by the number of recipes, then add the fitting once. Combine repeated parts into a single line on the terminal. A dash costs nothing.

| Standard module | Alloy Frame | Connector Ports | Filtering System | Storage Cylinder | Advanced Alloy Mesh | Battery Cell | Logic Chip |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Diesel Tank | 2 | 2 | 1 | 1 | — | — | — |
| Medium Battery | 2 | 3 | — | — | — | 2 | 1 |
| Petrol Tank | 2 | 2 | 1 | 2 | — | — | — |
| Water Tank | 2 | 2 | 1 | 2 | — | — | — |
| Salt water (Water Tank recipe) | 2 | 2 | 1 | 2 | — | — | — |
| Oxygen Tank | 6 | 2 | 1 | 4 | 2 | — | — |
| Methane Tank | 4 | 2 | 1 | 2 | 2 | — | — |
| CO₂ Tank | 4 | 2 | 1 | 1 | 2 | — | — |
| Oil Tank | 2 | 2 | 1 | 2 | 1 | — | — |

**Verified unlocks.** Use the [standard skills](docs/m2.md#sy-203). The separate Salt Water Tank skill is disabled on build 27464364. Use Water Tank for both water types. Keep their purchases independent.

**Reference values.** Compare with the [Diesel Tank](https://thelastcaretaker.wiki.gg/wiki/Diesel_Tank), [Medium Battery](https://thelastcaretaker.wiki.gg/wiki/Medium_Battery), [tank recipes](https://thelastcaretaker.wiki.gg/wiki/Filtering_System) and [CO₂ guide](https://thelastcaretakergame.org/guides/co2). CO₂ capacity is approximate. The [Neoseeker skills table](https://www.neoseeker.com/the-last-caretaker/Skills) differs on some part counts. Keep the agreed prices above explicit and compare against the target game build before retuning. Exclude bulk tanks and barrels from the baseline.

## Worked quotes

- **Diesel Mk I** costs 2 Alloy Frames, 3 Connector Ports, 1 Filtering System and 1 Storage Cylinder. A boat with 850 L in a 2,000 L tank leaves with 850 L in a 2,500 L tank.
- **Diesel Mk II** costs 4 Alloy Frames, 4 Connector Ports, 2 Filtering Systems, 2 Storage Cylinders and 1 Logic Chip. Capacity increases from 2,500 L to 4,000 L.
- **Oxygen Mk III** costs 24 Alloy Frames, 8 Connector Ports, 4 Filtering Systems, 16 Storage Cylinders, 8 Advanced Alloy Mesh and 1 Nano Mesh. Capacity increases from 9,000 L to 36,000 L.
- **Oxygen Mk IV** costs 48 Alloy Frames, 16 Connector Ports, 8 Filtering Systems, 32 Storage Cylinders, 16 Advanced Alloy Mesh and 1 Storage Matrix. Carrying all 121 pieces is the stress case for inventory payment.

## Balance checks

| Trial | What to observe |
| --- | --- |
| First visit | Can a new character repair the yard in around 3–5 minutes with common salvage and afford a first mark around the normal skill unlock? |
| Early voyage | Does the player prefer a deck tank for bulk storage while finding the fixed outlet worth buying? Count the storage modules still on deck. |
| Midgame | When less clutter becomes a reward, do extra tanks and deck machines still help with demand? Test the same route and production load with and without integrated equipment. |
| Rocket supply run | [Reported launch readings](https://thelastcaretakergame.org/calculator/resources) are 12,000 L oxygen, 3,000 L methane and 60 kWh. Even Mk II oxygen still needs help. A full Mk IV battery leaves just 6 kWh above that load before travel and reserves. Verify in the target build. |
| Late game | Time gathering parts separately from carrying them to the terminal. Test stacked upgrades, especially compression on deck and internal gas tanks. Include the cost of the yard expansions when judging total effort. |

Record the game build, recipe unlocks, spare parts, travel time, deck equipment displaced and the reason for each return visit. Change one variable between runs. All capacity and timing targets still need playtesting.

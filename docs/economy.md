# M5 economy check

[Issue #49](https://github.com/Janglinator/tlc-shipyard/issues/49) · [T07–T12](../planning/playtests.md#t07) · [Field checks](m5.md)

The first diesel refit costs **seven parts**. A player who wants every available upgrade after commissioning would spend **2,599 pieces in 99 orders** on one ship. That extreme case helps find large jumps in cost. Players can leave any unwanted line at its current mark. The earlier M5 audit counted 2,505 pieces in 95 orders before the [cargo hold](https://github.com/Janglinator/tlc-shipyard/issues/53) added four optional purchases.

## Parts at first eligibility

| Yard | Quests | Expansion | Tanks | Distribution | Machines | Handling | Cargo | Stage | Cumulative |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 0 | 0 | 88 | 0 | 0 | 0 | 7 | 95 | 95 |
| 2 | 0 | 7 | 0 | 81 | 0 | 0 | 0 | 88 | 183 |
| 3 | 1 | 14 | 167 | 0 | 0 | 42 | 13 | 236 | 419 |
| 4 | 2 | 22 | 0 | 144 | 178 | 29 | 0 | 373 | 792 |
| 5 | 3 | 36 | 325 | 59 | 220 | 42 | 25 | 707 | 1,499 |
| 6 | 4 | 54 | 641 | 26 | 330 | 0 | 49 | 1,100 | 2,599 |

Count each physical unit in a bill once, regardless of weight, rarity or crafting ingredients. Distribution includes nine branches, nine reel conversions, the trunk and wireless power. Exclude commissioning, electricity, skills, cables, ordinary construction and operating inputs. Facility expansions cost 133 pieces once per world. The other 2,466 pieces cover one vessel.

## Integrated cargo hold

Learn the ordinary **Durapack** skill before the first purchase. Choose **Cargo → Cargo hold** at Ship Engineering. Both access points share one inventory and one weight limit. Each mark adds empty space, leaving the contents in place. All four marks are optional, purchased in order. For comparison, the stock small chest holds 50 kg and the large chest holds 200 kg on the tested build.

| Mark | Yard | Total | Gain | Chest comparison | Bill for this step |
| --- | ---: | ---: | ---: | --- | --- |
| I | 1 | 25 kg | 25 kg | Half a small chest | 2 Alloy Frames, 3 Connector Ports, 2 Plastic |
| II | 3 | 100 kg | 75 kg | Half a large chest | 4 Alloy Frames, 4 Connector Ports, 4 Plastic, 1 Logic Chip |
| III | 5 | 400 kg | 300 kg | Two large chests | 8 Alloy Frames, 8 Connector Ports, 8 Plastic, 1 Nano Mesh |
| IV | 6 | 1,200 kg | 800 kg | Six large chests | 16 Alloy Frames, 16 Connector Ports, 16 Plastic, 1 Storage Matrix |

The first two marks favor keeping frequently used parts within reach on both decks. Chests still carry most of a salvage haul. To judge when the larger hold starts replacing deck storage, record the first chest removed, peak cargo weight on each voyage and trips saved between decks. Keep consumables, crafting and return journeys comparable across trials.

The [cargo order fixture](../tools/test-cargo-orders.lua) checks the skill gate, berth, four bills, duplicate confirmation and recovery from an interrupted installation. See [the in-game trials](m5.md#sy-507) for stack counts, overflow and reloading.

## Reasons to keep deck equipment

- **Levels 1–2.** A first tank adds a quarter of the matching [deck capacity](../balance.md) for the recipe plus a fitting. A deck tank remains cheaper for bulk capacity. The integral tank provides the fixed outlet and the optional high-flow branch.
- **Levels 3–4.** At Mk II, added tank capacity reaches one deck unit. The first [integrated machines](m4.md#sy-401--deck-comparisons) run at half of reference throughput. A player targeting 12,000 L of oxygen still lacks 3,000 L at maximum level 4 storage.
- **Levels 5–6.** Production reaches one then two reference units. A dedicated overflow tank still helps when only one product of a paired recipe is used. The single largest order is Oxygen Mk IV at 121 pieces. The [M2 loaded walk](m2.md#sy-201) covered 21.9 m in 4.42 seconds after supplying the stacks. That measurement excludes gathering, crafting and boarding.

In the M5 loaded walk, adding all 121 pieces raised an established character's calculated weight from 96.3 to 204.7. The display capped at 200. Scripted movement over 21.5 m took 6.15 seconds. One confirmation debited 108.4 weight, a duplicate charged nothing, and the original 850 L survived marks II through IV and reloaded at 850 / 90,000 L. The two walks used different characters and starting loads.

For example, start Sabatier with empty gas outputs, full inputs, 20% battery reserve, no other consumers, no external flow and the highest available marks. The **oxygen tank fills first** at all three levels. These are ideal game-time limits computed from rates. A discrete cycle can pause just short of the limit.

| Yard | O₂ at limit | Methane at limit | Electricity used | Time until full |
| ---: | ---: | ---: | ---: | ---: |
| 4 | 9,000 L | 4,500 L | 4.5 kWh | 9 min |
| 5 | 36,000 L | 18,000 L | 18 kWh | 18 min |
| 6 | 90,000 L | 45,000 L | 45 kWh | 22.5 min |

At level 6 the reactor needs 120,000 L/h of CO₂ while running. Even the nominal 2,000 L/h exhaust recovery ceiling supplies at most one sixtieth of that demand. Collect CO₂ beforehand or bring another source. Keeping the current prices and rates preserves this supply constraint. Level 6 accounts for 42% of the total piece count, so time spent gathering the last bills deserves a separate campaign check before price changes.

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

The fixture checks 259 combinations across all six yard levels for the [proposed cargo test](../balance.md) of 12,000 L oxygen, 3,000 L methane and 60 kWh. Assume the agreed deck recipes, all skills, enough space and no travel draw. Compare the fewest deck units, then the cheapest parts bill at that count. Include previous marks and required deck units from stock. Exclude yard expansions, salvage and operating reserves. A piece count measures neither rarity nor time spent gathering.

| Level | Deck modules needed | Parts | Oxygen / Methane / Battery |
| --- | ---: | ---: | --- |
| 1–2 | 12 | 113 | Stock on all three lines |
| 3–4 | 9 | 187 | II / II / II |
| 5 | 5 | 242 | III / II / III |
| 6 | 0 | 267 | III / II / IV |

At level 6 a mixed solution costs 165 pieces for Battery IV and three external tanks. Clearing those last three slots costs another 102 pieces. Maxing all three lines costs 522. Record which spaces actually matter and whether the extra plumbing is worth the cost. Separately, a full Mk IV battery with a 20% reserve powers refining 17,600 of 20,000 L crude with no other loads or generation. Processing the rest needs 7.2 kWh. These estimates use reference values. No prices changed pending player evidence.

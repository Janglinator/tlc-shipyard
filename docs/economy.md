# M5 economy check

[Issue #49](https://github.com/Janglinator/tlc-shipyard/issues/49) · [T07–T12](../planning/playtests.md#t07) · [Field checks](m5.md)

The first diesel refit costs **seven parts**. A player who wants every available upgrade after commissioning would spend **2,505 pieces in 95 orders** on one ship. That extreme case helps find large jumps in cost. Players can leave any unwanted line at its current mark.

## Parts at first eligibility

| Yard | Quests | Expansion | Tanks | Distribution | Machines | Handling | Stage | Cumulative |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 0 | 0 | 88 | 0 | 0 | 0 | 88 | 88 |
| 2 | 0 | 7 | 0 | 81 | 0 | 0 | 88 | 176 |
| 3 | 1 | 14 | 167 | 0 | 0 | 42 | 223 | 399 |
| 4 | 2 | 22 | 0 | 144 | 178 | 29 | 373 | 772 |
| 5 | 3 | 36 | 325 | 59 | 220 | 42 | 682 | 1,454 |
| 6 | 4 | 54 | 641 | 26 | 330 | 0 | 1,051 | 2,505 |

Count each physical unit in a bill once, regardless of weight, rarity or crafting ingredients. Distribution includes nine branches, nine reel conversions, the trunk and wireless power. Exclude commissioning, electricity, skills, cables, ordinary construction and operating inputs. Facility expansions cost 133 pieces once per world. The other 2,372 pieces cover one vessel.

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

# ShipYard · Progression and terminals

The player improves the facility to make new work possible, then chooses which equipment to buy for their ship. A yard expansion can also restore a service that benefits every eligible system. Both purchases require a visit to the [industrial complex](README.md).

## Two terminals ashore

| | Yard Operations | Ship Engineering |
| --- | --- | --- |
| Job | Restore another part of the facility | Install one vessel upgrade |
| Display | Current and next level, qualifying quests, parts, new services and equipment | System, installed mark, next effect, yard and blueprint requirements, parts and ship status |
| Required for payment | At the yard, commissioned facility, sufficient challenge credit and carried parts | At the yard, main vessel anchored in the bay, all listed prerequisites and carried parts |
| Result | Increase the yard level by one, activate the restored area and reveal new choices | Apply the quoted change to the docked ship once and cue Rivet |

The separate [shipboard Engineering interface](systems.md#shipboard-engineering) follows PECO navigation and operates installed equipment. Players can [remove modifications](physical-refits.md#removing-modifications) aboard the ship and review pinned parts lists. New capability purchases and installation remain at the yard. Access by a small vehicle or gate alone never authorizes work on an absent ship.

## What the player pays

**Blueprint rule.** Reuse the player's ordinary Skills knowledge. In the [base game's skill tree](https://thelastcaretakergame.org/blog/complete-skill-tree-guide-all-21-tiers), a tier makes a blueprint available to purchase. A player who already knows the standard recipe has satisfied this requirement permanently. Check the actual unlocked skill and show its current name and cost when missing. Never award a second ShipYard blueprint, charge a second skill fee or require a built tank as payment.

On Steam build 27464364 the English name for the [Diesel Tank](https://thelastcaretaker.wiki.gg/wiki/Diesel_Tank) skill asset is **Small Diesel Container** and its unlock cost reads 1 SP. Use the live name and cost at the terminal. A player who bought it to put a tank on deck arrives ready to buy the internal version. At yard level 1 the entire **Diesel Mk I** charge is 2 Alloy Frames, 3 Connector Ports, 1 Filtering System and 1 Storage Cylinder. Keep every deck tank in place.

- **Yard expansion** · Pay a single materials bill for the facility level. Completed challenges grant eligibility and stay credited. Expansion prices beyond the initial repair remain open.
- **Individual refit** · Pay only the listed parts for that step. A yard level grants access to eligible refits. It does not install every system.
- **Salt water** · Use the Water Tank skill for both water types if the target game lacks a separate obtainable saltwater blueprint. Pay for each tank separately, with independent marks, sockets and gauges.
- **Quality of life** · Include controls like reserve settings in the yard expansion itself. Hardware such as pumps, physical outlets and production equipment still costs parts. Avoid unlocking the same control nine times.

## How challenges work

Count distinct qualifying quests completed in this save, in any order permitted by the game. A player's **maximum purchasable yard level** rises by one for each completion above the initial ceiling of level 2. Grant credit both on quest completion and when loading older saves. Each quest counts once, even if it contains multiple scans. Credit never expires or gets spent.

**Starting progression** · Six yard levels, four distinct challenge completions to reach the top. The ceiling is `min(6, 2 + distinct completions)`. Buying levels still requires paying for each expansion in sequence. A player who arrives with all four complete can purchase every eligible expansion in one visit. The exact qualifying quest list needs confirmation.

| Yard level | Distinct quests needed | Restored area | Included service or new purchase choices |
| --- | ---: | --- | --- |
| 1 | 0 | Service bay | Repair the yard. Rivet, diagnostics, fixed connections and Mk I storage become available. |
| 2 | 0 | Control room | Reserve settings and machine status panel. Offer transfer improvements per resource. |
| 3 | 1 | Pipe workshop | Mk II storage and placeable single-resource sockets for internal stores. |
| 4 | 2 | Machine shop | Integrated production Mk I (50% of one deck machine), machine switches and 20 m retractable sockets. |
| 5 | 3 | Industrial gallery | Mk III storage, production Mk II (100%) and universal cables with paired extenders. |
| 6 | 4 | Final assembly hall | Mk IV storage, production Mk III (200%) and range-limited wireless power. |

Equipment marks and yard levels are separate. For example, a player buying their first methane tank at a level 5 yard starts at Mk I. They can buy Mk II and Mk III during that visit if they bring enough parts.

**How socket placement could work.** A tank refit includes its fixed connections. Restoring the pipe workshop enables the build menu for matching movable outlets. Pay parts for each physical outlet and place it aboard, just as with other deck equipment. A player rearranging a workbench at sea can move a socket without purchasing another ship refit. Expanding the internal plumbing system itself still requires a yard visit.

### Candidate quest list

These are candidates selected for their engineering themes. The [M0 quest checks](research/README.md#challenge-evidence) found distinct records for all four and verified credit for a previously completed gyro quest. Confirm the remaining three with completed saves before committing to the list.

| Candidate | What counts |
| --- | --- |
| [MOSES Field Reserve Program](https://thelastcaretaker.ru/en/quests/moses-field-reserve-program/) | Finish the storage prototype investigation at Central Warehouse Alpha. |
| [Local Transfer Gate](https://thelastcaretakergame.org/guides/local-transfer-gate) | Complete the gate blueprint challenge at Lazarus. |
| [Salvage Gyro — Lost Blueprints](https://thelastcaretaker.th.gl/db/quest-log/quest_cu4_gyro_lost_blueprints) | Recover the three gyro plans. |
| [Ugly Work](https://thelastcaretakergame.org/guides/ugly-work) | Complete both Recovery Grinder scans. |

The last two naturally favor flying. [A Place to Land](https://thelastcaretaker.wiki.gg/wiki/A_Place_To_Land) is a ship-focused alternative if the gyro becomes too dominant. In this four-of-four example MOSES contributes once toward the yard ceiling. Remove the old separate MOSES check on each Mk IV tank.

### Make a locked upgrade actionable

Both terminals show the exact missing condition, where to satisfy it and what it unlocks. Show the list of qualifying quests, the completed count, the next threshold, the maximum purchasable level and a separate materials checklist even when locked. Offer a location hint on request. Update the checklist immediately after a qualifying completion. Do not reveal secret objectives in a default hint.

**Example from Yard Operations**

```text
Machine shop                         Level 3 → 4
Maximum available level                       3
Qualifying quests                       1 of 2 needed
  ✓ MOSES Field Reserve Program
  ○ Local Transfer Gate
  ○ Salvage Gyro — Lost Blueprints
  ○ Ugly Work

Complete any one remaining quest to unlock level 4.
Materials                                Ready
New equipment        Integrated machines · Hose reels
```

**Example from Ship Engineering**

```text
Oxygen Mk II                             Locked
✓ Oxygen Tank skill       ✓ Oxygen Mk I
○ Yard level 3            Visit Yard Operations
○ Storage Cylinders       6 carried / 8 needed

Keep remaining parts list pinned
```

## Carry, craft and confirm

The original bin proposal would have pooled supplies at both terminals. **Use carried inventory for the initial design.** The player checks a quote, returns to the ship's fabricator, carries the requested components back and confirms at the relevant terminal.

- Keep shopping lists separate from payment. Browsing, pinning, canceling or leaving the area consumes nothing. Never draw from an attached module, nearby chest, ship inventory or a shared bin.
- For jobs with physical changes, check [fit and clearance](physical-refits.md#adaptive-installation) before confirmation.
- Recheck the relevant vessel, current mark or yard level, unlocks and quantities at confirmation. Record the upgrade and consumption together. If a condition changes, refresh the quote without losing parts.
- Store the schema, yard, quest and preferences in the loaded world’s native save variables. Key installations by the persistent hull ID within that world. Exclude M0 data. Refuse new work on unknown versions or an unfinished transaction and recover from the last verified backup. Never downgrade while contents exceed the lower limit.
- An interrupted animation or reload must preserve exactly one completed purchase or leave the prior state and parts intact. Keep the yard, Rivet, ship marks, settings and challenge credit consistent across saves.
- Test the heaviest bill with a normal character. Oxygen Mk IV alone takes **121 pieces**. Keep both terminals close to the boarding point. If transporting a full order is impractical, consider partial hand-ins tied to that order alone. This is an open fallback and would need explicit refund and save rules.

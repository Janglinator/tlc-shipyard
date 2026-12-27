# ShipYard · Progression and terminals

The player improves the facility to make new work possible, then chooses which equipment to buy for their ship. A yard expansion can also restore a service that benefits every eligible system. Both purchases require a visit to the [industrial complex](README.md).

## Two terminals ashore

| | Yard Operations | Ship Engineering |
| --- | --- | --- |
| Job | Restore another part of the facility | Install one vessel upgrade |
| Display | Current and next level, qualifying quests, parts, new services and equipment | System, installed mark, next effect, yard and blueprint requirements, parts and ship status |
| Required for payment | At the yard, commissioned facility, sufficient challenge credit and carried parts | At the yard, main vessel anchored in the bay, all listed prerequisites and carried parts |
| Result | Increase the yard level by one, activate the restored area and reveal new choices | Apply the quoted change to the docked ship once and cue Rivet |

Aim at a highlighted control and tap **E**. The shore cabinets have their own PECO-style menus. **Review** opens an order on the right. Confirm with **Upgrade** or **Install** on the left. The right control becomes **Cancel**, so a second press in the same spot cancels the review.

- **Yard Operations** · Choose **Quests** to see credit, **Locations** to find the sites and **Back** to return. **Resume** restores a dismissed introduction. Paid expansions require a commissioned yard.
- **Ship Engineering** · Complete the free **Diagnose** action when prompted. Choose a system on the left screen and a refit on the right. The highlight follows the selection and the station remembers the last item in each system during a visit. **Prev** and **Next** still browse orders. **Pin List** tracks one bill on the HUD. Use **Unpin** on that order to remove it. Only the center screen can confirm a purchase. During review the side lists lock and the arrows in a first-fitting preview browse mounting positions. Clear an obstruction and use **Recheck** before approving the new fit.

The separate [shipboard Engineering interface](systems.md#shipboard-engineering) and [removal controls](physical-refits.md#removing-modifications) are planned for M3. New capability purchases and installation remain at the yard. Access by a small vehicle or gate alone never authorizes work on an absent ship.

## What the player pays

**Blueprint rule.** Reuse the player's ordinary Skills knowledge. In the [base game's skill tree](https://thelastcaretakergame.org/blog/complete-skill-tree-guide-all-21-tiers), a tier makes a blueprint available to purchase. A player who already knows the standard recipe has satisfied this requirement permanently. Check the actual unlocked skill and show its current name and cost when missing. Never award a second ShipYard blueprint, charge a second skill fee or require a built tank as payment.

On Steam 27464364 the [standard Diesel Tank](https://thelastcaretaker.wiki.gg/wiki/Diesel_Tank) costs 2 SP at tier 8. M2 uses this skill for new purchases. Existing M1 marks remain installed. At yard level 1 the entire **Diesel Mk I** charge is 2 Alloy Frames, 3 Connector Ports, 1 Filtering System and 1 Storage Cylinder. Keep every deck tank in place.

- **Yard expansion** · Pay a single materials bill for the facility level. Completed challenges grant eligibility and stay credited. See [expansion prices](#expansion-prices).
- **Individual refit** · Pay only the listed parts for that step. A yard level grants access to eligible refits. It does not install every system.
- **Salt water** · Use the Water Tank skill for both water types if the target game lacks a separate obtainable saltwater blueprint. Pay for each tank separately, with independent marks, sockets and gauges.
- **Quality of life** · Include controls like reserve settings in the yard expansion itself. Hardware such as pumps, physical outlets and production equipment still costs parts. Avoid unlocking the same control nine times.

## How challenges work

Count distinct qualifying quests completed in this save, in any order permitted by the game. A player's **maximum purchasable yard level** rises by one for each completion above the initial ceiling of level 2. Grant credit both on quest completion and when loading older saves. Each quest counts once, even if it contains multiple scans. Credit never expires or gets spent.

**Starting progression** · Six yard levels, four distinct challenge completions to reach the top. The ceiling is `min(6, 2 + distinct completions)`. Buying levels still requires paying for each expansion in sequence. A player who arrives with all four complete can purchase every eligible expansion in one visit. Use the four quests below.

The table includes planned unlocks for later milestones. In `0.2.1-m2`, players can restore the yard and buy storage marks. Commission level 1 by [wiring the starter and throwing the breaker](README.md#power-and-repairs).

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

Credit each saved completion on Steam 27464364. See the [in-game checks](docs/m2.md#sy-201).

| Candidate | What counts |
| --- | --- |
| [MOSES Field Reserve Program](https://thelastcaretaker.ru/en/quests/moses-field-reserve-program/) | Finish the storage prototype investigation at Central Warehouse Alpha. |
| [Local Transfer Gate](https://thelastcaretakergame.org/guides/local-transfer-gate) | Complete the gate blueprint challenge at Lazarus. |
| [Salvage Gyro — Lost Blueprints](https://thelastcaretaker.th.gl/db/quest-log/quest_cu4_gyro_lost_blueprints) | Recover the three gyro plans. |
| [Ugly Work](https://thelastcaretakergame.org/guides/ugly-work) | Complete both Recovery Grinder scans. |

Gyro access helps with the high silo scans in Ugly Work. Credit the result even if a player found another way in. MOSES counts once.

### Expansion prices

Pay once per world after commissioning. Each expansion restores an area. The equipment table also lists later milestones' services. M2 covers storage and the physical restorations.

| To level | Alloy Frames | Connector Ports | Storage Cylinders | Logic Chips | Pieces |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 | 2 | 3 | 1 | 1 | 7 |
| 3 | 4 | 5 | 4 | 1 | 14 |
| 4 | 8 | 8 | 4 | 2 | 22 |
| 5 | 12 | 12 | 8 | 4 | 36 |
| 6 | 20 | 16 | 12 | 6 | 54 |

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

Repairs and upgrades take parts from carried inventory. Check the bill, craft aboard the ship, carry the components back and confirm at the relevant cabinet. The separate 1 kWh startup charge comes through the power room socket.

- Keep shopping lists separate from payment. Browsing, pinning, canceling or leaving the area consumes nothing. Never draw from an attached module, nearby chest, ship inventory or a shared bin.
- For jobs with physical changes, check [fit and clearance](physical-refits.md#adaptive-installation) before confirmation.
- Recheck the relevant vessel, current mark or yard level, unlocks and quantities at confirmation. Record the upgrade and consumption together. If a condition changes, refresh the quote without losing parts.
- Store the schema, yard, quest and preferences in the loaded world’s native save variables. Key installations by the persistent hull ID within that world. Exclude M0 data. Refuse new work on unknown versions or an unfinished transaction and recover from the last verified backup. Never downgrade while contents exceed the lower limit.
- An interrupted animation or reload must preserve exactly one completed purchase or leave the prior state and parts intact. Keep the yard, Rivet, ship marks, settings and challenge credit consistent across saves.
- Keep carried payment for Oxygen Mk IV. The 121 pieces weigh 108.4 units. Stow other cargo first. See [the carrying trial](docs/m2.md#sy-201).

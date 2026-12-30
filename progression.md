# ShipYard · Progression and terminals

The player improves the facility to make new work possible, then chooses which equipment to buy for their ship. A yard expansion can also restore a service that benefits every eligible system. Both purchases require a visit to the [industrial complex](README.md).

## Two terminals ashore

| | Yard Operations | Ship Engineering |
| --- | --- | --- |
| Job | Restore another part of the facility | Install one vessel upgrade |
| Display | All six plans, installed levels, qualifying quests, parts, new services and equipment | System, installed mark, next effect, yard and blueprint requirements, parts and ship status |
| Required for payment | At the yard, commissioned facility, sufficient challenge credit and carried parts | At the yard, main vessel anchored in the bay, all listed prerequisites and carried parts |
| Result | Increase the yard level by one, activate the restored area and reveal new choices | Apply the quoted change to the docked ship once and cue Rivet |

Aim at a highlighted control and tap **E**. The shore cabinets have their own PECO-style menus. **Review** opens an order on the right. Confirm with **Upgrade** or **Install** on the left. The right control becomes **Cancel**, so a second press in the same spot cancels the review.

- **Yard Operations** · Inspect any level on the left, even before startup. The center reports the previous level required, qualifying quest count and carried parts against the bill. Completed levels show the quantities paid. The right screen previews the selected level’s unlocks. Above the screens, amber segments show installed levels and a separate marker follows the selection. Choose **Quests** to see credit, **Locations** to find the sites and **Back** to return. **Resume** restores a dismissed introduction. Paid expansions require a commissioned yard and the next eligible plan.
- **Ship Engineering** · Complete the free **Diagnose** action when prompted. Choose a system on the left screen and a refit on the right. The highlight follows the selection and the station remembers the last item in each system during a visit. **Prev** and **Next** still browse orders. **Pin List** tracks one bill on the HUD. Use **Unpin** on that order to remove it. Only the center screen can confirm a purchase. During review the side lists lock. The first tank beyond diesel and battery checks the wall space for Trunk B. If blocked, clear the wall and choose **Recheck** before confirming. No deck position is required.

The separate [shipboard Engineering interface](systems.md#shipboard-engineering) and [removal controls](physical-refits.md#removing-modifications) operate installed gear. New capability purchases and installation remain at the yard. Access by a small vehicle or gate alone never authorizes work on an absent ship.

## What the player pays

**Blueprint rule.** Reuse the player's ordinary Skills knowledge. In the [base game's skill tree](https://thelastcaretakergame.org/blog/complete-skill-tree-guide-all-21-tiers), a tier makes a blueprint available to purchase. A player who already knows the standard recipe has satisfied this requirement permanently. Check the actual unlocked skill and show its current name and cost when missing. Never award a second ShipYard blueprint, charge a second skill fee or require a built tank as payment.

On Steam 27464364 the [standard Diesel Tank](https://thelastcaretaker.wiki.gg/wiki/Diesel_Tank) costs 2 SP at tier 8. M2 uses this skill for new purchases. Existing M1 marks remain installed. At yard level 1 the entire **Diesel Mk I** charge is 2 Alloy Frames, 3 Connector Ports, 1 Filtering System and 1 Storage Cylinder. Keep every deck tank in place.

- **Yard expansion** · Pay a single materials bill for the facility level. Completed challenges grant eligibility and stay credited. See [expansion prices](#expansion-prices).
- **Individual refit** · Pay only the listed parts for that step. The [tank](balance.md#tank-parts-by-mark) and [machine](systems.md#machine-parts-by-mark) tables give each mark’s complete bill. Raising the yard level unlocks the next eligible refits. Existing equipment keeps its paid marks.
- **Cargo hold** · Learn **Durapack** for the first purchase. Each yard level opens one [cargo upgrade](docs/economy.md#integrated-cargo-hold). After Mk VI, every additional 400 kg costs 8 Alloy Frames and 2 Display Screens. Both hatches need clear access. A purchase never consumes a chest or moves player gear.
- **Salt water** · Use the Water Tank skill for both water types if the target game lacks a separate obtainable saltwater blueprint. Pay for each tank separately, with independent marks, sockets and gauges.
- **Quality of life** · Include controls like reserve settings in the yard expansion itself. Hardware such as pumps, physical outlets and production equipment still costs parts. Avoid unlocking the same control nine times.

## How challenges work

Count distinct qualifying quests completed in this save, in any order permitted by the game. A player's **maximum purchasable yard level** rises by one for each completion above the initial ceiling of level 2. Grant credit both on quest completion and when loading older saves. Each quest counts once, even if it contains multiple scans. Credit never expires or gets spent.

**Starting progression** · Six yard levels, four distinct challenge completions to reach the top. The ceiling is `min(6, 2 + distinct completions)`. Buying levels still requires paying for each expansion in sequence. A player who arrives with all four complete can purchase every eligible expansion in one visit. Use the four quests below.

The level 1 plan reports the state of Rivet, Engineering, the switch and the starter charge. A red **Offline** identifies a fault, **Ready** indicates an intact unit awaiting power and **Online** confirms startup. Keep tool instructions and route hints off the maintenance displays. See [power and repairs](README.md#power-and-repairs) for the walkthrough.

| Yard level | Distinct quests needed | Restored area | Included service or new purchase choices |
| --- | ---: | --- | --- |
| 1 | 0 | Service bay | Rivet, hull diagnostic, Mk I tanks and cargo hold, Trunk B and an optional deck step with the first tank beyond diesel and battery. |
| 2 | 0 | Control room | Cargo hold Mk II, reserve settings, machine status, High flow with one movable wall socket per resource. |
| 3 | 1 | Pipe shop | Mk II tanks, cargo hold Mk III, fuel injection, efficient motors and reinforced hull. |
| 4 | 2 | Machine shop | Cargo hold Mk IV, production Mk I (50% of one deck machine), 20 m hose reels, transmission and advanced stabilization. |
| 5 | 3 | Gallery | Mk III tanks, cargo hold Mk V, production Mk II (100%), universal trunk (cabin bank A and a movable Universal node), advanced propellers and composite armor. |
| 6 | 4 | Assembly hall | Mk IV tanks, cargo hold Mk VI, repeatable cargo expansions, production Mk III (200%) and a placeable wireless transmitter. |

Equipment marks and yard levels are separate. For example, a player buying their first methane tank at a level 5 yard starts at Mk I. They can buy Mk II and Mk III during that visit if they bring enough parts.

Existing holds retain their paid upgrades, expansions and contents. Cargo marks now match the yard level that unlocks them. The original four purchases from [the first cargo build](docs/m5.md#sy-507) count as Mk I, III, V and VI respectively, including the intervening steps. For example, a 400 kg hold now reads Mk III. Its next purchase is Mk IV at level 4. A 1,200 kg hold can buy repeatable expansions immediately at level 6.

**Fixed sockets.** Trunk B in the workshop provides direct access to installed tanks, factory diesel and power. Each new resource activates a matching socket. Later marks reuse it. The level 5 trunk order adds A beside the cabin or both banks if B is missing.

**Manual fittings.** Press **B** and open **Shipyard** to place the service step, wall sockets, Universal node or wireless transmitter on your main ship. From level 2, buy **High flow** separately for each installed resource. Under **Wall sockets**, choose the resource to place one socket connected directly to the ship's integrated storage. Mount it on a clear wall, floor or ceiling. Disconnect it before moving it. Older saves keep any previously installed socket pair. At level 4 you can add a 20 m reel.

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

Pay once per world after commissioning. Each expansion restores one area. You can inspect all five bills before committing to the next one.

| To level | Alloy Frames | Connector Ports | Storage Cylinders | Logic Chips | Pieces |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2 | 2 | 3 | 1 | 1 | 7 |
| 3 | 4 | 5 | 4 | 1 | 14 |
| 4 | 8 | 8 | 4 | 2 | 22 |
| 5 | 12 | 12 | 8 | 4 | 36 |
| 6 | 20 | 16 | 12 | 6 | 54 |

### Make a locked upgrade actionable

The expansion screen keeps its materials list visible for future levels. Use **Quests** to compare the completed count with the selected threshold. **Locations** supplies optional hints about challenges. The level limit can rise with an eligible quest while the number of installed levels stays unchanged.

**Example from Yard Operations**

```text
YARD / LEVEL 3       QUESTS 1 / 4      LIMIT L3

L4 / MACHINE SHOP                  L4 / UNLOCKS
Requires L3 / 2 quests             Machines I   50%
Alloy Frame           8 / 8        20 m hose reels
Connector Ports       8 / 8        Transmission
Storage Cylinder      4 / 4        Advanced stabilizer
Logic Chip            2 / 2
Quest credit          1 / 2
```

**Example from Ship Engineering**

```text
Oxygen Mk II                             Locked
✓ Oxygen Tank skill       ✓ Oxygen Mk I
○ Yard level 3            Visit Yard Operations
○ Storage Cylinders       6 carried / 9 needed

Keep remaining parts list pinned
```

## Carry, craft and confirm

Shipboard crafting stations can draw ingredients from the shared cargo hold when its native nearby inventory option is enabled. Each stack counts once across both hatches. Yard repairs and upgrades still take parts from carried inventory. Check the bill, craft aboard the ship, carry the components back and confirm at the relevant cabinet. The separate 1 kWh startup charge comes through the power room socket.

- Keep shopping lists separate from payment. Browsing, pinning, canceling or leaving the area consumes nothing. Never draw from an attached module, nearby chest, integrated cargo hold or shared bin.
- For jobs with physical changes, check [fit and clearance](physical-refits.md#adaptive-installation) before confirmation.
- Recheck the relevant vessel, current mark or yard level, unlocks and quantities at confirmation. Record the upgrade and consumption together. If a condition changes, refresh the quote without losing parts.
- Store the schema, yard, quest and preferences in the loaded world’s native save variables. Key installations by the persistent hull ID within that world. Exclude M0 data. Refuse new work on unknown versions or an unfinished transaction and recover from the last verified backup. Never downgrade while contents exceed the lower limit.
- An interrupted animation or reload must preserve exactly one completed purchase or leave the prior state and parts intact. Keep the yard, Rivet, ship marks, settings and challenge credit consistent across saves.
- Stow other cargo before carrying all 113 pieces for [Oxygen Mk IV](balance.md#worked-quotes). This is the largest single payment. The [revised bill weighed 100.35 kg](docs/economy.md#carrying-trials) on Steam build 27464364. Check the pinned quantities before crafting.

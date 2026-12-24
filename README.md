# ShipYard

A ship refit facility for *The Last Caretaker*. Bring your ship to a dormant industrial complex, restore its machinery and work with Rivet to fit new storage.

**[M2 · Yard progression and storage](docs/m2.md)** is ready for a small playtest on [isolated disposable saves](docs/test-environment.md). This early build spends real inventory and stores upgrades in the world. Keep a full backup. Continue using ShipYard with upgraded saves. To disable it, restore a separate pre-mod profile.

## Playing the development build

1. Complete the Beacon 49 relay task or load an eligible save. Follow *Back in Service* to (47, 8.6). Enter from east or west and lower both anchors when centered. The entrance lamps cast amber light on approach, red if the lane check detects an obstruction and green when ready. Ship Engineering displays the berth status. Yard Operations shows any lane warning.
2. Swim to a ramp on Rivet’s quay. Bring 8 Iron, 4 Copper and 4 Plastic. Repair carriage 02 beside Rivet with **F6**. The power room shutters need electricity. Look for green work lights under the west stairs and follow the maintenance passage. Stand close to switchboard 01. Use **F6** to repair it, then **F6** for the ship lead or **F7** for solar. **F8** disconnects. At 1,000 Wh press **F6** at the breaker or screen 03 to put the yard online.
3. Use Yard Operations after commissioning. **F7** cycles through the challenge checklist, location hints and bill. Use **F6** to quote and again to pay for one level, or **F8** to cancel. Repeat for the next unlocked level. See [expansion prices](progression.md#expansion-prices).
4. Run the free **F6** diagnostic at Ship Engineering. A dismissed quest can be accepted again at Yard Operations. **F7** pins the parts list and **F9** hides it from anywhere.
5. Learn Diesel Tank and carry 2 Alloy Frames, 3 Connector Ports, 1 Filtering System and 1 Storage Cylinder. **F6** requests a quote, **F8** cancels and a second **F6** confirms Diesel Mk I. The new tank limit is 2,500 L. Normal connected tanks continue balancing.
6. At Ship Engineering press **F5** to cycle through all nine resources. Diesel and battery reuse their existing connections. For the other seven, **F6** previews a fixed service fitting on the forward deck. Inspect the outline and use **F5** for a different position. A compact fit omits the collar. **F8** cancels, **F6** buys the displayed installation when clear. Each later mark keeps that position.
7. Connect the appropriate hose to the fitted container. Each fitting represents one dedicated store. Fresh and salt water share the Water Tank skill and keep separate ports. Leave existing deck plumbing connected if you want automatic balancing. Shipboard gauges, reserves, PECO controls and removable trim are planned for M3.

Take the illuminated stairs at the east end of either quay to the yellow rooftop construction square. You can place your own power equipment there. For a longer walk, take the western stairs to the gallery, then follow the bridge to the roof stairs.

Follow the upper corridor above the switchboard to find the recovery room. Power opens the shutter to the healing station and checkpoint. Next door, connect the workshop battery to the recycler with a normal power cable. The pump lab across the channel and the rooftop workshop each have more than one way in.

Salvage the crates, furniture and old electronics with your normal tools. Look for loose supplies around the work areas. Explore off the main route for higher-value finds, including human growth supplies. Each spot is stocked once per world. Returning to the yard or loading a saved game preserves what you took. For the new layout start with a fresh copy of a save from before your first visit. Older visits keep loose objects in their old positions.

M2 uses keyboard controls and a switchboard-controlled lead. The hangar uses industrial parts from the installed game. See the [first refit tests](docs/m1.md#sy-107--acceptance) for the original gameplay checks. The design below includes later milestones.

[Roadmap](ROADMAP.md) · [GitHub milestones](https://github.com/Janglinator/tlc-shipyard/milestones) · [Issues](https://github.com/Janglinator/tlc-shipyard/issues) · [Playtests](planning/playtests.md) · [Contributing](CONTRIBUTING.md) · [MIT license](LICENSE)

See the [M0 experiments](research/README.md) for test results and reproduction steps. The [feasibility milestone](https://github.com/Janglinator/tlc-shipyard/milestone/1) tracks outstanding checks. The experiments run separately from the development build.

ShipYard is an independent, community-developed mod. The MIT license covers original ShipYard work. The game and its assets belong to their respective owners.

## Design requirements

**Starting values** are agreed starting points for tuning. **Proposals** and **open questions** are still under discussion.

| Document | Decisions covered |
| --- | --- |
| [Progression and terminals](progression.md) | Yard levels, quest credit, blueprint policy, quotes and payment |
| [Storage balance](balance.md) | Prices, capacity options, deck storage benchmarks and examples |
| [Ship systems](systems.md) | PECO navigation, Appearance, plumbing, propulsion, production and hull |
| [Physical refits](physical-refits.md) | Fixed footprints, adaptive installation, removal and protection of player builds |
| [Backlog and exclusions](backlog.md) | Enhancements, postponed features and ideas set aside |

## Location and discovery

**Selected site** · Build an east–west lane at **(47, 8.6)**, 40 m north of the original **(47, 9)** pin. [M0 clearance tests](research/README.md#two-way-survey--4) found a floating obstruction on the original eastern approach. The straight-line distances use the surveyed locator positions. Keep both approaches free of guide piles and buoys. Mount lights on the entrances. Leave 40 m clear between the 96 m quays. Keep both ends open and use water-accessible boarding routes. Never remove drift, wildlife or player builds to clear the lane. Keep drifting objects and nearby sharks in the arrival check. Give ShipYard its own silhouette and marker. Keep the site and discovery trigger independently adjustable.

| Straight-line leg | Approx. distance |
| --- | ---: |
| Navigation Beacon 49 (33, 6) → ShipYard | 1.34 km |
| ShipYard → Lazarus Complex (69, −2) | 2.48 km |
| Beacon 49 → Lazarus directly | 3.67 km |
| Extra distance for a first visit on that route | 0.14 km |

The [community map](https://thelastcaretakergame.org/guides/map-locations) uses about 100 m per grid unit. Survey both approaches in game for obstacles, traffic, saved player builds and enough turning room. These distances do not account for hazards.

### Back in Service

Grant this optional quest and its marker when the player activates **Navigation Beacon 49**, the relay in [Signals From Silence](https://thelastcaretaker.ru/en/quests/signals-from-silence/). Sanctuary Dock 37 is the architectural reference. The starting dock does not trigger the quest.

The [discovery experiment](research/README.md#discovery-and-credit) checks the live uplink switch and the saved story quest. Visiting the relay changes its discovery flags before activation.

| Save state | Required result |
| --- | --- |
| Relay has yet to be activated | Wait for activation. A visit to the starting dock or Beacon 49 alone is insufficient. |
| Player activates the relay during play | Immediately grant the quest and mark the yard. |
| Existing save loads with the relay activated or its quest completed | Immediately grant the quest and marker on that load, even if the player is far beyond this point. No return to the beacon. |
| Quest already active or completed | Keep progress. Never restart it, duplicate markers or replay rewards. |
| Player dismissed the optional quest | Remove the marker and respect that choice on reload. Allow explicit reacceptance at Yard Operations. |
| Player has already completed a qualifying challenge | Recognize it on load, even if it predates ShipYard. Keep earned credit separate from purchased upgrades. |

**Proposed objectives** · Locate the yard, restore power, free Rivet's carriage, throw the breaker and run a hull diagnostic. The diagnostic completes the introduction even if the player cannot afford a refit. If an explorer has already repaired equipment, credit completed objectives when the quest starts. Leave the main story independent.

## A drive-through industrial complex

The yard takes its shape from [Sanctuary Dock 37's hangar](https://thelastcaretakergame.org/guides/light-the-way-home). A continuous roof and two solid side walls enclose **both working quays and the full water lane**. Yellow guards, recessed vents and illuminated entrances stand out from the weathered concrete. Inside, steel trusses span the bay above two rows of work lights. The east and west entrances stay open even during a blackout. Enter from either direction, stop and leave straight ahead.

```text
 West               SERVICE HALL                         East
         Stairs ─── Gallery over power room ─── Roof stairs
 Ramp      Yard Ops   Carriage   Rivet   Engineering      Ramp

 Open sea  ⇄         40 m clear   /   ANCHOR             ⇄  Open sea

 Ramp           Pumps    Intake hall    Workshop          Ramp
         Stairs ─── Gallery over pump house ─── Roof stairs
                    PUMP HOUSE
```

**Clearance.** The roughly [30 m stock hull](https://thelastcaretaker.wiki.gg/wiki/Boat) has room to line up before stopping between the 96 m quays. A ramp at each corner leads up from the water. The foundation closes 39 m below the surface. The center channel has about 31 m of water above the sill and 26 m of headroom below the portal beams. Allow room for tall equipment and under-hull attachments. The walls, beams and underwater faces have collision.

Show the switch room through the closed shutters. Leave a walkable maintenance route behind the west generators. After startup, open both direct entrances and the shutters at recovery, reclaim, the pump lab and rooftop stores. Furnish the work areas with usable equipment, salvage and supplies. Computers belong on desks, parts on racks and scrap in piles away from walking routes. Each gallery connects to one of two five-flight stairs. The two routes meet on the roof, where the marked 44 m square is reserved for player construction. The starter array, damaged rooftop equipment and player-built power operate independently.

Look for the **two amber lamps** over Yard Operations and **three blue lamps** over Ship Engineering. Both counters face the water beside the carriage. Restoring power opens the shutters and lights the bay. Each expansion adds visible equipment in order, starting with a control bank over Operations, then a pressure header above the tanks, wall drives on the pump lab, lit gallery eaves and a twin lift above Rivet.

The two freight rooms have six extra finds. Previously collected salvage stays depleted. Original narrative memories and additional secrets remain [enhancements](backlog.md).

## Power and repairs

Start with red emergency lighting, amber approach lamps and a motionless maintenance arm. Restoring power turns the work lights cool white. The startup cost is **8 Iron, 4 Copper, 4 Plastic and 1 kWh**, paid once.

| Task | Cost | Visible result |
| --- | --- | --- |
| Repair the switchboard | 2 Iron, 2 Copper, 2 Plastic | Charge gauge and input socket light up |
| Charge the starter bank | 1 kWh from the ship or the yard's solar array | Starter lamp turns steady |
| Repair Rivet's rail carriage | 6 Iron, 2 Copper, 2 Plastic | Rail latch releases |
| Throw the main breaker | Both repairs and full charge | Rivet wakes, work lights come on and level 1 opens |

Provide a reusable cable at the switchboard. Charge only the remaining amount. Let the player repair the rail while charging and retain partial progress across visits. Once commissioned, the yard powers itself. Keep the workshop supply isolated from the ship after startup. No recurring activation fee.

## Rivet

Look for the orange mechanic on the rail beside Ship Engineering. Rivet works from a protected cradle on the quay. The terminal finishes payment and installation before the animation starts, so you can leave at once.

| Event | Response |
| --- | --- |
| Unpowered | Slumped carriage, dark lens, visible repair point |
| First startup | Lens flickers, arm frees itself, scans the player and sweeps the hull as the bay lights come on |
| Idle and arrival | Tracks the player curiously, moves alongside the vessel and signals readiness in either orientation |
| Installation | Slides toward the ordered fitting, aims the tool, welds with light, sparks and sound, then retracts. If the sweep is occupied, the tool stays inside the cradle. |
| Completion or interruption | The arc switches off and the arm folds back. The animation never charges for a job. |

**Tone sample** · “Vessel identified. I was beginning to think you'd walked.”

**Returning with a crowded deck** · “I see you've continued to disregard the manufacturer's recommendations.”

## A visit to the yard

1. Sail into either entrance and anchor the main vessel in the marked service zone. Use the hull position for detection. Allow for waves and attached modules. Show *Move forward*, *Lower anchor* or *Ready* with symbols and lights.
2. Walk ashore to the **Yard Operations** terminal to improve the facility or **Ship Engineering** to refit the vessel. Both are physically at the yard. The [payment flow](progression.md) uses carried parts.
3. Review the effect, prerequisites and missing parts. Check [fit and clearance](physical-refits.md#adaptive-installation) before paying. Craft aboard, carry parts back and confirm. Rivet performs the approved work. Allow several purchases per visit.
4. Raise anchor and continue out the far end. A closed terminal, power loss or incomplete job must never trap the boat.

**Checks for the design** · Approach from both ends with a stock boat and a tall, wide build. Verify access to both terminals, clear departure with a dead yard, correct quest credit on older saves and a single charge per successful job. Test an interrupted purchase, a second click and a reload during Rivet's animation.

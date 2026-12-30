# ShipYard

A ship refit facility for *The Last Caretaker*. Bring your ship to a dormant industrial complex, restore its machinery and work with Rivet to fit new storage.

**[M5 · Handling and release checks](docs/m5.md)** · Candidate `0.5.0-m5` is on hold for testing. Follow [installation and recovery](docs/install.md) on isolated disposable saves. This build spends real inventory and stores upgrades in the world. Keep a full backup. Continue using ShipYard with upgraded saves. To disable it, restore a separate pre-mod profile.

Use **Yard Operations** to inspect all six levels, including future unlocks and their costs. **Ship Engineering** offers a [shared cargo hold](#integrated-cargo-hold) from level 1, an [aft moonpool with dive services](docs/moonpool.md) from level 2 and seven [handling orders](docs/m5.md#sy-501--propulsion) starting at level 3. See [the complete economy](docs/economy.md) and [changes](docs/changes.md).

## Playing the development build

Stand close to a cabinet, aim the reticle at a control and tap **E** when the action appears. The two shore terminals use PECO-style pages with highlighted controls on the screen. You can look away or walk off at any time.

For an unguided visit, stop reading here. The maintenance displays report equipment condition and available power. The walkthrough below includes the route into the switch room.

<details>
<summary>First visit and repair walkthrough</summary>

1. Complete the Beacon 49 relay task or load an eligible save. Follow *Back in Service* to (47, 8.6). Enter from either end. Once the whole hull is between the quays, lower both anchors and let the ship settle. Parking to one side or at an angle is fine. The entrance lamps cast amber light on approach, red if the lane check detects an obstruction and green when ready. Ship Engineering displays the berth status. Yard Operations shows any lane warning.
2. Bring **12 Iron, 4 Copper, 4 Plastic**, a power cable and a source of electricity. On the quay, hold **T** and equip the repair wrench. Walk up to **Rivet** and aim at the sparks on his lowered head. Repair him, then fix the yellow **02 Engineering** cabinet. Follow the green lights under the west stairs through the maintenance passage and repair **03**, the power switch.
3. Connect your character’s power port, the ship or a battery to the **blue wall socket** with the cable tool. Use extenders for a long run. Watch for pulses moving toward the wall on the last cable as the bank charges. When the bar turns green at **1 kWh**, aim at the yellow lever and press **E**. You can disconnect the cable after startup.
4. At **Ship Engineering**, select **Diagnose** to finish *Back in Service* for free. If you dismissed the quest, select **Resume** at **Yard Operations**.

</details>

### Planning a yard expansion

At the amber **Yard Operations** console, select any level on the left. The center screen lists the requirements and the right screen shows the services and refits that level opens. The six bars above the screens show levels already restored. The moving marker shows the plan you’re reading.

Choose **Quests** to check challenge credit, **Locations** for hints and **Back** to return. Each qualifying quest raises the level limit by one. Choose **Review**, then **Upgrade** to pay for the next [yard level](progression.md#expansion-prices). The refits themselves are sold separately.

### Reading Rivet’s guidance display

The screen above **Ship Engineering** stays live while you browse. The arrow points toward the bow. Heading runs clockwise from the right-hand gate (0°). X measures position along the bay and Y across it, both from the center.

**Gates** and **Quays** show the closest clearance in metres. A negative value and a red edge show how far the hull crosses that boundary. Bring the hull inside, drop both anchors and wait for **Calibrated / Ready**. You can park off center or face either way.

### Ordering and using equipment

1. At Ship Engineering, **Storage** on the left and **Diesel** on the right are selected by default. Aim and tap **E** on another row to change it. The center screen shows the effect, parts and next step. **Prev** and **Next** still browse the catalog. **Pin List** puts a shopping list on the HUD. Return to the same resource and choose **Unpin** to hide it. For Diesel Mk I, learn Diesel Tank and carry 2 Alloy Frames, 3 Connector Ports, 1 Filtering System and 1 Storage Cylinder. Choose **Review**. The upgraded tank holds 2,500 L.
2. Choose **Install** to pay or **Cancel** to leave the order. The first tank other than diesel or battery includes **Trunk B** on the workshop wall beside the engine room. If the wall is blocked, clear the obstruction and choose **Recheck**, then **Install**. The tanks fit beneath the floor, leaving the deck free.
3. Connect a compatible hose or cable to the labelled socket on **Trunk B**. All nine positions stay visible. Diesel and power connect directly to the factory stores. Each gray cap changes to a working, color-coded socket with a resource symbol when you buy that tank. Fresh and salt water share the Water Tank skill and have separate sockets.
4. Open **Engineering** at the ship's powered PECO. Use the arrows or D-pad to change pages (Left/Right) and rows (Up/Down). Press **X** on the keyboard or Xbox controller to apply, or click the footer. Enter or A confirms and closes the window. Escape or B goes back. Check reserves on **Storage** and toggle the underfloor tank shells or armor plates on **Appearance**. Hidden tanks still store resources and their sockets remain available. Hidden plates still protect the hull.
5. **Place fittings from Build.** From level 2, buy **High flow** at Ship Engineering for a resource the ship stores. This unlocks one movable wall socket linked directly to the ship's integrated storage for that resource. Press **B** aboard your main ship and choose **Shipyard → Wall sockets**, then the resource. Aim at a clear wall, ceiling or floor within 3 m. Left-click to place or right-click to cancel. Disconnect the lead before moving a socket. Level 4 adds optional 20 m reels.
6. The first tank beyond diesel and power unlocks **Build → Shipyard → Service step**. Aim at a clear station on the forward deck to deploy it. To stow it, clear the step, select it again in Build and left-click the existing step.
7. From level 4, buy a line under **Machinery** at Ship Engineering. Install all of its internal stores first. Check its mark and controls on **Engineering → Machinery** at PECO. For a local switch, aim at the matching row on the starboard wall beside the engine room door and press E or pad X. Check the engine room side first, then the workshop side. New lines start off. Both controls list only fitted lines. When a production machine is fitted, the last row pauses production while generators and propulsion stay available. The solar wing and turbine extend from opposite front roof corners.
8. At level 5 buy the **Universal trunk** under **Trunk** to add **Trunk A** beside the cabin. If B is missing, the order fits both banks. It also unlocks one movable nine-port **Universal node** in **Build → Shipyard**. All three panels share the same stores. Disconnect all leads from the node before moving it.
9. At level 6 buy **Wireless** and place its transmitter through **Build → Shipyard**. Open **PECO → Engineering → Wireless** to check coverage and use **Set** to switch it on. The ship battery supplies eligible equipment within 12 m of the transmitter. An electrical cable takes priority. Older saves keep coverage centered on the cabin door until you move the transmitter.

**Checking supplies?** Stand at the wheel facing forward and look right, above the clock. The **Internal Storage** monitor hangs from the bridge ceiling on the starboard side. It works from your first voyage and leaves the piloting HUD clear. At **PECO → Engineering → Overview**, use **Set** on **Bridge display** to switch between **Detailed** (amount and capacity) and **Compact** (percentage). Both show net flow. An amber **!** marks a low supply or a fitting to check.

**Going diving?** At level 2, fit **Ship Engineering → Moonpool**. Take the illuminated steps beside the engine to the aft room. Drop anchor to open the pool and swim out through the keel. The optional wall station heals you, the submerged power outlet accepts electric cable, and the sonar plots loaded deposits at 100, 500 or 900 m. Disconnect dive power before raising anchor. See [orders and unlocks](docs/economy.md#moonpool).

**Updating an older save?** Back it up first. The former **Tap A** and **Tap B** were identical outlets for the same store. Older saves keep both if already placed. Build shows one entry per resource and prefers the free socket when moving a pair.

For older trunk installations, remove old jumper hoses if possible. If the HUD reports an old trunk lead, disconnect it at the indicated bank. The old plug disappears once unplugged. Reconnect your equipment directly to the matching colored socket. A hose from a former side outlet may need rerouting if it cannot reach B.

Reserves apply to ShipYard automatic inputs. Connected tanks and engines can still draw below them. See [production rates, installation prices and test conditions](docs/m4.md). See [M3 results and limits](docs/m3.md) and the [PECO input test](docs/m3.md#t09--rendered-input).

### Integrated cargo hold

Learn **Durapack** and choose **Cargo → Cargo hold** at Ship Engineering. Bring 2 Alloy Frames, 1 Display Screen and 1 Connector Port for Mk I. Each yard level opens the [matching cargo mark](docs/economy.md#integrated-cargo-hold), from Mk I through Mk VI. The shared limit rises from 100 kg to 250, 400, 600, 800 and 1,200 kg. Existing holds keep all paid upgrades and contents.

After Mk VI you can keep buying **400 kg** at a time. Each expansion costs 8 Alloy Frames and 2 Display Screens, the same as building two large FortiHolds. A separate chest is still handy when you need more room away from the yard or want to sort supplies.

Aim at a hatch beside the upper cabin entrance or on the bulkhead between the workshop and engine room. Press **E** or **Xbox X** to open the usual chest interface. If the wall is crowded, check its other face. Both hatches show the shared capacity. Check the current mark at **PECO → Engineering → Overview** or at Ship Engineering in the yard.

Stow a stack upstairs and you can collect it below. Both hatches open the same inventory. Ordinary chests keep their contents separately. Carry parts to the yard yourself when paying for an order.

Check **Proximity** at the top of the hold inventory. It starts on for new holds. Nearby crafting stations can then use the contents directly. Turn it off to set those supplies aside. Both hatches reflect the same choice, including after a refit or reload.

### Exploring the yard

Take the illuminated stairs at the east end of either quay to the yellow rooftop construction square. You can place your own power equipment there. For a longer walk, take the western stairs to the gallery, then follow the bridge to the roof stairs.

Follow the upper corridor above the switchboard to find the recovery room. Power opens the shutter to the healing station and checkpoint. Next door, connect the workshop battery to the recycler with a normal power cable. The pump lab across the channel and the rooftop workshop each have more than one way in.

Salvage the crates, furniture and old electronics with your normal tools. Look for loose supplies around the work areas. Explore off the main route for higher-value finds, including human growth supplies. Each spot is stocked once per world. Returning to the yard or loading a saved game preserves what you took. For the new layout start with a fresh copy of a save from before your first visit. Older visits keep loose objects in their old positions.

The hangar uses industrial parts from the installed game. See the [first refit tests](docs/m1.md#sy-107--acceptance) for the original gameplay checks. The design below includes later milestones.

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
| Quest already active or completed | Keep progress and one ShipYard diamond at (47, 8.6), just west of Helios Reserve Orion. Never restart the quest or replay rewards. |
| Player dismissed the optional quest | Keep the discovered yard on the map without reopening the quest. Allow explicit reacceptance at Yard Operations. |
| Player has already completed a qualifying challenge | Recognize it on load, even if it predates ShipYard. Keep earned credit separate from purchased upgrades. |

**Proposed objectives** · Locate the yard, repair Rivet, Ship Engineering and the switch, charge the bank, throw the breaker and run a hull diagnostic. The diagnostic completes the introduction even if the player cannot afford a refit. If an explorer has already repaired equipment, credit completed objectives when the quest starts. Leave the main story independent.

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

**Clearance.** The berth check follows the tapered outline of the main hull (about 42.3 × 15.2 m) inside the 96 × 40 m channel. It allows 30 cm of movement at the edges and excludes player attachments. Rivet and both rows of cranes adjust to the ship’s position and heading. A ramp at each corner leads up from the water. The foundation closes 39 m below the surface. The center channel has about 31 m of water above the sill and 26 m of headroom below the portal beams. Allow room for tall equipment and under-hull attachments. The walls, beams and underwater faces have collision.

Show the switch room through the closed shutters. Leave a walkable maintenance route behind the west generators. After startup, open both direct entrances and the shutters at recovery, reclaim, the pump lab and rooftop stores. Furnish the work areas with usable equipment, salvage and supplies. Computers belong on desks, parts on racks and scrap in piles away from walking routes. Each gallery connects to one of two five-flight stairs. The two routes meet on the roof, where the marked 44 m square is reserved for player construction. To charge the starter with your own rooftop equipment, route a cable to the switch room. Daylight alone leaves the starter empty.

Look for the **six amber level indicators** over Yard Operations and the **blue canopy** at Ship Engineering. The drawing above the canopy tracks the ship’s position and heading between the quays. Both counters face the water beside the carriage. Restoring power opens the shutters and lights the bay. Each expansion adds visible equipment in order, starting with a control bank over Operations, then a pressure header above the tanks, wall drives on the pump lab, lit gallery eaves and a pair of winch drives above the opposite gallery.

The two lower wings use the same local water exclusions as Sanctuary Dock 37. Waves still pass through the bay and reach all four boarding ramps.

The two freight rooms have six extra finds. Previously collected salvage stays depleted. Original narrative memories and additional secrets remain [enhancements](backlog.md).

## Power and repairs

Rivet hangs limp under the emergency lights. Read **01 Service bay** at Yard Operations for the status of each unit and the starter bank. A red **Offline** identifies a fault. **Ready** means that unit can start when the yard receives power. **Online** means the yard has started. These are maintenance readings. The route, tool and repair sequence are left for the player to discover.

Aim the **wrench** at each damaged unit and hold the repair action. The game shows durability, repair time, tool energy and materials. The wrench identifies the robot as **Rivet**, the cabinet as **Ship Engineering** and the switch as **Outlet**. Existing saves keep repair progress from Rivet’s old wall cabinet.

| Task | Cost | Visible result |
| --- | --- | --- |
| Fix 01 on Rivet’s head | 4 Iron, 2 Copper, 2 Plastic | The sparks stop. Rivet still needs power. |
| Fix 02 beside Ship Engineering | 4 Iron, 2 Copper, 2 Plastic | The station reports its status. |
| Fix 03 in the power room | 4 Iron | The input lights up. All three repairs must be complete to charge. |
| Charge the starter | 1 kWh through the wall socket | The pitch rises as a cyan bar fills behind the needle. It turns green at 1,000 Wh. |
| Throw the lever | Full charge | Six lighting circuits flicker on over four seconds as machinery starts up. Rivet wakes and level 1 opens. |

The bank accepts up to 50 Wh per second from connected equipment with energy available to share. Use electrical extenders if needed. **Inlet – Open** means no cable is connected. **Transfer – Interlocked** means at least one of the three units is still offline. **No supply** means a cable is connected but the bank has no incoming power.

Older saves keep previous repairs. A powered yard stays commissioned. Disconnecting stops the draw and leaves the partial charge in the world save. You can start with your own battery and finish from the ship. Allow enough energy for your character’s other needs. If the transfer reads **Declined**, reconnect the supply or change sources. A full bank stops drawing even if the cable stays connected. Once commissioned, the yard powers itself.

## Rivet

Look up beside Ship Engineering for Rivet’s orange housing and stenciled nameplate. **Six tools work from each side** of the bay. Rivet controls the lead torch. The other eleven carriages share his cue to lower, then work at their own pace. The terminal commits the purchase before Rivet moves, so you can leave without waiting for the animation.

| Event | Response |
| --- | --- |
| Unpowered | Lowered head and dark lens. Sparks jump from the housing until you repair it. |
| First startup | The lens flickers, the hoist lifts and Rivet looks toward the operator |
| Idle | Rivet trails you along the quay by several metres. He swings out over the water when you pass and keeps watching you during his idle routines. After three seconds he waves the inspection lamp. Watch for a double take, a sticky wrist, a sputtering lamp, a steam sneeze and a nap that ends with a jolt. |
| Arrival | Rivet breaks off to scan the hull in the direction the bow faces. |
| Installation | The crew finds exposed plating clear of the boarding ladders. Six welders make three passes each, four pneumatic hammers strike the plate and two impact drivers turn in short bursts. Rivet’s crosshead slides toward the ship. He sights along his torch, shades his lens and welds the hull. |
| Completion or interruption | A blocked auxiliary tool stays up or folds early. Losing the berth or Rivet’s own contact stops the crew. All arms fold before returning along their rails. Extra orders wait their turn for the animation. |

Stand on the quay near Ship Engineering for about 45 seconds to catch the whole set. Rivet pauses for 2.8–4.4 seconds between routines. Listen for the ratchet catching twice and the relay snapping him awake. Short robot calls accompany his gestures. Listen for the low rollers above the joint whirr, then the arc crackle, heavy hammer blows and short pneumatic bursts at the hull. Arrivals and refits take priority, and you can use the terminals throughout.

**Proposed dialogue** · The current cues are mechanical. These lines illustrate the character’s intended voice.

- On arrival, “Vessel identified. I was beginning to think you'd walked.”
- Returning with a crowded deck, “I see you've continued to disregard the manufacturer's recommendations.”

## A visit to the yard

1. Sail into either entrance. Bring the bow and stern inside the bay and drop both anchors. Check the overhead plan at Ship Engineering for **Berth ready**.
2. Walk ashore to the **Yard Operations** terminal to improve the facility or **Ship Engineering** to refit the vessel. Both are physically at the yard. The [payment flow](progression.md) uses carried parts.
3. Review the effect, prerequisites and missing parts. Check [fit and clearance](physical-refits.md#adaptive-installation) before paying. Craft aboard, carry parts back and confirm. Rivet performs the approved work. Allow several purchases per visit.
4. Raise anchor and continue out the far end. A closed terminal, power loss or incomplete job must never trap the boat.

**Checks for the design** · Approach from both ends with a stock boat and a tall, wide build. Verify access to both terminals, clear departure with a dead yard, correct quest credit on older saves and a single charge per successful job. Test an interrupted purchase, a repeated press of E and a reload during Rivet's animation.

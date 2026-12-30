# ShipYard · Ship systems

The [shipyard](README.md) has separate terminals for improving the facility and refitting the ship. Yard levels unlock access to equipment and quality-of-life features. New refits require a visit to the yard. Players operate installed systems and [manage removable modifications](physical-refits.md#removing-modifications) aboard the ship. See [storage balance](balance.md) for costs and capacities and the [backlog](backlog.md) for deferred and excluded ideas.

## Shipboard Engineering

**Agreed navigation.** Use the navigation conventions of the ship's PECO terminal, including an **Appearance** page. [Channel37's Update 7 notes](https://steamcommunity.com/app/1783560/discussions/0/567052848806797333/) describe the PECO OS desktop and app windows. The [M0 prototype](research/README.md#native-engineering-command) adds a ship-only Engineering icon and a live readout. The [M3 app](docs/m3.md#sy-301--engineering) adds interactive pages. [T09](docs/m3.md#t09--rendered-input) covers the rendered desktop with emulated Xbox input, keyboard and pointer events.

**Preferred host.** Register a ship-only *Engineering* app before the existing PECO desktop initializes. Use the arrows or D-pad to navigate. Use X on keyboard or Xbox controller to apply. PECO reserves Space for Confirm. The shore consoles work independently. Keep the physical machinery cabinet, its local switches and the bridge storage monitor. They share the same settings with Engineering.

**Fallback.** If the terminal is missing or extending it breaks native functions, put the same navigation on an accessible surface at the lower-deck cabinet. Use a single set of settings across both hosts. Switching hosts must preserve saved preferences. Test [SY-005](planning/00-feasibility.md#sy-005) before committing to either layout.

| Engineering page | What the player can do |
| --- | --- |
| Overview | Check yard level, anchoring, fitted stores and the cargo hold’s mark and capacity. Use **Set** on **Bridge display** to switch between **Detailed** and **Compact**. |
| Storage | Inspect installed capacity, amount, net flow and connected storage. Set available reserve controls and check time to reserve. |
| Machinery | Check the installed mark, rates and waiting reasons. Switch individual machines or pause production. |
| Appearance | Hide or restore individual underfloor tank shells and armor plates, or toggle all optional visuals together. The sockets and paid upgrades remain functional. |
| Plumbing | Inspect each purchased wall socket, its transfer limit, reel and mounting position. |
| Fittings | Inspect stored amounts, stock limits, active links and auxiliary branches before considering a rollback. |
| Wireless | Preview receiver distances and eligibility. Switch the installed transmitter on or off. |

Follow the game's current focus, select, back and close behavior with a mouse, keyboard and controller. Back returns to the previous view and selection. Closing returns control to the game normally. Preserve native PECO apps, cartridges and other terminals. Both purchasing interfaces stay at the yard. Use consistent navigation there without exposing remote orders.

## Storage and onboard controls

- Track diesel, battery charge, petrol, crude oil, fresh water, salt water, oxygen, methane and CO₂ independently. Players choose which systems to buy and advance each in order. Salt water is optional. Preserve the absolute contents when upgrading. Deck tanks continue to work with the ship's normal connections and resource balancing.
- Keep the ship's original diesel and battery connections. Each of the seven additional tank types gets a fixed hose outlet on the workshop bulkhead. Mount its visual shell below the engine room floor, clear of the deck and inaccessible to dismantling. The shell is purely visual. It can be hidden without removing the outlet, disconnecting a hose or changing the amount stored.
- Show installed stores on **Internal Storage**, above the clock to starboard of the wheel. The monitor is available from the start. **Detailed** shows amount and capacity in litres or Wh. **Compact** shows percentage. Both show signed net flow in L/min or watts. The ship retains its display preference across reloads. Taking the wheel leaves the piloting HUD unchanged.
- Unlock configurable reserves through yard progression. Let players protect a percentage of each resource from automatic consumption. Indicate the protected amount on the gauge and identify consumers paused by a reserve.
- Give each integrated machine an on/off control and a visible operating state. Distinguish *Off*, *Running* and *Waiting*. Show the specific reason for waiting, such as *Crude oil at reserve*, *Petrol tank full* or *No sunlight*.

**Approved controls.** Group reserve controls and machine switches in Engineering. Show the stored amount and the amount available to automation separately. For example, a 20% reserve on a 1,000 L tank protects 200 L. At 350 L, automated machines can use 150 L. At 300 L, only 100 L is usable and the bridge monitor marks the line **! LOW**. At 200 L, pause automatic draws until replenished.

**Reserve proposal.** Start at 0% per resource. Let the player protect fuel and charge for the journey home while ShipYard automation operates. Leave manually commanded propulsion available with a warning when it uses the reserve. Preserve settings on reload. If an upgrade raises the threshold above the amount on hand, pause protected consumers until supplies recover. Never add fluid to satisfy a threshold.

**Reserve scope.** [M3 tests](docs/m3.md#sy-304--reserves) showed that connected deck tanks and propulsion can draw below the limit. ShipYard protects its own automatic machine inputs. Engines, cables, equalization and other mods can still consume the protected supply. Storage shows net draw, including these consumers. No reserve setting closes a native socket.

### Example in Engineering

A player has a full petrol tank, a low diesel tank and plenty of crude. The on switch alone cannot explain why the refinery has stopped.

```text
Oil refinery                 ON    WAITING
  Crude oil           1,200 / 2,000 L       400 L reserved
  Diesel              1,100 / 4,000 L
  Petrol              2,000 / 2,000 L       OUTPUT FULL

Make room for petrol to resume refining.
```

**Proposed interaction.** Select the warning to highlight the relevant fixed outlet on a small ship diagram. At the helm, one amber indicator signals a waiting machine. Engineering shows the detailed explanation and a measured production rate where available.

### Approved operating controls

- **Time to reserve.** Show an estimate using the recent net draw. With 350 L remaining, 200 L protected and a steady net draw of 30 L per minute, the display reads *5 min to reserve*. Show *Filling*, *Steady* or *Estimating* when a countdown would mislead.
- **Pause production.** One switch suspends integrated production loads before a long crossing. Keep propulsion, storage, gauges and generation available. On resume, restore only the machines the player previously enabled and recheck their limits. This leaves each machine's own switch useful.

## Plumbing, power and transfer

Buy upgrades at Ship Engineering. For manual placement, press **B**, open **Shipyard** in the normal Build menu and select a fitting. Aim at an eligible surface on your main ship within 3 m. Left-click to place or right-click to cancel. The same menu handles moves and the [service step](physical-refits.md#removing-modifications). PECO handles monitoring and controls.

| Feature | Required behavior |
| --- | --- |
| Fixed sockets | The first new tank type adds Trunk B on the workshop bulkhead. Its nine labelled sockets access installed stores directly, including factory diesel and power. The original factory connections remain usable. Missing stores leave blank, inactive sockets. |
| Placeable sockets | From level 2, each **High flow** purchase unlocks one wall socket connected directly to that resource's integrated storage. Place it on a clear wall, ceiling or floor and disconnect it before moving it. Older saves retain installed pairs, with one Build entry per resource. |
| Optional reels | A level 4 reel supplies up to 20 m of compatible hose or cable when grabbed. It stays extended while connected and retracts when released loose. The player need not carry a spare line. |
| Wall socket transfer limits | Up to 10 L/s for liquids or gases and 500 kW for battery power, in either direction. |
| Wireless power | The level 6 order unlocks one transmitter. Place it to supply dedicated electric inputs within 12 m on the same hull. Shares 12 kW at 80% efficiency. Any electrical lead has priority. |
| Universal trunk | The level 5 order adds Trunk A beside the cabin, fits B if needed and unlocks one movable nine-port Universal node. All three panels share the same stores. Each active socket shows its resource color and symbol. |

**Routing example.** Connect a cabin purifier to **Power** and **Salt water** on A. Lead its output to **Fresh water** on A. Draw fresh water from B downstairs. The purifier can fill the integrated tank even when B has no hoses connected.

**[Output selection](docs/m4.md#sy-407--pick-a-port).** Aim at a permanently labelled port on either bank. The port chooses the resource before the lead connects. Disconnect to pick another port. Ordinary ship sockets keep their dedicated resource types.

**Connection safeguards.** Require disconnection before changing sockets. Preserve each port's resource type on reload. Reject incompatible connections. Test a connected retractable socket at the end of its reach. A loose end should return to the reel without spawning a spare inventory cable.

**Flow limits.** A dedicated socket saves a run back to the fixed bank. The **High flow** order leaves factory connections and existing cable ratings unchanged. A weak source, a slow cable or a full destination still limits transfer. See [the transfer tests](docs/m3.md#sy-305--high-flow).

**[Wireless coverage](docs/m4.md#sy-409--wireless).** Preview each receiver in PECO after placement. Earlier saves keep coverage centered on the cabin doorway until the transmitter is moved. Shore connections still need a physical cable. The transmitter honors the battery reserve independently of production pause.

**Conditional upgrade.** High-pressure compression is worth exploring only if it also benefits on-deck gas tanks. Test its combined effect with the largest internal tanks before choosing a bonus. Resolve what happens to extra gas when a compressed tank disconnects before adopting the feature.

## Integrated machinery cabinet

Mount the cabinet on the starboard bulkhead beside the lower engine room door. List only installed machines, in the same order as Engineering. Show “No integrated machines” when empty. Include production pause only when a production machine is fitted. Keep those controls synchronized with Engineering. The cabinet only needs a full navigation surface if it hosts the fallback.

Keep tier numbers on PECO and at the yard. Both cargo hatches show the shared weight limit, and the local machinery controls show each line’s operating state. This also applies when the cabinet hosts the fallback.

The cabinet keeps the same footprint as machines are added and upgraded. The [fit check](physical-refits.md#adaptive-installation) tries the engine room side first and then the workshop side, preserving the cargo hatch and lower trunk bank. Leave the aisle and the cargo deck clear. If no supported wall site is available, block the order before payment.

Keep functional switches, gauges and warning indicators available when optional visuals are hidden. Turning a machine off preserves its installation and settings. Functional removal is unavailable under the [M3 policy](physical-refits.md#removing-modifications).

## Integrated production

Introduce integrated machines from midgame onward. Each should cost more than comparable deck equipment and have its own upgrades. Keep deck machines useful for throughput until late game. The solar roof and compact turbines also save repair work, which should factor into their cost and initial output.

Require all internal stores used by a machine before installation. Show missing stores in the yard quote. During operation, check inputs, reserves, power and room for every output before starting a cycle. If a required output cannot be stored, pause the cycle without consuming its inputs.

| System | Required supply | Destination and behavior |
| --- | --- | --- |
| Desalination | Salt water and electricity | Fresh water tank |
| Exhaust recovery | Running engine producing CO₂ | CO₂ tank, limited to available exhaust |
| Air compressor | Air and electricity | Oxygen tank only |
| Oil refinery | Crude oil and electricity | Diesel and petrol tanks, with room in both |
| Sabatier reactor | Fresh water, CO₂ and electricity | Oxygen and methane tanks, with room in both |
| Waste heat recovery | Available engine waste heat | Electricity for the ship's shared battery and loads |
| Rainwater collector | Rain | Fresh water tank |
| Solar roof | Sunlight | Battery, on the forward port roof bracket and maintenance-free |
| Compact wind turbines | Wind | Battery, on the forward starboard roof bracket, maintenance-free underway and at anchor |

**Output.** The first installation trades throughput for space. The last mark doubles the Mk II rate. Each mark scales input and output together. Compare the six machines with direct deck equivalents under the same conditions. Rain, exhaust and heat have their own [reference rates](docs/m4.md#sy-401--deck-comparisons). See [yard progression](progression.md) for unlocks and [physical refits](physical-refits.md) for clearance checks.

| Yard access | Installed output relative to one deck machine | Test question |
| --- | ---: | --- |
| Level 4 | 50% | Does a deck machine still earn its space under normal demand? |
| Level 5 | 100% | Can the integrated system handle background use while a deck unit handles bursts? |
| Level 6 | 200% | Can the ship supply inputs and store both units' worth of output under sustained load? |

**Performance checks.** Compare solar and wind generation over the same weather cycle and account for maintenance saved. Compare consumption per unit of product for powered equipment. Even at the same rated output, either full destination can stop the integrated Sabatier reactor or refinery.

**Energy check.** Treat waste heat as a contribution to the shared electrical system. As a starting rule, reclaim only a fraction of actual diesel engine losses after efficiency upgrades. Never recover energy from the recovery system itself. Verify that electric-only propulsion cannot sustain itself.

**Storage tradeoff.** Saltwater storage is an independent player choice. Installing integrated desalination makes that choice useful because the machine needs a saltwater source. Ordinary deck production remains available without buying the integrated line. Run exhaust recovery only against exhaust still available after any external consumption.

### Machine parts by mark

Buy each line in order at yard levels 4, 5 and 6. Bring the Alloy Frames, Connector Ports and other parts on that row. A dash means zero. **Pieces** counts finished parts. **Raw items** counts materials needed to craft them. Required tanks are [separate purchases](balance.md#tank-parts-by-mark).

| Purchase | Alloy Frames | Connector Ports | Other parts | Pieces | Raw items |
| --- | ---: | ---: | --- | ---: | ---: |
| Desalination Mk I | 3 | 3 | 1 × Compression Pump, 1 × Filtering System | 8 | 36 |
| Desalination Mk II | 4 | 5 | 1 × Compression Pump, 1 × Filtering System | 11 | 48 |
| Desalination Mk III | 6 | 7 | 2 × Compression Pump, 1 × Filtering System | 16 | 70 |
| Rain collector Mk I | — | 3 | 1 × Filtering System, 2 × Storage Cylinder | 6 | 26 |
| Rain collector Mk II | — | 4 | 1 × Filtering System, 3 × Storage Cylinder | 8 | 34 |
| Rain collector Mk III | — | 6 | 1 × Filtering System, 4 × Storage Cylinder | 11 | 46 |
| Oxygen compressor Mk I | 4 | 4 | 1 × Advanced Alloy Mesh, 1 × Cooling Radiator, 1 × Filtering System, 1 × Power Core | 12 | 57 |
| Oxygen compressor Mk II | 6 | 6 | 1 × Advanced Alloy Mesh, 1 × Cooling Radiator, 1 × Filtering System, 1 × Power Core | 16 | 73 |
| Oxygen compressor Mk III | 9 | 9 | 1 × Advanced Alloy Mesh, 1 × Cooling Radiator, 1 × Filtering System, 1 × Power Core | 22 | 97 |
| Exhaust capture Mk I | 2 | 4 | 1 × Cooling Radiator, 1 × Filtering System, 2 × Storage Cylinder | 10 | 44 |
| Exhaust capture Mk II | 3 | 5 | 1 × Cooling Radiator, 1 × Filtering System, 3 × Storage Cylinder | 13 | 56 |
| Exhaust capture Mk III | 5 | 7 | 1 × Cooling Radiator, 1 × Filtering System, 4 × Storage Cylinder | 18 | 76 |
| Waste heat Mk I | 3 | 4 | 1 × Cooling Radiator, 2 × Magnetic Coil | 10 | 50 |
| Waste heat Mk II | 5 | 6 | 1 × Cooling Radiator, 2 × Magnetic Coil | 14 | 66 |
| Waste heat Mk III | 8 | 9 | 2 × Cooling Radiator, 3 × Magnetic Coil | 22 | 104 |
| Oil refinery Mk I | 12 | 7 | 3 × Advanced Alloy Mesh, 6 × Compression Pump, 1 × Isotope Stabilizer, 1 × Storage Matrix | 30 | 147 |
| Oil refinery Mk II | 16 | 10 | 3 × Advanced Alloy Mesh, 8 × Compression Pump, 1 × Isotope Stabilizer, 1 × Storage Matrix | 39 | 187 |
| Oil refinery Mk III | 24 | 15 | 4 × Advanced Alloy Mesh, 12 × Compression Pump, 2 × Isotope Stabilizer, 2 × Storage Matrix | 59 | 288 |
| Sabatier Mk I | 19 | 12 | 1 × Isotope Stabilizer, 6 × Nano Fabric Mesh, 1 × Power Core, 1 × Storage Matrix | 40 | 188 |
| Sabatier Mk II | 26 | 17 | 1 × Isotope Stabilizer, 8 × Nano Fabric Mesh, 1 × Power Core, 1 × Storage Matrix | 54 | 248 |
| Sabatier Mk III | 40 | 26 | 2 × Isotope Stabilizer, 12 × Nano Fabric Mesh, 2 × Power Core, 2 × Storage Matrix | 84 | 392 |
| Solar roof Mk I | 4 | 2 | 1 × Logic Chip, 1 × Magnetic Coil, 2 × Solar Cells | 10 | 46 |
| Solar roof Mk II | 6 | 3 | 1 × Logic Chip, 1 × Magnetic Coil, 2 × Solar Cells | 13 | 58 |
| Solar roof Mk III | 9 | 4 | 1 × Logic Chip, 1 × Magnetic Coil, 4 × Solar Cells | 19 | 82 |
| Compact wind Mk I | 4 | 2 | 1 × Advanced Alloy Mesh, 1 × Logic Chip, 2 × Turbine Blade | 10 | 41 |
| Compact wind Mk II | 6 | 3 | 1 × Advanced Alloy Mesh, 1 × Logic Chip, 3 × Turbine Blade | 14 | 56 |
| Compact wind Mk III | 9 | 5 | 1 × Advanced Alloy Mesh, 1 × Logic Chip, 4 × Turbine Blade | 20 | 79 |

**Industrial materials.** A deck Sabatier Reactor and a Distillation Tower each use one Storage Matrix and one Isotope Stabilizer. Each integrated line requires both at Mk I, both again at Mk II and two of each at Mk III. Together these parts account for 4 Neutronium, 8 Gold and 4 Plasma Gel per completed line. The [machine bills](src/ShipYard/Scripts/sy_recipes.lua) use at most six distinct parts per purchase so the terminal can display every requirement.

**Deck comparison.** The six lines with matching primary outputs cost 515 raw items to install at half output. One full set of deck units costs 448. The final integrated marks bring cumulative spend to 2,193 against 896 for two sets on deck. See the [raw bills, rates and operating differences](docs/materials.md#production-machinery).

## Propulsion and hull

| Upgrade | Effect |
| --- | --- |
| Fuel injection | Lower diesel consumption |
| High-efficiency motors | Lower electric propulsion draw |
| Advanced propellers | Raise maximum speed only |
| Transmission | Improve acceleration and reverse speed |
| Reinforced hull | Increase maximum durability |
| Composite armor | Reduce damage from collisions and creatures |
| Advanced stabilizers | Improve rough-sea handling beyond the standard stabilizer |

**Conditional upgrade.** [Early player reports](https://steamcommunity.com/app/1783560/discussions/0/564796840407590962/) describe an ice sheet blocking boats. Confirm current behavior and whether there is traversable ice that can reasonably be broken. A map boundary or scripted progression barrier is a reason to leave out the icebreaker bow.

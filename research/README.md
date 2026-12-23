# M0 experiments

These Lua modules are manual experiments for the [isolated lab](../docs/test-environment.md). They are excluded from the normal build. Use the game thread for reflected calls. Results below apply to Steam build 27464364. Keep private checkpoint files outside the checkout.

Copy the research modules together into the Scripts directory of a separate UE4SS development mod. Use `require("boat")` to resolve the live ship. During level streaming, class enumeration can include a second noncolliding placeholder or a locator owned by a static world actor. Wait for the active main-boat locator and check its owner before doing any work.

## Save pairing · #2

[T02 and T06](../planning/playtests.md) cover isolation and recovery. This experiment uses a small marker as the ShipYard payload. It neither edits the native save nor automates purchases.

**Identity.** On the one live `BP_Boat_Barge_C`, take `VoyagePersistentActor.PersistentUniqueId` as a 16-digit hexadecimal string. Require exactly one main hull. The same ID occurred in different worlds. The fresh world's creation time was zero. Neither field identifies a save by itself. After loading, read `VoyageGameStateSubsystem:GetLastSaveSlotName()` and resolve it with `VoyageSaveGame:GetFullSaveGamePath`. The travel slot name was empty on an autosave restore. Bind the hull to the whole immutable saved revision. A filename alone can be reused.

**Repeat.** Use an unused manual slot and call `RequestSaveGame(slot)`, then `RequestAutoSaveGame()` separately. Check each return value and wait for completion, no pending save and a loadable file before capturing. Resolve the actual output path separately for each. From a development Lua script, use a fresh private checkpoint path for every capture.

```lua
local probe = dofile(lab .. "/snapshot.lua")
probe.store(checkpoint, probe.capture(savePath, hullHex, "B"))
-- After a full restart, resolve the current save and vessel again.
local marker, reason = probe.restore(currentPath, currentHullHex, probe.load(checkpoint))
```

| Loaded revision | Observed marker |
| --- | --- |
| Earlier manual slot after rollback | A |
| Later manual slot after exiting and restarting the game | B |
| Autosave after restart | C |
| Byte-identical copy of the earlier file paired with A | A |
| Established world loaded in the same process | None of A, B or C |

Removing the record, truncating the header or payload, changing the schema to SY2, changing the hull, or pairing B with the earlier file all refused restoration. A partial write stays under a temporary name. The experiment stores a full private copy per checkpoint. It is deliberately expensive and unsuitable for every production autosave. A production implementation needs a verified save-completion signal, compact revision matching and recovery across automatic slot rotation. No general mod key/value writer was confirmed in the reflected mod subsystems.

**Migration.** An explicitly new world starts empty. Enroll a known pre-mod save from a backup after checking stock capacity and importing its actual quest and skill state. An absent record alone cannot distinguish that case from lost mod data. Treat unknown provenance as unpaired, suspend refits, and offer restore. A copied pair inherits only its captured revision and diverges on the next save. Reject newer schemas, ambiguous matches and missing hulls. Migrate a supported older schema into a new checkpoint while preserving the old pair.

**Purchase boundary for M1.** Serialize orders per vessel. Before payment, require a verified recovery pair, no pending save, the same hull, berth, quote, current mark, unlocks and carried quantities. Capture exact inventory, connections, contents, capacity and prior mark. Revalidate immediately before changing anything. Apply the parts debit and mark once on the game thread under one order ID. Persist the order ID with its result and publish a new matching pair only after a successful native save and readback. An animation never debits parts. Replaying an ID returns the existing result. If saves can interleave, a debit cannot be reversed or publication fails, lock orders and restore the prior pair before resuming. Do not ship until interrupted and duplicate orders pass T06.

For downgrade, refuse a reduction while actual volume exceeds the target. Move the excess to confirmed free storage, verify conservation, then save again. Otherwise exit, set the failed profile aside and restore the complete matching archive, including mod state. Never clamp contents or apply a fresh empty state over an upgraded ship.

## Diesel tank · #3

Run [diesel.lua](diesel.lua) on the game thread in the disposable Crowded world. Resolve again after each load. The barge's own module returned zero. Its built-in diesel container is attached to the barge in the boat level instance. The six deck tanks have the same class but live in the world level. Wait for registration and cross-check the barge maximum. This name-based level check needs retesting on other builds.

1. Call `inventory()`. The character's weight inventory had 29 occupied slots. Scan to the last occupied index, never the nominal 2,147,483,647 slot limit. Compare `DA_Part_AlloyFrame`, `DA_Part_ConnectorPorts`, `DA_Part_FilteringSystem` and `DA_Part_StorageCylinder` counts against 2, 3, 1 and 1. The standard diesel skill returned true. The lab fixture lacked parts. This experiment made no purchase.
2. With the engine off, call `SetOfferResourcesState(false)` and `SetReceiveResourcesState(false)` on each resolved tank. Require stationary readings. Only in the disposable setup, prepare 850 L in the internal tank. Read resource 16 with `GetResourceAmount` and `GetMaxResourceAmount`. Record deck volumes, capacities and linked fuel cable endpoints by persistent actor and socket.
3. Call `setMark(true)` to set an absolute named bonus. Observed 850/2,000 → 850/2,500 L. Reapplication did not stack. Breaking a deck input connection and reconnecting the same hose using the character returned the six measured socket pairs to their prior endpoints. The six 2,000 L external tanks retained their individual amounts.
4. Save, pair the revision with mark I, return to menu and reload. The native tank read 850/2,000 L until the verified mark was reapplied. After streaming settled it read 850/2,500 L with matching endpoints and external volumes. Never rely on the bonus persisting.
5. At 2,300/2,500 L, `setMark(false)` returned false and 300 L excess. Transferring 150 L into each of two confirmed receivers then removing the bonus yielded 2,000/2,000 L. Seven-tank total stayed 12,940.992697 L. Use the original snapshot to reset test changes including flow flags.

**Load-order risk.** In a separate above-stock save, delayed application allowed about 62 L to move out before pausing. Seven-tank total remained 13,240.992697 L. M1 must restore capacity before transfer or leakage, including with every receiver full. The paired snapshot and safe downgrade are proven separately from that startup requirement.

## Two-way survey · #4

**Recommend an east–west axis at (47, 8.6)**, 40 m north of the initial pin. Treat the location as adjustable. The game's locator positions for Beacon 49 and Lazarus were approximately (337689, 66490) and (695487, −16688) cm. The [map frame](https://gamesomg.com/assets/data/the-last-caretaker-map/index.json) uses 10,000 cm per grid unit with positive Y south.

On the game thread, `require("berth").create(world, false, 86000)` spawns a removable pair of 50 × 4 m collision blocks at X 470000 with a 24 m gap and a top 1 m above mean water. Pass the returned table to `remove` before saving. Use Y 90000 for the original pin. Set the second argument true for a north–south lane.

Run T03 on disposable Pre and Crowded saves. Keep the player clear, lift both anchors and sweep the live barge through the centerline using `K2_SetActorLocationAndRotation` with sweep and teleport enabled. Check the hit result and final position, since a successful call can stop short. Sample ±155, 110, 75, 34 and 0 m along the axis at yaw 0 and 180 degrees. Allow streaming and cable physics to settle before measuring attachment bounds. Never move a placeholder. The engine sweeps only the root, so measure attached collision bounds separately.

| Observation | Result |
| --- | --- |
| Exact pin, established world | Both directions clear. At rest, 18.3 m wide with 2.6 m minimum side clearance. Solar and wind equipment reached about +16.2 m. Fishing equipment reached −19.4 m. |
| Exact pin, fresh world | Stock width about 16.6 m, minimum side clearance 3.4 m. The bay itself cleared. A floating dynamic mesh at about 83 m east blocked the long approach from both sides. North–south had another obstruction about 59 m south. |
| Shifted east–west lane | Both fixtures reached the far end from each direction with no blocking hit on the sampled passes. Keep both ends open, no overhead spans, and no solid threshold below water. |
| Boarding | Five boat ladder bounds reached water level. Typical sideways gap to the proposed quay was 3.9–4.1 m. Provide fixed quay ladders from below the waterline on both sides. A direct step from the ship is unsafe to assume. |

The settled fore–aft collision envelope approached 51.2 m, so allow bow and stern overhang beyond the work section. Exclude deployed anchor and mooring lines from the fixed footprint, but check them separately before departure. Gate orders on the main hull, service-zone position and `AnchorsDropped` with both onboard `VoyageAnchorComponent.AnchorDropped` values settled. These changed with lift/drop despite wave motion. One active main vessel returned after departure, collider removal and reloading a new manual save. The service blocks left no collision. This was a scripted physical survey. Player steering, climbing the finished quays, gyro clearance, powered machinery and dynamic traffic need a playable bay.

## PECO host · #5

Use `local ui = require("engineering")` on the game thread. `ui.open()` returns a view or nil. Call `ui.preview(view)` and `ui.close(view)` on the returned view. The probe adds a read-only, hit-test-invisible label to the live ship screen. A normal PECO app would also need its own desktop command, app layer and focus lifecycle.

On the crowded boat, a single attached terminal owned the displayed widget. Twelve base info modules did not qualify. Detaching the terminal made the probe return nil. After reload it reacquired a new screen instance with the same seven desktop entries. The overlay showed 2,000 L and changed the overlay child count from 7 to 8 and back. Previewing the existing style changed index 2 to 3 and back. This is a reversible preview only.

The probe left shared terminal data alone. The reflected screen can launch an app object. No supported way to register a new per-instance app object with its own command, content and focus handling was verified. With focus acquired by the interaction detector, scripted navigation opened the style app and returned via Back. Selecting Cartridge opened a layer with three entries. Releasing focus closed the layers and cleared controller and terminal focus. Reopening worked. Direct widget key and pointer calls did not reliably select the intended icon. A physical controller was unavailable. Do not treat simulated navigation as a hardware pass.

**Decision.** Plan a PECO-style cabinet backed by the same ship state as the helm indicators. Keep the existing desktop intact. Reconsider a native app if an isolated registration path passes T09 with mouse, keyboard and controller. Keep refitting ashore independent of this decision.

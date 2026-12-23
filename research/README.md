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

The [discovery experiment](#discovery-and-credit) found a native alternative for small integer flags. The [diesel startup experiment](#diesel-startup) verified a vessel-specific mark inside the native save. Prefer that mechanism for marks on this build. Maintain recovery snapshots until interrupted payment and downgrade tests pass.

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

### Diesel startup

**Finding.** The quest subsystem has the saved mark before the built-in tank enters BeginPlay. The tank still reports 0 L at that point. With no hook, the first frame sampled after BeginPlay showed 2,300/2,000 L. Later, ordinary network balancing treated the tank as overfull. The original 62 L observation depended on when we sampled it.

**Fix under test.** Require [restore.lua](restore.lua) once from the lab entry point before loading a world, with diesel.lua and boat.lua alongside. The [UE4SS pre-hook](https://docs.ue4ss.com/v4.0.0/lua-api/global-functions/registerbeginplayprehook.html) checks the boat level, owning barge, persistent hull ID and the current world's versioned diesel mark. At that point the main boat locator can still be unavailable. Set the named bonus on the internal module only. The game restores the contents itself. Do not refill the tank from a second copy or pause the whole network.

For T05/T06 use separate disposable Crowded revisions. Stop consumption, isolate the seven tanks, prepare the stated volumes and use `require("diesel").setMark(true)` before filling above stock. Call `require("restore").record()` once when creating a new marked fixture. Save manually and via autosave. For the delayed control, start a separate session without restore.lua. For the early case, load with the module and check `require("restore").verify()` after streaming. It returns the mark, internal volume, capacity, number of deck tanks and total liters. Check the first frame and later settled readings separately. The first timing comparison used a test integer shared by the one ship in that save. The follow-up used the versioned key including the hull ID.

| Saved internal volume | Six deck tanks, each | Observed after loading | Seven-tank total |
| --- | ---: | --- | ---: |
| 2,300 L, delayed control | 1,840 L | Stock limit, −20 L/s during balancing | 13,340 L |
| 2,300 L, early restoration | 1,840 L | All at 92%, zero transfer, including a cold autosave load | 13,340 L |
| 2,300 L, early restoration | 2,000 L | First sample 2,300 L, then fuel moved into the ship | 14,300 L |
| 2,300 L, early restoration | 1,700 L | First sample 2,300 L, then fuel moved into deck tanks | 12,500 L |
| 2,500 L, early restoration | 2,000 L | All tanks full, zero transfer | 14,500 L |

The stock control with all six receivers full also retained 14,300 L in the observed interval, although the built-in tank reported an invalid 2,300/2,000 L. A closed test flow state did not reliably persist through load. Preserve normal equalization after correct initialization.

**Isolation.** Switching back to the established stock slot and the fresh unmodified world returned mark 0 and 2,000 L capacity in both. The marked manual slot still had 2,300/2,500 L. A new marked copy of Pre with no deck receivers also preserved 2,300/2,500 L and rejected a duplicate record. Wait for the boat module registry to settle before calling verify. It correctly refused incomplete registration during loading.

Verify capacity and amount in production and suspend refits if confirmation fails. Test missing marks, other capacity mods and game updates separately. This lab hook has no payment, recovery UI or automatic rollback.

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

### Spawn clearance

At Sanctuary Dock 37, a 20 m sphere using the `TrashSpawner` profile at the dock center hit level geometry. The moving `BP_OceanTrashSpawner_C` reported a 20 m empty radius and 100 m water depth requirement. Its native `GenerateLocation` returned no candidates in a 50 × 24 m rectangle at the dock in 600 attempts, with 151 valid elsewhere. No shared dock exclusion switch was identified. `VoyageSafeZone` is a UI widget.

**T03 follow-up.** On a disposable Pre world, move the player to the revised site, wait for the spawner to follow and run `require("approach").compare(2000)` on the game thread. This exercises the game's location generator without spawning items. The [probe](approach.lua) temporarily adds real collision, then removes it. Each cell below counts candidates inside the 310 × 24 m lane, including the central 50 m bay. Each layout received 2,000 attempts per run.

| Layout | First run | Repeat | Repeat inside central bay |
| --- | ---: | ---: | ---: |
| Open water | 231 | 74 | 7 |
| Quays only | 123 | 40 | 0 |
| Quays plus 20 guide piles | 0 | 0 | 0 |
| All geometry removed | 212 | 70 | 17 |

The repeat still returned 536 valid positions outside the protected lane with the piles present. Crowded returned no valid open-water control at that moment, so exclude its spawn counts. Both hulls cleared the guided lane in both directions in root sweeps. For that test call `approach.addPiles(world, walls)` after creating the quays and remove the combined list. The piles are 1 m square, 14.5 m off center, spaced every 25 m from 48 to 148 m either side of the center. They reach 11 m below the surface. Test visible, lit guides in the playable prototype. Check turning and side access before adopting the full length.

**Sharks.** The ordinary shark spawn location followed the player at both sites. Its entry specified a 100 m blocking check, 100 m minimum camera distance and 10 m underwater offset. The nearby regional spawn location also included ram and laser sharks. These values suggest geometry can discourage new spawns. They establish no guarantee against spawning or pursuit. The experiment sampled trash only. The earlier floating obstruction's origin is unknown.

**Decision.** Keep the shifted location. Use the structure's collision to reduce new debris. Check for an obstructed lane on arrival, warn the player and leave both exits usable. Never delete salvage, displace a player's build, disable regional spawners or add an invisible barrier. Test drift, pursuit and late streaming separately.

## PECO host · #5

Use `local ui = require("engineering")` on the game thread. `ui.open()` returns a view or nil. Call `ui.preview(view)` and `ui.close(view)` on the returned view. The probe adds a read-only, hit-test-invisible label to the live ship screen. A normal PECO app would also need its own desktop command, app layer and focus lifecycle.

On the crowded boat, a single attached terminal owned the displayed widget. Twelve base info modules did not qualify. Detaching the terminal made the probe return nil. After reload it reacquired a new screen instance with the same seven desktop entries. The overlay showed 2,000 L and changed the overlay child count from 7 to 8 and back. Previewing the existing style changed index 2 to 3 and back. This is a reversible preview only.

The probe left shared terminal data alone. The reflected screen can launch an app object. No supported way to register a new per-instance app object with its own command, content and focus handling was verified. With focus acquired by the interaction detector, scripted navigation opened the style app and returned via Back. Selecting Cartridge opened a layer with three entries. Releasing focus closed the layers and cleared controller and terminal focus. Reopening worked. Direct widget key and pointer calls did not reliably select the intended icon. A physical controller was unavailable. Do not treat simulated navigation as a hardware pass.

### Native Engineering command

**Revised decision.** Prefer the existing ship desktop. Reserve the cabinet for a missing or incompatible terminal. Installing a per-instance command **before** terminal BeginPlay gave PECO an eighth icon. Adding it after startup left seven even though the system app could enumerate the extra command. The upper-level action field on the command data assets was empty on this build. The usable launch action is nested in the command struct.

For T09, copy [desktop.lua](desktop.lua), [engineering.lua](engineering.lua), [boat.lua](boat.lua) and [diesel.lua](diesel.lua) to the lab mod and call `require("desktop")` once during mod startup. Load a powered ship, interact with PECO, select Engineering, then confirm to dismiss. Use a new session without the module to disable it. Never load this experiment on a live save.

The [pre-BeginPlay hook](https://docs.ue4ss.com/v4.0.0/lua-api/global-functions/registerbeginplayprehook.html) checks for the built-in terminal attached to the barge, then creates a local launch action and message app in `TerminalDynamicCommands`. It skips an occupied array to avoid replacing other extensions. PECO builds and navigates the icon and clones the app on launch. Refresh only the matching active message window. The underlying panel is a read-only message, with capacity, rate, aggregate deck stores and anchor state. Deck totals include attached diesel tanks regardless of hose connection.

- On a cold launch in Crowded, focus via the character interaction detector, use `home:FocusNavigation(home:FindIcon(FName("Engineering")))` and `screen:HandleNavigationInputK2(1)`. The native dialog opened. Its live readings showed 1,773.5/2,000 L, then 1,783.5/2,500 L at +20 L/s during an enabled-flow test. Deck totals fell by 10 L. Removing the temporary bonus returned the display to 1,773.5/2,000 L after balancing.
- Confirmation via `screen:GetTopDialog():HandleNavigationInputK2(1)` closed the layer and retained icon focus. Back alone left this native message open. Afterward Cartridge showed three entries, launched the rendered PECO Athletics start screen and returned through the grid to the desktop with Back. Style opened and closed, and release restored character focus.
- On Pre, the unpowered ship still registered one command and eight icons. The shore terminal had no extra command and seven icons. Both worlds used the shared stock asset unchanged.
- Rendered at 1600 × 900 after a fresh launch with the restore and discovery modules enabled. The Engineering window showed 2,300/2,500 L, 200 L free, zero net flow, six deck tanks at 11,040/12,000 L and anchor down. The window's status and progress bar both showed 92% internal fill. Confirm returned to Engineering. Release cleared both focus flags. Inspect these values in the rendered game because the native message window normally shows line count and message progress.
- T09 remains open for physical input. Calling the pointer event directly failed to launch the selected icon. A gamepad was unavailable. Verify actual mouse, keyboard, controller, dialog dismissal and gameplay controls. A dedicated interactive layer for Appearance is still future work.

## Discovery and credit

[Issue #6](https://github.com/Janglinator/tlc-shipyard/issues/6) · [Back in Service](../README.md#back-in-service) · [T02](../planning/playtests.md#t02) · [T07](../planning/playtests.md#t07)

**Trigger.** On this build, visiting Sanctuary Dock 37 and visiting Navigation Beacon 49 both produced locator flags of 9. Repairing and charging the tower left the quest hidden. Switching on the uplink changed `BP_Uplink_Tower_V2_C.UplinkActivated` to true while the beacon flags stayed at 9. Match the tower within 30 m horizontally of the Beacon 49 locator. The activation test used scripted travel, module repair, charge and the tower's switch on a disposable new world. The story quest was still unavailable, isolating the switch as the trigger.

**Existing saves.** Query `IsQuestsCompletedIdGameProgress` for `DA_Quest_New_Main_Signals_From_Silence` before looking for a streamed tower. The established world returned true away from the beacon. Its fifth task, *Activate the Relay*, had positive progress at zero-based index 4. In a separate lab world, use the native task calls in order to prepare two saves with story status 4 (in progress). With only the first four tasks done, the intro waited. With the fifth done and story completion still false, the intro started on load. These were scripted test saves. Recheck the task identity after game updates.

### Repeat the experiment

1. Put [discovery.lua](discovery.lua) and [watch.lua](watch.lua) together in the separate development mod. Add `require("watch")` once in its entry point. This **writes quest state** on eligible worlds. Use only disposable copies. The watcher queues a game-thread check every half second until the world is ready and the quest is active or complete.
2. Follow T02. From a game-thread callback use `local d = require("discovery")` and `print(d.inspect())`. This counts the native active quests named `DA_Quest_ShipYard_M0` and registered virtual locators keyed `8_SHIPYARD_SHIPYARD_M0` without starting anything. Repeat after `local phase, credit, quest = d.sync()`. The counts should stay the same.
3. Save the active test in a fresh slot. Return to the menu, reload it twice, then test an autosave across a process restart. To simulate commissioning, get the current active object from `d.sync()` again, call `d.finish(quest)` twice and save to a separate slot. The first call succeeded and the repeat returned false. Load that slot, the older world and the pre-beacon fixture in turn.

| Observation | Saved stage | Active quests | Registered markers |
| --- | ---: | ---: | ---: |
| Starting dock, visit, or charged but inactive beacon | 0 | 0 | 0 |
| Switch activated during play | 1 | 1 | 1 |
| Active manual save on both reloads | 1 | 1 | 1 |
| Active autosave after restart | 1 | 1 | 1 |
| Existing world with *Signals From Silence* complete on first eligible load | 1 | 1 | 1 |
| Dismissed via AbandonQuest and reloaded | 3 | 0 | 0 |
| Explicitly accepted again using d.resume() | 1 | 1 | 1 |
| Completed intro, including after reload | 2 | 0 | 0 |
| Return to the unmodified pre-beacon slot | 0 | 0 | 0 |

**Map.** Registration alone gave a false positive. The first version produced one locator and no visible marker. The visibility fields use bit masks. Setting the Always bit (mask 1) on the icon, name, distance and map produced a single visible ShipYard diamond at (47, 8.6) in the game's map overlay. Verify the overlay after loading, including when the map was closed during registration. Dismiss the quest and check that the indicator disappears. The virtual pin uses the game's default symbol and leaves the visited area alone.

**Lifetime.** A temporary quest with only an outer disappeared from the active list after garbage collection. Store an explicit reference in this world's quest registry under its unique primary asset ID. On a marked save, status 4 sometimes loaded without a corresponding active runtime entry. Check the active list independently and enroll only if absent. For a regression test, force a collection in the lab after sync, wait a frame and recheck both counts. Save, reload, sync twice and finish once. This method is for the taskless probe. A packaged quest with repair objectives must also preserve individual task progress.

**Dismissal.** The quest subsystem saves the integer `ShipYard.M0.Intro`. The watcher listens for a successful native `AbandonQuest` for this exact quest, removes its pin and records stage 3. Call `d.resume()` to simulate explicit reacceptance. It rejects another resume once active or complete. The final player-facing location of that action is open. The test quest awards nothing. Test payment and reward replay separately once those exist.

### Challenge evidence

Read the distinct [candidate quests](../progression.md#candidate-quest-list) from the loaded world. Count each completed asset once, regardless of scan count. The established save predated ShipYard.

| Quest | Asset name | Established save | Counted |
| --- | --- | --- | --- |
| MOSES Field Reserve Program | `DA_Quest_CU5_5_WayofFluids` | Available (1) | No |
| Local Transfer Gate | `DA_Quest_CU8_Player_Portal` | Available (1) | No |
| Salvage Gyro — Lost Blueprints | `DA_Quest_CU4_Gyro_Lost_Blueprints` | Completed (6) | Yes |
| Ugly Work | `DA_Quest_CU5_Dumpster` | In progress (4) | No |

The fresh world yielded zero credits and the older world one, giving purchase ceilings of 2 and 3. The alternate *A Place to Land* also has a distinct asset, `DA_Quest_CU5_GyroBoatExtension`, and is excluded. Only the gyro quest had a positive completion sample. Finish the other three in multiple orders and check an all-complete save before relying on the full T07 progression.

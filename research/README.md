# M0 experiments

These Lua modules are manual experiments for the [isolated lab](../docs/test-environment.md). They are excluded from the normal build. Use the game thread for reflected calls. Results below apply to Steam build 27464364. Keep private checkpoint files outside the checkout.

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

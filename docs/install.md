# ShipYard 0.5.0-m5 · Private release candidate

**Hold for testing.** This build changes inventory, ship capacities, fixtures, health and world progression. Use a disposable Windows profile and a copied game. Keep normal Steam saves and cloud sync out of the test. There is no safe in-place downgrade.

## Before loading any world

1. Exit the game. Archive the entire matching `Saved\SaveGames` tree, account files and any paired mod data. The normal profile is under `%LOCALAPPDATA%\Voyage`. Store the backup outside the active profile and sync directories. Keep the previous package and matching loader. Compare filenames and SHA-256 hashes of **every** copied file before proceeding.
2. Use Windows x64 Steam build 27464364 of The Last Caretaker, UE 5.8.2, with UE4SS 4.0.0. Follow [the isolated setup](https://github.com/Janglinator/tlc-shipyard/blob/main/docs/test-environment.md) through loader installation. Use this ZIP for the mod step. Keep the bundled mods disabled on the test copy. No other gameplay mod combination is certified.
3. Extract into a new staging folder. Compare the archive digest against the candidate record and verify SHA256SUMS there. The revision in revision.txt identifies the source. Copy just the ShipYard folder into `Voyage\Binaries\Win64\ue4ss\Mods` under the copied game root. Check for `ShipYard\enabled.txt` and `ShipYard\Scripts\main.lua` directly below Mods. Move any old ShipYard folder completely outside Mods first.
4. Launch the copy with a separate `-UserDir` as described in the setup. Check the executable path, the new profile location and exactly one `[ShipYard] 0.5.0-m5 ready` in `ue4ss\UE4SS.log`. If any check fails, exit before loading. Repeat on a second launch.

## Existing worlds

For M4 0.4.0-m4, replace the entire mod folder while closed. Keep its corresponding save tree together. Schema 1 uses world quest variables and persistent hull IDs. Unpurchased handling flags default to zero. Compare the fuel network total, storage marks, installed machines, wiring, paint and armor choices before saving in a **new** slot. Expect connected tanks to equalize normally. A pending order or unexpected schema suspends purchases. Return to the last good backup instead of editing quest variables. Other versions are unverified.

After Beacon 49, find the facility at (47, 8.6). Bring the whole main hull inside and lower both anchors. Check the maintenance displays for offline equipment. Browse any of the six levels at Yard Operations, including its unlocks, parts and quest requirements. At Ship Engineering, select a system on the left and an order on the right. Review and confirm in the center. The four propulsion options and three hull options appear under Handling from yard level 3. At PECO open Engineering → Appearance for armor plates. The original powered stabilizer is required for advanced damping.

After learning Durapack, choose Cargo at Ship Engineering. Earlier cargo installations keep their paid upgrades and contents. The [mark shown](economy.md#integrated-cargo-hold) may change to match the yard level that unlocks it. The cabin entrance and workshop bulkhead hatches open one saved inventory. Proximity controls nearby crafting access. Check the opposite face if a wall is occupied. If the game reports a missing hold, wait for the vessel to finish loading. If the warning persists, stop before saving and restore the matching backup.

## Recovery drill

- **Stop before disabling or changing versions.** Exit and archive the entire current profile separately. If diesel reads 2,300 / 2,500 L, the original 2,000 L store cannot hold 300 L. Even emptying a tank cannot remove paid outlets, wiring, hull health, world objects or quest progress safely. Never open that world without the matching mod.
- **Recover an upgraded world.** Keep the matching package enabled. Move the failed profile outside the active directory. Restore a fresh copy of the complete known-good upgraded backup to the original profile path. Verify its file hashes, then load the corresponding slot. Check 2,300 / 2,500 L with transfers isolated, or check that the entire network total agrees. Verify marks, anchors, attachments and inventory before saving. Stop on any mismatch.
- **Return to the base game.** With the game closed, store both the upgraded profile and its mod elsewhere. Restore a verified clean pre-mod profile in a vacant directory. Verify zero ShipYard startup lines on a fresh launch. Only then load its original save. Rolling back reverts all progress after the snapshot. To resume the upgraded timeline, restore its exact package and whole profile together. Never combine individual slots.

Avoid simultaneous changes to PECO, the main ship, storage, health, fuel consumption, running gear or save hooks. Unknown engine or rotor settings can prevent installation. The reserve only governs ShipYard consumers. Generation approximates ambient weather. Physical controllers, natural storms, long sessions and full campaign pacing need further verification. See [candidate evidence](https://github.com/Janglinator/tlc-shipyard/blob/main/docs/m5.md).

# Playing a balance test

[Player checklist](../planning/fieldwork.md) · [Test cases](../planning/playtests.md) · [Build and recovery](install.md)

Use the first two sections for ordinary play. Keep the initial attempt blind. Play as you would without the mod, including skipping a purchase. The most helpful notes are what you expected, the first thing you tried, where you lost time, and why you kept or retired an item. Keep stress tests on separate saves.

### Offline log

Run `node tools/fieldbook.mjs` from the repository to build `dist/ShipYard-Playtest.html`. Open it in a browser on either computer. The log has no network access and uses browser storage when available. Save each session with **Export log**. Use **Open log** to resume from that JSON file on another computer. **Save report** writes readable text. Print also includes all sections. Browser storage for local files varies, so keep the exported file. Flag deviations and give skipped cases a reason. Done means observed and satisfactory.

**Read automatic field notes** opens a local CSV in a separate viewer. Select a load by UTC start time to see changes in active minutes and seconds. Copy relevant values into your observations. The viewer does not merge sessions, mark tests complete or include the CSV in the export.

### Prepared saves

Open **ShipYard Playtest** from Steam or the desktop. Both shortcuts use the same isolated installation. Every launch loads **Powered berth - Rivet & refits** with the yard online and Diesel Mk I fitted. This starting save is separate from the eight manual slots. Relaunch to return to the berth. Choose **Load Game** for the other scenarios or to resume your own progress. The prepared saves use staged resources and progression.

| Slot | Load Game title | What to test |
| --- | --- | --- |
| 0 | Moonpool - dive services | Start near the aft stairs. Walk down to the anchor lever and turn left for the [diving well](moonpool.md), heal station, submerged outlet and 900 m sonar. |
| 1 | Offline yard - repairs & power | Diagnose the three faults, charge the starter and switch on the yard. |
| 2 | Level 6 - storage orders | Start at Engineering with all six yard levels open and no ship storage upgrades. |
| 3 | PECO - plumbing & reserves | Check the nine Mk I stores, wall sockets, reels and reserve controls before adding machines. |
| 4 | Machinery & wireless power | Test nine Mk I machines and wireless power, or take baseline handling measurements. |
| 5 | Ship handling & armor | Compare the same equipment with all seven handling orders installed. |
| 6 | All upgrades - loaded ship | Check access and transfers on the crowded ship. Two gas cables crossed the room footprint. Their 8 m and 12 m runs were returned to the backpack. |
| 7 | All upgrades - empty ship | Rebuild the deck with loose cargo and player builds cleared. The engine cylinders, stabilizer and integrated fittings remain. |

Slots 6 and 7 include **all 107 finite orders** at yard level 6. Both have Cargo Mk VI (1,200 kg), the moonpool, dive power, healing and sonar Mk III. Solar and wind start on. Other machines and wireless start off. Use **Build → Shipyard** to place the purchased fittings. The archived versions of this pair had 101 orders and predated [the room](https://github.com/Janglinator/tlc-shipyard/issues/65).

On a new save, stand at the wheel facing the bow and look right, above the clock. Check diesel and battery on the starboard **Internal Storage** monitor. Take the wheel, switch cameras and leave the wheel. The storage list should stay on the monitor throughout. Use **PECO → Engineering → Overview → Bridge display → Set** to switch between **Detailed** and **Compact**. Check that the preference survives a reload and that newly installed stores appear.

For [#67](https://github.com/Janglinator/tlc-shipyard/issues/67), buy **High flow** for one resource at level 2. Expect one entry for that resource under **Build → Shipyard → Wall sockets**. Place the socket, transfer through it and check the ship's integrated storage in PECO and on the bridge. Disconnect the lead before moving the socket. Confirm other resources stay locked until purchased. On an older save with a pair already installed, check both leads reconnect and Build still lists the resource once.

For [#62](https://github.com/Janglinator/tlc-shipyard/issues/62), press **B** aboard the ship. Choose **Shipyard** and try a wall socket with its purchased reel, the Universal node, the wireless transmitter and the service step. Aim within 3 m on the main hull. Left-click to place or right-click to cancel. The step uses forward deck stations. Verify that PECO reports the new wireless coverage. Older wireless purchases retain the cabin-door origin until moved.

For [#59](https://github.com/Janglinator/tlc-shipyard/issues/59) and [#61](https://github.com/Janglinator/tlc-shipyard/issues/61), walk the same route on each ship after loading. Record any warnings, recurring pauses and where they occur.

- Check all nine stores on **PECO → Engineering → Storage** against the symbols and colors on Trunk B in the workshop and Trunk A beside the cabin. Expect nine sockets per bank and no extra side outlets. With other consumers isolated, draw diesel and power from each bank in turn. Compare PECO changes with the amounts received. Check the original factory fittings too.
- Look through the engine room grating. Toggle a tank shell in **Appearance** and check the same socket, stored amount and capacity again. The shell should offer no dismantle action and the deck should remain free of ShipYard barrels. Leave player-built tanks in place.
- Check both hatch lids from straight on and at an angle. Each should show the same capacity. Look up the cargo mark in **Overview**. Check the machinery controls beside the engine room door on the starboard bulkhead, including the workshop side near the lower hatch. Switch a line and compare its state with **Machinery** in PECO.

**All eight manual slots are occupied with the full set.** For an ordinary campaign, choose **New Game**. If you need space, check that slot 0 still says **Moonpool - dive services** and has its backup before reusing it. Continue saving in that slot and look for its native title on subsequent loads. To restore a prepared test, close the game, back up any progress and copy the matching reference back under the original numbered filename. Restoring the previous powered berth copy to slot 0 also restores its title.

The [optional Scenarios helper](../tools/Scenarios/Scripts/main.lua) names the menu row and details panel. The game identifies a manual save by its numbered filename. Renaming that file would break slot lookup. This helper reads the files and changes only the displayed text. If a save changes, its original test name disappears when the menu reopens. Removing the helper's `enabled.txt` restores native labels.

For a separate test host, prepare your own eight manual slots in the order shown. With the game closed, keep a copy of each and the powered berth under `ShipYardLab/Playtest/Scenarios` alongside the isolated `Profile` folder. Use each exact title above and the `.sav` extension. The launcher uses a separate `Profile/Saved/SaveGames/ShipYardStart.sav` copy of the powered berth. Install the helper as a separate UE4SS mod with an empty `enabled.txt` on a test host. It accepts only the isolated playtest path and its disposable validation counterpart `ShipYardLab/M5names`. The helper, launcher and saves are excluded from the release package.

### Optional event recording

The development helper in [tools/FieldNotes](../tools/FieldNotes/Scripts/main.lua) is separate from ShipYard. Use it only in the isolated Windows playtest installation. With the game closed, copy the FieldNotes folder next to ShipYard under the test copy's UE4SS Mods, add an empty `enabled.txt` file under FieldNotes and create an empty `FieldNotes.on` in the playtest profile's Saved directory. Rename the flag to `FieldNotes.off` to stop recording. Removing the flag preserves existing notes. For a clean performance baseline, disable the helper mod too.

The observer checks the configured save root, waits for a playing world and samples every two seconds. It reads quest and hull variables, never changes gameplay, and appends only to `Saved/FieldNotes.csv`. No saves, names, account IDs, vessel IDs or exact coordinates are exported. Store test records privately. The permitted directory suffixes are `ShipYardLab/Playtest/Profile` and the disposable validation profile `ShipYardLab/M5retest/Profile`. A missing file or disabled observer does not stop play. Check for a new row at the start of a session.

- Each **load** starts a new segment. The load counter restarts with the process. Identify the segment by its UTC start, fixture and level. Exclude short transition segments with missing vessel data, the automatically loaded berth, prepared ships, time spent deliberately replaying a failure and setup. The CSV cannot tell which slot you meant to test.
- **active_s** measures game seconds from the first sample of the segment at normal time scale. A game pause freezes the clock. Rows are written on changes and after 60 quiet game seconds. For cumulative minutes, add active durations of selected segments plus the current event time, then divide by 60. Note your finishing time before leaving. The last row may miss up to a minute. Avoid counting the same segment twice.
- **near** means within 100 m of the yard center. The visit ends outside 150 m. Passing through can count as a visit. **intro** records quest state, **level** the paid yard level, **charge** a band, and repair flags indicate readiness. Commissioned older worlds count as ready. Challenge columns represent completion credit. An already completed quest on load has no observable completion time.
- The remaining columns show each installed storage and machine mark and the ownership flags for handling, distribution and reels. Blank means unavailable. A snapshot on load, boat visibility change or earlier save is never evidence of a purchase. Events inside one sample can merge. The helper records no raw inventory, hose placement, reason for a trip or deck equipment decisions. Add those in the checklist.

For the first trip, take the elapsed time at arrival, diagnosis and the first paid mark. Separate the sailing, walking, parts collection, crafting and quote time. Record both first refit and first diesel refit if they differ. Note your starting materials and what you had to source. A faster trip with existing stock should stay separate from a new player's gathering time.

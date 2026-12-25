# Playing a balance test

[Player checklist](../planning/fieldwork.md) · [Test cases](../planning/playtests.md) · [Build and recovery](install.md)

Use the first two sections for ordinary play. Keep the initial attempt blind. Play as you would without the mod, including skipping a purchase. The most helpful notes are what you expected, the first thing you tried, where you lost time, and why you kept or retired an item. Keep stress tests on separate saves.

### Offline log

Run `node tools/fieldbook.mjs` from the repository to build `dist/ShipYard-Playtest.html`. Open it in a browser on either computer. The log has no network access and uses browser storage when available. Save each session with **Export log**. Use **Open log** to resume from that JSON file on another computer. **Save report** writes readable text. Print also includes all sections. Browser storage for local files varies, so keep the exported file. Flag deviations and give skipped cases a reason. Done means observed and satisfactory.

**Read automatic field notes** opens a local CSV in a separate viewer. Select a load by UTC start time to see changes in active minutes and seconds. Copy relevant values into your observations. The viewer does not merge sessions, mark tests complete or include the CSV in the export.

### Optional event recording

The development helper in [tools/FieldNotes](../tools/FieldNotes/Scripts/main.lua) is separate from ShipYard. Use it only in the isolated Windows playtest installation. With the game closed, copy the FieldNotes folder next to ShipYard under the test copy's UE4SS Mods, add an empty `enabled.txt` file under FieldNotes and create an empty `FieldNotes.on` in the playtest profile's Saved directory. Rename the flag to `FieldNotes.off` to stop recording. Removing the flag preserves existing notes. For a clean performance baseline, disable the helper mod too.

The observer checks the configured save root, waits for a playing world and samples every two seconds. It reads quest and hull variables, never changes gameplay, and appends only to `Saved/FieldNotes.csv`. No saves, names, account IDs, vessel IDs or exact coordinates are exported. Store test records privately. The permitted directory suffixes are `ShipYardLab/Playtest/Profile` and the disposable validation profile `ShipYardLab/M5retest/Profile`. A missing file or disabled observer does not stop play. Check for a new row at the start of a session.

- Each **load** starts a new segment. The load counter restarts with the process. Identify the segment by its UTC start, fixture and level. Exclude short transition segments with missing vessel data, the automatically loaded berth, prepared ships, time spent deliberately replaying a failure and setup. The CSV cannot tell which slot you meant to test.
- **active_s** measures game seconds from the first sample of the segment at normal time scale. A game pause freezes the clock. Rows are written on changes and after 60 quiet game seconds. For cumulative minutes, add active durations of selected segments plus the current event time, then divide by 60. Note your finishing time before leaving. The last row may miss up to a minute. Avoid counting the same segment twice.
- **near** means within 100 m of the yard center. The visit ends outside 150 m. Passing through can count as a visit. **intro** records quest state, **level** the paid yard level, **charge** a band, and repair flags indicate readiness. Commissioned older worlds count as ready. Challenge columns represent completion credit. An already completed quest on load has no observable completion time.
- The remaining columns show each installed storage and machine mark and the ownership flags for handling, distribution and reels. Blank means unavailable. A snapshot on load, boat visibility change or earlier save is never evidence of a purchase. Events inside one sample can merge. The helper records no raw inventory, hose placement, reason for a trip or deck equipment decisions. Add those in the checklist.

For the first trip, take the elapsed time at arrival, diagnosis and the first paid mark. Separate the sailing, walking, parts collection, crafting and quote time. Record both first refit and first diesel refit if they differ. Note your starting materials and what you had to source. A faster trip with existing stock should stay separate from a new player's gathering time.

# ShipYard playtests

For M5 player sessions, use the [playtest log](fieldwork.md) and [offline recording instructions](../docs/field-notes.md). The [candidate results](../docs/rc51.md) distinguish scripted checks from hands-on work.

Use these IDs in GitHub issues. Start with [T01 on an isolated copy](../docs/test-environment.md) for each target build. For the first playable refit, run T02 through T06 in order, then repeat from a save that already activated Beacon 49. Record a separate result for each variant.

## T01

**Prepared saves on the playtest host.** In PowerShell, run `& "$env:LOCALAPPDATA\ShipYardLab\Playtest\ShipYard Playtest.exe" --check` for a file check without starting the game. Launch from Steam and the desktop in separate runs. Both should start at **Powered berth - Rivet & refits** and offer the same [eight manual saves](../docs/field-notes.md#prepared-saves) in Load Game. Compare each title with the focused details panel and load each on disposable copies. Slots 6 and 7 should have all 107 finite orders, including the room and dive services.

Replace slot 0 with a new campaign in the disposable profile. Reopen the menu and check that its native title returns. Restore the older powered berth copy, then **Moonpool - dive services**. Only exact matches should keep their test names. Leave autosaves, personal campaigns and empty slots unchanged.

**Build, install and disable.** Record the game build, mod revision, loader, other mods and settings. In an isolated test profile, prepare disposable copies of a pre-beacon save, a post-beacon save and a crowded vessel. Keep untouched originals and a clean pre-install restore point outside the test profile.

Build the package from the recorded revision, install it, launch twice and check the logs. Disable it, restore the clean fixture with its matching state files and launch again. Expect one active copy when enabled and normal base-game behavior when disabled. Test removal from an upgraded save separately in T06.

## T02

**Discovery and save isolation.** Visit the starting dock and Beacon 49 before activation. Activate the relay, reload twice, then switch between the pre-beacon and post-beacon fixtures. Also load a save with [Back in Service](../README.md#back-in-service) already completed.

Expect no early quest, one immediate quest and marker on activation or first eligible load, and no duplicates, replayed rewards or progress leaking across saves. Credit completed repairs and earlier qualifying quests.

Compare saves immediately before and after the final relay task with the story quest still active. Abandon the optional introduction, reload, accept again and finish. The discovered yard keeps one map diamond at (47, 8.6) throughout. Dismissal and completion leave no active introduction.

## T03

**Location and berth.** Verify that both approaches are free of guide piles and buoys. Check for drifting objects in the wider channel. Repeat with existing debris, sharks and a blocked approach. Verify that the yard leaves existing actors alone and the player can always leave. Survey both approaches near grid (47, 8.6) with a stock vessel, then a wide build with a gyro deck, tall equipment and under-hull attachments. Enter from both ends with the yard dark and powered. Try a skimmer, an unanchored ship and a correctly anchored main hull in waves.

**Off-center refit.** Leave the bow or stern a metre beyond a quay end. Check the reason shown and confirm no parts are taken. Bring the full hull inside, anchor close to either quay and repeat at an angle of about 20°. Once both anchors settle, expect Ready in either direction. Check both review and payment, then watch the near side arms fold in and the far side reach across. Record direction, angle, distance from the quay and any tools that miss the hull, cross a ladder or pass through equipment. Repeat with the opposite quay. Compare with the [scripted berth checks](../tools/test-berth.lua).

**Guidance.** Keep an order open as the ship moves. Check the bow arrow, heading and offsets against the view from the quay. Confirm that the crossed boundary turns red and its clearance goes negative. The ship and bay should stay on the glass. Check the transition through anchor and motion warnings to Calibrated / Ready. Compare with Review availability on an otherwise eligible order and the [guidance checks](../tools/test-guidance.lua).

Inspect the roof, side walls and both lit portals from the sea. Compare the approach, trusses, walkways and lighting with Sanctuary Dock 37. Check the red emergency lights and cool white work lights from the deck and both quays. Look for gaps, placeholder materials, unreadable panels or equipment passing through the beams. Leave the area and reload nearby. Check for duplicate structures and stalls on both a cold load and a normal approach.

Look along the deck at the wall under the west stairs with the green route lights on. Check both sides of the partition and the bases of the gallery and rooftop walls. Expect continuous contact at floor ribs and recesses. Walk through doorways and vents to check that the trim leaves them clear.

Swim against the underwater returns, both inner faces and the underside. Check collision in both directions at the side walls, door jambs, equipment, railings and roof openings. With the inspection camera off, walk up both sets of stairs, cross the galleries, search the maintenance recesses and return through the other wing. Inspect pipe joints, lamps and hoists from below. Place a solar blueprint inside the yellow roof boundary, save and reload. Check attachment, placement conflicts and clear walking space.

Compare environmental text and recoverable objects with Dock 37. Check the amber, red and green approach lights against the lane and berth readings at the terminals. Look for loose materials, dismantlable objects and a higher-value find off the main route. Break a crate, collect items, save and reload. Cross the 900 m teardown boundary and return. Check that the remaining items keep their IDs, quantities and support surfaces. Leave a placement occupied, clear it later and check for a single spawn. Confirm a different world has its own stock.

On a fresh world, walk through the receiving bay, dispatch, both galleries and the rooftop workshop. Check each vent from both ends. Look at the screens from the chairs and at the shelves from the side. Check that the checkpoint touches its backing, the healing station sits on the floor and the supplies rest on the bench. Use the equipment, wire the recycler to the workshop battery and inspect the damaged generators. Save and reload after moving or dismantling items. Verify that the damage, charge and remaining contents persist.

In an isolated build with an inspection camera, fly through the yard, pause and resume, allow the HUD to fade, toggle back and check movement and UI recovery. Also change maps in flight. Record elapsed time, errors, build and whether a remote client was connected.

During high waves, check both lower rooms and the quay. Expect a dry floor while waves remain visible in the lane and at the ends of the ramps. Leave far enough to unload the yard and return. Verify both wings stay dry and the four ramps remain swimmable.

Expect clear passage, four usable boarding ramps and access to both [yard terminals](../progression.md#two-terminals-ashore). Only the anchored main vessel qualifies for refits. Confirm that loss of power and closing the menu never trap the ship.

## T04

**Maintenance readings.** On an offline copy, read the level 1 plan at Yard Operations and compare it with Ship Engineering, Rivet and the starter displays. Check each fault in isolation. Expect a red **Offline** next to the failing unit, **Ready** for an intact unit before power and **Online** after startup. Check the words without relying on color. Log any disagreement, clipped labels, direct advice about tools or passages, or step-by-step repair instructions. Keep native repair costs visible on the wrench.

**Repairs and manual power.** Start offline. Check both switch room doors and the shutters at recovery, reclaim, the pump lab and rooftop stores. Follow the green lights behind the west machinery to the switch room. Walk the passage in reverse. Equip the wrench from **T**.

- Approach **01 Rivet** from the channel side on foot. Aim at the sparks on his lowered head. Check for the native **Rivet** repair card, task and action, with no separate yellow station for him. Try missing materials, interrupt the repair and reload. Finish the repair and check that sparks stop while the lens stays dark. Load saves with partial and completed repairs from the old cabinet. Check progress and verify that the old cabinet is gone. After startup, walk through the space where Rivet’s head was and check for lingering collision or repair prompts.
- Fix the **02 Engineering** cabinet on the quay and the damaged **03 Outlet** in the switch room. The wrench must name Ship Engineering correctly and a real navigation array must keep its original name. Record native durability, repair time, materials and electricity. Expect 4 Iron, 2 Copper and 2 Plastic each for Rivet and Engineering, and 4 Iron for the switch. Compare the screen to the three units. Expect no cable draw before the last repair. Rivet must stay limp and the lever must stay locked.

- Check for zero charge in daylight with an unwired socket. Expect **Open** at the inlet and **Interlocked** while a unit is damaged. After all repairs, connect an empty source to the blue inlet with a standard cable and look for **Connected** and **No supply**. Repeat with a charged battery, then with a working source through an extender. Log the gauge and source readings with other loads isolated. Check that the illuminated fill follows the needle, the pitch climbs only under load and the bar turns green at full charge.
- Start the cable at the wall, then repeat starting at the source. In both cases, watch for pulses toward the wall on the last length of cable. Check for no pulses before repair, with an empty supply, after disconnect and at 1,000 Wh. Compare unrelated cable traffic before and after.
- Test the character port with a consumption-efficiency bonus. Connect directly and through several extenders. Start on the character, disconnect, then use a ship battery without reloading. Expect the source to lose the same number of Wh credited to the bank, allowing for unrelated loads. Verify that changing the supplier clears a declined transfer and that a failed save still suspends the feed.
- Unplug partway through, leave and reload. Confirm that the partial charge is intact and only one inlet remains. Reconnect and check the remaining draw. Check that the charge sound stops on unplug. Load pre-existing partial and commissioned saves and verify each previous repair is credited.
- When all three repairs are done and the bank holds 1,000 Wh, aim at the physical lever beside display 03 and press **E**. Confirm that pressing the display itself cannot throw the switch. Expect [startup](../README.md#power-and-repairs) to consume 1 kWh total and each repair bill once. Leave the cable connected and verify that the starter stops drawing.

Check for a single lever prompt. Watch the staggered light flicker spread across the bay over four seconds and listen for the relay, drives and steam release. Rivet should wake and Yard Operations should show level 1. Reload and verify there is no second startup. Inspect all six shutters, their green lights and both bypasses. Use **Diagnose** at Ship Engineering to finish the quest without a purchase. Return after disconnecting the cable. Load an older offline save inside the new recovery room and check that the player can get out.

**Rivet between jobs.** Walk both directions along the quay. Check that Rivet follows a few metres back, swings clear on a reversal and keeps moving during each gesture. Listen for separate trolley and joint sounds and short robot calls. Wait near Ship Engineering on a powered quay for 45 seconds after the arrival scan. Check for a lamp wave and wink, a sticky wrist, a sideways double take, a steam sneeze, a sleepy nod and startled wake-up, and a flickering lamp that needs a shake. Each should play once before the shuffle starts again. Listen for the lift, hinge, relay, ratchet, brake and steam sounds at the moving parts. Expect 2.8–4.4 seconds of rest between routines. Pause during a routine, then resume. Move over 38 m from the carriage and return. Check for quiet, no repeated beats and a fresh delay. Interrupt a routine with an arrival and another with a confirmed refit. Watch the joints fold smoothly and check for lingering sounds, steam or stray sparks. Repeat in the unpowered yard and expect no routines.

**Rivet on the rail.** Check the nameplate and lens from the quay. Walk around Rivet, including directly beneath the carriage. Look for smooth turns and tilts without a sudden spin. Approach with the barge facing each direction. During a paid refit, watch the hoist, travel, braking and tool extension from the quay and ship. Check six carriages on each rail, a common drop, a shaded lens and independent strokes. Look along both sides for three passes from each of six torches, four hammer heads pulling back and two rotating impact sockets. Check ladder clearance as the hull pitches. Obstruct one auxiliary and verify it folds without stopping its neighbours. Watch Rivet’s whole body travel out over the water and his torch follow the plating. Compare frame rates and listen for separate rollers, moving arms, a sustained weld with crackle, heavy single blows and fast pneumatic chatter. Repeat with the approach blocked, then raise anchor mid-weld. Expect no exposed arc once the target is lost. Check that the arm retracts and no sound loops remain after departure or a reload. Record visual and audio results separately.

## T05

**Find an order.** Compare the overhead plan with the ship’s heading and position. At level 3 or above, aim and press **E** on Handling on the left, then Advanced propellers on the right. Switch to Storage and back. Check for the remembered row, legible requirements, prompt alignment and responsive highlights. Try a locked system. Compare with **Prev** and **Next**. Record time, extra presses and any lag or clipped text. During Review, side lists must never change the bill or authorize work.

**First diesel refit.** Unlock the standard Diesel Tank skill. With the engine off and external flows paused, record 850 L in the 2,000 L internal tank, any connected deck tank contents and hose endpoints. Carry 2 Alloy Frames, 3 Connector Ports, 1 Filtering System and 1 Storage Cylinder. At Ship Engineering, select Storage and Diesel if needed. Try **Pin List**, check the HUD and choose **Unpin**. On the center screen aim at **Review** on the right, then **Install** on the left to purchase [Diesel Mk I](../balance.md#worked-quotes).

Expect one parts charge and 850 L in 2,500 L internally. Verify unchanged deck equipment, external capacities and connections. Reload before restarting the engine. Resume normal balancing and account for transfers across the whole network. Sail out and return to confirm Mk I stays installed.

**Startup regression.** Use [the load-timing test](../research/README.md#diesel-startup). At 2,300/2,500 L, put 1,840/2,000 L in each connected deck tank. Require zero transfer on reload with balancing enabled. Repeat with lower and higher external percentages. Expect normal equalization in the correct direction and constant network totals. Repeat at full capacity and switch between an older stock save, manual saves and an autosave after a restart.

## T06

**Interrupted orders and recovery.** Repeat T05 with a locked skill, a missing carried part in a nearby chest, a canceled quote and an anchor raised before confirmation. Tap **E** twice without moving the reticle off **Review**. The second press should cancel. Aim away, step out of reach, put an obstruction in front of the cabinet and open inventory. Check each case for accidental actions. Repeat a valid confirmation and reload during Rivet's animation. Expect either the original inventory and capacity or exactly one completed refit and charge. Failed checks cost nothing.

On a separate copy, fill the upgraded tank above stock capacity, for example 2,300 L. Exercise the documented rollback or uninstall procedure. Expect a safe transfer path or a clear stop before reducing capacity, with the 300 L surplus preserved. Verify recovery from the matching backup. Flag silent loss, duplication or an unloadable save as a release blocker.

## T07

**Compare yard plans.** At the dark yard, select each of the six levels on the left. Compare the right screen with the [unlock table](../progression.md#how-challenges-work) and the center with the [expansion bills](../progression.md#expansion-prices). Expect level 1 to show equipment and starter status. Future levels show carried parts, required quantities, prior level and quest requirement even when locked. Check the marker follows the selection while installed bars remain unchanged. Return to the service bay after commissioning. Browse a future plan, open Quests and Locations, then return to that plan. Confirm that browsing, a locked plan and a repeated press on Review cost nothing.

**Yard progression and large orders.** Start with zero challenge credit. Complete the selected quests in different valid orders, repeat a scan, then load a fixture with all four already complete. Check [progression](../progression.md#how-challenges-work) after each event. At Yard Operations, compare **Quests** and **Locations** with the world state. Try **Back**, then **Review** and **Cancel**. Complete one expansion with **Review** and **Upgrade** and check the next bill.

Expect ceilings of 2, 3, 4, 5 and 6 for zero through four distinct completions. Only sequential paid expansions raise the actual level. Check that the level selector locks during review. Lose a part or walk away before payment. Expect no charge. On success, look for one new lit segment and paid quantities on the completed plan. Revisit at level 6 and verify that every level is readable and none can be repurchased. Try carrying the entire 113-piece Oxygen Mk IV order. Record encumbrance, trips, time and any inability to confirm with carried parts alone.

## T08

**Shared cargo hold.** Use a disposable vessel with a stocked chest and a separate empty manual slot. Record both player and chest inventory. At Ship Engineering select **Cargo → Cargo hold**. Verify the ordinary Durapack skill gate before Mk I. Pin the bill, return, cancel review, and check that the pin survives. Try insufficient carried parts with the missing parts in a chest or the hold. Neither store should pay the bill. Block both sides of one hatch location, then clear a single candidate. Check for a usable alternative without moving builds.

1. Buy the [six upgrades](../docs/economy.md#integrated-cargo-hold) in order, one per yard level. For Mk I through Mk VI, compare the unlock in Yard Operations with the quote and pinned bill, then verify the mark on PECO and the capacity alone at both hatches. Try the next mark before each unlock. After Mk VI, buy two more expansions. Expect 1,600 and 2,000 kg, each for 8 Alloy Frames and 2 Display Screens. Retry an outdated quote and check for a second charge.
2. Open the hatch by the upper cabin entrance with **E**. Deposit two different stacks, close the chest and open the lower hatch on the workshop or engine room side with **Xbox X**. Withdraw part of one stack. Recheck upstairs. Compare counts, used weight and the shared limit. Try the reverse direction and verify that the ordinary chest stays separate.
3. Test a load just under the limit and an excess transfer. Compare totals across player and hold after any partial transfer. Save with cargo inside, depart, reload and check both hatches again. Repeat after each upgrade, expecting exactly the same contents and an increased limit. Check another world and a pre-purchase save for leaked marks or items. Treat any missing or duplicated stack as a blocker.
4. Leave iron only in the hold and two plastic in another available inventory. Toggle Proximity off, try an Alloy Frame at the ship fabricator, turn it back on and craft one. Expect one output and exactly two of each ingredient spent. Check a food processor recipe and reload with Proximity off. Verify the preference survives. Load a legacy hold and compare contents, mark and pinned list before and after a purchase.

**Storage and crowded builds.** Check all [nine storage lines and four marks](../balance.md) against the tables. For each of 36 quotes, compare prerequisites, the individual tier bill, the pinned ingredient list, prior and final capacity, absolute contents and independence from other lines.

Repeat on a [crowded vessel](../physical-refits.md). Obstruct the first new tank’s workshop bank with a crate or crossing hose between Review and Install. Clear it, choose **Recheck** and verify that payment still needs explicit confirmation. Repeat with the Gyro Deck installed first and last. Expect no charge for a blocked bank, a fixed footprint through Mk IV and no displaced builds. Check the deck for unwanted barrels and the grates for visual-only tank details. Try the grinder. Connect a hose to B, then save and reload. Verify quantity and connection. Check that a second tank activates its own socket without adding another panel.

**Aft moonpool.** On disposable copies, check an unowned hull and a blocked fit. Load **Moonpool - dive services** and walk straight down the stairs. Check that the deck panel matches the green deck, the overhead engine is gone and the wall fittings are flush. Walk and crouch against each wall and fixture. The camera should stay outside the player model.

Save on the dry grating and again while swimming in the open shaft. Reload each from a fresh launch. Check that the room, floor and water are ready when play resumes. Expect the game to restore position without preserving momentum or an active climb. Check **STEP CLEAR** with an occupied cover. Test the [heal station, 900 m sonar and dive power](../docs/moonpool.md). Try to depart with a lead attached, then disconnect and verify normal propulsion. Dive and return in waves using the [player log](fieldwork.md) for the safety checks.

## T09

**Ship machinery.** With no machines installed, check for **No integrated machines** on the wall display. There should be no bars or selectable rows. Fit a generator alone, then one production line. Only installed machines should appear, with **Pause production** available once a production line is fitted. Aim at each row with **E** or gamepad **X** and compare the result with PECO. Repeat with all nine lines on **Machinery & wireless power**.

**Onboard navigation and Appearance.** Open Engineering on the ship's PECO terminal or the selected PECO-style cabinet fallback. Use keyboard and mouse, then a controller where supported. Check selection, back, close, reopen and restoration of ship controls. Visit the original PECO functions before and after. Verify D-pad selection, X to apply, A to confirm and B to go back. Play a cartridge and confirm the right stick moves the camera after exiting. Repeat with keyboard X and pointer clicks. Test the fallback after detachment and verify a single icon and footer after reload.

For emulated controller tests, send button and stick states through the game input system. Verify prompts, key events and visible changes. Record the input method and distinguish device discovery from in-game behavior. Direct calls to navigate or open an app skip this check. See [M3 results](../docs/m3.md#t09--rendered-input).

Expect accessible [onboard controls](../systems.md), working original menus and no at-sea purchases. Hide individual cosmetics and then all optional visuals. Reload, upgrade and restore the appearance. Verify saved choices, original paint, unchanged performance, working indicators and no invisible collision. Obstructed armor restoration should explain the conflict. Check that the wall-mounted machinery screen leaves the lower aisle clear and only PECO and yard terminals show tiers.

**Build menu.** Press **B**. Alternate between ordinary builds and **Shipyard**. Check available fittings before and after each purchase. Yard level alone must not grant paid items. Try each fitting on shore, a second vessel and a blocked spot. Only a valid mount on the main ship within 3 m should work. Right-click to cancel and left-click to place. Reopen and reload to check for duplicate entries, lost focus, extra charges and unintended changes to the ordinary build list.

After the first tank beyond diesel and power, choose **Service step** and aim at a forward deck station. Deploy, reload and select it again. Aim at the existing step with equipment on top. Check the named blocker, clear it and cancel once. Stow and check for invisible collision. Inspect a system with excess contents in PECO. No option should remove it.

## T10

**Reserves and plumbing.** Set 20% on a 2,000 L tank with 550 L remaining. At a steady net draw of 30 L/min, expect 150 L available, five minutes to reserve and protected consumers paused at 400 L. Check external draws against the stated reserve scope. For M3, exercise the automatic input guard and verify native exports and propulsion remain independent. From M4, test production pause and resume with one machine already off.

Check [transfer equipment](../systems.md#plumbing-power-and-transfer) in both directions. Buy a level 2 high-flow branch. Before advancing the yard, expect one entry for that resource under **Build → Shipyard → Wall sockets**. Check its description, place it, and verify the tile changes to Move. Check transfer in both directions. Moving while connected should fail. Check shared rate limits, then 20 m reels at level 4. Disconnect and reconnect after reload. Check that taps from an earlier PECO save retain their positions and leads.

Buy the level 5 trunk with and without an existing B. Check nine sockets on each bank, no side outlets, active colors and symbols, and blank sockets for missing resources. Draw diesel and power at A with B disconnected, then reverse the test. Use both banks simultaneously. Compare PECO with receiver deltas. Try a mismatched resource. Run power and both waters, empty one supply, save and reload. Check for cross-feed, duplicated resources or dropped leads. On a disposable copy of an older save, record what happens to existing junction leads, stored amounts and player equipment after updating.

Place the **Universal node** from Build. Verify nine positions and the same active resources as A and B. Buy a missing tank and verify all three panels activate that resource. Attempt a move with a lead attached, then disconnect it and retry. Only the second move should work. Reload and check for one movable node, both fixed banks and unchanged storage totals.

Buy level 6 **Wireless**. Expect no new coverage until the transmitter is placed. Use Build to place it and PECO to enable it. Check a receiver on both sides of 12 m, then move the transmitter, reload and compare preview distances with actual transfer. Test a cabled receiver and the battery reserve. On an older wireless save, check the cabin-door origin before the first move.

## T11

**Production and energy.** Run each [integrated machine](../systems.md#integrated-production) with missing, depleted and reserved inputs, then with full outputs. Fill just one output of each dual-output machine. Check on/off, waiting reasons and restart. A blocked cycle consumes no inputs.

Measure usable output over equal periods against one equivalent deck unit under matching conditions. Target 50%, 100% and 200% at yard levels 4, 5 and 6. Record a separate reference for machines without a deck equivalent. Test darkness, calm weather, rain and competing exhaust use. Isolate generation and check that electric propulsion plus heat recovery cannot sustain itself.

## T12

**Handling, compatibility and performance.** Compare the same route, load, throttle and conditions before and after each [propulsion and hull upgrade](../systems.md#propulsion-and-hull). Measure fuel and power use, top speed, acceleration, reverse speed, hull durability, damage and motion in waves. Verify that propellers affect maximum speed only.

Repeat bay transit, terminal use, production and save/load on fresh and existing saves with stock and crowded ships. Compare the base game, ShipYard alone and any declared compatible combinations. Record hardware, frame times, memory, load times, errors and repeatable regressions under identical settings. Report measured differences without assuming a performance budget.

## Evidence for a GitHub issue

```text
Test ID and variant    [T__]
Result                 [Pass / Fail / Blocked / Unrun]
Build and environment  [game, loader, mod revision, other mods, hardware]
Starting state         [fixture, yard level, ship, inputs]
Steps                  [actions and interruption point]
Expected and observed  [before/after counts, readings or timings]
Evidence               [redacted log, screenshot or clip]
Recovery and retest    [restored state, issue link, revision]
```

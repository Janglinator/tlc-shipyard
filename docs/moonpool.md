# Aft moonpool room

[SY-519 / #65](https://github.com/Janglinator/tlc-shipyard/issues/65) makes the [swim-through prototype](https://github.com/Janglinator/tlc-shipyard/issues/64) a permanent refit for one ship. The prototype marker no longer opens the hull. An older save without a paid room keeps its original deck.

## Fitting and using the room

1. At yard level 2, complete the ship diagnostic and open **Ship Engineering → Moonpool** with the ship berthed. Fit the room first. The [terminal bills](economy.md#moonpool) and [raw materials](materials.md#moonpool-and-dive-services) cover the six orders.
2. Clear the port edge of the aft staircase and both under-deck bays of player equipment and crossing cables. The yard checks these spaces before payment. The stock pump line has its own covered channel. The paid room now starts assembling as soon as the ship is playable. An obstruction leaves the original surfaces visible. Move the obstruction and the room will retry.
3. Face aft from the lower deck. Take the illuminated passage on your right down four steps. The stairs on the left still go up to the pump deck. The yellow **ANCHOR** control is straight ahead. Turn right for the service lockers and pressure bottles or left for the pool.
4. Use **E** or gamepad **X** on the lever. Raising anchor retracts the ladder, closes the walking cover and seals the keel. Dropping anchor here or at the helm cuts both drives and opens the doors. Wait for **POOL OPEN**. If the sign says **STEP CLEAR**, move off the cover onto the grating.
5. Walk into the water facing away from the yellow ladder. Swim through the illuminated frame and turn under the keel. Swim back through the centre, face the ladder and swim toward it to climb out.

### Optional fittings

- **Dive power** adds a 500 kW socket on the forward wall low in the tube. Bring electric cable. Aim at the lightning symbol to connect a lead to the ship battery. A connected lead keeps the ship anchored. Disconnect before leaving. Ordinary cable length and the receiving equipment still limit the run.
- **Heal station** places a rechargeable unit beside the well on the aft wall. With your hands and chest socket free, aim at the unit and use **E** or **X** to connect its data cable to your suit. Use the same control again or walk beyond the 1.5 m reel to disconnect. The unit spends its own charge while healing and recharges after disconnection.
- **Dive sonar** adds a wall display opposite the heal station. Learn Scan-50 Sonar for Mk I (100 m, 25 m rings), then Deep Scan-500 for Mk II (500 m, 100 m rings). Their recipes and operating ranges match the installed game. At yard level 4, Mk III buys another 400 m with two sets of Deep Scan parts (900 m, 300 m rings). No additional skill is required.

The dial points bow up. For each of the four nearest returns the list gives the mineral, clockwise bearing from the bow, horizontal distance from the pool and depth below mean sea level. A bearing of 090 degrees means directly to starboard. Only loaded deposits can appear.

**Reloading inside the room.** The game restores your position. The mod fits the paid room and applies its collision rules on entry, without moving your character. On dry grating you should still be standing there. Inside the open shaft, swimming resumes and the sea can move you. In tests, a ladder save resumed standing on the closed cover instead of attached to a rung. For **STEP CLEAR**, walk onto the grating and let the cover open. Keep a separate dry save before diving, especially if you are moving equipment near the stairs.

Exit on dry deck and disconnect any external lead before changing versions. Keep the matching mod with an upgraded save. To remove it, restore a pre-upgrade backup.

## How it works

The game exports the three cooked surfaces once per ship. Temporary GLB streams are removed from the active profile before parsing. The mod cuts the deck, engine room liner and hull in disposable runtime copies, taking account of the liner's separate pivot. It hides the originals only after assembly succeeds. The boat keeps its original physics and buoyancy.

The main span measures 4.48 × 12.50 m. Port and starboard bays extend 4.26 m forward over clear widths of 2.68 m and 3.43 m on either side of the stairs. Together these cover about 82 m² before deducting machinery and water, up from about 47 m². The 90 cm return behind the well gives access to both bays with the cover open. The aft wall at X −2006 cm and side limits at Y ±632 cm leave 8 cm and 14 cm respectively at the measured hull turns. Forward expansion stops at the engine room and the surviving stair stringer.

The floor sits 68 cm below the engine room. The 3.28 × 3.36 m well is centred at ship-local (−1745, 336) cm, clear of the rudder fitting and the aft path. Water starts 19 cm below the rim, at Z −415 cm. The exclusion and the reflective surface move with the hull. The same ocean supplies swimming below it. The local level stays fixed relative to the ship as outside waves pass.

The passage jamb meets the yellow engine at Y −326 cm. Moving the passage 96 cm to port gives that width back to the upper staircase. The railing follows the partition. The upper landing uses the surrounding deck material and a clean region of its texture. Station trim uses local material variants on the moving shell so its wear follows the ship.

The decorative overhead engine has been removed. Ceiling lights sit between the ribs. Lockers, a vent and a pressure bottle rack occupy the port bay. Mounts and straps join the pipes, winch and cylinders to the bulkheads. A red stripe follows the lower skirting. The real engine and electric motor still provide propulsion.

Only the controlled character's two capsules temporarily ignore Vehicle collision within the passage. Replacement floors, walls, steps and the ladder follow the boat. The game controls movement, swimming and climbing throughout. The swim capsule height blends below the surface to avoid a crouch bounce. The stock mesh smoother samples the original staircase even after its collision has been bypassed. While in the passage the character mesh follows the swept capsule directly, retaining its normal relative animation offsets. It returns to the smoother on exit. The view stops at the first panel between the capsule and the eye. While the camera is pushed back, the game hides the suit from its wearer and restores its original visibility when the view clears. At the ladder the camera briefly follows the capsule, sampling the original head socket to smooth the grab. It reattaches as the view clears the lip. Other actors and traces still encounter the stock hull.

The local lever drives the existing helm switch. The boat's actual anchor state controls both the lever and a 2.4-second door cycle. A pawn-only floor spans the well until the deck shutter clears and the ladder deploys. Standing on a closed cover delays opening. Raising anchor with the controlled character in the open well trips the anchor again. The inner door covers the water, so the anchor control and engine room remain reachable underway.

The hull hydraulics, sliding cover and ladder latch use positional sounds from the installed game. The moving panels control pitch and gain. Reversing a stroke cuts the previous motor and skips the end stop. Loading an idle door is silent.

The sonar polls the current world's mineable ore actors once per game second while the player is in the dry passage or room. It tracks up to 12 submerged, unspent deposits within the purchased range. A cluster shows the nearest marker when labels would overlap. An empty sweep only rules out deposits currently loaded by the game. The scan never loads distant areas or adds persistent map markers.

The liner rolls into the original hull along the clipped triangle edges. A temporary panel uses the removed faces and their UVs during the stroke. The closed position uses the original uncut skin and turns off the lights in the well. This preserves the travel silhouette and the existing hydrodynamics. It adds no physical drag model. The wall sheets use ship-local geometry for the finish and seams. The winch, its axle and the lower guide share a mounting frame.

On swimming into the well under throttle, the interlock uses the boat's native anchors, zeros both engine throttles and switches both modules off. It checks the modules attached to this boat once per swim entry. Walking through the room, wave drift and a swim with zero throttle leave the controls alone. The ship can coast after the cut. Climbing out never restarts the engines.

## Restore and refit checks

[SY-520 / #66](https://github.com/Janglinator/tlc-shipyard/issues/66) · T01, T08, T09, T10, T12. Steam build 27464364 and UE4SS 4.0.0, with disposable copies, scripted input, offscreen rendering and audio muted.

- Cold starts and direct save changes used the native loader. At 0.01 s the submerged character was at local Z −511 cm. At 0.24 s the character was swimming at −513 cm inside the open shaft. The [older candidate](rc51.md#reproducible-limitation) had pushed the swimmer beneath the hull by then. The first eligible update now starts the build. A missing mesh gets a short retry window. A blocked footprint still leaves the original skin in place and checks again every five seconds.
- Dry grating restored at Z −294 cm with the cover open. The occupied cover and ladder saves restored with a solid floor, disabled ladder and **STEP CLEAR**. Stepping off the occupied cover gave **POOL OPEN** and enabled the ladder. The saved dive lead reconnected after streaming and a helm lift attempt dropped the anchor again.
- Inspected the green landing, the port bay and the clear ceiling. Walked into the anchor control, plain aft wall, lockers and pressure bottle rack. Crouched at the lever. The lens stayed outside the suit and the normal view returned on backing away. Checked the empty machinery screen and the full nine-machine list with production pause.
- Loaded all [nine prepared scenarios](field-notes.md#prepared-saves) including the automatic start. Both all-upgrade ships exposed 21 Build choices, nine machine controls, the room, one heal station, a submerged outlet and sonar Mk III. Saves without the room retained the original landing. Each upgraded level 6 equipment save passed direct socket ID and module ownership checks. Both fully upgraded ships had nine stores and 44 sockets. Repeated travel after the Rivet lighting fix produced no ShipYard errors.
- Both Lua runners passed 63 suites. Retest on physical inputs, in storms and during long sessions. Door sound, an underwater city under sustained load and naturally streamed ore at maximum range still need player checks.

## Paid room test record

These earlier checks predate the restore and refit changes above.

T01, T08 and T10 on Steam build 27464364 with UE4SS 4.0.0. These checks used an isolated copy of a loaded ship, offscreen rendering, scripted aim and movement, and muted audio.

- Exercised the six orders at a real berth. Set yard levels and a skill, supplied parts, and simulated a nearby terminal operator without running Rivet's animation. Verified the deductions, prerequisite refusals, paid marks and clear journal. The first fit check caught a pump cable. A covered corner now accommodates it.
- Walked the upper flight both ways and followed 14 waypoints through the two bays and around the open well. Swam below the keel, came back up the ladder and returned to the lower deck. Checked closed doors, dry routes, overhead drive, pump channel, wall fixtures and lit outlet. The deck and keel opened again on anchoring.
- Healing raised health from 193 to 200, spent charge and started recharging. A save and reload restored the same unit and left the original ship station alone. The paid room, sonar and battery socket also survived. A second save on the grating returned to the dry room after the ship settled.
- Charged a temporary battery with the native electric cable. It disappeared and a follow-up diagnostic referencing it crashed the test process. Repeated with an existing ship battery. The cable reconnected after loading and an attempted departure dropped the anchor. Confirmed the connect and disconnect prompts while swimming and used them in the shaft. The pointer can hit the uncut hull there, so the mod handles a close aim at the socket when the hull masks it.
- Checked Scan-50 at 100 m and Deep Scan with the native add-on at 500 m. The Mk III screen showed four temporary ore deposits in order, including a return at 661 m. The campaign used for reload tests had no added ore.
- Both Lua runners passed 62 tests, including old pins, all seven Mk I ingredients, stale orders, payment rollback, clearance, optional mounts, sonar limits, dry routes, and late cable reconnection. Physical controller feel, an actual underwater city under sustained load, naturally streamed ore at the outer range, storm travel and saving mid-dive remain unverified.

## Earlier prototype sonar and passage tests

T01 on Steam build 27464364, UE4SS 4.0.0. The test used a disposable powered berth, offscreen rendering and scripted movement and aim.

- Walked both ways on the reclaimed strip of the upper flight at Y −84 cm, with the hose still in place. Walked down the passage and checked the sight line to the lever. Pushed into the lever while standing and crouching. Walked against the winch frame, aft panels, sonar, pipe bank and generator with the cover shut. The capsule stopped at the guards. Compared the cabinet wear against its flange across wave motion and inspected the lit lower lip from inside the water.
- Raised anchor through the relocated control and dropped it through the helm switch. The cover sealed in 2.4 seconds and reopened. The mixer reported all 14 distinct cues playing during the cycle, then no active voices. The tests cover reversal and the stationary interlock. Sound balance still needs a listening pass.
- Swam below the keel and climbed back onto the grating. Recorded the first-person camera each frame in ship coordinates. The earlier trace dipped about 6 cm at the grab. Three return traces with the correction dipped 0.3, 0.6 and 0.7 cm. The camera returned to the head socket with its initial offset, the mesh to its smoother and the capsule to normal collision and crouch settings. Teardown restored all three original surfaces.
- The berth had no loaded ore. Added four temporary native deposits in the test world. Chromite, copper, titanium and quantum crystal appeared in distance order. Destroying them cleared the plot and list on the next sweep. Nothing was added to the test save. The display still needs a check against a naturally populated mining site.
- The planner and build passed, as did 58 Lua tests offline and in UE4SS. The dedicated launcher check passed. Manual controller feel, full-speed travel, storms and saving inside the well were outside this pass.

## Earlier interlocked room test record

T01 on Steam build 27464364, UE4SS 4.0.0, isolated Windows copy, powered berth fixture. Input was scripted. The local control was exercised through the mod's aimed interaction handler and the helm through its native switch.

- Walk down the stairs, crouch repeatedly on the grated passage and in the engine bay, then return. The earlier visual offset approached a metre even though the capsule followed the stairs. In four crouch cycles at each position, the bottom of the capsule stayed within 0.5 cm of local Z −394 cm, including the normal 2 cm floor clearance. The mesh returned to the stock smoother on exit. Reviewed the frames, fittings and local panel seams from the deck and at close range.
- The opening has about 72% more area. Its 24 edge segments trace the measured stern from Z −497 to −640 cm. Reviewed the moving panel from below and checked that the original hull was visible when sealed. From above, raising the anchor made a walkable cover. Dropping anchor from the helm with the player on top kept it closed until the player stepped clear.
- On the recorded run the player used the lever twice, swam below Z −1050 cm, returned through the well, climbed out and walked back to the engine room. The boat re-anchored in a separate test that lifted the anchors during the dive. Both collision responses returned on exit. Teardown returned all three stock surfaces and removed the extra exclusion volume.
- At 6.86 m/s with both drives under power, dropping anchor locally synchronized the bridge switch, deployed both anchors and immediately zeroed both throttles. Both modules subsequently reported off with zero power. The boat still coasts.
- The planner and build succeeded. All 54 Lua tests passed offline and in UE4SS. The review recording uses reduced simulation speed at 30 frames per game second, with a temporary inspection light under the keel.
- The native ladder can cause a short dip on mounting. Manual controller feel, extreme storms, saving while inside the well and changing onboard builds after the clearance check remain untested. Keep tests on disposable saves.

## Earlier open-room test at 2428b35

Steam build 27464364, UE4SS 4.0.0, M5 plus this branch, isolated Windows copies and scripted movement inputs. The test fixture descends from the powered berth copy. Two additional oxygen lines crossed the new entrance and were disconnected only in the disposable fixture.

- T01 covered cold starts, both stair routes and a walk beneath the drive. The old fixture correctly refused the entrance on crossing oxygen lines. On the prepared copy the character walked in, swam to local Z −1203 cm, returned via the stock ladder and walked out with health unchanged at 193. The first-person recording uses reduced simulation speed sampled at 30 frames per game second. No relocation, forced velocity or forced movement mode was used during traversal.
- In a powered test the ship accelerated from 2.73 m/s on the approach to 3.56 m/s at swim entry. Both modules had full throttle on the walk in. Both throttles read zero and both anchors were down on entry. Both modules then reported zero power. The test drove the installed modules directly, without simulating helm buttons.
- A sideways approach while coasting caused a 44 cm ladder hitch in one run. The shorter grab area reduced the largest vertical step to under 10 cm on the next powered pass. A brief surface bob or early ladder grab remains possible.
- Teardown restored all three original surfaces, reduced the dynamic exclusion count from four to three and left one ocean supplying buoyancy. All 52 Lua checks passed offline and in UE4SS. The 20 existing playtest save checksums matched.
- Still untested are extreme storms, saving or loading inside the room, manual controller feel, full-speed travel and changes to player builds after the initial clearance check. Keep the ship anchored for normal exploration. Use only a disposable profile for powered runs.

## Earlier shaft experiments

The following results refer to earlier commits. The open hatch on the upper deck has been retired.


### Upper deck hatch at 5cb48f0

Steam build 27464364, UE4SS 4.0.0, M5 plus this branch, isolated Windows copies, offscreen rendering and scripted movement input. The initial test uses the **world waterline**. It establishes a passage through the ship. It does not establish a dry room below sea level.

- T01 scope included cold starts, repeated loads, a crowded ship, removal of the temporary skin and a separate playtest profile. The empty ship opened. The loaded ship and the unmodified powered berth refused the opening on crossing cables. Only the disposable berth fixture had two power leads disconnected.
- The recorded berth run went from walking to swimming, down to Z −1064 cm, back through the keel, onto the stock ladder and back to walking at Z +34 cm. Health stayed at 193. No pawn position, velocity or movement mode was supplied during the swim. Both collision responses and the original crouch height returned. Walking alongside the rim stayed in walking mode.
- Wave motion moved the hull and shell together from world Z 339.0 to 323.8 cm. Ladder placement remained at local (−1739, 370, 0). Teardown restored visibility of both original surfaces. All 51 Lua checks passed offline and in UE4SS. The original 20 playtest save checksums were unchanged.
- Still untested are powered travel, extreme storms, save or reload inside the shaft, native controller feel and changes to onboard builds after the clearance check. Use a stationary, anchored ship for this experiment.

### Lowered waterline at f91e694

The second experiment sets the waterline at local Z −415 cm in `sy_moon_shaft.lua`, about 3.47 m below the deck. A moving water exclusion overlaps the existing dry zone above and ends at that level. A collision-free plane uses the stock ocean material there. The actual ocean remains accessible below it. The same level sets the ladder length and the depth where the diver's capsule returns to normal. The first-person lens eases inward between the lips to avoid viewing the hull from inside the wall. The player's own suit is hidden from that camera in the passage and restored on exit.

An alternative using a second native water body also registered against the barge's buoyancy and sank the disposable ship, even with a pawn-only overlap profile. That approach was discarded. The retained implementation never spawns a water body, changes the global sea height, or replaces boat buoyancy.

The setting controls the dry boundary relative to the ship. It does not simulate pumping or maintain a prescribed pressure difference through arbitrary waves. This early test covered the shaft only.

### Lowered passage results

- A cold start at the powered berth reported the ocean at local Z −333 cm and the pool at −415 cm, an 82 cm difference in that sample. A probe at −410 cm was dry and one at −420 cm found water. There was still one ocean and a single water body influencing the barge. The temporary exclusion count returned from four to three on teardown.
- Four consecutive descent and return tests at the new level ended with the original 193 health. The final first-person recording used scripted movement and look inputs at reduced simulation speed, sampled at 30 frames per game second. The character swam to Z −1052 cm, re-entered from underneath and walked out at Z +34 cm. Collision, crouch height, first-person camera offset and suit visibility returned to normal. All 51 tests passed again in both runtimes.
- Residual issues include a short bob on some entries, visible equipment attachments at very close range and a faint surface inside the narrow shaft. Turning toward the ladder during descent can engage it briefly. Face aft until clear of the ladder to dive. Underwater camera effects were checked visually, without a frame-exact measurement of the transition.

# Aft moonpool room

[SY-518 / #64](https://github.com/Janglinator/tlc-shipyard/issues/64) is an opt-in experiment on `prototype/64-swim-through-moonpool`. The room adds no purchase, permanent ship part or save fields.

## Running the swim test

1. Build the branch with `tools/build.ps1` in a clean staging directory. Use the [isolated environment](test-environment.md) and a disposable campaign. Create an empty `Moonpool.on` in that profile's `Saved` directory before launch.
2. Keep the **port edge of the stairs** from the engine room to the rear deck clear of builds and hoses. Wait about eight seconds after the ship loads. A detected obstruction leaves the original stairs intact for this visit. Reroute the line and reload. The dedicated test copy starts on the lower deck facing the entrance.
3. Face aft from the lower deck. Take the illuminated passage on your right down four steps. The stairs on the left still go up to the pump deck. At the bottom, turn right for the exposed engine or left for the water.
4. Aim at the yellow **ANCHOR** lever straight ahead, beside the aft vent. Use **E** or gamepad **X**. Raising the anchor retracts the ladder, closes the walking cover and seals the keel. Drop anchor here or at the helm to cut both drives and open the doors in reverse order. Wait for **POOL OPEN**. If the sign says **STEP CLEAR**, move off the cover onto the grating.
5. Turn back toward the entrance to read **DIVE SONAR**. The bow points up on the dial. The rings are 100 m apart. For the nearest four returns, read the mineral, clockwise bearing from the bow, horizontal distance from the pool and depth below mean sea level. A bearing of 090 degrees is directly to starboard.
6. Walk into the pool facing away from the yellow ladder. Swim down past the illuminated frame and turn under the keel. Swim back up through the centre of the opening. Face the yellow ladder and swim toward it to climb onto the grating.
7. To revert, exit on dry deck, quit the game and return to the regular profile. Removing the marker before launch also disables the experiment. For a clean package, switch back to main, move the prototype staging directory aside and rebuild. Never overwrite an existing campaign with a test copy.

## How it works

The game exports the three cooked surfaces once per ship. Temporary GLB streams are removed from the active profile before parsing. The mod cuts the deck, engine room liner and hull in disposable runtime copies, taking account of the liner's separate pivot. It hides the originals only after assembly succeeds. The boat keeps its original physics and buoyancy.

The room spans approximately 4.3 × 11 m below the pump deck. The floor sits 68 cm below the engine room. The 3.70 × 3.36 m well is centred at ship-local (−1766, 336) cm. The ladder edge moved 32 cm clear of its earlier position to miss the rudder fitting. The far edge stays at Y 504 cm. Water starts 19 cm below the rim, at Z −415 cm. The exclusion and the reflective surface move with the hull. The same ocean supplies swimming below it. The local level stays fixed relative to the ship as outside waves pass.

The passage jamb meets the yellow engine at Y −326 cm. Moving the passage 96 cm to port gives that width back to the upper staircase. The landing, railing, overhead drive and generator follow the new partition. Station trim uses local material variants on the moving shell so its wear follows the ship.

The ceiling reveals the lower 93 cm of a suspended drive with five heads, an output flange, two slings and paired manifolds. It leaves about 2.1 m of standing clearance. All of it is visual. The real engine and electric motor still provide propulsion. The mod loads mesh references from the installed game.

Only the controlled character's two capsules temporarily ignore Vehicle collision within the passage. Replacement floors, walls, steps and the ladder follow the boat. The game controls movement, swimming and climbing throughout. The swim capsule height blends below the surface to avoid a crouch bounce. The stock mesh smoother samples the original staircase even after its collision has been bypassed. While in the passage the character mesh follows the swept capsule directly, retaining its normal relative animation offsets. It returns to the smoother on exit. Solid guards also keep the first-person lens clear of fittings. At the ladder the camera briefly follows the capsule, sampling the original head socket to smooth the grab. It reattaches as the view clears the lip. Other actors and traces still encounter the stock hull.

The local lever drives the existing helm switch. The boat's actual anchor state controls both the lever and a 2.4-second door cycle. A pawn-only floor spans the well until the deck shutter clears and the ladder deploys. Standing on a closed cover delays opening. Raising anchor with the controlled character in the open well trips the anchor again. The inner door covers the water, so the anchor control and engine room remain reachable underway.

The hull hydraulics, sliding cover and ladder latch use positional sounds from the installed game. The moving panels control pitch and gain. Reversing a stroke cuts the previous motor and skips the end stop. Loading an idle door is silent.

The sonar polls the current world's mineable ore actors once per game second while the player is in the dry passage or room. It tracks up to 12 submerged, unspent deposits within 300 m. A cluster shows the nearest marker when labels would overlap. An empty sweep only rules out deposits currently loaded by the game. The scan never loads distant areas or adds persistent map markers.

The liner rolls into the original hull along the clipped triangle edges. A temporary panel uses the removed faces and their UVs during the stroke. The closed position uses the original uncut skin and turns off the lights in the well. This preserves the travel silhouette and the existing hydrodynamics. It adds no physical drag model. The wall sheets use ship-local geometry for the finish and seams. The winch, its axle and the lower guide share a mounting frame.

On swimming into the well under throttle, the interlock uses the boat's native anchors, zeros both engine throttles and switches both modules off. It checks the modules attached to this boat once per swim entry. Walking through the room, wave drift and a swim with zero throttle leave the controls alone. The ship can coast after the cut. Climbing out never restarts the engines.

## Dive sonar and passage test record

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

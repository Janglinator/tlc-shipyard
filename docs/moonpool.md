# Aft moonpool experiment

[SY-518 / #64](https://github.com/Janglinator/tlc-shipyard/issues/64) is a separate research branch. It adds no purchase, permanent ship part or save fields.

## Running the swim test

1. Build `prototype/64-swim-through-moonpool` with `tools/build.ps1` in a clean staging directory. Use the [isolated environment](test-environment.md) and a disposable campaign. Create an empty `Moonpool.on` in that profile's `Saved` directory before launch.
2. Leave a 1.4 m square clear on the aft starboard pump deck beside the blue reel. The opening is centered at ship-local X −1800, Y +370 cm. Wait for the cyan lights about eight seconds after the ship loads. A crossing cable or obstruction detected at startup leaves the deck closed for that visit. Reroute it and reload.
3. Walk into the opening, swim down the center and turn under the keel. Swim back into the lit square from below. Face the yellow ladder toward the bow and swim up to climb out.
4. To revert, exit on dry deck, quit the game and return to the regular profile. Removing the marker before launch also disables the experiment. For a clean package, switch back to main, move the prototype staging directory aside and rebuild. Never overwrite an existing campaign with a test copy.

## What the opening changes

The branch uses the game's GLTF exporter to read the two cooked surfaces once per ship. It removes the temporary streams from the active profile before processing them. The mod cuts a 1.30 m square from runtime visual copies, fits a lined shaft through the sloping hull and attaches a stock boat ladder. It hides the two original surfaces only after assembly succeeds. The boat keeps its original physics and buoyancy.

Only the controlled character's two capsules temporarily ignore Vehicle collision at the shaft. Separate ledges and walls support the pawn there. The swim capsule height blends below the surface to prevent the game's crouch change from bouncing the player in and out of the water. The game controls movement, swimming and climbing throughout. Other actors and traces still encounter the stock hull. New builds after assembly are not guarded.

## Initial test record

Steam build 27464364, UE4SS 4.0.0, M5 plus this branch, isolated Windows copies, offscreen rendering and scripted movement input. The initial test uses the **world waterline**. It establishes a passage through the ship. It does not establish a dry room below sea level.

- T01 scope included cold starts, repeated loads, a crowded ship, removal of the temporary skin and a separate playtest profile. The empty ship opened. The loaded ship and the unmodified powered berth refused the opening on crossing cables. Only the disposable berth fixture had two power leads disconnected.
- The recorded berth run went from walking to swimming, down to Z −1064 cm, back through the keel, onto the stock ladder and back to walking at Z +34 cm. Health stayed at 193. No pawn position, velocity or movement mode was supplied during the swim. Both collision responses and the original crouch height returned. Walking alongside the rim stayed in walking mode.
- Wave motion moved the hull and shell together from world Z 339.0 to 323.8 cm. Ladder placement remained at local (−1739, 370, 0). Teardown restored visibility of both original surfaces. All 51 Lua checks passed offline and in UE4SS. The original 20 playtest save checksums were unchanged.
- Still untested are powered travel, extreme storms, save or reload inside the shaft, native controller feel and changes to onboard builds after the clearance check. Use a stationary, anchored ship for this experiment.

## Lowered waterline

The second experiment sets the waterline at local Z −415 cm in `sy_moon_shaft.lua`, about 3.47 m below the deck. A moving water exclusion overlaps the existing dry zone above and ends at that level. A collision-free plane uses the stock ocean material there. The actual ocean remains accessible below it. The same level sets the ladder length and the depth where the diver's capsule returns to normal. The first-person lens eases inward between the lips to avoid viewing the hull from inside the wall. The player's own suit is hidden from that camera in the passage and restored on exit.

An alternative using a second native water body also registered against the barge's buoyancy and sank the disposable ship, even with a pawn-only overlap profile. That approach was discarded. The retained implementation never spawns a water body, changes the global sea height, or replaces boat buoyancy.

The setting controls the dry boundary relative to the ship. It does not simulate pumping or maintain a prescribed pressure difference through arbitrary waves. A wider habitable room would need its own dry floor, surrounding exclusion and an access route. A full room is outside this shaft test.

### Lowered passage results

- A cold start at the powered berth reported the ocean at local Z −333 cm and the pool at −415 cm, an 82 cm difference in that sample. A probe at −410 cm was dry and one at −420 cm found water. There was still one ocean and a single water body influencing the barge. The temporary exclusion count returned from four to three on teardown.
- Four consecutive descent and return tests at the new level ended with the original 193 health. The final first-person recording used scripted movement and look inputs at reduced simulation speed, sampled at 30 frames per game second. The character swam to Z −1052 cm, re-entered from underneath and walked out at Z +34 cm. Collision, crouch height, first-person camera offset and suit visibility returned to normal. All 51 tests passed again in both runtimes.
- Residual issues include a short bob on some entries, visible equipment attachments at very close range and a faint surface inside the narrow shaft. Turning toward the ladder during descent can engage it briefly. Face aft until clear of the ladder to dive. Underwater camera effects were checked visually, without a frame-exact measurement of the transition.

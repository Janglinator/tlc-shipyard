# M1 · First playable refit

A new or returning player can discover the yard, repair it, buy Diesel Mk I, sail away and reload. Build an enclosed industrial hangar with two permanent ship openings, accessible service stations and distinct lighting for each power state.

[M1 evidence and coverage](../docs/m1.md#sy-107--acceptance) · [Roadmap](../ROADMAP.md) · [Working with issues](../CONTRIBUTING.md) · [Playtests](playtests.md)

## SY-101

**Persist upgrades and protect interrupted purchases**

P0 · Feature · Persistence

Use native save variables scoped to this world, version the schema and key installations by persistent hull ID. Keep M0 probe values isolated. Refuse overlapping orders and unsupported state. Retain a verified pre-upgrade backup.

**Depends on** [SY-002](00-feasibility.md#sy-002), [SY-003](00-feasibility.md#sy-003)

**Reference** [Carried parts](../progression.md#carry-craft-and-confirm) · [T02](playtests.md#t02), [T06](playtests.md#t06)

- [ ] Store schema version, yard progress, installations, settings and quest state against the verified identities. Initialize an older save without granting upgrades.
- [ ] Separate validation from committing an order. Demonstrate one successful payment and grant or neither after failure, rapid confirmation or reload.
- [ ] Detect unsupported data and offer the tested recovery path. Exercise switching saves and restoring an older revision.

## SY-102

**Grant Back in Service and the yard marker once**

P0 · Feature · Quests

Use the live switch, saved relay task or completed story quest. Keep one registered quest and visible locator through garbage collection and reload. Respect dismissal and explicit reacceptance.

**Depends on** [SY-006](00-feasibility.md#sy-006), [SY-101](01-first-refit.md#sy-101)

**Reference** [Back in Service](../README.md#back-in-service) · [T02](playtests.md#t02)

- [ ] Grant the quest and marker on the verified relay event or first eligible load. A visit to either site alone grants nothing.
- [ ] Keep previous repair progress, and preserve active and completed states on repeated loads. Never replay rewards.
- [ ] Expose a diagnostic completion step that does not depend on a refit purchase. Keep main story progress independent.

## SY-103

**Build the drive-through bay and detect an anchored ship**

P0 · Feature · World

Construct an east–west bay at (47, 8.6) with 96 m quays, 40 m clear water, lights mounted on the entries, water access and clear exits. Warn about obstacles and preserve existing objects.

**Depends on** [SY-004](00-feasibility.md#sy-004)

**Reference** [Service bay](../README.md#a-drive-through-industrial-complex) · [T03](playtests.md#t03)

- [ ] Enter from either end with stock and crowded ships. Reach both console sites by ramp or walkway. Exit forwards with the power off.
- [ ] Show approach, anchor and ready states with words or symbols. Reject a skimmer or a drifting main vessel. Avoid forced repositioning.
- [ ] Refresh berth state after movement, departure, reload and return. Check there is only one yard at the surveyed location.

## SY-104

**Restore the yard and wake Rivet**

P0 · Feature · World

Commission the yard once using common salvage, an electrical connection and an animated response from the mechanic.

**Depends on** [SY-101](01-first-refit.md#sy-101), [SY-103](01-first-refit.md#sy-103)

**Reference** [Repairs](../README.md#power-and-repairs) · [T04](playtests.md#t04)

- [ ] Charge the switchboard repair 2 Iron, 2 Copper and 2 Plastic and the carriage repair 6 Iron, 2 Copper and 2 Plastic. Require 1 kWh total from the ship or solar source.
- [ ] Allow simultaneous repairs and charging. Save partial work, stop charging at capacity and require both repairs and a full bank before the breaker works.
- [ ] Power the work lights, wake a simple Rivet model and open level 1. Keep the lane clear and the yard self-powered thereafter, without supplying free ship power.

## SY-105

**Separate yard management from ship refits**

P0 · Feature · Interface

Give each terminal a distinct purpose. Let a curious player finish the introduction and inspect the first quote without spending anything.

**Depends on** [SY-102](01-first-refit.md#sy-102), [SY-104](01-first-refit.md#sy-104)

**Reference** [Yard terminals](../progression.md#two-terminals-ashore) · [T03](playtests.md#t03), [T04](playtests.md#t04), [T05](playtests.md#t05)

- [ ] Yard Operations shows the commissioned facility and level and permits quest reacceptance. Ship Engineering detects the main ship, runs the diagnostic and completes the introduction once.
- [ ] Show the current and next diesel rating, actual skill ownership, berth status, available and missing carried parts. Allow cancellation and a pinned parts list.
- [ ] Permit browsing without the main ship. Prevent installation when it is absent, moving, unanchored or outside the bay. No shipboard purchase action.

## SY-106

**Install Diesel Mk I at Ship Engineering**

P0 · Feature · Storage

Complete a real paid refit. Restore the named bonus before tank BeginPlay, verify the registered main hull after streaming and preserve normal resource balancing.

**Depends on** [SY-105](01-first-refit.md#sy-105)

**Reference** [Storage prices](../balance.md) · [T05](playtests.md#t05), [T06](playtests.md#t06)

- [ ] Recheck the vessel, actual Diesel Tank unlock, stock mark, yard level and inventory on confirmation. Charge exactly 2 Alloy Frames, 3 Connector Ports, 1 Filtering System and 1 Storage Cylinder from carried parts.
- [ ] Increase the internal limit from 2,000 to 2,500 L once. Keep 850 L at 850 L with flow paused. Leave external equipment unchanged. No duplicate purchase on reload.
- [ ] Have Rivet perform a short service animation after the order commits. Allow immediate departure and verify the rating after a full restart.

## SY-107

**Play through the first refit on new and returning saves**

P0 · Test · Quality

Decide whether the first playable loop is ready for a small playtest. Capture observed results alongside the game and mod revisions.

**Depends on** [SY-106](01-first-refit.md#sy-106)

**Reference** [Yard design](../README.md) · [T01](playtests.md#t01), [T02](playtests.md#t02), [T03](playtests.md#t03), [T04](playtests.md#t04), [T05](playtests.md#t05), [T06](playtests.md#t06)

- [ ] Run discovery through refit, departure and reload on both starting states. Include a crowded vessel, entry from both ends and the matched-fill startup regression.
- [ ] Record actual starting and ending part counts, volumes, repair charge and time to first service. Exercise every T06 interruption and recovery case.
- [ ] Link reproducible defects and retests. Block a build that loses progress, duplicates charges or items, breaks connected equipment or traps the ship.

## SY-108

**Enclose the drive-through yard and match Sanctuary Dock 37’s industrial finish**

P0 · Feature · World

Enclose the service quays and the full drive-through channel under one industrial hangar at (47, 8.6). Use Sanctuary Dock 37 as the in-game reference for scale, construction, surface finish, working equipment and lighting.

**Depends on** [SY-103](01-first-refit.md#sy-103), [SY-104](01-first-refit.md#sy-104), [SY-105](01-first-refit.md#sy-105), [SY-107](01-first-refit.md#sy-107)

**Reference** [Service bay](../README.md#a-drive-through-industrial-complex) · [T03](playtests.md#t03)

- [ ] Enclose both sides and roof the whole bay. Frame two always-open ship portals and retain safe access from the water.
- [ ] Compare the approach and interior with the installed game's industrial architecture. Use detailed surfaces, structure, machinery, wayfinding and distinct emergency and operational lighting.
- [ ] Verify clear passage, working stations, reload and performance on the private game copy. Document visual comparisons, tested limits and installation.

## SY-109

**Expand the yard, support the structure and open the roof to builders**

P0 · Feature · World

Rework the first playable yard using the latest playtest findings. Compare scale, underwater construction, routes and detail placement with Sanctuary Dock 37. Retain the working drive-through refit.

**Depends on** [SY-108](01-first-refit.md#sy-108)

**Reference** [Service bay](../README.md#a-drive-through-industrial-complex) · [T03](playtests.md#t03) · [T04](playtests.md#t04)

- [ ] Widen and lengthen the bay, remove approach piles and test both directions. Anchor pipes, fixtures and foundations, and check collisions on foot and underwater.
- [ ] Add a separate power room with a repairable, powered switch. Keep commissioning and refits working. Provide connected routes, hidden areas and walkable roof access.
- [ ] Leave clear rooftop space for player-built power. Check placement and reload, update the requirements and stage an isolated playtest.

## SY-110

**Match Dock 37 signage and stock the yard with recoverable salvage**

P1 · Feature · World

Finish the two halls using Sanctuary Dock 37 as a reference. Preserve legibility at interactive equipment while reducing environmental text. Investigate reported inspection crashes separately from gameplay.

**Depends on** [SY-109](01-first-refit.md#sy-109)

**Reference** [Service bay](../README.md#a-drive-through-industrial-complex) · [T03](playtests.md#t03)

- [ ] Compare in-game wayfinding and resource interactions. Remove excessive text and refit the surfaces that carried it.
- [ ] Add native harvestable junk and pickups with higher value finds in hidden spaces, including human growth supplies.
- [ ] Check collection, persistence and safe re-entry on disposable saves. Record crash findings and retest the isolated build.

## SY-111

**Redesign the yard for exploration and powered shortcuts**

P1 · Feature · World

Use a new game to study Sanctuary Dock 37 before redesigning the yard. Give players reasons to leave the quay and to revisit after restoring power.

**Depends on** [SY-110](01-first-refit.md#sy-110)

**Reference** [Service bay](../README.md#a-drive-through-industrial-complex) · [T03](playtests.md#t03) · [T04](playtests.md#t04)

- [ ] Record a fresh-save comparison of power access, vents, rooms, equipment, salvage and the roof.
- [ ] Build distinct rooms, multi-turn service tunnels, optional finds and shortcuts that open with power. Preserve the drive-through lane, both stairs, roof building space and refit loop.
- [ ] Add usable facilities and organized salvage on appropriate surfaces, including the roof. Verify movement, placement and persistence in isolation and record limits.

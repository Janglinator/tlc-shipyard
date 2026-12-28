# M2 · Yard progression and storage

Expand one proven refit into six facility levels and nine independently upgraded storage lines. Finish the yard and Rivet without changing the service lane.

[Roadmap](../ROADMAP.md) · [Working with issues](../CONTRIBUTING.md) · [Playtests](playtests.md)

## SY-201

**Choose qualifying quests and price facility expansions**

P1 · Decision · Progression

Set a progression baseline that rewards exploration and keeps the material bill separate from quest credit.

**Depends on** [SY-006](00-feasibility.md#sy-006), [SY-107](01-first-refit.md#sy-107)

**Reference** [Challenges](../progression.md#how-challenges-work) · [T07](playtests.md#t07)

- [ ] Verify a proposed four-quest set on the target build, including prerequisites and any dependence on another quest in the set. Explain the choice and any substitute.
- [ ] Record itemized expansion costs for levels 2–6 and compare with the effort of buying the associated equipment. Check that earlier tiers can provide every required part.
- [ ] Test the 113-piece Oxygen Mk IV bill with ordinary carrying capacity. Decide whether carried-only payment works or a separate hand-in design needs review.

## SY-202

**Apply challenge credit and sell six yard levels in sequence**

P1 · Feature · Progression

Make the next upgrade and its missing requirements clear to a returning or first-time player.

**Depends on** [SY-201](02-yard-storage.md#sy-201)

**Reference** [Challenges](../progression.md#how-challenges-work) · [T07](playtests.md#t07)

- [ ] Compute the level ceiling as 2 through 6 for zero through four distinct completions. Include existing saves, never count a duplicate and never spend a completion.
- [ ] Show current level, ceiling, named quests with progress, next benefit, materials and missing conditions. Allow several paid steps in one visit.
- [ ] Charge each expansion once at Yard Operations. Respect the level 1 repair cost. Unlock available offers only, keeping all ship marks independent.

## SY-203

**Define and test all 36 storage quotes**

P1 · Feature · Storage

Make the nine independent storage lines and their four sequential marks calculable from one catalog.

**Depends on** [SY-106](01-first-refit.md#sy-106)

**Reference** [Storage prices](../balance.md) · [T07](playtests.md#t07), [T08](playtests.md#t08)

- [ ] Match all totals and costs in the balance tables, including fractional kWh, base capacity, the four individual payments per line and one count per distinct ingredient.
- [ ] Check yard levels 1/3/5/6 and the actual standard skill. Use the shared Water Tank skill for salt water if there is no obtainable saltwater skill. Keep the tanks distinct.
- [ ] Cover all 36 quotes in repeatable tests, including attempts to skip marks, pay twice, use nearby parts or add a separate MOSES requirement.

## SY-204

**Preview a fixed footprint and reject obstructed mounts**

P1 · Feature · Installation

Give the player a usable fitting while protecting every existing structure and cable.

**Depends on** [SY-004](00-feasibility.md#sy-004), [SY-106](01-first-refit.md#sy-106)

**Reference** [Fit checks](../physical-refits.md#adaptive-installation) · [T08](playtests.md#t08)

- [ ] Compare adaptive fitting with a small choice of fixed mounts. Record the least complex option that supports full and compact layouts. Scan both sides of walls, access space and the Gyro Deck area.
- [ ] Show obstructing items before charging. Allow omission of optional trim. Reject blocked essential fixtures and recheck the chosen location at confirmation.
- [ ] Retain mounting position and sockets through upgrades and reloads. Never move player objects. Test both installation orders with the Gyro Deck.

## SY-205

**Install nine independent stores and fixed connections**

P1 · Feature · Storage

Extend the proven diesel path to battery, petrol, oil, two water types, oxygen, methane and CO₂ alongside diesel.

**Depends on** [SY-202](02-yard-storage.md#sy-202), [SY-203](02-yard-storage.md#sy-203), [SY-204](02-yard-storage.md#sy-204)

**Reference** [Storage prices](../balance.md) · [T05](playtests.md#t05), [T08](playtests.md#t08)

- [ ] Fit accessible dedicated connections at first installation or reuse equivalent stock connections. Separate fresh from salt water. Permit filling and drawing each resource.
- [ ] Apply each quoted capacity without adding or losing contents. Keep external tank capacity, normal equalization, existing connections and unrelated marks intact.
- [ ] Test all marks, including a reload with live connections, repeated purchases and a crowded hull. Verify the 113-piece order or record its agreed alternative.

## SY-206

**Restore the industrial complex as the yard levels up**

P1 · Feature · World

Expand the [M1 complex](01-first-refit.md#sy-110) with additional salvage and visible repairs inspired by the starting dock. Keep the two stair routes, hidden workshop and roof construction space usable at every level.

**Depends on** [SY-202](02-yard-storage.md#sy-202)

**Reference** [Service bay](../README.md#a-drive-through-industrial-complex) · [T03](playtests.md#t03), [T04](playtests.md#t04), [T07](playtests.md#t07)

- [ ] Keep existing salvage depleted after collection. Make both terminals easy to find from the water with lighting and distinctive equipment. Preserve the clear through lane with the facility dark or lit.
- [ ] Give each level a recognizable physical change that persists on reload. Keep recurring services close to the berth.
- [ ] Recheck both docking directions with the largest test builds. Keep custom story memories and further secrets in the backlog.

## SY-207

**Animate Rivet through a complete service visit**

P1 · Feature · World

Build Rivet as a recognizable rail-mounted mechanic and coordinate the arm, lens, audio and work lights with the service state.

**Depends on** [SY-106](01-first-refit.md#sy-106), [SY-204](02-yard-storage.md#sy-204)

**Reference** [Rivet](../README.md#rivet) · [T03](playtests.md#t03), [T04](playtests.md#t04), [T06](playtests.md#t06)

- [ ] Show the inactive pose, first awakening, player and vessel inspection, installation and retraction. Check both vessel orientations.
- [ ] Keep the arm clear of equipment and occupants. Shorten the movement when clearance is limited. Return to a safe pose on departure or interruption.
- [ ] Verify repeated visits and reloads never replay a purchase, with payment independent of animation timing.

## SY-208

**Verify progression, storage and the finished service bay together**

P1 · Test · Quality

Check the expanded yard on a fresh world, an existing late save and a crowded ship.

**Depends on** [SY-205](02-yard-storage.md#sy-205), [SY-206](02-yard-storage.md#sy-206), [SY-207](02-yard-storage.md#sy-207)

**Reference** [Challenges](../progression.md#how-challenges-work) · [T02](playtests.md#t02), [T03](playtests.md#t03), [T04](playtests.md#t04), [T05](playtests.md#t05), [T06](playtests.md#t06), [T07](playtests.md#t07), [T08](playtests.md#t08)

- [ ] Record all five quest ceilings, all six visual states and 36 storage outcomes. Check that completing challenges alone grants no paid equipment.
- [ ] Compare deck storage use before and after Mk I and Mk II. Record first-visit repair time, repeat travel time and heavy-order handling.
- [ ] Retest interrupted transactions, save isolation, both docking directions and existing connections against the first playable baseline.

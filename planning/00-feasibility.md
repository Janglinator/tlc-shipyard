# M0 · Technical feasibility

Record what the current game build actually supports. An experiment can close with a documented limitation, but dependent work needs a viable approach or a revised requirement.

[Roadmap](../ROADMAP.md) · [Working with issues](../CONTRIBUTING.md) · [Playtests](playtests.md)

## SY-001

**Establish a reproducible mod build and isolated test saves**

P0 · Research · Tooling

Find the smallest supported workflow that can load, identify and cleanly disable original ShipYard content on one PC game build.

**Depends on** None

**Reference** [Contributing](../CONTRIBUTING.md) · [T01](playtests.md#t01)

- [ ] Record game build, platform, compatible tools, versions, setup steps and the command or procedure for building and installing a minimal test package.
- [ ] Show a unique version marker once per launch, then remove the package and verify a clean launch. Document how to repeat from a clean checkout.
- [ ] Prepare disposable pre-beacon, post-beacon and crowded-boat test cases outside the repository. Rehearse restoring a copy. Keep personal saves, game binaries and raw logs out of Git.

## SY-002

**Verify save isolation, migration and rollback**

P0 · Research · Persistence

Identify a durable way to associate a yard, refits and preferences with the correct save and vessel before adding permanent state.

**Depends on** [SY-001](00-feasibility.md#sy-001)

**Reference** [Carried parts](../progression.md#carry-craft-and-confirm) · [T02](playtests.md#t02), [T06](playtests.md#t06)

- [ ] Round-trip a harmless test value across manual save, autosave, full restart and an earlier save. Load a different world and verify isolation.
- [ ] Document how new, pre-mod, copied and incompatible data are distinguished. Test missing or interrupted state without altering the originals.
- [ ] Specify a recoverable purchase boundary for carried materials and installed marks. Record how to stop a downgrade with excess contents and how to restore matching state.

## SY-003

**Prove an internal diesel upgrade preserves fuel and deck equipment**

P0 · Research · Storage

Prove the internal tank can be identified and changed independently of the network total. Work on a disposable vessel with all transfers paused.

**Depends on** [SY-001](00-feasibility.md#sy-001)

**Reference** [Storage prices](../balance.md) · [T05](playtests.md#t05), [T06](playtests.md#t06)

- [ ] Record how to read the owned Diesel Tank skill, carried parts, internal capacity, actual volume, and separate connected tank values.
- [ ] Demonstrate 850 L in 2,000 L becoming 850 L in 2,500 L. Check after reload and after disconnecting and reconnecting a deck tank. Preserve external contents, hoses and ratings.
- [ ] Demonstrate a safe recovery when 2,300 L exceeds the stock limit. Record any unavailable operation and its effect on the proposed refit before accepting a workaround.

## SY-004

**Survey the proposed yard site and test two-way clearance**

P0 · Research · World

Determine whether a persistent facility at grid (47, 8.6) can serve both an unmodified hull and heavily customized boats.

**Depends on** [SY-001](00-feasibility.md#sy-001)

**Reference** [Service bay](../README.md#a-drive-through-industrial-complex) · [T03](playtests.md#t03)

- [ ] Record the surveyed location, orientation, existing objects and approach hazards on new and established saves. Test a temporary, removable bay with an approximately 50 m working section.
- [ ] Approach from both ends with tall, wide, stern and under-hull attachments. Record measured clearances, waterline boarding access and any blocked configurations.
- [ ] Identify how to distinguish the main hull and anchor state from other vehicles and wave movement. Verify that leaving and reloading creates no duplicate or trapped vessel.

## SY-005

**Test a ship-only Engineering app in PECO OS**

P1 · Research · Interface

Prefer the existing ship terminal. Determine whether an Engineering entry can coexist with its native apps before designing a separate screen.

**Depends on** [SY-001](00-feasibility.md#sy-001)

**Reference** [Engineering](../systems.md#shipboard-engineering) · [T09](playtests.md#t09)

- [ ] Identify the ship terminal independently of a fixed coordinate. Prototype one read-only vessel value and one reversible cosmetic preference. Keep shore terminals unchanged.
- [ ] Check mouse, keyboard, controller focus, back, close, reopen, existing applications and cartridges. Record behavior after a reload and with a missing or relocated terminal.
- [ ] Document the supported extension point or the specific blocker. Choose the native app or a PECO-style cabinet interface with shared state. The first diesel refit must remain usable either way.

## SY-006

**Verify Beacon 49 discovery and quest credit on existing saves**

P0 · Research · Quests

Identify reliable evidence of Beacon 49 activation, prior challenge completion and quest progress on the selected build.

**Depends on** [SY-001](00-feasibility.md#sy-001)

**Reference** [Back in Service](../README.md#back-in-service) · [T02](playtests.md#t02), [T07](playtests.md#t07)

- [ ] Compare a visit before activation, activation during play and a world with Signals From Silence complete. Distinguish Sanctuary Dock 37 from the relay.
- [ ] Demonstrate one optional quest and map marker on activation and on first eligible load. Check repeated loads and completed quests for duplicates or replayed rewards.
- [ ] Record which candidate engineering quests expose distinct completion evidence, including completions earned before installation. Identify unsupported quest or marker operations explicitly.

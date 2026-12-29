# ShipYard development roadmap

First prove that a player can leave the yard with a better ship and exactly the agreed parts spent. Six [GitHub milestones](https://github.com/Janglinator/tlc-shipyard/milestones) organize 47 original work items. The table counts those items. The [M2 test record](docs/m2.md#sy-209) also covers four playtest follow-ups for the shore controls, Rivet, startup and [lower-deck fixes](docs/m2.md#sy-212). These milestones are separate from the six yard levels a player buys in the game.

The [first M5 follow-up](docs/m5.md#sy-506) covers the berth, wall seams, commissioning and Ship Engineering. The [second](docs/m5.md#sy-507) adds a six-level Yard Operations console, maintenance readouts and a shared cargo hold.

[Shared crafting and cargo expansion](docs/m5.md#sy-508) add a purchase at every yard level. [Cargo marks](docs/m5.md#sy-510) match levels 1 through 6, with repeatable extensions beyond Mk VI.
[Rivet’s guidance display](docs/m5.md#sy-509) tracks the ship and shows clearance while the player browses refits.
[Named playtest saves](docs/m5.md#sy-511) separate the eight prepared scenarios from ordinary campaigns.

The [revised economy](docs/m5.md#revised-prices-and-full-ship-fixtures) applies the [tank](balance.md#tank-parts-by-mark) and [machine prices](systems.md#integrated-production) to new purchases. The final two scenarios compare fully upgraded ships with and without a deck build. Unassisted campaign notes are optional.

## First playable target

Start with an ordinary boat carrying **850 L of diesel**. Activate Beacon 49, or load an existing save that has already done so. Find the yard, sail through the bay, restore power, wake Rivet and buy Diesel Mk I. With transfers isolated or matching fill ratios, on departure and after a reload the player should have **850 L in a 2,500 L tank**, one charge for parts and every deck attachment still connected.

Test the full refit inside the [expanded shipyard](docs/m1.md#sy-109--expanded-shipyard), including the [three wrench repairs, charging and startup](docs/m2.md#sy-211), then Rivet’s work on the hull. [M2 results](docs/m2.md) cover the 36 storage upgrades and restored hall. [M3 results](docs/m3.md) cover the onboard PECO app, helm gauges, reserve scope, removable fittings and live transfers. [M4 results](docs/m4.md) cover nine production lines, front corner roof brackets, two wall banks for the universal trunk and wireless coverage. [T09](docs/m3.md#t09--rendered-input) exercised keyboard, mouse and emulated Xbox input. A lost save, silent loss of contents, duplicate charge or trapped ship blocks a playable build.

## Milestones

| Milestone and work items | Items | Completion evidence |
| --- | ---: | --- |
| [M0 · Technical feasibility](planning/00-feasibility.md) | 6 | Repeatable test setup and documented results for save identity, capacity, placement, PECO and quest state. Record an alternative for any unsupported operation. |
| [M1 · First playable refit](planning/01-first-refit.md) | 11 | Stock and crowded ships clear the roofed bay in either direction. Native salvage stays collected on return. Both starting saves complete the Diesel Mk I loop, including interrupted payments, reload and safe recovery. |
| [M2 · Yard progression and storage](planning/02-yard-storage.md) | 8 | Six yard levels, four challenge credits, 36 verified quotes, nine working storage lines, crowded-ship fit checks, an explorable complex and animated Rivet. |
| [M3 · Onboard controls and plumbing](planning/03-ship-controls.md) | 8 | PECO-style navigation, reversible Appearance, working gauges and reserves, dedicated outlets, flow limits and retractable lines. |
| [M4 · Production and distribution](planning/04-production.md) | 9 | Nine machines, measured 50% / 100% / 200% output, dedicated ports for simultaneous transfers and limited wireless power. |
| [M5 · Handling and release](planning/05-release.md) | 5 | Measured handling improvements, economy review, installable package, clean installation and recovery evidence for a release decision. |

[The aft moonpool](docs/m5.md#sy-519) opens at yard level 2 with optional dive power, healing and three sonar marks.

**M5 playtest status.** The [seven handling upgrades](docs/m5.md) are available for isolated testing. [Hold public release](docs/m5.md#sy-505--candidate-verdict) pending the [remaining clean-install tests](https://github.com/Janglinator/tlc-shipyard/issues/51). Preserve the matching mod and profile when testing an upgraded save.

Milestone order expresses delivery priority. Use the dependencies on each issue to identify parallel work. A research issue records a finding even if the idea fails. Dependent implementation needs a workable outcome or an agreed revision. Schedule estimates follow the feasibility tests.

## Decisions carried into M1

- Use world-local native save variables, a schema version and a persistent vessel key for the mark. Keep M0 fixtures separate. Complete each payment before animating the work.
- Restore the named capacity bonus before the tank begins play. Verify the live main hull again after streaming. Keep normal balancing enabled.
- Enclose both quays and the east–west channel at (47, 8.6) under one roof. Leave a 40 m lane between 96 m quays. Keep both approaches clear of buoys and piles. Fit lights to the portals and keep four boarding ramps. Preserve existing salvage, builds and wildlife. [Use light and color for wayfinding](docs/m1.md#sy-110--wayfinding-and-salvage). Use [maintenance passages and powered shortcuts](docs/m1.md#sy-111--explorable-shipyard) to connect the working rooms. Stock recoverable junk and supplies once per world. Reserve the higher-value items for exploration.
- Place the switchboard and breaker in the power room. Connect both halls to the roof by stairs, include maintenance detours and leave a 44 m square open for independent power builds. Check the mounts, submerged foundation and wall collision on foot and in the water.
- Prefer the ship’s native PECO desktop for onboard Engineering. Repeat [T09](planning/playtests.md#t09) after input changes. Only the two shore consoles authorize purchases.

## Feasibility questions

| Issue | What we need to learn | Unblocks |
| --- | --- | --- |
| [SY-001](planning/00-feasibility.md#sy-001) | Can a second developer reproduce a minimal build and restore a clean test world? | All five experiments below |
| [SY-002](planning/00-feasibility.md#sy-002) | Can yard and ship changes survive reload and rollback without leaking across saves? | Saving and order recovery |
| [SY-003](planning/00-feasibility.md#sy-003) | Can we change only the internal tank while preserving quantities and deck gear? | Diesel Mk I and storage design |
| [SY-004](planning/00-feasibility.md#sy-004) | Can both stock and customized ships traverse the proposed site at (47, 8.6)? | Bay location and physical dimensions |
| [SY-005](planning/00-feasibility.md#sy-005) | Can a ship-only Engineering app preserve PECO's native controls and applications? | Choice of onboard interface |
| [SY-006](planning/00-feasibility.md#sy-006) | Can discovery and challenge credit be recovered on an older save? | Quest and progression rules |

**M1 result.** The [two-world test record](docs/m1.md#sy-107--acceptance) supports a small playtest with isolated profiles. Prioritize human checks of keyboard focus, boarding and handling. Preserve the pre-mod recovery path. See [#5](https://github.com/Janglinator/tlc-shipyard/issues/5) for PECO validation.

## Decisions to make from evidence

| Decision | Starting position | Evidence needed |
| --- | --- | --- |
| [PECO or separate panel](planning/00-feasibility.md#sy-005) | Prefer an Engineering app on the ship's PECO desktop. Use the cabinet as fallback. | Native apps intact, input focus restored, preferences retained on both paths. |
| [Challenge pool and yard prices](planning/02-yard-storage.md#sy-201) | Four qualifying completions, then pay for each expansion. Keep inventory-only payment. | Verified quest flags and dependencies, available parts by level, practical handling of a 113-piece oxygen order. |
| [Installation complexity](planning/02-yard-storage.md#sy-204) | Keep tanks below deck and check wall space for Trunk B before installing the first new tank type. | [Loaded ship and storage checks](docs/m5.md#sy-513). The optional step still uses deck stations. |
| [Reserve scope](planning/03-ship-controls.md#sy-304) | Protect supplies from automatic consumption. | ShipYard automatic inputs only. Native propulsion and external transfers can draw below the reserve. |
| [Functional removal](planning/03-ship-controls.md#sy-307) | Keep cosmetic changes reversible at sea. Preserve working systems until removal is safe. | [Removal policy](docs/m3.md#sy-307--removal-decision) keeps paid systems installed and checks blockers before stowing the service step. |
| [Production costs](planning/04-production.md#sy-401) | Reward compactness early and throughput late. | Comparable deck output, energy and material measurements. |
| [Universal cable selection](planning/04-production.md#sy-407) | Keep each resource on a dedicated, labelled socket. | The [M4 trial](docs/m4.md#sy-408--universal-trunk) restored six leads on the original pass-through. [#61](https://github.com/Janglinator/tlc-shipyard/issues/61) replaces those junctions with direct storage connections. Check both banks in [T10](planning/playtests.md#t10). |

Keep [deferred ideas](backlog.md) outside these milestones. Gas compression and icebreaking remain conditional. Record a decision before promoting either to a delivery commitment.

## Using this plan

- The [design requirements](README.md#design-requirements) define behavior. The milestone files describe scope and acceptance checks. Follow [GitHub Issues](https://github.com/Janglinator/tlc-shipyard/issues) for current status, dependencies and test results. Publish later work items as earlier milestones settle the open questions.
- **P0** covers the first playable loop and data integrity. **P1** covers the remaining planned work, including early experiments that can proceed independently.
- Each issue has a stable SY identifier, type, area, dependencies, source requirement, playtest references and acceptance checks. The SY identifier is separate from GitHub's issue number.
- See [contributing](CONTRIBUTING.md) for issue preparation and completion criteria. [T01–T12](planning/playtests.md) describe the planned evidence. Track results on the linked issues.

# M5 · Handling and release

Finish the ship upgrades and check installation, progression, performance and recovery on the builds we intend to support.

[Roadmap](../ROADMAP.md) · [Working with issues](../CONTRIBUTING.md) · [Playtests](playtests.md)

## SY-501

**Tune engines, propellers and transmission independently**

P1 · Feature · Handling

Sell propulsion improvements with distinct effects while retaining the normal steering and engine controls.

**Depends on** [SY-205](02-yard-storage.md#sy-205), [SY-404](04-production.md#sy-404)

**Reference** [Ship handling](../systems.md#propulsion-and-hull) · [T11](playtests.md#t11), [T12](playtests.md#t12)

- [ ] Set unlock levels, costs and values for diesel injection, electric motors, propellers and transmission. Explain the next effect at the terminal.
- [ ] Measure diesel and electric savings independently. Propellers increase maximum speed only. Transmission affects acceleration and reverse speed.
- [ ] Repeat a controlled route with all upgrades installed. Verify persistence, unobstructed cylinder access and no free energy with heat recovery.

## SY-502

**Improve hull durability, armor and stabilization**

P1 · Feature · Handling

Improve survival and handling while preserving the original vessel shape and manual repair loop.

**Depends on** [SY-205](02-yard-storage.md#sy-205), [SY-302](03-ship-controls.md#sy-302), [SY-308](03-ship-controls.md#sy-308)

**Reference** [Ship handling](../systems.md#propulsion-and-hull) · [T08](playtests.md#t08), [T09](playtests.md#t09), [T12](playtests.md#t12)

- [ ] Define and display costs, prerequisites and effects. Separate maximum durability from reduced impact and creature damage. Document damage handling when the limit increases.
- [ ] Compare rough-water motion with the existing stabilizer and the upgraded one. Check combined effects, anchoring, docking and ordinary repairs.
- [ ] Disable optional armor visuals without changing protection. Check player paint, attachment positions and existing equipment after reload.

## SY-503

**Playtest the complete economy and compatibility matrix**

P1 · Test · Quality

Implement the revised integrated tank and machinery prices. Verify the full economy against native equipment and document compatibility evidence. Unassisted campaign play is a separate, optional maintainer playtest.

**Depends on** [SY-306](03-ship-controls.md#sy-306), [SY-308](03-ship-controls.md#sy-308), [SY-403](04-production.md#sy-403), [SY-404](04-production.md#sy-404), [SY-405](04-production.md#sy-405), [SY-406](04-production.md#sy-406), [SY-408](04-production.md#sy-408), [SY-409](04-production.md#sy-409), [SY-501](05-release.md#sy-501), [SY-502](05-release.md#sy-502)

**Reference** [Storage prices](../balance.md) · [T07](playtests.md#t07), [T08](playtests.md#t08), [T09](playtests.md#t09), [T10](playtests.md#t10), [T11](playtests.md#t11), [T12](playtests.md#t12)

- [ ] Verify all 63 tank and machine payments, rare ingredients, overall totals and deck alternatives. Preserve the matched voyage evidence and distinguish assisted tests from ordinary progression.
- [ ] Record all recipe and rate changes in the design tables and retest affected orders. Include the largest load, gas capacity, blocked outputs, weather and recovery.
- [ ] Verify user input, crowded geometry, terminal fallback, reload and performance against baseline. Record compatible versions, unresolved conflicts and impacts.

## SY-504

**Package a repeatable release candidate with recovery instructions**

P1 · Task · Release

Prepare a reviewable package and instructions for users with existing saves.

**Depends on** [SY-503](05-release.md#sy-503)

**Reference** [Contributing](../CONTRIBUTING.md) · [T01](playtests.md#t01), [T06](playtests.md#t06), [T12](playtests.md#t12)

- [ ] Build from a clean revision. Document the exact game, loader and tool versions, reproducible steps, installation paths, conflicts, upgrade path and known limitations.
- [ ] Inspect the package for personal data, saves, credentials, debug material and game assets. Include applicable licenses, third-party notices and a changelog.
- [ ] Test clean installation, migration and documented rollback with excess contents. Include a restore procedure verified on a copy and explain what persists.

## SY-505

**Verify a release candidate from a clean install**

P1 · Test · Release

Make the release decision from evidence collected on the packaged build.

**Depends on** [SY-504](05-release.md#sy-504)

**Reference** [Contributing](../CONTRIBUTING.md) · [T01](playtests.md#t01), [T02](playtests.md#t02), [T03](playtests.md#t03), [T04](playtests.md#t04), [T05](playtests.md#t05), [T06](playtests.md#t06), [T07](playtests.md#t07), [T08](playtests.md#t08), [T09](playtests.md#t09), [T10](playtests.md#t10), [T11](playtests.md#t11), [T12](playtests.md#t12)

- [ ] Run all twelve cases on the recorded revision and intended game builds. Include fresh and existing worlds, both input methods where supported, and a heavily modified vessel.
- [ ] Link results and remaining problems. Reproduce and resolve save damage, lost or duplicated purchases, displaced equipment and trapped ships before recommending release.
- [ ] Record a release or hold recommendation, tested versions and outstanding limitations. Leave publication as a separate maintainer action.

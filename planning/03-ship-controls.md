# M3 · Onboard controls and plumbing

Operate the ship through a PECO-style interface. Preserve existing builds and make the benefit of each yard level visible aboard ship.

[Roadmap](../ROADMAP.md) · [Working with issues](../CONTRIBUTING.md) · [Playtests](playtests.md)

## SY-301

**Deliver Engineering through the selected PECO-style interface**

P1 · Feature · Interface

Use the PECO feasibility result to operate installed systems from the ship. Keep preferences and readouts independent of the screen that hosts them.

**Depends on** [SY-005](00-feasibility.md#sy-005), [SY-101](01-first-refit.md#sy-101)

**Reference** [Engineering](../systems.md#shipboard-engineering) · [T09](playtests.md#t09)

- [ ] Use the existing ship terminal if supported. Otherwise use a reachable cabinet display with the same navigation. Keep one active interface without duplicate apps or settings.
- [ ] Reach Overview, Storage, Machinery and Appearance, including a clear empty state for locked or uninstalled equipment. Preserve native apps, keyboard and mouse behavior, controller focus and normal exit.
- [ ] Recover from a missing or relocated terminal without resetting data. No onboard action can purchase a refit or expand the yard.

## SY-302

**Make cosmetic changes reversible through Appearance**

P1 · Feature · Interface

Let players choose the look of their own ship at sea, without affecting purchased functions.

**Depends on** [SY-204](02-yard-storage.md#sy-204), [SY-301](03-ship-controls.md#sy-301)

**Reference** [Removal rules](../physical-refits.md#removing-modifications) · [T09](playtests.md#t09)

- [ ] Toggle individual optional changes and all optional visuals together. Restore the original finish for free while preserving paid effects and usable indicators.
- [ ] Remember choices on reload and later marks. If a new build blocks restoration, name the obstruction and leave the item off.
- [ ] Verify no invisible collision, displaced module, disconnected cable or paint loss. Include one representative optional visual even before the final hull art.

## SY-303

**Show storage gauges, alerts and time to reserve**

P1 · Feature · Interface

Give the helm and Engineering consistent readings with a distinction between installed capacity, external storage and usable supply.

**Depends on** [SY-205](02-yard-storage.md#sy-205), [SY-301](03-ship-controls.md#sy-301)

**Reference** [Onboard controls](../systems.md#storage-and-onboard-controls) · [T09](playtests.md#t09), [T10](playtests.md#t10)

- [ ] Show installed lines with resource names, units, actual amount, capacity and flow. In Engineering show the protected amount and the amount available to automation.
- [ ] Link each waiting state to an actionable reason. Use text or symbols in addition to colored lamps. Keep the helm readable at different UI scales.
- [ ] For 550 L in 2,000 L with 20% protected at 30 L/min net draw show five minutes. Handle steady, filling and unknown rates without a misleading estimate.

## SY-304

**Define and enforce reserve limits for automatic consumers**

P1 · Feature · Systems

Protect a player-selected amount independently per resource and state exactly which consumers honor the setting.

**Depends on** [SY-205](02-yard-storage.md#sy-205), [SY-301](03-ship-controls.md#sy-301)

**Reference** [Onboard controls](../systems.md#storage-and-onboard-controls) · [T10](playtests.md#t10)

- [ ] Test whether deck equalization, exports and propulsion can obey the selected reserve. Document the chosen scope and show any external draws that can bypass it.
- [ ] Unlock settings with yard level 2. Store a percentage per resource. At a threshold of 400 L, a draw from 405 L must never take protected units. Pause a cycle that cannot complete.
- [ ] Retain settings after restart and capacity changes. A newly raised threshold must never create contents or prevent a player from seeing why a consumer paused.

## SY-305

**Upgrade transfer rates and add dedicated placeable sockets**

P1 · Feature · Systems

Reward improved yard infrastructure while preserving the need for cable runs on early ships.

**Depends on** [SY-205](02-yard-storage.md#sy-205)

**Reference** [Plumbing](../systems.md#plumbing-power-and-transfer) · [T08](playtests.md#t08), [T10](playtests.md#t10)

- [ ] Offer per-resource flow upgrades from yard level 2, including electricity. Record parts and bidirectional limits. Keep source, cable and destination bottlenecks effective.
- [ ] Verify each level 2 purchase unlocks two identical movable sockets connected directly to its internal store. Allow either on the main ship’s walls, ceiling and floor. Keep original fixed sockets immovable and the two water types separate.
- [ ] Verify multiple outlets cannot multiply a shared rate limit. Reposition a placeable outlet, reload and test ordinary deck equipment.

## SY-306

**Add retractable cable and hose sockets**

P1 · Feature · Systems

Offer a level 4 reel that supplies a compatible line without consuming an inventory cable.

**Depends on** [SY-305](03-ship-controls.md#sy-305)

**Reference** [Plumbing](../systems.md#plumbing-power-and-transfer) · [T10](playtests.md#t10)

- [ ] Confirm a matching storage line and a clear mount before installing. Test with no loose cables in the player's inventory.
- [ ] Allow a reach of 20 m, retain connected endpoints and retract an unattached end on release.
- [ ] Handle overextension, disconnection, boarding and reload without leaving duplicate items or dangling connections. Verify shared flow limits still apply.

## SY-307

**Decide removal and reinstallation rules for working equipment**

P1 · Decision · Installation

Separate at-sea cosmetic controls from removal that affects capacity, supports, connections or dependent machines.

**Depends on** [SY-205](02-yard-storage.md#sy-205), [SY-302](03-ship-controls.md#sy-302)

**Reference** [Removal rules](../physical-refits.md#removing-modifications) · [T06](playtests.md#t06), [T08](playtests.md#t08), [T09](playtests.md#t09)

- [ ] Specify allowed removal, refund and reinstallation terms for structural and functional parts. Preserve the ability to remove unwanted cosmetic changes at sea.
- [ ] Demonstrate how to identify and protect attached player builds. Test a 2,300 L load against the stock 2,000 L capacity and explain the 300 L excess.
- [ ] If a functional operation cannot be made safe, label it unavailable. Capture the agreed outcome before implementing removal behavior.

## SY-308

**Support safe structural removal and enforce the functional policy**

P1 · Feature · Installation

Apply the removal decision to each relevant part without silently rearranging the ship.

**Depends on** [SY-307](03-ship-controls.md#sy-307)

**Reference** [Removal rules](../physical-refits.md#removing-modifications) · [T06](playtests.md#t06), [T08](playtests.md#t08), [T09](playtests.md#t09)

- [ ] Allow a clear removable structure to come off aboard the ship. Identify the precise blocker when it supports gear or is occupied. Restore usable space and collision together.
- [ ] Keep functional fixtures intact unless removal was explicitly approved and the safety checks pass. Test links, dependencies, stored quantities, failure and reload.
- [ ] Verify cancellation and retries never grant duplicate parts or bypass purchase rules.

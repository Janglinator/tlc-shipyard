# M4 · Production and distribution

Give every machine explicit inputs, outputs and limits. Measure the value of integrated equipment against the same deck installation.

[Roadmap](../ROADMAP.md) · [Working with issues](../CONTRIBUTING.md) · [Playtests](playtests.md)

## SY-401

**Set production recipes, throughput references and energy costs**

P1 · Decision · Balance

Establish how to measure an upgrade against one equivalent deck machine under identical conditions.

**Depends on** [SY-208](02-yard-storage.md#sy-208)

**Reference** [Production](../systems.md#integrated-production) · [T11](playtests.md#t11)

- [ ] Record rates, costs, inputs, outputs and test conditions for all nine machines. Pick a measurable alternative reference when a deck equivalent does not exist.
- [ ] Price each installation and its improvements. Test the higher material cost against the benefit of space and maintenance saved. Check each refinery and Sabatier payment against the exotic inputs in one, one and two deck machines respectively.
- [ ] Specify 50%, 100% and 200% output at facility levels 4, 5 and 6, including energy per unit and a consistent interval for weather-dependent generation.

## SY-402

**Build the shared machinery cabinet and production controls**

P1 · Feature · Systems

Fit one lower-deck cabinet and synchronize its working switches and indicators with Engineering.

**Depends on** [SY-303](03-ship-controls.md#sy-303), [SY-304](03-ship-controls.md#sy-304), [SY-401](04-production.md#sy-401)

**Reference** [Cabinet](../systems.md#integrated-machinery-cabinet) · [T09](playtests.md#t09), [T10](playtests.md#t10), [T11](playtests.md#t11)

- [ ] Use the same footprint through all marks. Populate blank positions on installation. Confirm the cabin PECO and any cabinet fallback share a single control state.
- [ ] Require the relevant internal stores before purchase. Check all inputs, reserves, power and space for every output before a cycle. A blocked cycle consumes nothing and explains why.
- [ ] Show off, running and waiting states. Pause production without stopping generation or propulsion. Restore only previously enabled machines on resume. Check restart and reload.

## SY-403

**Produce fresh water and oxygen aboard the ship**

P1 · Feature · Production

Install and independently improve desalination, rain collection and the oxygen compressor.

**Depends on** [SY-402](04-production.md#sy-402)

**Reference** [Production](../systems.md#integrated-production) · [T11](playtests.md#t11)

- [ ] Require salt water and power for desalination. Feed only fresh water to the destination. Add rainwater only in suitable weather and within tank capacity.
- [ ] Consume electricity for atmospheric compression and produce oxygen only. Verify each machine stops with a full output or insufficient required input.
- [ ] Measure each output at all three marks against the approved references and retain normal deck production.

## SY-404

**Recover engine exhaust and useful heat**

P1 · Feature · Production

Use available engine byproducts once and avoid creating self-sustaining power.

**Depends on** [SY-402](04-production.md#sy-402)

**Reference** [Production](../systems.md#integrated-production) · [T11](playtests.md#t11)

- [ ] Collect available CO₂ into its tank without duplicating exhaust already routed externally. A full tank stops recovery without disabling the engine.
- [ ] Convert only documented waste heat into shared electricity. Account for efficiency improvements and respect battery capacity and load.
- [ ] Compare engine off, diesel, electric-only and external exhaust draws. Record net energy at all three marks and reject any self-powering loop.

## SY-405

**Run the integrated refinery and Sabatier reactor**

P1 · Feature · Production

Make dual-output production predictable so players can diagnose a stopped line without losing scarce inputs.

**Depends on** [SY-402](04-production.md#sy-402)

**Reference** [Production](../systems.md#integrated-production) · [T11](playtests.md#t11)

- [ ] Require internal crude, electricity, diesel and petrol storage for the refinery. Convert crude into both fuels at the agreed costs.
- [ ] Require fresh water, CO₂, electricity, oxygen and methane storage for the reactor. Credit both gases in the same cycle.
- [ ] Fill only one output, hit an input reserve and reload mid-cycle. Confirm no lost or duplicated resources and resume safely. Measure both outputs for each mark.

## SY-406

**Integrate solar roofing and compact wind generation**

P1 · Feature · Production

Provide maintenance-free generation that respects existing roof builds and does not force turbines to retract while sailing.

**Depends on** [SY-402](04-production.md#sy-402)

**Reference** [Production](../systems.md#integrated-production) · [T08](playtests.md#t08), [T11](playtests.md#t11)

- [ ] Fit a flush solar surface and compact wind hardware without displacing mounts. Keep rotor clearance valid at every mark. Document the coverage rule.
- [ ] Test darkness and calm conditions, sailing and anchoring, full storage and shared loads. Report the relevant waiting state.
- [ ] Compare production over matching weather intervals at 50%, 100% and 200%. Retain optional deck generation.

## SY-407

**Choose how a universal extender selects its outputs**

P1 · Decision · Systems

Compare ways to assign outgoing resources without making ordinary dedicated wall outlets configurable.

**Depends on** [SY-305](03-ship-controls.md#sy-305)

**Reference** [Plumbing](../systems.md#plumbing-power-and-transfer) · [T10](playtests.md#t10)

- [ ] Walk through one trunk carrying electricity and both water types using a sketch or prototype. Show how the player recognizes the chosen water type before connecting it.
- [ ] Compare output assignment options for keyboard, mouse and controller use. Record the choice and its tradeoffs.
- [ ] Define how to handle ambiguous connections, changing an active output, disconnects, empty supply and saved selections.

## SY-408

**Carry multiple resources simultaneously over one universal cable**

P1 · Feature · Systems

Offer paired extenders and a single trunk at level 5 using the agreed output-selection method.

**Depends on** [SY-407](04-production.md#sy-407)

**Reference** [Plumbing](../systems.md#plumbing-power-and-transfer) · [T10](playtests.md#t10)

- [ ] Feed at least fresh water, salt water and electricity separately at one end and draw all three concurrently from matching outputs at the other.
- [ ] Verify compatibility and isolation for every supported resource, including the remaining gases and fuels. Stop one channel without mixing supplies or stopping other channels.
- [ ] Preserve selections and limits through cable changes and reloads. Document per-resource rates and purchase costs.

## SY-409

**Bound wireless electrical distribution on the vessel**

P1 · Feature · Systems

Offer level 6 wireless power with a visible limit that preserves the value of wired equipment.

**Depends on** [SY-305](03-ship-controls.md#sy-305)

**Reference** [Plumbing](../systems.md#plumbing-power-and-transfer) · [T10](playtests.md#t10)

- [ ] Define and document range, eligibility, draw, build price and shore behavior.
- [ ] Preview coverage and explain out-of-range equipment. Verify that approaching a powered dock respects the agreed boundary.
- [ ] Test a receiver moving across the boundary and a receiver that also has a cable. Verify power is paid once and availability survives reload.

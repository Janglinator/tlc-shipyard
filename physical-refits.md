# ShipYard · Fitting upgrades around player builds

**Agreed direction** · Preserve player construction, keep one footprint across all marks and let players remove modifications from aboard the ship. Rivet never moves, scraps, hides, unplugs or replaces anything the player placed. The [M3 decision](docs/m3.md#sy-307--removal-decision) protects functional equipment.

## One footprint, several marks

Keep the bulk of an integrated tank inside the hull. Expose a small service panel with the resource name, gauge and dedicated fittings. A shared [machinery cabinet](systems.md#integrated-machinery-cabinet) houses the controls for installed machines.

The first installation establishes the functional footprint. Higher marks change details within it. Keep the mounting surface, socket positions, connection identities and amount stored constant through an upgrade. A player who made room for Oxygen Mk I has already made room for Mk IV.

This matters on the existing boat. The [boat reference](https://thelastcaretaker.wiki.gg/wiki/The_Boat) describes the stock battery and diesel tank as inaccessible. [Channel37](https://thelastcaretaker.game/support/) confirms that players can build beneath the hull. Even a cable extender can obstruct the [Gyro Deck](https://thelastcaretakergame.org/guides/a-place-to-land), with [reports of conflicts on the inside of the stern](https://steamcommunity.com/app/1783560/discussions/0/572667758936933137/). No wall, roof or underside location is guaranteed empty.

## Removing modifications

Players should be able to remove an unwanted change at any time, including at sea. Buying new capabilities still requires the [shipyard](progression.md). Classify each part of a refit separately. A valve cover can come off while its working socket stays connected.

| Category | Player control | What stays intact |
| --- | --- | --- |
| Cosmetic | Remove or restore an individual visual change aboard the ship at any time. | Keep the paid upgrade, performance, underlying paint and player attachments. A removed visual leaves no collision or occupied build space. |
| Structural | Allow removal aboard the ship. If something depends on the structure, identify the exact attachment or occupied area to clear first. | Preserve supported builds and occupants. Remove the physical structure and its collision together once clear. |
| Functional | Keep switches and normal machine controls available. Removal and downgrades are unavailable, including when empty. | Protect stored resources, live connections, installed dependencies and access to essential controls. |

**Appearance page.** In [shipboard Engineering](systems.md#shipboard-engineering), provide individual toggles and *Hide all optional visuals*. Keep cosmetic changes free and reversible. Remember the player's choices per vessel across saves, refits and later marks. If an obstruction prevents restoring a visual, leave it off and show the conflict. Clearing an obstruction must never re-enable trim the player deliberately removed.

**Example.** A player dislikes the new armor panels. They switch off the armor appearance while underway. The original hull finish is visible, protection stays active and the choice survives the next armor upgrade.

**Functional removal is unavailable.** Show any excess before a player tries to revert. For example, reverting a 2,500 L diesel tank holding 2,300 L to its 2,000 L stock capacity requires transferring or using at least 300 L first. Never discard the surplus, unplug hoses or dismantle dependent equipment automatically. No parts are refunded or sold back. No reinstall action exists for functional items. Keep a matching pre-refit backup for rollback. An unplugged movable outlet can still be repositioned at level 3.

**Structural parts.** A new forward tank fitting includes one optional shared service step per hull. It starts stowed. Deploy it on an unobstructed station and remove or reinstall it from Engineering at sea for free. The paid fitting stays put. No inventory item changes hands. Show the selected station and require confirmation. Cancel on exit. Refuse to remove a support under attachments, occupants, equipment or crossing lines. Recheck on confirmation and preserve the saved station through reload.

## Physical design limits

- Keep the lower-deck cabinet and controls accessible. Add each machine to an existing blank position. All marks use the same space.
- Reuse compatible stock connections. Preserve the access needed to operate valves, retractable reels, engine cylinders and repair points.
- Keep roof mounts clear for solar upgrades. Check the full rotor sweep of wind equipment and propellers. A moving or load-bearing part cannot be treated as optional trim.
- Preserve the ship's paint, attachment surfaces and handling when changing appearance. Additional decorative details are [deferred](backlog.md#enhancements).

## Adaptive installation

**M2 implementation.** Use [22 fixed forward stations](docs/m2.md#sy-204), a full or compact fit, and a preview that follows the ship. Reuse native battery and diesel connections. Keep the stern clear. The broader design follows.

 The sequence below describes the desired experience. If automatic selection proves too complex, offer a few predefined mounts and let the player choose one that passes the fit check. In either case, preserve existing builds and verify clearance before charging.

From [Ship Engineering](progression.md), select a refit and see the change outlined on the actual vessel. Preview from the yard and allow the player to walk aboard to inspect it. Nothing is installed during the preview.

1. **Find placements.** Check a short list of ship-specific locations, including both sides where practical. Prefer an existing compatible fixture, then an open mount. Show the player any alternatives. Fixed mounts are limited to these positions, preserving the value of midgame placeable sockets.
2. **Check the working space.** Include existing machinery, cables crossing the proposed route, fittings behind thin walls, doors, ladders, maintenance access, moving parts and room to approach and attach a hose. Keep clear of the stern area needed by the Gyro Deck, including on boats without it. Check loose objects and occupants before moving Rivet's arm.
3. **Show the result.** List what fits, what is optional and what obstructs each blocked position. A highlighted outline, name and location should work without relying on color. Show shaft and rotor clearance for moving equipment.
4. **Confirm once.** Recheck the selected location, ship and price immediately before consuming parts. If the fit changed, show the updated preview and keep the parts. Never silently select a different mounting point once the player has confirmed.
5. **Save the installation.** Store the chosen mount relative to this boat, its visual variant and mark. Keep each functional connection stable on reload. Do not choose a new position just because another option became free.

| Fit result | Player choice | Payment |
| --- | --- | --- |
| Full assembly fits | Preview and install | Normal price |
| Optional casing or pipes conflict | Fit a compact version with the same function, or pick another clear mount | Same price and performance |
| Purely cosmetic detail is obstructed | Hide that detail, keep another visible cue such as the helm rating | Never withhold the mechanical upgrade for optional trim |
| All usable mounts for an essential part are obstructed | Pin the obstruction, clear the smallest indicated area manually or leave | Keep all parts until a usable installation is confirmed |
| Fit cannot be verified | Omit unverified decorative pieces. For an essential new fixture, leave the order pending without consuming parts. | No charge for an unconfirmed order |

### An example on a crowded boat

A player has a battery rack on the preferred wall and a hose crossing the other wall above the outlet position. The second wall has room for the compact service plate. The regular and compact versions have identical capacity and connection functions.

```text
OXYGEN Mk I                              2,250 L
Port side      Blocked       Battery rack
Starboard      Compact fit   Upper pipe cover omitted
Connections    Both accessible
Existing gear  No changes

[Preview starboard]    [Install compact]    [Cancel]
```

If a crate also covers the second plate, replace Install with *Show obstructions*. Mark the crate and rack as alternatives. Clearing one mount is enough. If the player later clears room for the optional cover, let them restore it aboard the ship.

## After installation

- Respect player builds added **after** a refit. Prefer the game's ordinary placement checks for the actual functional footprint and interaction space. Keep optional trim out of build collision and suppress it if new geometry intersects it. Avoid full-wall exclusion zones and reservations for unpurchased upgrades.
- Recheck when the boat finishes loading, when relevant attachments change and before confirmation. If a game update or another mod creates a conflict, preserve the upgrade, stored contents and cable links. Flag unresolved access problems for inspection. Never fix them by silently moving a live connection.
- Rivet can work from the quay when the complete tool animation would hit equipment. Use a safe abbreviated movement, light and sound. Keep the drive-through bay clear above tall builds and below the keel.
- Capacity, production rate and pricing belong to the installed mark. Optional visual differences never change those values. A physically required rotor or usable hose socket must have a valid site.

## What needs verification in game

The examples are conceptual. Check whether the mod can identify ship attachments, detect mounted and flexible cables, inspect usable space behind surfaces, retain socket identities, refresh optional trim and preview ship-relative geometry. Exact positions, dimensions and support for selective collision checks remain unverified.

| Test vessel or action | Expected outcome |
| --- | --- |
| Existing save with walls, roof, underside and stern occupied | Load without changing builds. Identify individual obstructions and leave blocked orders unpaid. |
| Gyro Deck installed before or after ShipYard equipment | Both installation orders work without occupying the expansion's attachment area. |
| Mk I to Mk IV with two hoses connected and an adjacent crate | Hoses remain connected. The crate stays put. The absolute amount stored remains constant. |
| Hose intersects only a decorative pipe | Compact fit retains usable sockets, normal operation and full rated storage. |
| A player adds a module between preview and confirmation | Recheck, show the conflict and leave inventory unchanged. |
| All nine storage systems and all integrated machines together | Every essential control is reachable. The ship still has working stairs, repair points and exit routes. |
| Reload after moving cargo or during Rivet's animation | No duplicate charge, lost contents, detached connections or spontaneous relocation. |
| Remove a cosmetic layer at sea, upgrade and reload | The player's finish remains visible, the layer stays off and the upgrade works at the new mark. |
| Request removal of a structure supporting a player module | Identify the module, preserve it and let the player retry after moving it. |
| Request a capacity reduction with surplus contents, if supported | Show the exact excess and preserve the installation and contents until the tank has room. |

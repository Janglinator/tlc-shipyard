# ShipYard · Fitting upgrades around player builds

**Agreed direction** · Preserve player construction, keep one footprint across all marks and let players remove modifications from aboard the ship. Rivet never moves, scraps, hides, unplugs or replaces anything the player placed. The [M3 decision](docs/m3.md#sy-307--removal-decision) protects functional equipment.

## One footprint, several marks

Keep the bulk of an integrated tank inside the hull. Expose a shared panel with labelled sockets. A shared [machinery cabinet](systems.md#integrated-machinery-cabinet) houses the controls for installed machines.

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

**Structural parts.** The first new tank type includes one optional service step per hull. It starts stowed. Press **B** and choose **Shipyard → Service step**. Aim at a clear forward deck station within 3 m and left-click to deploy. Select it again and aim at the existing step to stow it. Right-click cancels. Check for attachments, occupants, equipment and crossing lines before stowing. The position survives reload. Moving it costs nothing.

## Physical design limits

- Keep the lower-deck cabinet and controls accessible. Add each machine to an existing blank position. All marks use the same space.
- Reuse compatible stock connections. Preserve the access needed to operate valves, retractable reels, engine cylinders and repair points.
- Keep roof mounts clear for solar upgrades. Check the full rotor sweep of wind equipment and propellers. A moving or load-bearing part cannot be treated as optional trim.
- Preserve the ship's paint, attachment surfaces and handling when changing appearance. Additional decorative details are [deferred](backlog.md#enhancements).

## Adaptive installation

The [M2 deck picker](docs/m2.md#sy-204) has been retired for tanks. The 22 deck positions still serve the optional step. Existing saves keep their original purchase records.

1. **Review the order.** Factory diesel and battery connections stay available. The first new tank type includes Trunk B on the workshop bulkhead by the engine room. The level 5 universal trunk order adds A by the cabin and includes B if needed. Place its additional nine-port Universal node through **Build → Shipyard**.
2. **Check the wall.** Leave room for the bank, the plugs and a player to reach them. Move any blocking equipment or hoses and choose **Recheck**. Rechecking spends nothing.
3. **Install.** Confirm the bill. Immediately before payment, the order checks the berth, tier, parts and fit again. A blocked mount leaves the parts with the player. Later marks reuse the same store and fitting.
4. **Inspect aboard.** The engine room grates give glimpses of tank shells and colored caps where the floor is clear. The caps have no interaction or collision. Hide this detail in PECO Appearance without affecting hose access.

For a direct connection elsewhere, buy **High flow** for that resource from level 2. Both [movable sockets](docs/m3.md#sy-305--high-flow) connect directly to the same internal store. Place or move either through **Build → Shipyard** after disconnecting its lead. The fixed panels stay in place.

### An example on a crowded boat

Suppose oxygen is your first new tank and a crate blocks the workshop bank. Move the crate, choose **Recheck**, then **Install**. Attach a gas hose to **Oxygen** on B. Once A is installed, equipment upstairs can draw from the same tank through A’s oxygen socket. No jumper hose is needed.

## After installation

- Respect player builds added **after** a refit. Prefer the game's ordinary placement checks for the actual functional footprint and interaction space. Keep optional trim out of build collision and suppress it if new geometry intersects it. Avoid full-wall exclusion zones and reservations for unpurchased upgrades.
- Recheck when the boat finishes loading, when relevant attachments change and before confirmation. If a game update or another mod creates a conflict, preserve the upgrade, stored contents and cable links. Flag unresolved access problems for inspection. Never fix them by silently moving a live connection.
- Rivet can work from the quay when the complete tool animation would hit equipment. Use a safe abbreviated movement, light and sound. Keep the drive-through bay clear above tall builds and below the keel.
- Capacity, production rate and pricing belong to the installed mark. Optional visual differences never change those values. A physically required rotor or usable hose socket must have a valid site.

## What needs verification in game

See [M5 verification](docs/m5.md#sy-513) for completed checks. Repeat these scenarios when changing the hull or attachment rules.

| Test vessel or action | Expected outcome |
| --- | --- |
| Existing save with walls, roof, underside and stern occupied | Load without changing builds. Identify individual obstructions and leave blocked orders unpaid. |
| Gyro Deck installed before or after ShipYard equipment | Both installation orders work without occupying the expansion's attachment area. |
| Mk I to Mk IV with two hoses connected and an adjacent crate | Hoses remain connected. The crate stays put. The absolute amount stored remains constant. |
| Hide tank shells with a hose connected | The wall outlet and cable stay in place and retain full rated storage. |
| A player adds a module between review and confirmation | Recheck, show the conflict and leave inventory unchanged. |
| All nine storage systems and all integrated machines together | Every essential control is reachable. The ship still has working stairs, repair points and exit routes. |
| Reload after moving cargo or during Rivet's animation | No duplicate charge, lost contents, detached connections or spontaneous relocation. |
| Remove a cosmetic layer at sea, upgrade and reload | The player's finish remains visible, the layer stays off and the upgrade works at the new mark. |
| Request removal of a structure supporting a player module | Identify the module, preserve it and let the player retry after moving it. |
| Request a capacity reduction with surplus contents, if supported | Show the exact excess and preserve the installation and contents until the tank has room. |

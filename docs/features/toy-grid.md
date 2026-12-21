# Pick toys for a list

The window shows every hearthstone toy the addon knows. With a custom list selected, the player
clicks toys to add them to the list or remove them from it.

## Sub-features

- `add-remove` toggles a toy in the selected list from either grid.
- `unobtained` shows or hides toys the character does not own.
- `ownership-scan` reads names, icons and ownership from the toy box at login and on toy events.
- `new-toy` rescans when the character learns a toy; a new hearthstone refills every list's bag.

## How a user gets there

- `/ss`, select a custom list in the dropdown, then click icons under `IN THIS LIST (n)` to remove
  or under `ALL HEARTHSTONES (n owned)` to add.
- The `Unobtained` checkbox at the right of the lower grid's header.
- Hovering a toy shows its tooltip, the click action and `In lists: …`.

## Where it lives

- [`ToggleToyInList`](../../UI/MainFrame.lua#L18): the add/remove and the rotation reset.
- [`NS.CreateIconGrid`](../../UI/IconGrid.lua#L46): pooled icon buttons, tooltip, lock badge.
- [`NS.ScanToys`](../../ToyEngine/Scanner.lua#L10): ownership, names and icons.
- [`NS:TOYS_UPDATED`](../../Core.lua#L106) and [`NS:NEW_TOY_ADDED`](../../Core.lua#L112): rescans.
- [`NS.HEARTHSTONE_TOYS`](../../Data.lua#L6): the toy registry the grids draw from.

## How to prove it

Preconditions: the build is installed and loaded per [TESTING.md](../../test/TESTING.md); a
custom list is selected in the window.

- **Add.** Click an owned toy without a checkmark in the lower grid. It gains a green checkmark,
  appears in `IN THIS LIST`, and the count in the header and dropdown rises by one.
- **Remove.** Click that toy in `IN THIS LIST`. It leaves the upper grid and loses its checkmark.
- **Rotation reset.** After either click, `/ss debug` shows that list's bag refilled: `remaining`
  is the list's owned-toy count minus the one toy now queued.
- **Unobtained.** Tick `Unobtained`. Gray toys with a lock badge appear; untick and they go. The
  setting survives `/reload`.
- **All list.** Select `All Hearthstones`. The grid header reads `YOUR HEARTHSTONES (n owned)` and
  clicks change nothing.
- **Proof.** Screenshot the window before and after the add.

Automated: none.

## Gotchas

- An unowned toy can sit in a list; its tooltip says `Skipped during randomization`.
- In combat a click prints `Cannot edit lists during combat.` and the list is unchanged, because
  the list's secure button cannot take the new toy until combat ends.
- Right after login, icons can show the default hearthstone until the toy box data arrives; the
  `TOYS_UPDATED` rescan fixes them within a frame or two.
- A toy missing from both grids is missing from `NS.HEARTHSTONE_TOYS`, not from the scan.

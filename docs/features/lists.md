# Manage lists

The player creates, renames, deletes and switches toy lists, picks each list's icon, and drags a
list's macro to an action bar.

## Sub-features

- `create` adds `New List`, `New List 2`, … seeded with one random owned toy.
- `rename` edits the name in the list row; the macro is renamed in place.
- `delete` removes the list, its macro and its rotation.
- `switch` picks the list the window edits from the dropdown.
- `icon` picks a list icon from the icon picker.
- `dynamic-icon` toggles whether the macro icon follows the queued toy.
- `drag-macro` drags the list row's macro icon to an action bar.

## How a user gets there

- `+ New List` button, top right of the window.
- The list dropdown, top left; the trash button beside it deletes the selected list.
- The list row under the dropdown: name box (Enter to save, Escape to cancel), `Change Icon`,
  `Dynamic Icon` checkbox, and the macro icon to drag.
- Macros also appear as `SS: <list>` in the game's `/macro` window.

## Where it lives

- [`NS.CreateNewList`](../../UI/MainFrame.lua#L428): the new list and its seed toy.
- [`editor.onNameChanged`](../../UI/MainFrame.lua#L199) and
  [`NS.RenameListButton`](../../ToyEngine/Buttons.lua#L284): rename checks, macro rename, rotation
  carried over.
- [`deleteListBtn`](../../UI/MainFrame.lua#L153) and
  [`NS.RemoveListButton`](../../ToyEngine/Buttons.lua#L269): delete.
- [`NS.CreateListEditor`](../../UI/ListEditor.lua#L3): the list row and macro drag.
- [`NS.ShowIconPicker`](../../UI/IconPicker.lua#L63): the icon picker window.

## How to prove it

Preconditions: the build is installed and loaded per [TESTING.md](../../test/TESTING.md); out of
combat; the window is open with `/ss`.

- **Create.** Click `+ New List`. The dropdown reads `New List`, the row shows one toy in
  `IN THIS LIST (1)`, and `/macro` lists `SS: New List`.
- **Rename.** Type `Raid Night` in the name box and press Enter. The dropdown reads `Raid Night`
  and `/macro` lists `SS: Raid Night` and no `SS: New List`.
- **Rename keeps the slot.** With the macro on an action bar, rename again. The same slot now
  shows the renamed macro.
- **Refused rename.** Rename to the name of another list. Chat prints
  `List '<name>' already exists.` and the box reverts.
- **Icon.** Turn `Dynamic Icon` off, click `Change Icon`, pick a toy. The row icon and the action
  bar macro icon both change to it.
- **Delete.** Click the trash button. The dropdown returns to `All Hearthstones` and `/macro` no
  longer lists the macro.
- **Combat.** Enter combat and click `+ New List`. Chat prints
  `Cannot create lists during combat.` and no list appears.
- **Persist.** `/reload`. Lists, names and icons are unchanged.
- **Proof.** Screenshot the window and the `/macro` window after rename.

Automated: none.

## Gotchas

- A rename to `All` or `__all__` is refused with `The name '<name>' is reserved.` and the box
  reverts: `All` would make the list's macro `SS: All`, the All Hearthstones macro.
- WoW caps account macros at 120; when full, creating a list prints a macro-limit warning and the
  list has no macro.
- Deleting or renaming in combat prints `Cannot delete during combat.` or
  `Cannot rename during combat.`; nothing is queued, so retry after combat.
- The row's macro icon only drags: clicking it does nothing, and in combat the drag does nothing.

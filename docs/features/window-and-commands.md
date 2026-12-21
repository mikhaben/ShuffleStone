# Window and commands

The player opens and closes the ShuffleStone window, moves it, and prints a diagnostic dump.

## Sub-features

- `toggle` opens or closes the window.
- `move` drags the window by its frame; the position is saved.
- `debug` prints owned toys, lists, macros, secure buttons and rotation state to chat.
- `settings` is the addon's page in the game's Settings, with an `Open ShuffleStone` button.

## How a user gets there

- `/ss` or `/shufflestone` toggles the window; `/ss debug` prints the dump.
- Escape closes the window.
- Game Menu, `Options`, `AddOns`, `ShuffleStone`, then `Open ShuffleStone`.

## Where it lives

- [`SlashCmdList`](../../Core.lua#L128): the slash commands.
- [`NS.PrintDebugInfo`](../../Core.lua#L142): the dump.
- [`NS.ToggleMainFrame`](../../UI/MainFrame.lua#L415): show, hide and refresh.
- [`NS.CreateWindow`](../../UI/WindowFactory.lua#L6): the draggable frame and Escape-to-close.
- [`NS.InitializeSettings`](../../UI/Settings.lua#L6): the Settings page.

## How to prove it

Preconditions: the build is installed and loaded per [TESTING.md](../../test/TESTING.md).

- **Toggle.** `/ss` opens the window titled `ShuffleStone`; `/ss` again closes it; `/shufflestone`
  does the same; Escape closes it.
- **Move and persist.** Drag the window elsewhere, `/reload`, `/ss`. It opens where it was left.
- **Debug.** `/ss debug` prints `[SS]` lines with the version, `Owned hearthstones`, each list,
  each macro marked `OK`, `Secure buttons` and one `Rotation [...]` line per list with a bag.
- **Settings.** Open the addon's Settings page and click `Open ShuffleStone`. The window opens.
- **Proof.** Screenshot the `/ss debug` output.

Automated: none.

## Gotchas

- A macro marked `MISSING` in the dump was deleted from `/macro` by hand, or could not be created
  because all 120 account macro slots were full. Opening its list in the window, out of combat and
  with a free slot, recreates it.
- The window's height follows its content between fixed limits; it has no resize grip.
- The window opens, closes, moves and refreshes in combat. Creating, renaming or deleting a list and
  adding or removing toys are refused there with a `Cannot … during combat` line. `Change Icon` and
  `Dynamic Icon` still save in combat; the macro picks them up on its next pick after combat.

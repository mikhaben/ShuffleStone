# ShuffleStone

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![CurseForge](https://img.shields.io/badge/CurseForge-Download-F16436?logo=curseforge&logoColor=white)](https://www.curseforge.com/wow/addons/shufflestone-random-hearthstone)
[![Wago](https://img.shields.io/badge/Wago-Download-A34FE0)](https://addons.wago.io/addons/shufflestone-random-hearthstone)

A World of Warcraft addon that randomizes your hearthstone toys with a shuffle-bag rotation algorithm, ensuring no repeats until all toys in your list are used.

## Features

- **No-Repeat Rotation** — Uses shuffle-bag algorithm to randomly select from a list of hearthstones without repeating until all are cycled
- **Action Bar Macro** — Create custom macros for your action bar that automatically use the next random hearthstone in your list
- **Custom Lists** — Create multiple toy lists ("Favorites", "Holiday Hearthstones", etc.) and switch between them instantly
- **All Home Hearthstones Supported** — Covers every home hearthstone toy from Classic through Midnight (not Dalaran/Garrison variants)
- **Click-to-Manage** — Visual overlay UI for adding/removing toys from lists with checkmarks and icons
- **Dynamic Icon** — The macro's action bar icon shows the hearthstone queued next, or the list icon you pick
- **Floating Window** — Draggable window that remembers its position
- **Filtering** — Toggle "Unobtained" to see all supported toys or only the ones you own
- **Combat Safe** — Uses SecureActionButton for macro usage during combat

## Quick Start

1. Download and install ShuffleStone into your `World of Warcraft\_retail_\Interface\AddOns\` folder
2. Reload your UI (`/reload`) or restart WoW
3. Type `/ss` to open the main window
4. Drag the macro icon at the top left to your action bar to rotate through every hearthstone you own, or click **+ New List** and pick toys for a list of your own
5. Click your macro to use a random toy!

## Commands

| Command | Effect |
|---------|--------|
| `/ss` or `/shufflestone` | Toggle the main window |
| `/ss debug` | Print debug info (owned toys, lists, macros, rotation state) |

## Main Window

The window edits one list at a time, picked in the **list dropdown** at the top left. "All Hearthstones" is built in and uses every hearthstone you own; each list you create gets its own macro.

- **+ New List** creates "New List" with one random hearthstone you own in it.
- **Trash button** beside the dropdown deletes the selected list and its macro.
- **List row** under the dropdown: drag the macro icon to your action bar, type a new name and press Enter, click **Change Icon** to pick the list icon, and tick **Dynamic Icon** to let the macro icon follow the queued hearthstone.
- **Toy grids**: for a custom list, "In This List" shows its toys (click to remove) and "All Hearthstones" shows the rest (click to add; a green checkmark marks toys already in the list). Tick **Unobtained** to include toys you don't own.

## Supported Hearthstones

Every home hearthstone toy, from The Innkeeper's Daughter and the holiday hearthstones through the Shadowlands covenant hearthstones to Midnight's Preyseeker's Hearthstone and Shadeweaver's Hearthstone. The full list is in [`Data.lua`](Data.lua).

Does NOT include Dalaran, Garrison, or battle pet hearthstones.

## Creating Lists

1. Click **+ New List**
2. Type a name in the list row (e.g., "Raid Night") and press Enter
3. Click toys in the "All Hearthstones" grid to add them (checkmark appears)
4. Drag the macro icon from the list row to your action bar
5. Use the macro to get random toys from that list!

## How It Works

### Shuffle-Bag Rotation

When you click your macro:
1. The addon uses a shuffle-bag algorithm to pick a random toy from your list
2. That toy is marked as "used" so it won't appear again until all toys in the list are cycled
3. Once all toys are used, the list resets and the cycle repeats
4. No toy is repeated twice in a row, ensuring variety

Example: If your list has [Cosmic Hearthstone, Explosive Hearthstone, Stone of the Hearth]:
- Click 1: Uses Explosive Hearthstone
- Click 2: Uses Stone of the Hearth (never Explosive Hearthstone again this cycle)
- Click 3: Uses Cosmic Hearthstone
- Click 4: The cycle restarts with Explosive Hearthstone or Stone of the Hearth, never Cosmic Hearthstone twice in a row

### Macro System

ShuffleStone creates individual macros for each list you create. These macros:
- Use `SecureActionButton` for combat safety
- Can be dragged to your action bar
- Remember which list they belong to
- Don't have the 255-character macro limit (uses attributes instead)

### Persistence

All your lists, toy selections, and rotation state are saved across WoW sessions in `ShuffleStoneDB` SavedVariables.

## Troubleshooting

### The macro doesn't seem to do anything

1. Make sure the toy list has toys in it (check the grid for checkmarks)
2. Verify you own at least one of the toys (`/reload` to rescan)
3. Run `/ss debug` to check macro status and rotation state

### Can't drag the macro to my action bar

- Ensure you're not in combat (`InCombatLockdown`)
- Check the macro icon displays correctly in the list editor row
- Try reloading your UI (`/reload`)

### A toy isn't in my list after reload

1. Reload your UI (`/reload`) to force a rescan of your toy inventory
2. Check that `ShuffleStoneDB` is present in your WoW SavedVariables
3. Try creating a new list and manually adding the toy again

## Author

justLuther

## Releasing

Releases are cut by the maintainer by pushing a version tag on `main`; the steps are in the header of
[`.github/workflows/release.yml`](.github/workflows/release.yml).

## Contributing

Found a bug or have a feature request? Open an issue or submit a pull request — see [CONTRIBUTING.md](CONTRIBUTING.md) for how to build, test, and what to expect in review.

## License

ShuffleStone is released under the [MIT License](LICENSE).

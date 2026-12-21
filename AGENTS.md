# ShuffleStone

## North star

A World of Warcraft addon that picks a random hearthstone toy from the player's own lists, without
repeats until the list is cycled, and fires it from an action-bar macro that stays safe in combat.
It stays a small, dependency-free addon (no Ace, only the embedded LibStub/CallbackHandler).

## Commands

- `./check.sh` — must pass before a commit. It runs `luacheck .` (config in `.luacheckrc`: a new
  WoW API the addon reads goes in `read_globals`, a global it writes goes in `globals`), the
  no-comments rule (`ast-grep scan`, rule in `lint-rules/`) and the 1000-line cap per Lua file.
  It also fails when a Markdown file outside `release-notes/` copies the TOC's `## Version` or
  `## Interface` value, links a missing file, or has a `#L<n>` link whose line no longer contains
  the link text; after moving code, point the link at the symbol's new line. Needs
  `brew install luacheck ast-grep`.
- `./build.sh` — versioned zip in `build/`.
- `./deploy-local.sh` — build and install into the local AddOns folder (`WOW_ADDONS_DIR` in the
  gitignored `.env`, template `.env.example`).
- There is no automated test suite. To check a change in game, follow
  [test/TESTING.md](test/TESTING.md) for install, `/reload` and `/ss debug`.

## Where things live

- What the addon does for the player, where each feature's code is and how to prove it in game:
  [docs/features/README.md](docs/features/README.md). Read it before changing a feature.
- Load order is the file list in `ShuffleStone.toc`; every file shares the addon namespace `NS`.
- `Core.lua` owns events, SavedVariables defaults and their merge, slash commands and the debug
  dump; `Constants.lua` owns shared sizes, textures, colors and helpers.
- New toys go in `Data.lua` (id and name). Sources: [Wowpedia](https://wowpedia.fandom.com/wiki/Category:Hearthstones)
  and [Wowhead](https://www.wowhead.com/items/consumables/toys).
- Packaging and upload: `.github/workflows/release.yml` and `.pkgmeta`.

## Rules

- The next toy is pre-selected into the SecureActionButton's attributes, not chosen in a PreClick
  handler, so one click consumes exactly one rotation entry. Rotation advances on click, not on
  `UNIT_SPELLCAST_SUCCEEDED`.
- Combat: anything that creates, edits or deletes macros or secure buttons checks
  `InCombatLockdown()` first. User actions print "Cannot … during combat" and do nothing; internal
  calls return early. Nothing is queued for after combat, so the user retries.
- No secure template or protected frame is parented or anchored to the window or its children:
  WoW applies a protected frame's combat restrictions to its parents and anchors, which would
  block `/ss`, refreshes and dragging the window in combat. The per-list click buttons hang off
  `UIParent`.
- Refreshes reuse the button pools and pre-allocated buffers instead of building new tables.
  `NS.GetOwnedToysForList` (for a custom list) and `NS.GetListsContainingToy` return a buffer the
  next call overwrites; copy it before keeping it.
- `TOYS_UPDATED` fires in bursts, so Core coalesces it into one rescan at the end of the frame.
  `NS:NEW_TOY_ADDED` rescans at once and suppresses `TOYS_UPDATED` for the rest of that frame.
- `NS.UpdateMacroIcon` edits the macro one frame later (`C_Timer.After(0)`), so a macro body is
  never edited while it runs. Only the `PostClick` pick needs that delay.
- `MapButtons` in `ToyEngine/Buttons.lua` is the one place that assigns `/click` names. When a
  list's name moves to another button, it carries the queued toy over and rewrites that list's
  macro in the same call, because combat may start before a deferred edit runs.
- UI sizes, textures and colors come from `Constants.lua`.
- The icon picker shows every icon at full brightness on purpose: it picks a look, not a toy the
  player owns.
- New files the addon does not ship (tooling, docs) go in the `.pkgmeta` `ignore` list; `build.sh`
  copies an explicit file list.

## Saved state

`ShuffleStoneDB` holds lists (name, icon, toyIDs), per-list rotation state, window position and
settings. Each list's `remaining[]` shrinks by swap-and-pop; after a refill `lastUsed` is moved to
the end so the same toy never plays twice in a row.

- Adding or removing a toy in a list resets that list's rotation.
- `lastUsed` is the toy queued in the button, already taken out of `remaining`. `/reload` loads it
  back into the new button instead of picking again. Learning a hearthstone from `Data.lua`
  (`NEW_TOY_ADDED`) empties every list's `remaining` and keeps `lastUsed`; other toys change
  nothing.
- Macros are named `SS: <listname>` and live in WoW's macro storage, so they survive sessions;
  renaming edits the macro in place to keep its action-bar slot.

## Releasing

The flow is in the header of `.github/workflows/release.yml`. A GitHub ruleset on `main` requires
a pull request (work lands on `develop`, then a `develop` → `main` PR) and restricts `v*` tags to
admins. Pushing a `v*` tag publishes to CurseForge, Wago and GitHub Releases, so never push one
unless asked.

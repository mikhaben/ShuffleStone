# ShuffleStone testability contract

Features and how to prove each: [docs/features/README.md](../docs/features/README.md).

## Unit

None. The addon runs only inside the World of Warcraft client, and every module calls the game
API, so there is no runner outside it. `./check.sh` is static only: luacheck, the no-comments
rule, the file-length cap and the docs version-copy scan.

## Targets

### wow-retail

Platform: World of Warcraft retail client on the developer's Mac.
Driver: none. No playbook drives the game client; a person runs every step by hand.

**Launch.** `./deploy-local.sh` builds the zip and unpacks it into `WOW_ADDONS_DIR` from `.env`.
In game, `/reload` (or log in). Ready when `/ss` opens the `ShuffleStone` window.

**Doctor.** `/ss debug`. The first `[SS]` line shows the version from `ShuffleStone.toc`, and
`Owned hearthstones` is above zero on a character that owns toys.

**Auth.** Not applicable: the player's own logged-in character.

**Seed / reset.** No seed. For a clean addon state, quit the client, delete
`WTF/Account/<account>/SavedVariables/ShuffleStone.lua` under the WoW install, and delete the
`SS: …` macros from `/macro`; macros live in the game's storage, not in SavedVariables.

**Fixture.** None. Ownership comes from the character's real toy box, so the proof needs a
character that owns at least three hearthstone toys.

**Routes.** Not applicable; entry points are slash commands, listed in each feature file.

**Handles.** Global frame names, visible with `/fstack`: `ShuffleStoneFrame` (window),
`ShuffleStoneListDropdown`, `ShuffleStoneShowUnobtained`, `ShuffleStoneEditorMacroBtn` (the list
row's macro icon), `ShuffleStoneIconPicker`, and one `ShuffleStone_<list>` secure button per
list. Created in `UI/` and `ToyEngine/Buttons.lua`.

**Run.** No suite. Follow How to prove it in the affected feature files.

**Artifacts.** Screenshots from the game's screenshot key land in `Screenshots/` under the WoW
install; copy the ones a proof needs into the task's temp directory.

**Cleanup.** Nothing to stop. Delete test lists in the window, or reset as above.

**Evidence standards.** Drive the real window, macro and slash commands. A chat line saying a
change happened is not proof: reopen the window or check `/macro`, and read rotation progress
from `/ss debug`.

## Not covered

- Every target. No automated driver reaches the game client, so agents run `./check.sh` and hand
  the feature files' How to prove it steps to the user for an in-game check.

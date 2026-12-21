# Use a random hearthstone

The player clicks a list's macro on an action bar and gets the next toy from that list's shuffle
bag. No toy repeats until the bag is empty, and the last toy of one cycle never opens the next.

## Sub-features

- `rotation` picks the next owned toy from the list's remaining entries and refills when empty.
- `macro` is the `SS: <list>` macro that `/click`s the list's hidden secure button.
- `dynamic-icon` swaps the macro icon to the queued toy; off keeps the list's own icon.
- `all-list` is the built-in `All Hearthstones` list (`SS: All`) over every owned toy.

## How a user gets there

- Click or keybind the `SS: <list>` macro on an action bar.
- Type `/click ShuffleStone_<list name without spaces or symbols>` in chat or another macro. A
  list whose stripped name no other list shares always keeps that name. When several lists strip
  to the same name, the first in list order (with `All`, `ShuffleStone_all`, ahead of every list)
  keeps it and the others get `_2`, `_3`, …: `ShuffleStone_RaidNight_2`. Names written only in
  non-Latin letters strip to nothing: `ShuffleStone_`, then `ShuffleStone__2`.
- An alias can change when an earlier list with the same stripped name is renamed or deleted. The
  list's `SS: <list>` macro follows it; a hand-written `/click` line does not.

## Where it lives

- [`NS.PickNextToy`](../../ToyEngine/Rotation.lua#L3): the shuffle bag, refill and no-repeat rule.
- [`ClickFrameFor`](../../ToyEngine/Buttons.lua#L74): the hidden button, one per `/click` name
  per session; its `PostClick` pre-selects the next toy for the following click.
- [`MapButtons`](../../ToyEngine/Buttons.lua#L100): gives each list its `/click` name and button.
- [`NS.EnsureMacro`](../../ToyEngine/Buttons.lua#L122): creates or rewrites the `SS: <list>` macro.
- [`NS.UpdateMacroIcon`](../../ToyEngine/Buttons.lua#L152): the `#showtooltip item:<id>` line and
  icon, edited one frame after the click.
- [`NS.PreSelectAllButtons`](../../ToyEngine/Buttons.lua#L250): loads a toy into every button
  after login and each rescan.

## How to prove it

Preconditions: the build is installed and loaded per [TESTING.md](../../test/TESTING.md); the
character owns at least three hearthstone toys; a list holds three owned toys and its macro is on
an action bar; Dynamic Icon is on.

- **Next toy shown.** Hover the macro. The tooltip names one toy from the list, and the button
  shows that toy's icon and cooldown.
- **One click, one entry.** Click the macro, then run `/ss debug`. The list's
  `Rotation [<list>]` line shows `remaining` one lower, and `last=` is the newly queued toy's ID,
  the one the tooltip now names.
- **No repeats.** Note the tooltip's toy before each of three clicks. The three toys differ.
- **No back-to-back across cycles.** The toy queued after the third click differs from the third
  click's toy.
- **Persist.** Note the tooltip's toy and `/ss debug`, then `/reload`. The tooltip names the same
  toy, and `remaining` and `last=` are unchanged.
- **Empty list.** Remove every toy from the list. Its row shows the empty-list warning and the
  macro does nothing when clicked.
- **Proof.** Screenshot the `/ss debug` chat lines before and after the clicks.

Automated: none.

## Gotchas

- A click advances the rotation even when the toy is on cooldown and nothing casts, so read
  progress from the tooltip or `/ss debug`, not from the cast.
- `last=` in `/ss debug` is the queued toy, not the one used last.
- After a reload or a rename the button gets back the toy queued before it (`last=`), so neither
  costs a rotation entry.
- In combat the button keeps its pre-selected toy and the rotation does not advance; the next
  pick happens on the first click after combat.
- A list with one owned toy always returns that toy; repeats are only avoided from two toys up.
- Unowned toys in a list are skipped, so `remaining` counts owned toys only.

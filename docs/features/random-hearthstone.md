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
- Type `/click ShuffleStone_<list name without spaces or symbols>` in chat or another macro. When
  that name is already taken by another list (or by `All`, whose button is `ShuffleStone_all`), the
  later list gets a number appended: `ShuffleStone_RaidNight2`. The list's `SS: <list>` macro
  always names the right button.

## Where it lives

- [`NS.PickNextToy`](../../ToyEngine/Rotation.lua#L3): the shuffle bag, refill and no-repeat rule.
- [`CreateSecureButton`](../../ToyEngine/Buttons.lua#L95): the hidden button; its `PostClick`
  pre-selects the next toy for the following click.
- [`NS.EnsureMacro`](../../ToyEngine/Buttons.lua#L113): creates or rewrites the `SS: <list>` macro.
- [`NS.UpdateMacroIcon`](../../ToyEngine/Buttons.lua#L143): the `#showtooltip item:<id>` line and
  icon, edited one frame after the click.
- [`NS.PreSelectAllButtons`](../../ToyEngine/Buttons.lua#L234): loads a toy into every button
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

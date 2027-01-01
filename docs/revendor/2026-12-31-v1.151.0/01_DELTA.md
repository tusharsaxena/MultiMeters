Delta: LibKa0s v1.150.0 -> v1.151.0

Item SB-MM-01 of the save box run (Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`). The payload comes from
`git -C ../LibKa0s archive v1.151.0 LibKa0s testkit tools` (`ac03634a`). The tag was local on this day. If it moves before
it is pushed, that is a refresh (`06_REFRESH_1.md`).

## Base

`grep -n '[Bb]undles' CLAUDE.md` names v1.150.0, and the newest bundle (`2026-12-30-v1.150.0`) ends at v1.150.0. No span
bundle is owed and no base needs correcting.

## Payload before the copy

`diff -rq --strip-trailing-cr` of the v1.150.0 tag against `libs/LibKa0s/`: only the undeclared icons, the sounds and the ten
Forever files are missing here. `diff -rq` of its `testkit/` against `tests/_kit/`: empty. Nothing had forked.

## Per-file minors

`git -C ../LibKa0s diff --stat v1.150.0 v1.151.0 -- LibKa0s testkit tools` names five files.

| File | Old | New |
|---|---|---|
| `Options.lua` | 43 | 44 |
| `OptionsWidgets.lua` | 49 | 50 |
| `OptionsSaveBox.lua` | new | 1 |
| `WidgetsSaveBox.lua` | new | 1 |
| `LibKa0s.xml` | | loads the two new files |

The test kit stays at revision 84, byte for byte.

## Contract changes under the majors this addon looks up

`LibKa0s-Options-1.0` and `LibKa0s-Widgets-1.0` are both looked up here.

- **A `dialogControl = "EditBox"` row is a save box.** Four rows carry it and the library's row maker draws none of them:
  `window.name` (`settings/Windows.lua` draws its own box), `export.whisperTo` (`hidden`, drawn in the export window), and
  `skin.font` and `skin.texture` (`skipRender`, drawn as dropdowns by the library's Skin tab).
- **A row's `set` now says whether it stored.** The descriptor's `set` dropped `NS.SetByPath`'s answer. See the blockers.

## Blockers, fixed in this commit

- **The descriptor's `set`** (`settings/OptionsSetup.lua`) passes on true or false. Case: `tests/test_options_panel.lua`.
- **A profile change, copy or reset owes `O.DropSaveDrafts()`.** `core/Database.lua`'s `rebuild`, which all three share,
  calls it first. Case: `tests/test_database.lua`.
- **The library-absent stub** lacked the three new members, and `tests/test_surface_parity.lua` said so. `SaveBox` and
  `SaveBoxState` answer nil, `DropSaveDrafts` does nothing.

No suite pins an Options or OptionsWidgets minor. `tests/run.lua` reads its load list from `LibKa0s.xml`; its list of files
that must be there gains the two new ones.

## Declarations

- **Icons:** the line is kept, 23 names. The save box's check mark is `confirm`, which is declared.
- **Forever:** `no.` kept.

Delta: LibKa0s v1.151.0 -> v1.151.1

Written by the `/dev-copilot:wow-pre-release` chain, step `libka0s`. The payload comes from the tag (`git -C ../LibKa0s
archive v1.151.1 LibKa0s testkit tools`, commit `9c695040`), never from the library's working tree. Both tags were local on
this day. If v1.151.1 moves before it is pushed, that is a refresh (`06_REFRESH_1.md`).

## Base

`grep -n '[Bb]undles' CLAUDE.md` named v1.151.0. The last commit that touched either payload
(`git log -1 --format=%H -- libs/LibKa0s tests/_kit`) is `288c4cc`; its `CLAUDE.md` names v1.151.0 and its parent's v1.150.0,
which is the base the bundle `2026-12-31-v1.151.0` states. No correction is owed.

The vendored-and-unrecorded listing printed nothing (106 tags vendored since the store's first bundle, 106 recorded), so no
span bundle is owed.

## Payload before the copy

`diff -rq` of the v1.151.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the sounds,
`LibKa0sForever.xml` and the nine files it loads are missing here. Nothing had forked.

## Per-file minors

`git -C ../LibKa0s diff --stat v1.151.0 v1.151.1 -- LibKa0s testkit tools` names four files.

| File | Old | New |
|---|---|---|
| `Options.lua` | 44 | 45 |
| `OptionsWidgets.lua` | 50 | 51 |
| `OptionsSaveBox.lua` | 1 | 2 |
| `WidgetsSaveBox.lua` | 1 | 2 |

## Kit pairing

The test kit stays at revision 84, byte for byte.

## Majors this addon looks up

Of the majors it looks up, `LibKa0s-Options-1.0` and `LibKa0s-Widgets-1.0` moved.

## Contract changes under those majors

Read by diffing the two versions of each document: `docs/api/Options/version-44.5.50...3.1.2.1-docs.md` against
`version-45.5.51...3.1.2.2-docs.md`, and `docs/api/Widgets/version-35.4...2.1.1.1-docs.md` against `...2.1.1.2-docs.md`.

- **`applyDefault` now answers.** The old row says "Reset one row. Same reasoning." The new one adds: "From O45 exactly
  `false` says the row was left alone, and a page's Defaults keeps its unsaved text." A blocker, below.
- **`O.DropSaveDrafts(rows)`** goes by place. This addon calls it with no argument only (`core/Database.lua`). No change.
- **`"justSaved"` belongs to the key, not to the box.** No case here expected `"saved"` inside the two seconds.

## Blockers, fixed in this commit

- **The options descriptor's `applyDefault`** (`settings/OptionsSetup.lua`) answered nothing, for the minimap row it leaves
  alone and for every other row. It answers true for a row it wrote and false for one it did not. A refusal, which
  `NS.ApplyDefault` answers as nil, is false too. Nothing a player sees changes today: the library's row maker draws no
  text row of this addon's. Case: `tests/test_options_panel.lua`, red before the change.

No suite pins an Options, OptionsWidgets, OptionsSaveBox or WidgetsSaveBox minor. The library-absent stub needs no new
member, because the release adds none to the public surface.

## Declarations

- **Icons:** kept, 23 names. The release draws no new icon.
- **Forever:** `no.` kept. No addon code reads ForeverDB, Recipes or GatherNodes, and `MultiMeters.toc:28` loads
  `LibKa0s.xml` alone.

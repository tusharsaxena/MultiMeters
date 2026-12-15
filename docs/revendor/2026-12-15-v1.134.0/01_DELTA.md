Delta: LibKa0s v1.133.0 -> v1.134.0

# 01 — Delta (MultiMeters)

Written 2026-12-15 on branch `feat/2026-12-15-fade-fold-marker` (item FF-1 of Ka0sAddonsCommonTasks
`docs/2026-12-15-FADE_AND_FOLDED_MARKER/`, milestone M2), following `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.30.0) with no owner interview: the run plan's calls C1-C8 pre-decide the adoption. Library
tag v1.134.0 (commit `a7d4b3a8`), a **local** tag cut on the run branch and pushed only at finalize
(`git -C ../LibKa0s ls-remote --tags origin v1.134.0` prints nothing). Extracted with
`git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools`, never from the working tree. Written before
the copy.

## Step 0 — pre-flight

The newest single-tag bundle, `2026-12-14-v1.133.0/`, states base v1.132.0, and the provenance line
before its re-vendor named v1.132.0. **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).
diff -rq <v1.133.0>/LibKa0s libs/LibKa0s   # only the undeclared icons and media/sounds
diff -rq <v1.133.0>/testkit tests/_kit     # clean
```

**Base: v1.133.0.** `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0` lists 7 commits (LK-139's
releasing.md line, the merge of the issue batch, LK-FOLD `dad7f028`, LK-FADE `0605e005`, LK-REV
`c3d7a6a8`, v1.134.0 `fda63234` and its release record). Under the two payload folders
`git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit` moves 15 files (+932 / -44).

## 3b — actual version

The payload matches v1.133.0 file for file. Line and bytes agree.

## 3c — per-file minor delta

| File | old | new |
|---|---|---|
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 8` | `COPY_MINOR = 9` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 5` | `HEADER_MINOR = 6` |
| `WidgetsFade.lua` | (new) | `FADE_MINOR = 1` |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 8` | `APPEARANCE_MINOR = 9` |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 13` | `PICKER_MINOR = 14` |
| `DebugLog.lua` | `MINOR = 24` | `MINOR = 25` |
| `ExportWindow.lua` | `WINDOW_MINOR = 1` | `WINDOW_MINOR = 2` |
| `PerfPanel.lua` | `PANEL_MINOR = 14` | `PANEL_MINOR = 15` |
| `SimPanelRender.lua` | `RENDER_MINOR = 7` | `RENDER_MINOR = 8` |
| `IconBrowser.lua` | `BROWSER_MINOR = 4` | `BROWSER_MINOR = 5` |
| `WaypointArrow.lua` | `MINOR = 4` | `MINOR = 5` |

One payload file is added (`WidgetsFade.lua`, loaded by `LibKa0s.xml` after `WidgetsFramePick.lua`). No
major is new, no `NEEDS_*` floor rises, no cross-major skew.

## 3d — both diffs, before and after the copy

Before: content differs in the 15 moved files, the icons this addon does not declare and
`media/sounds/callout` (no `LibKa0s sounds:` line). After the copy, `diff -rq --strip-trailing-cr` is empty
for both payloads; after the prune only the undeclared icons and the sounds remain as `Only in <tag>` lines.

## 3e — consumption map

`LibKa0s-Widgets-1.0` (46 lookup sites), `LibKa0s-Options-1.0` (27), `LibKa0s-DebugLog-1.0` (4),
`LibKa0s-Export-1.0` (1), `LibKa0s-Perf-1.0` (4), `LibKa0s-Sim-1.0` (17), `LibKa0s-IconBrowser-1.0` (4) and
`LibKa0s-WaypointArrow-1.0` (1) are consumed, so every moved major reaches this addon.

## 3f — kit revision

`Kit.VERSION` 75 -> 76 (`mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`). Both payloads move together.

## 3g — contract delta

- **The library windows' `IsShown` answers are logical** (DebugLog 25, PerfPanel 15, SimPanelRender 8,
  WaypointArrow 5): false from the start of a fade-out. Under the kit's instant mode no suite here moves.
  The host sites that read them (`settings/Schema_Compose.lua`'s debug-console checkbox `get`,
  `NS.DebugLog:IsShown()`; `core/LauncherSetup.lua`'s step-panel read, `IsPanelShown`) want the logical
  state: a console fading out reads unticked. Not a blocker.
- **`O.FadeRows` is a new public member of the Options instance.** `tests/test_surface_parity.lua`
  compares the library-absent stub against the live surface, so the stub owes it: **blocker**, fixed in
  this commit (`settings/OptionsSetup.lua`, `Helpers.FadeRows` answering an empty row list).
- No suite here pins a moved minor (`MODULES.WidgetsHeader` and the rest) or `KIT_VERSION`.

## 3h — tags vendored and never recorded

None. v1.133.0 is recorded in `../2026-12-14-v1.133.0/`.

## 3i — the icon declaration

Kept unchanged, directly under the provenance line (23 names). Neither the fader nor the fold's marker
draws an icon; the prune put `media/icons/` back to the same set. Hand lists have drifted before (KickCD
`tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is
the backstop.

## 3j — tests that assume the whole icon folder

Declared icons only, as at v1.133.0. Not a blocker.

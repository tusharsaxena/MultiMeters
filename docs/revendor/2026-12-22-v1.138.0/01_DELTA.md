Delta: LibKa0s v1.137.0 -> v1.138.0

# 01 — Delta (MultiMeters)

Written 2026-12-22 on branch `feat/2026-12-21-is-redesign-lk140` (item IR-RV-MultiMeters of
Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`), following `/dev-copilot:wow-revendor-libka0s`
(dev-copilot 2.31.2) non-interactively. The run's plan decides the adoptions (they land in IR-R-MultiMeters),
so nobody was interviewed and no GitHub issue was filed. Library tag v1.138.0 (commit `7ad5fbc1`), a **local**
tag (`git -C ../LibKa0s ls-remote --tags origin v1.138.0` prints nothing). Extracted with
`git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools`, not from the working tree.

## Step 0 — pre-flight

The newest single-tag bundle, `2026-12-20-v1.137.0/`, states base v1.135.0. The provenance line before its
re-vendor (`7ac2f0b`) named v1.135.0 (`git show 7ac2f0b^:CLAUDE.md`). **ok**, so no correction is owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 63:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0 (MIT).
diff -rq --strip-trailing-cr <v1.137.0>/LibKa0s libs/LibKa0s   # only undeclared icons and media/sounds
diff -rq --strip-trailing-cr <v1.137.0>/testkit tests/_kit     # clean
```

**Base: v1.137.0.** `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` lists 22 commits. Under the two payload
folders, `git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s testkit` moves 42 files (+4992 / -1255).

## 3b — actual version

The payload matched v1.137.0 file for file (see 3a's diff), so the line and the bytes agree.

## 3c — per-file minor delta

Only the files that moved are listed. An empty old column means a new file. The last six rows are the files
the tag moves from `LibKa0s.xml` to the new `LibKa0sForever.xml`. This addon prunes them (3i).

| File | old | new |
|---|---|---|
| `CoreIcon.lua` | (new) | `ICON_MINOR = 1` |
| `TooltipBlock.lua` | 3 | 4 |
| `TooltipBlockRoles.lua` | (new) | `ROLES_MINOR = 1` |
| `FeedModel.lua` / `FeedRow.lua` | 8 / 8 | 9 / 9 |
| `WaypointArrowProvider.lua` | (new) | `PROVIDER_MINOR = 1` |
| `SkinPaintExtras.lua` | 19 | 20 |
| `SkinPaintTitle.lua` | (new) | `TITLE_MINOR = 1` |
| `SkinPaintControls.lua` | 21 | 22 |
| `SkinEUI.lua` | 5 | 6 |
| `Widgets.lua` | 34 | 35 |
| `WidgetsReorder.lua` | 7 | 8 |
| `WidgetsAutocomplete.lua` | 8 | 9 |
| `WidgetsHeader.lua` | 7 | 8 |
| `WidgetsReorderPool.lua` | (new) | `POOL_MINOR = 1` |
| `WidgetsVirtualBand.lua` | (new) | `BAND_MINOR = 1` |
| `Export.lua` / `ExportWindow.lua` | 1 / 2 | 2 / 3 |
| `DebugLog.lua` / `DebugLogDiagnostics.lua` | 26 / 18 | 27 / 19 |
| `Options.lua` | 42 | 43 |
| `OptionsFlow.lua`, `OptionsIdSuggest.lua`, `OptionsIdList.lua` | 4, 2, 9 | 5, 3, 10 |
| `OptionsTabbed.lua`, `OptionsScroll.lua`, `OptionsNav.lua` | 4, 14, 7 | 5, 15, 8 |
| `OptionsIconChooser.lua` | 2 | 3 |
| `IconBrowserWindow.lua` | 3 | 4 |
| `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua` | 8, 2, 1 | 10, 3, 2 (pruned) |
| `Recipes.lua`, `RecipesForever.lua` | 2, 1 | 3, 2 (pruned) |
| `GatherNodes.lua` | (no minor) | (pruned) |

No file was behind the claimed tag, so there is no cross-major skew.

## 3d — both diffs

After the copy and before the prune, the content diffs (`--strip-trailing-cr`) were empty for both payloads.
After the prune, the only differences are `Only in <tag>/LibKa0s/…` lines for the undeclared icons, the
`media/sounds` packs and the seven Forever files. No file was removed upstream inside the declared set, so no
`Only in libs/LibKa0s` line needed a deletion.

## 3e — consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings | awk -F: '{print $NF}' | sort | uniq -c
```

Bus, Charts, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options (3), Perf, Pool, Schema, Sim (6),
Skin (4), Slash, Stepper, Tooltip (5), Widgets (9). The moved majors this addon consumes are **Core (CoreIcon),
DebugLog, Options, Skin and Widgets**. The moved majors it does not consume are TooltipBlock, Feed,
WaypointArrow, Export, IconBrowser, ForeverDB and Recipes.

## 3f — kit revision

`Kit.VERSION` 78 -> **81** (`tests/_kit/framework.lua:20`). Both payloads move together in one commit, which
satisfies the pairing rule by construction.

## 3g — contract changes under unchanged signatures

I read these against CHANGELOG v1.138.0 (*What a consumer owes*) and the consumed majors' documents at the tag:

- **DebugLog 27 / DebugLogDiagnostics 19** (`docs/api/DebugLog/version-27.19.2.6.1-docs.md`, LibKa0s#154):
  this console sets `stepReports = true` (`core/DebugLogSetup.lua:435`), so `D:RunDiagnostics()` now fills a
  step a frame. Its chat line is `DIAG_QUEUED` ("%d lines written, %d to come") while lines are still to come.
  This is a blocker (see below).
- **Options 43 / OptionsTabbed 5** (`docs/api/Options/version-43.5.48.5.7.3.10.19.5.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md:36`):
  a degraded stub checked for parity adds `KeepProbe`. This is a blocker (see below). The first visit drawn
  above the fold and the kept bodies are delivered.
- **Skin (SkinPaintTitle 1, SkinEUI 6)**: header titles are bounded against their controls, and `S.Font`
  takes a role. This addon calls no `S.Header` and no `S.Font` with a fold `spec.marker` (`grep -rn
  'S\.Header\|RelayTitle\|S\.Font(' core modules settings` finds nothing), so nothing moves.
- **Core (CoreIcon 1)**: the icon crop moves to 0.08 and `W.IconText`'s markup changes with it. This addon's own
  crop is `modules/Row_NameCell.lua:267` (`ICON_TRIM_MIN, ICON_TRIM_MAX = 0.07, 0.93`), which is hand-written and
  is therefore not changed by the copy. That is the R18 adoption in IR-R-MultiMeters.
- **Widgets 35 (ReorderPool, VirtualBand, Reorder 8)**: additive. `settings/ColumnBlocks.lua:283` keeps
  `W.ReorderList` working, and the move to `ReorderPool` (#161) is an IR-R-MultiMeters adoption.
- `OptionsCompose.lua` did not move, so the `__AttachCompose` site is unaffected.

### Blockers (fixed in the re-vendor commit, only as far as green)

The first gate on the new payload ran 2807 passed / 53 failed / 1 skipped, and `tests/perf.lua` exited 1. The
fixes:

1. **Stepped diagnostics in the suites.** The report helpers in `tests/test_diagnostics.lua`,
   `tests/test_diagnostics_runtime.lua` and `tests/test_diagnostics_deathrecap.lua`, and the console-routing
   case, drain the report (`D.__flushReport()`) before they read the buffer. That cleared 49 cases. The case
   "exactly one chat line, naming Copy" is re-pinned as "exactly one chat line, with its count": a report this
   long now prints `DIAG_QUEUED`, and the case asserts that the written and to-come counts add up to the report.
2. **Options stub parity.** `settings/OptionsSetup.lua` adds `KeepProbe` to the degraded no-op list.
3. **eol and client-globals gates.** These suites read every tracked file and were red only until the pruned
   Forever files were staged as deletions.
4. **Perf.** `tests/perf_budgets.lua` drains the stepped diagnostics report after `reportDiagnostics`. Without
   the drain, its tail landed inside `loginWindowSteps` (api 796 -> 1111, bytes over), which was a measurement
   artifact and not a login cost. `reportWindowList` bytes rose 2977 -> 3113 under the new library, so its
   ceiling is re-pinned 3100 -> 3200 (measured plus about 2%), with the reason recorded on the row.

## 3h — vendored tags never recorded

Run per the spec from the store's horizon (2026-08-25). The listing is empty, so no span bundle was written.

## 3i — icon declaration and the Forever opt-in

The icon declaration is kept as is (`CLAUDE.md:64`), 23 names, and this commit adds no catalog name. A new line
sits directly under it: **`LibKa0s forever: no.`** This addon reads neither `LibKa0s-ForeverDB-1.0` nor
`LibKa0s-Recipes-1.0` (`tests/run.lua:510`). The tag's `tools/prune-icons.lua` removed 5816 undeclared icon
files, 362 sound files (no `LibKa0s sounds:` line) and the seven Forever files: `LibKa0sForever.xml`,
`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua` and
`GatherNodes.lua`. `MultiMeters.toc` does not list `LibKa0sForever.xml` (`grep -n LibKa0sForever
MultiMeters.toc` prints nothing). There is no provenance split. The README credits are unchanged, because Open
Iconic and Phosphor still ship and no `gi:` icon does.

## 3j — tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
```

The hits are `tests/test_mediasetup.lua:90/126`, which read declared names only, `tests/test_options_panel.lua:890`
(`info`, which is declared) and two comments. None of them is a blocker.

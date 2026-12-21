Delta: LibKa0s v1.135.0 -> v1.137.0

# 01 — Delta (MultiMeters)

Written 2026-12-20 on branch `feat/2026-12-19-perf-loads-windows` (item PL-RV-MultiMeters of
Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, addendum `M4_REVENDOR_STEP.md`), following
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) non-interactively: the run's plan pre-decides the
adoption (steps 2-3 of the run, `PL-R-MultiMeters`), so nobody was interviewed and no GitHub issue was filed.
Library tag v1.137.0 (commit `3a37d229`), a **local** tag (`git -C ../LibKa0s ls-remote --tags origin v1.137.0`
prints nothing). Extracted with `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools`, never from the
working tree.

## Step 0 — pre-flight

The newest single-tag bundle, `2026-12-16-v1.135.0/`, states base v1.134.0, and the provenance line before its
re-vendor (`b334544`) named v1.134.0 (`git show b334544^:CLAUDE.md`). **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 63:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).
git log -1 --format=%h -- libs/LibKa0s tests/_kit        # b334544, its line names v1.135.0
diff -rq --strip-trailing-cr <v1.135.0>/LibKa0s libs/LibKa0s   # only the undeclared icons and media/sounds
diff -rq --strip-trailing-cr <v1.135.0>/testkit tests/_kit     # clean
```

**Base: v1.135.0.** `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0` lists 41 commits (v1.136.0, the NPC
Search library half, and v1.137.0, the perf/loads library half with its M2b round and reviews). Under the two
payload folders `git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit` moves 33 files
(+5520 / -417). v1.136.0 was never vendored here; the range covers it.

## 3b — actual version

The payload matched v1.135.0 file for file (3a's diff). Line and bytes agree.

## 3c — per-file minor delta

Every file in the tag's `LibKa0s.xml`; only the moved ones are listed (an empty old column is a new file).

| File | old | new |
|---|---|---|
| `Stepper.lua` | (new major) | `LibKa0s-Stepper-1.0`, 1 |
| `ForeverDB.lua` | 6 | 8 |
| `ForeverDBCreatures.lua` | (new, v1.136.0) | `CREATURES_MINOR = 2` |
| `ForeverDBLoad.lua` | (new) | `LOAD_MINOR = 1` |
| `VerdictScore.lua` | `SCORE_MINOR = 1` | 3 |
| `VerdictGear.lua` | `GEAR_MINOR = 2` | 4 |
| `FeedPreview.lua` | `PREVIEW_MINOR = 3` | 4 |
| `Skin.lua` | 19 | 20 |
| `Widgets.lua` | 33 | 34 |
| `WidgetsSearchBox.lua` | (new) | `SEARCH_MINOR = 1` |
| `WidgetsLoading.lua` | (new) | `LOADING_MINOR = 1` |
| `WidgetsVirtualList.lua` | (new) | `VLIST_MINOR = 1` |
| `DebugLog.lua` | 25 | 26 |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR = 17` | 18 |
| `DebugLogTiming.lua` | (new) | `TIMING_MINOR = 1` |
| `Options.lua` | 41 | 42 |
| `OptionsTabbed.lua` | `TABBED_MINOR = 3` | 4 |
| `OptionsScroll.lua` | `SCROLL_MINOR = 13` | 14 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 14` | 15 |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 3` | 4 |
| `OptionsMedia.lua` | `MEDIA_MINOR = 5` | 6 |
| `IconBrowserSources.lua` | 1 | 2 |
| `IconBrowser.lua` | `BROWSER_MINOR = 5` | 6 |

No file was behind the claimed tag: no cross-major skew.

## 3d — both diffs

After the copy, before the prune: content (`--strip-trailing-cr`) and bytes both empty for both payloads.
After the prune: only `Only in <tag>/LibKa0s/media/icons…` lines for undeclared icons and the
`media/sounds/callout` packs (no `LibKa0s sounds:` line means none). No file was removed upstream, so no
`Only in libs/LibKa0s` deletion.

## 3e — consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings | awk -F: '{print $NF}' | sort | uniq -c
```

Bus, Charts, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options (3), Perf, Pool, Schema, Sim (6),
Skin (4), Slash, Tooltip (5), Widgets (9). Moved and consumed: **DebugLog, Options, Skin, Widgets**. Moved and
not consumed: Stepper (new), ForeverDB, Verdict, Feed, IconBrowser.

## 3f — kit revision

`Kit.VERSION` 76 -> **78** (`tests/_kit/framework.lua:20`). Both payloads move together in one commit (the
pairing rule, satisfied by construction).

## 3g — contract changes under unchanged signatures

Read against the consumed majors' documents at the tag (each header's `Supersedes` row names the old one):

- **Widgets 34** (`docs/api/Widgets/version-34.4.7.19.3.8.8.9.7.2.3.1.1.1.1.1-docs.md:40-49`): `W.SearchBox`
  debounces `onChange` 0.15 s by default. `grep -rn SearchBox core modules settings` finds no search box in this
  addon: nothing moves.
- **Skin 20** (`docs/api/Skin/version-20.1.28.11.20.19.2.1.21.1.5.10-docs.md:14-47`): `Skin:Repaint` paints only
  shown frames, hidden ones on their show; `Skin:PaintPending(owner[, frame])` forces it. This addon has one
  host path that reads a painted look in an `OnLooksChanged` pass: `modules/WindowManager.lua:560` `Reskin` ->
  `ApplyConfig` -> `modules/Window_Header.lua:530` `PlaceFoldMarker` reads `title:GetStringWidth()` after
  copying the title's font. A window hidden during a skin change measures the old face. No suite goes red;
  recorded as a contract item **carried to `PL-R-MultiMeters`** (characterization test first there). Three
  comments now overstate the repaint ("repaints every frame recorded for this owner"):
  `core/Database.lua:349`, `core/SkinSetup.lua:36`, `modules/WindowManager.lua:549`; listed, not edited here.
- **DebugLog 26** (`docs/api/DebugLog/version-26.18.2.6.1-docs.md:74`): the degradation stub owes
  `CancelReport`; the parity case also sees the timing members (`OpenTimer`, `TimingNote`, `Timings`,
  `TimingSection`, `WatchLongFrames`) and six `__` private seams.
- **Options 42** (`docs/api/Options/version-42.5.48.4.7.2.9.19.4.2.4.22.4.14.7.5.8.9.15.4.1.2.6.2-docs.md:35`):
  a degraded Options stub checked for parity adds `ViewSwitch` and `ForgetTabs`.
- **ForeverDB 8 / kit 78** (CHANGELOG v1.137.0, *Frame-budget helpers and the ForeverDB load gate in the kit*):
  `tests/run.lua` declares `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }`. ForeverDBLoad.lua makes a
  bare library event frame (`lib.__loadFrame`) at file load, which this addon's stand-down survey must not count.
- `OptionsCompose.lua` did not move; the `__AttachCompose` site (`settings/Schema_Compose.lua:344`) is unaffected.

### Blockers (fixed in the re-vendor commit, only as far as green)

The first gate on the new payload ran 2832 passed / 8 failed; the fixes:

1. `tests/run.lua`: the kit suite inventory refused the run until `test_foreverdb_loads` was declared. Declared.
2. `core/DebugLogSetup.lua` stub: `CancelReport` (answers 0), `OpenTimer` (a timer whose `Mark`/`Done` do
   nothing, `Done` nil), `TimingNote`, `Timings` (`{}`), `TimingSection`, `WatchLongFrames`.
   `tests/test_debuglogsetup.lua`: the six `__` private seams join the ignore list beside `__view`.
3. `settings/OptionsSetup.lua` stub: `ForgetTabs` (no-op) and `ViewSwitch` (runs `fn(ctx)`).
4. `tests/test_disabled.lua` `isLibraryFrame`: ForeverDB's `__loadFrame` excluded like the Skin library's
   EllesmereUI frame (six Disabled 5-8c cases had counted it as an addon frame left on screen).

## 3h — vendored tags never recorded

Run per the spec from the store's horizon (2026-08-25): the listing is empty. No span bundle.

## 3i — icon declaration

Kept as is (`CLAUDE.md:64`), the next line under the provenance line:
`LibKa0s icons: chat, ph:chat-text, chevron-down, chevron-up, clear, close, confirm, copy, expand, export, eye,
info, lock, minimise, move, reset, segment, settings, sort-down, sort-up, spreadsheet, unlock, volume-high.`
The run adds no catalog name in this commit. `tools/prune-icons.lua` (from the tag) removed every undeclared
icon again plus 362 sound files (no `LibKa0s sounds:` line); `media/icons` holds the 23 declared icons and the
two license files exactly as before (`git status libs/LibKa0s/media` clean).

## 3j — tests that assume the whole icon folder

```sh
grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'
```

`tests/test_mediasetup.lua:90` reads declared names only (unchanged, green); the other two hits are comments.
No blocker.

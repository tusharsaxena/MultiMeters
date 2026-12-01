Delta: LibKa0s v1.113.0 -> v1.124.0

# 01 — Delta (MultiMeters)

Written 2026-12-01 for item RV124-MM of the Ka0sAddonsCommonTasks bundle
`docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, on branch `feat/2026-12-01-revendor-libka0s-v1-124`, before
the copy. Library tag v1.124.0 (commit `d77d4858`). Candidates and adoptions are that run's milestone M2,
decided upfront by the owner; this file covers Steps 0 to 4 only.

## Step 0 — pre-flight

The newest single-tag bundle, `2026-11-20-v1.108.0/`, states base v1.107.0; the provenance line before
its re-vendor `38b9da9` named v1.107.0. **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.113.0 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)        # ee2a010 (FB2-MM-02, the re-cut v1.113.0)
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'   # v1.113.0
git log --format='%h %s' "$c..HEAD" -- CLAUDE.md              # (none)
diff -rq <v1.113.0>/testkit tests/_kit                         # clean
diff -rq <v1.113.0>/LibKa0s libs/LibKa0s                       # only the pruned icons and media/sounds/callout
```

The two answers agree. **Base: v1.113.0.** The range is 93 library commits
(`git -C ../LibKa0s log --oneline v1.113.0..v1.124.0`), and
`git -C ../LibKa0s diff --stat v1.113.0 v1.124.0 -- LibKa0s testkit` reports 46 files changed,
13288 insertions and 242 deletions.

## 3b — actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matches the
library at v1.113.0 file for file (the 3a payload diff is clean). Line and bytes agree.

## 3c — per-file minor delta

Every file in the tag's `LibKa0s.xml`; 74 files are unchanged. The ones that moved or are new
(an empty old column is a new file):

| File | Old | New |
|---|---|---|
| `CorePixel.lua` | `PIXEL_MINOR = 1` | `PIXEL_MINOR = 2` |
| `Tooltip.lua` | `MINOR = 1` | `MINOR = 2` |
| `TooltipBlock.lua` |  | `MINOR = 1` |
| `ForeverDB.lua` |  | `MINOR = 4` |
| `Verdict.lua` |  | `MINOR = 3` |
| `VerdictConstants.lua` |  | `CONSTANTS_MINOR = 1` |
| `VerdictClassData.lua` |  | `CLASSDATA_MINOR = 1` |
| `VerdictTierTokens.lua` |  | `TIERTOKENS_MINOR = 1` |
| `VerdictEvaluate.lua` |  | `EVALUATE_MINOR = 1` |
| `VerdictReads.lua` |  | `READS_MINOR = 1` |
| `VerdictCollect.lua` |  | `COLLECT_MINOR = 1` |
| `VerdictFacts.lua` |  | `FACTS_MINOR = 1` |
| `VerdictScore.lua` |  | `SCORE_MINOR = 1` |
| `VerdictGear.lua` |  | `GEAR_MINOR = 2` |
| `VerdictSettings.lua` |  | `SETTINGS_MINOR = 2` |
| `Feed.lua` |  | `MINOR = 3` |
| `FeedModel.lua` |  | `MODEL_MINOR = 5` |
| `FeedRow.lua` |  | `ROW_MINOR = 4` |
| `FeedRowFit.lua` |  | `FIT_MINOR = 1` |
| `FeedInput.lua` |  | `INPUT_MINOR = 2` |
| `FeedPreview.lua` |  | `PREVIEW_MINOR = 1` |
| `Media.lua` | `MINOR = 13` | `MINOR = 14` |
| `Widgets.lua` | `MINOR = 30` | `MINOR = 31` |
| `WidgetsDragHandle.lua` | `DRAG_MINOR = 17` | `DRAG_MINOR = 18` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 2` | `HEADER_MINOR = 3` |
| `WidgetsDragPlace.lua` |  | `PLACE_MINOR = 1` |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR = 11` | `DIAG_MINOR = 15` |
| `Options.lua` | `MINOR = 38` | `MINOR = 39` |
| `OptionsTabs.lua` | `TABS_MINOR = 17` | `TABS_MINOR = 18` |
| `OptionsSwitch.lua` | `SWITCH_MINOR = 1` | `SWITCH_MINOR = 2` |
| `OptionsIconChooser.lua` |  | `CHOOSER_MINOR = 1` |
| `IconBrowser.lua` | `BROWSER_MINOR = 2` | `BROWSER_MINOR = 3` |
| `Sim.lua` | `MINOR = 5` | `MINOR = 6` |

No file is behind: no cross-major skew.

## 3d — both diffs, before the copy

`diff -rq --strip-trailing-cr <tag>/LibKa0s libs/LibKa0s` lists the 33 files of the table above (12 changed, 21 new)
as differing or new, plus `LibKa0s.xml`; nothing is `Only in libs/LibKa0s` outside the pruned
`media/icons/` and `media/sounds/`. `diff -rq --strip-trailing-cr <tag>/testkit tests/_kit` differs in
`README.md`, `bindings_xml.lua`, `client_globals_forever.lua`, `framework.lua`, `inventory.lua`,
`run-automated-tests.sh` and `vendor_sync.lua`, and adds `mock_foreverdb.lua`, `test_toc_paths.lua` and
`toc_paths.lua`. Nothing has forked: the addon is simply one tag range behind.

## 3e — consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings --include='*.lua'
```

Majors looked up: Bus, Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Perf, Pool,
Schema, Sim, Skin, Slash, Tooltip, Widgets. Of the moved files, the consumed ones are Core (CorePixel),
DebugLog (DebugLogDiagnostics), Media, Options (Options, OptionsTabs, OptionsSwitch, OptionsIconChooser,
IconBrowser), Sim, Tooltip and Widgets (Widgets, WidgetsDragHandle, WidgetsHeader, WidgetsDragPlace).
The new majors ForeverDB, Verdict, Feed and TooltipBlock have no lookup here.

## 3f — kit revision

```sh
grep -n 'Kit.VERSION' <tag>/testkit/framework.lua tests/_kit/framework.lua
# <tag>: Kit.VERSION = 68      tests/_kit: Kit.VERSION = 60
```

Both payloads move together in one commit (the pairing rule since kit revision 11).

## 3g — contract delta

The library states the whole range is additive with no `NEEDS_*` floor rising
(`git -C ../LibKa0s show v1.124.0:CHANGELOG.md`, v1.123.0 *Re-vendor notes (REL-01)*). The one visible
behavior change, FeedModel 4's nudge limit, is under Feed, which this addon does not consume.
`grep -rn '__Attach[A-Za-z]*' core modules settings` finds `optlib.__AttachCompose`
(settings/Schema_Compose.lua); OptionsCompose did not move in this range.

### Blockers (fixed in the re-vendor commit)

1. **Kit 68's suite inventory.** `testkit/test_toc_paths.lua` is a new kit suite, and
   `Kit.assertSuiteInventory` fails until `tests/run.lua` declares
   `{ name = "test_toc_paths", dir = "tests/_kit/" }`. MultiMeters.toc's comment paths resolve
   (discovery ran `toc_paths.lua`: 0 stale), so no TOC edit is owed.
2. **Options 39's five instance members.** `OptionsIconChooser.lua` attaches `O.IconChooser`,
   `O.IconChooserLease`, `O.IconChooserStandDown`, `O.IconChooserStandUp` and
   `O.IconChooserIsStoodDown` to every instance, so the by-name parity case in
   `tests/test_surface_parity.lua` sees five live members the degraded Helpers surface lacks. This addon
   picks no icon, so the names join that case's live-only list, as `PageHeader` and `SubTabStrip` did;
   a stub member would have no caller.
3. **The provenance line** rolls v1.113.0 -> v1.124.0 (`tests/test_vendor_sync.lua` checks the payload
   against the tag it names).

No test list or majors table needs the new span files: `tests/run.lua` and `tests/perf.lua` derive the
library load list from `LibKa0s.xml` through `Loader.xmlFiles`. No suite pins a moved minor exactly
(the one pin, `tests/test_coresetup.lua`, is Core >= 10).

## 3h — span bundle

Tags vendored and never recorded: v1.109.0, v1.112.0, v1.113.0. Written beside this bundle as
`docs/revendor/2026-12-01-v1.109.0-v1.113.0/`.

## 3i — the icon declaration

```sh
grep -n 'LibKa0s icons:' CLAUDE.md
# 63:LibKa0s icons: chat, ph:chat-text, chevron-down, chevron-up, clear, close, confirm, copy, expand, export, eye, info, lock, minimise, move, reset, segment, settings, sort-down, sort-up, spreadsheet, unlock, volume-high.
```

Kept as decided by the run (no M1 change draws a new mark). It is the next non-blank line under the
provenance line. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup
`tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop. There is no
`LibKa0s sounds:` line, so the prune keeps no voice pack.

## 3j — tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds
`tests/test_mediasetup.lua:90,115,126` and `tests/test_options_panel.lua:889`. All of them read
declared names only (they passed after the v1.113.0 prune), so none is a blocker.

Delta: LibKa0s v1.124.1 -> v1.129.0

# 01 — Delta (MultiMeters)

Written 2026-12-08 for item RV-MultiMeters of the Ka0sAddonsCommonTasks run
`docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6), on branch `feat/2026-12-08-collection-sweep`. Library
tag v1.129.0 (commit `1e8cca11`), extracted with `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools`,
never from the working tree.

## Step 0 — pre-flight

The newest single-tag bundle, `2026-12-02-v1.124.1/`, states base v1.124.0; the provenance line before its
re-vendor `75182f3` named v1.124.0. **ok**, no correction owed.

## 3a — claimed version and the base

```sh
grep -n '[Bb]undles' CLAUDE.md
# 62:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).
c=$(git log -1 --format=%H -- libs/LibKa0s tests/_kit)        # 75182f3 (RV1241-MM)
git show "$c:CLAUDE.md" | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'   # v1.124.1
git log --format='%h %s' "$c..HEAD" -- CLAUDE.md              # a7f74ed MM-16 (docs only; line unchanged)
diff -rq --strip-trailing-cr <v1.124.1>/testkit tests/_kit    # clean
diff -rq <v1.124.1>/LibKa0s libs/LibKa0s                      # only the pruned icons and media/sounds/callout
```

The two answers agree. **Base: v1.124.1.** `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` lists 69
commits; `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 -- LibKa0s testkit` reports 56 files changed,
3727 insertions and 610 deletions.

## 3b — actual version

`grep -hoE 'local (MAJOR, )?[A-Z_]*MINOR *= *("[^"]+", *)?[0-9]+' libs/LibKa0s/*.lua` matched the library at
v1.124.1 file for file before the copy (the 3a payload diff is clean). Line and bytes agree.

## 3c — per-file minor delta

The loop over the tag's `LibKa0s.xml`. Every file not listed is unchanged; the six with an empty Old cell
are new in this range (Recipes, RecipesForever and GatherNodes from v1.127.0, Export, ExportWindow and
IconBrowserLease from v1.129.0). No file was removed.

| File | Old | New |
|---|---|---|
| `Core.lua` | `MINOR = 20` | `MINOR = 21` |
| `CorePixel.lua` | `PIXEL_MINOR = 2` | `PIXEL_MINOR = 3` |
| `TooltipBlock.lua` | `MINOR = 1` | `MINOR = 2` |
| `Lifecycle.lua` | `MINOR = 3` | `MINOR = 4` |
| `Bus.lua` | `MINOR = 2` | `MINOR = 3` |
| `Schema.lua` | `MINOR = 3` | `MINOR = 4` |
| `ForeverDB.lua` | `MINOR = 4` | `MINOR = 6` |
| `Recipes.lua` | | `MINOR = 2` |
| `RecipesForever.lua` | | `DATA_MINOR = 1` |
| `GatherNodes.lua` | | `GATHER_MINOR = 1` |
| `Verdict.lua` | `MINOR = 3` | `MINOR = 4` |
| `VerdictSettings.lua` | `SETTINGS_MINOR = 2` | `SETTINGS_MINOR = 3` |
| `Toast.lua` | `MINOR = 4` | `MINOR = 5` |
| `Feed.lua` | `MINOR = 4` | `MINOR = 5` |
| `FeedModel.lua` | `MODEL_MINOR = 6` | `MODEL_MINOR = 8` |
| `FeedRow.lua` | `ROW_MINOR = 5` | `ROW_MINOR = 8` |
| `FeedRowFit.lua` | `FIT_MINOR = 2` | `FIT_MINOR = 3` |
| `FeedPreview.lua` | `PREVIEW_MINOR = 2` | `PREVIEW_MINOR = 3` |
| `CalloutSettings.lua` | `SETTINGS_MINOR = 6` | `SETTINGS_MINOR = 7` |
| `Charts.lua` | `MINOR = 3` | `MINOR = 4` |
| `Skin.lua` | `MINOR = 18` | `MINOR = 19` |
| `SkinAce.lua` | `ACE_MINOR = 9` | `ACE_MINOR = 10` |
| `Widgets.lua` | `MINOR = 31` | `MINOR = 32` |
| `WidgetsDragHandle.lua` | `DRAG_MINOR = 18` | `DRAG_MINOR = 19` |
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 7` | `COPY_MINOR = 8` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 3` | `HEADER_MINOR = 4` |
| `WidgetsDragPlace.lua` | `PLACE_MINOR = 2` | `PLACE_MINOR = 3` |
| `Export.lua` | | `MINOR = 1` |
| `ExportWindow.lua` | | `WINDOW_MINOR = 1` |
| `DebugLog.lua` | `MINOR = 23` | `MINOR = 24` |
| `DebugLogDiagnostics.lua` | `DIAG_MINOR = 15` | `DIAG_MINOR = 17` |
| `DebugLogGates.lua` | `GATES_MINOR = 1` | `GATES_MINOR = 2` |
| `Slash.lua` | `MINOR = 23` | `MINOR = 24` |
| `Launcher.lua` | `MINOR = 11` | `MINOR = 12` |
| `Options.lua` | `MINOR = 39` | `MINOR = 40` |
| `OptionsWidgets.lua` | `WIDGETS_MINOR = 46` | `WIDGETS_MINOR = 47` |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 7` | `APPEARANCE_MINOR = 8` |
| `OptionsSkinPickerQueue.lua` | `QUEUE_MINOR = 1` | `QUEUE_MINOR = 2` |
| `OptionsMedia.lua` | `MEDIA_MINOR = 4` | `MEDIA_MINOR = 5` |
| `OptionsIconChooser.lua` | `CHOOSER_MINOR = 1` | `CHOOSER_MINOR = 2` |
| `IconBrowser.lua` | `BROWSER_MINOR = 3` | `BROWSER_MINOR = 4` |
| `IconBrowserLease.lua` | | `LEASE_MINOR = 1` |
| `Perf.lua` | `MINOR = 16` | `MINOR = 17` |
| `Sim.lua` | `MINOR = 6` | `MINOR = 7` |
| `SimPanel.lua` | `SIM_PANEL_MINOR = 11` | `SIM_PANEL_MINOR = 12` |
| `SimPanelRender.lua` | `RENDER_MINOR = 4` | `RENDER_MINOR = 5` |

No consumer file is behind after the copy: no cross-major skew. No `NEEDS_*` floor rises (CHANGELOG
v1.125.0 to v1.129.0, each block's *Versions in this block* line).

## 3d — both diffs

Taken after the copy (Step 4); see below.

## 3e — consumption map

```sh
grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'
```

Lookup sites per major: Core 65, Widgets 41, Skin 44, Options 27, Compat 18, Tooltip 18, Media 15, Sim 15,
Verdict 10, Pool 7, Feed 5, Slash 5, Bus 4, DebugLog 4, Perf 4, Callout 3, Env 3, IconBrowser 3, Item 3,
Schema 3, Launcher 2, Lifecycle 2, Charts 1, ForeverDB 1, Role 1, WaypointArrow 1. The Verdict, Feed,
Callout, Charts, ForeverDB and IconBrowser counts are in this addon's tree only through the vendored files'
own self-lookups and the diagnostics report; the host code itself never looks up Verdict, Feed, Charts,
ForeverDB, Recipes, Toast, TooltipBlock or Export. Recipes, Export and Toast are unadopted majors (Step 5,
class C).

## 3f — kit revision

`grep -n 'Kit.VERSION'`: 72 in the tag, 68 vendored. Both payloads are copied whole in one commit, so the
pairing rule is met by construction. Revisions 69 to 72 add `mock_recipes.lua`, `afterSuite`, the cheaper
`M.__fire`, the `M.__hooks()` / `M.__fireHooks()` recorder and `Kit.flushNotes` (`flush_notes.lua`). None
adds a kit suite a consumer must register in `tests/run.lua`.

## 3g — contract delta

The majors that moved, intersected with the ones the host looks up: Core, Widgets, Skin, Options, Slash,
Launcher, DebugLog, Perf, Sim, IconBrowser, Lifecycle, Bus, Schema.

- Core, Lifecycle, Bus, Schema, Launcher, Perf, SkinAce, WidgetsDragHandle, WidgetsCopyWindow, DebugLog,
  DebugLogDiagnostics, IconBrowser (LKA-7): every unread receiver renamed `_` (`function lib.New(_, d)`
  for `function lib:New(d)`); colon calls land as before. CHANGELOG v1.129.0, *No top-level lint ignore*:
  "No member, argument, return value, string or floor moves".
- CorePixel 3, WidgetsDragPlace 3 (#132, #131): opt-in `stopAt` and `place.width`; "What a consumer owes:
  nothing unless it opts in". MultiMeters is not a place-spec host.
- OptionsWidgets 47 (#127, #133): `TextRow{gapBelow}`, `Section{gapAbove}`, function tooltips; opt-in. A
  host test hard-coding `type(row.tooltip) == "string"` must accept a function: this repo passes no
  function tooltip, so none is affected.
- OptionsSkinPickerQueue 2 (LIB-PCS-25), Slash 24 (LIB-ABT-6), Skin 19 (LIB-TC-35), Sim 7 / SimPanel 12 /
  SimPanelRender 5 (LIB-ABT-13, LIB-RNG-3), DebugLogGates 2 (LIB-CM-17): each new member or descriptor
  field is opt-in.
- ForeverDB 6 (LKA-21): `Available()` may answer `false, "combat"`. The host never calls ForeverDB.

The 1 `__Attach*` site in host code (`settings/Schema_Compose.lua`, `optlib.__AttachCompose`) hands over
nothing a moved file changed (OptionsCompose did not move).

**Blockers: three, all of one kind, fixed in the re-vendor commit.** Three new public members are
missing from this addon's library-absent stubs, and the surface-parity suites caught each one on the first
gate after the copy:

| Member | Live source (tag) | Stub fixed | Suite that went red |
|---|---|---|---|
| `S.Escape` (Skin facade) | `LibKa0s/Skin.lua` `lib.Escape`, facade `S.Escape` | `core/SkinSetup.lua` degraded facade | `tests/test_skinsetup.lua` "the degraded facade answers every name" |
| `O.SkinNoticeArm` | `LibKa0s/OptionsSkinPickerQueue.lua` `lib.__AttachSkinNoticeArm` | `settings/OptionsSetup.lua` Helpers stub | `tests/test_surface_parity.lua` "the Options stub carries every public member" |
| `Sl:PerfHeldLine` | `LibKa0s/Slash.lua` `Sl:PerfHeldLine` | `settings/Slash.lua` `SlashLib:New` stub | `tests/test_surface_parity.lua` "the Slash stub carries the live dispatcher's surface" |

Each stub answers what the live member answers with no library: `S.Escape` colors the text from the host
copy's token table by the library's own rounding rule, `SkinNoticeArm` answers a handle whose `Ask` says
`"unavailable"`, and `PerfHeldLine` answers the library's words through `NS.L` (a new `locales/enUS.lua`
key).

## 3h — tags vendored and never recorded

The audit's walk over `libs/LibKa0s`, `tests/_kit` and provenance rolls since the store's first bundle
(2026-08-25), minus the tags the store records: empty output. No span bundle.

## 3i — icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` → line 63, directly under the provenance line. Kept unchanged. The
tag's `docs/releasing.md` table *Library-drawn icons are the host's to declare* is byte-identical at
v1.124.1 and v1.129.0, so no library-drawn name joins the set. Hand lists have drifted before in other
addons; the owner's in-client smoke stays the backstop for a name the host forgot to declare.

## 3j — tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds only
declared-icon reads (`tests/test_mediasetup.lua`, `tests/test_options_panel.lua` `info.tga`) and comments, as
at v1.124.1. No blocker.

## Re-pins

`grep -rnE 'MODULES\.[A-Za-z]+ *[=,]|MINOR *[=,] *[0-9]|KIT_VERSION' tests/*.lua` finds no exact minor or
kit pin (the only hit, `tests/test_coresetup.lua`'s `lib.MODULES.Core = 9`, is a fixture that sets and
restores a floor). The run lists no hand-typed library file list here: `tests/run.lua` and `tests/perf.lua`
derive it from `LibKa0s.xml` (`Loader.xmlFiles`), so Export.lua, ExportWindow.lua, IconBrowserLease.lua and
the Recipes files load with no edit. Docs stating the bundled version as current: `CLAUDE.md:62`
(provenance) and `docs/testing.md:235` (kit note), both rolled.

## 3d / Step 4 — after the copy

`cp -r` of both payloads from the v1.129.0 extract, then `diff -r --strip-trailing-cr` and `diff -r`
against the extract for `LibKa0s/` and `testkit/`: all four empty before the prune. The tag's
`tools/prune-icons.lua` then reported `23 icon(s) declared; kept 26 file(s), removed 5816` (every one an
undeclared icon the copy brought back) and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed
362`. After the prune the only differences are those undeclared icons and the sounds, as `Only in
<extract>` lines. `git status` shows 42 modified files under `libs/LibKa0s/` (40 `.lua`, `LibKa0s.xml` and `media/fonts/FONTS.md`), the 6 new ones under `libs/LibKa0s/`, the
6 moved kit files and the 2 new kit files (`flush_notes.lua`, `mock_recipes.lua`).

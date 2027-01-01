# MultiMeters: release checklist, 2027-01-01

Moment `check`, standard v2.154.0, fetched today. HEAD f925593; last release 2.2.0-release (2026-12-26), 96 commits
since without merges. The second run of the day, after the byte ceiling was raised and the battery made again.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty (record left out); after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0. On feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:63 v1.152.0 = the newest remote tag; byte identity proved by the commit gate in B4 |
| releasing-§2.B3 | Standard reference current | pass | all three places present; docs/midnight-quirks.md stamp v2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | Quick gate at HEAD green: `ka0s-bounded lua tests/run.lua` 2952 passed, 0 failed, 1 skipped; `--jobs 4` the same; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 212 files. Battery: docs/automated-tests/20270101-125651/manifest.json, release 2.3.0 at 8b78e60, clean tree: lint, tests, perf and complexity all `pass`, tests failed 0, budgets 56 checked and 0 over, complexity warnings 0, blindFiles 0, crashedFiles 0. `holds --step tests --version 2.3.0` prints `holds`. `windowsTab_frame2` still reads 254307 bytes; it passes because 8b78e60 raised its ceiling to 259400 (tests/perf_budgets.lua:89), decided by the main session under the owner's ruling of 2026-12-28 |
| releasing-§2.B5 | Interface number current | pass | MultiMeters.toc:1 `120107`, Clients Retail; Live Retail 120107 was passed to this run as `retail=120107`; README.md:3 badge Midnight-12.1.7 matches (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md present, stamp v2.154.0; docs/forever-quirks.md absent and not expected |
| releasing-§2.B7 | Loads clean on each client | n/a | Clients is Retail |
| releasing-§2.B8 | No smoke debt since the last release | block | 45 checks new or changed since 2.2.0-release: 6 cleared, 39 blank (listed below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/MultiMeters --state open --label bug` with severity:critical, then severity:high: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | core/Database.lua:71 `CURRENT_DB_VERSION` is 30 at the tag and at HEAD, and the diff of core/Database_Migrations.lua adds no step: it changes log lines only |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block | The tooltip fill and the meter windows' `OnUpdate` pass run changed code since the tag (below). The newest capture, docs/perf-analysis/20261210-130818 (3beadc6, 2026-12-10), is older. No waiver in the attempt file; the owner may give one |
| releasing-§2.B12 | Version named everywhere | owed | written by the bump |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis, read-only, finds nothing it would change (below) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is at HEAD; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20270101-125651/ANALYSIS.md, *Preview and simulation data*: Current. docs/test-sim/2027-01-01/03_FIX_LIST.md has no P1 row, and the one P1 before it, TS-36, was closed by a68ca82. |
| releasing-§2.B16 | README passes the README check | pass | no finding in README.md, 146 lines; the counter's rows are below |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31-3 (v2.154.0) has one, MM-A-53, closed by a68ca82: core/LifecycleSetup.lua:202 ends test mode before the windows resume when a fight is on (modules/WindowManager.lua:823) |
| releasing-§2.B18 | The log explains a bug, no unsafe line | pass | `holds --step debug` prints `holds`; docs/debug-coverage/2027-01-01 has no blocking row |
| releasing-§2.W1 | Older smoke debt | warn | 17 older checks not cleared (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium 0, low 0; 8 open enhancements (below) |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest media/screenshots commit a0cc4a4, 2026-12-27; later commits changed what a player sees (below). Showcase: captured at cebff71 (2026-12-13), 88 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false: player files changed |
| releasing-§2.W5 | Seed lists checked against the current build | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | none open. The one in the audit, MM-A-52, was closed by 4b03cfa: modules/Insights_View.lua:209 and modules/Export.lua:83 name the addon, and :831 builds the copy window's title from the same text |
| releasing-§2.W7 | Noise and small gaps in the debug output | warn | 1 open, missing: DC-1, modules/WindowManager.lua:823, test mode ending at a stand-up in a fight does not name the fight. Lines: 143 in a normal session, 0 over a steady state of 100 passes, 144 in the report |

## B8: blank smoke rows since 2.2.0-release

- PANEL-71 (docs/smoke-tests.md:778), blank, new since the tag: Tool window scale names this addon's windows
- PANEL-73 (docs/smoke-tests.md:783), blank, new since the tag: Column spacing
- PANEL-74 (docs/smoke-tests.md:787), blank, new since the tag: Delete window…
- PANEL-75 (docs/smoke-tests.md:789), blank, new since the tag: Frame > Size and position, the words
- PANEL-76 (docs/smoke-tests.md:793), blank, new since the tag: Frame > Background and border, the words
- PANEL-77 (docs/smoke-tests.md:798), blank, new since the tag: Frame > Rows, the words
- PANEL-78 (docs/smoke-tests.md:801), blank, new since the tag: Header > Title bar, the words
- PANEL-79 (docs/smoke-tests.md:805), blank, new since the tag: Header > Text, the words
- PANEL-80 (docs/smoke-tests.md:808), blank, new since the tag: Header > Controls, the words
- PANEL-81 (docs/smoke-tests.md:812), blank, new since the tag: Bars > Bar, the words
- PANEL-82 (docs/smoke-tests.md:817), blank, new since the tag: Bars > Text, the words
- PANEL-83 (docs/smoke-tests.md:821), blank, new since the tag: Bars > Icons, the words
- PANEL-84 (docs/smoke-tests.md:824), blank, new since the tag: Tooltip > General, the words
- PANEL-85 (docs/smoke-tests.md:827), blank, new since the tag: Tooltip > Contents, the words
- PANEL-86 (docs/smoke-tests.md:830), blank, new since the tag: Tooltip > Bar, the words
- PANEL-87 (docs/smoke-tests.md:833), blank, new since the tag: Tooltip > Text, the words
- PANEL-88 (docs/smoke-tests.md:835), blank, new since the tag: Visibility > Rules, the words
- PANEL-89 (docs/smoke-tests.md:838), blank, new since the tag: Columns > Column header, the words
- PANEL-90 (docs/smoke-tests.md:841), blank, new since the tag: Master controls, the minimap button
- PANEL-91 (docs/smoke-tests.md:843), blank, new since the tag: General > Behavior, the words
- STATE-13 (docs/smoke-tests.md:971), blank, new since the tag: A perf capture refuses every feature command with one line
- STATE-14 (docs/smoke-tests.md:980), blank, new since the tag: The export and simulator windows close with the addon
- STATE-15 (docs/smoke-tests.md:988), blank, new since the tag: Turning the addon back on in a fight ends Test mode
- TIP-46 (docs/smoke-tests.md:1730), blank, new since the tag: Show tooltips
- TIP-47 (docs/smoke-tests.md:1734), blank, new since the tag: Maximum deaths
- EXPORT-2 (docs/smoke-tests.md:1745), blank, its opening line changed since the tag: The modal's title bar
- INSIGHTS-16 (docs/smoke-tests.md:2078), blank, its opening line changed since the tag: The Insights title stays centered and unclipped
- INSIGHTS-17 (docs/smoke-tests.md:2082), blank, new since the tag: The cards look like the Farm Session boxes
- INSIGHTS-18 (docs/smoke-tests.md:2087), blank, new since the tag: The bars reach close to their names and numbers
- INSIGHTS-19 (docs/smoke-tests.md:2092), blank, new since the tag: The settings gear
- INSIGHTS-20 (docs/smoke-tests.md:2098), blank, new since the tag: Insights window scale
- DIAG-55 (docs/smoke-tests.md:2488), blank, new since the tag: The log says what opened and why something is empty
- DIAG-56 (docs/smoke-tests.md:2498), blank, new since the tag: Refusals, a meter reset and the simulator in the log
- DIAG-57 (docs/smoke-tests.md:2505), blank, new since the tag: A quiet log over a dungeon, and the shorter report
- DIAG-58 (docs/smoke-tests.md:2512), blank, new since the tag: Refusals in the menu, by the key and on a settings page
- DIAG-59 (docs/smoke-tests.md:2519), blank, new since the tag: Copy with no source window picked
- SIM-27 (docs/smoke-tests.md:2733), blank, new since the tag: The delve scenario's companion and guardian
- SIM-28 (docs/smoke-tests.md:2740), blank, new since the tag: The raid night's billions and hours
- SIM-29 (docs/smoke-tests.md:2745), blank, new since the tag: The raid night's fifteen deaths

Cleared: PANEL-69, PANEL-70, WIN-34, GRID-12, EXPORT-66, EXPORT-67.

## B11: the hot paths that changed

- Tooltip fill: `openTooltip` (modules/Tooltip.lua:718) now reads **Show tooltips**, and `addDeathList`
  (modules/Tooltip_Builders.lua:517) takes its cap from **Maximum deaths** instead of a fixed 12 (b8ec4c1). At 0 the list
  has no cap, so a long raid night can draw more lines than before.
- The meter windows' `OnUpdate` pass: `WindowProto:Refresh` (modules/Window_Render.lua:335) calls the new `traceMeter`
  (92659ae), and the aggregator pass behind it builds the segment word, the feign count and the reason's column for its
  log line (modules/Aggregator.lua, 7a9c851). With logging off, each pass gains a few checks and two stored fields.
- Event handlers: `NS:OnCombatChanged` (core/MultiMeters.lua:431) books the held skin picker on a timer that can be
  canceled, and `NS:OnMeterReset` (:604) writes a log line.

The changes are small and the scenario costs in the offline suite did not move, but the offline suite does not stand in for a capture.

Not hot paths: the library files under libs/LibKa0s/ add no `OnUpdate` and no event registration, and nothing in the addon's
code names TooltipBlockRoles.lua, which adds tooltip lines. SimWorld, SimDrivers and SimScenario run only during a simulation. Insights,
Export, the settings files, the defaults and the locale run on a click or a page open. The debug and diagnostics files run
only on request or with logging on.

## B13: what was read

Since the docs sync at 24ffbaf, only docs/automated-tests/, this record, the attempt file and `tests/perf_budgets.lua` changed.
`holds --step docs` names that last file, so this run read its diff: one ceiling and its comment. No living document quotes
either figure, and docs/performance.md:303-329 still describes the file correctly.
The first run of today read the rest, on files that have not changed since: relative links and backticked paths in the living documents, the Documentation map against
docs/ in both directions, docs/module-map.md against the TOC, the slash verbs in docs/slash-dispatch.md against
settings/Slash.lua, counts of events and scenarios, exports with no caller, and paths named in comments. Every path that did not resolve
names a retired file as history, or a file in LibKa0s, the workspace repo or, in the quirks catalog, another addon.

- `DEAD:modules/SimDrivers.lua:D.Disband` (modules/SimDrivers.lua:55): ruled by the owner 2026-12-31: no.
- Seven more functions have no caller in the addon. Six say so where they are defined or name the suite that reads them;
  `Export.CsvField` (modules/Export.lua:187) is described in docs/common-tasks.md:271.

Seen, and outside what sync-docs acts on (a wrong count in a code comment): MultiMeters.toc:194 says five scenarios and there
are eight; four Lua files say twenty-one game events and the documents say twenty-two (MM-A-49, Info). The record
of 2026-12-31 counted the first one as a B13 finding. Neither reaches a player.

## B16: README check (documentation-§1, v2.154.0)

| Part of Usage | Words |
|---|---|
| Lead | 0 |
| Getting started | 221 |
| Meter windows | 297 |
| Extra windows and profiles | 74 |
| Sim mode | 153 |
| Skins and motion | 248 |
| Insights and export | 175 |
| Configuration line (README.md:83) | 30 |
| Total | 1198 |

Meter windows is 3 words under its cap of 300. The Tests badge reads 2952/2952, as docs/test-cases.md does.

## W1: older smoke debt (docs/smoke-tests.md)

- INSTALL-18, line 188: blank
- SLASH-11, line 241: blank
- PANEL-41, line 531: blank
- PANEL-58, line 657: blank
- PANEL-59, line 664: blank
- PANEL-60, line 671: blank
- PANEL-61, line 679: blank
- GRID-35, line 1497: not run
- EXPORT-22, line 1803: blank
- EXPORT-63, line 1955: blank
- INSIGHTS-1, line 1986: blank
- INSIGHTS-11, line 2038: blank
- SIM-13, line 2617: not run
- SKIN-4, line 2825: not run
- SKIN-34, line 2991: Failed (owner, 2026-11-02): re-opened as R3-L3
- SKIN-43, line 3000: not run
- SKIN-44, line 3001: blank

## W2: open enhancements

- #57 Death recap: the two-pane window needs its own event capture
- #18 Date a death against the run it happened in
- #12 Keep snapped windows attached
- #11 Snap windows to each other and to the screen
- #10 Automatic screenshot of the end-of-dungeon summary
- #9 End-of-dungeon summary popup
- #8 Multiple class, role and spec icon sets
- #2 Enemy damage taken in its own window

## W3: commits that changed the look since the newest screenshot

- 4b03cfa: the Insights and Export title bars name the addon
- b487be0: the settings gear on the Insights window
- 13129e3, 917b6e8, b8ec4c1, c5c5e35: new rows on the settings pages
- ae039b3: the strip on the export window for sample rows
- 1f7e4cb to 1c40ee1: reworded rows on the Windows and General pages

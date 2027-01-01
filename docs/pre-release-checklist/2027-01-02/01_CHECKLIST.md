# MultiMeters: release checklist, 2027-01-02

Last release: 2.2.0-release (2026-12-26), 113 commits since, merges included. HEAD 8331e9f5 on feat/2026-12-30-pre-release. Moment: check. Standard v2.154.0.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; after `git fetch`, `git rev-list --count HEAD..origin/master` prints 0; on feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:63 v1.152.0 = the newest remote tag; byte identity proved by the commit gate in B4 |
| releasing-§2.B3 | Standard reference current | pass | all three places present; docs/midnight-quirks.md stamp v2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | The gate at HEAD 8331e9f5, in a clone of that commit: Total: 0 warnings / 0 errors in 212 files; Retail 2952 passed, 0 failed, 1 skipped, 2953 total (4 shards). The battery, docs/automated-tests/20270101-125651 for 2.3.0, still covers the tree (`holds --step tests` prints `holds`): only documents changed since |
| releasing-§2.B5 | Interface number current | pass | MultiMeters.toc:1 `120107`, Clients Retail; Live Retail 120107 was passed to this run as `retail=120107`; README.md:3 badge Midnight-12.1.7 matches (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md present, stamp v2.154.0; docs/forever-quirks.md absent and not expected |
| releasing-§2.B7 | Loads clean on each client | n/a | Clients is Retail |
| releasing-§2.B8 | No smoke debt since the last release | pass | `smoke.blocking` is empty: 45 checks new or changed since 2.2.0-release, all cleared. 39 of them were recorded in fac5a5c as `pass (the owner's word, 2027-01-01)` |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/MultiMeters --state open --label bug` with severity:critical, then severity:high: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | core/Database.lua:71 `CURRENT_DB_VERSION` is 30 at the tag and at HEAD, and the diff of core/Database_Migrations.lua adds no step: it changes log lines only |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf") | The tooltip fill and the meter windows' `OnUpdate` pass run changed code since the tag (below), and the newest capture, docs/perf-analysis/20261210-130818 (3beadc6, 2026-12-10), is older. The waiver is in the attempt file (12b3f7d) |
| releasing-§2.B12 | Version named everywhere | owed | written by the bump |
| releasing-§2.B13 | No doc drift outside the README | pass | The sync-docs analysis was run over the whole addon again on 2027-01-02. What it found wrong in the live docs is fixed in the commits named below the table. Stale code comments: ruled by the owner 2027-01-02: leave (LibKa0s#193) |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is at HEAD; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20270101-125651/ANALYSIS.md, *Preview and simulation data*: Current. docs/test-sim/2027-01-01/03_FIX_LIST.md has no P1 row, and the one P1 before it, TS-36, was closed by a68ca82. |
| releasing-§2.B16 | README passes the README check | pass | No finding. Its changed lines were read against the code. 146 lines, Usage 1219 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | docs/audits/2026-12-31-3 (v2.154.0) has one, MM-A-53, closed by a68ca82: core/LifecycleSetup.lua:202 ends test mode before the windows resume when a fight is on (modules/WindowManager.lua:823) |
| releasing-§2.B18 | The log explains a bug, no unsafe line | pass | `holds --step debug` prints `holds`; docs/debug-coverage/2027-01-01 has no blocking row |
| releasing-§2.W1 | Older smoke debt | warn | 17 older checks not cleared (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium 0, low 0; 8 open enhancements (below) |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest media/screenshots commit a0cc4a4, 2026-12-27; later commits changed what a player sees (below). Showcase: captured at cebff71 (2026-12-13), 88 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` is false: player files changed |
| releasing-§2.W5 | Seed lists checked against the current build | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | none open. The one in the audit, MM-A-52, was closed by 4b03cfa: modules/Insights_View.lua:209 and modules/Export.lua:83 name the addon, and :831 builds the copy window's title from the same text |
| releasing-§2.W7 | Noise and small gaps in the debug output | warn | 1 open, missing: DC-1, modules/WindowManager.lua:823, test mode ending at a stand-up in a fight does not name the fight. Lines: 143 in a normal session, 0 over a steady state of 100 passes, 144 in the report |

## What changed since the last record (2027-01-01, at 1b3702b5)

Only documents. Every row but B1, B4, B13 and B16 is carried, and the facts behind them were read again for this record.

- 8331e9f Docs: last sync before 2.3.0 (the README names Tool window scale)
- 8cd4d36 Docs: last sync before 2.3.0 (page count, profile keys, sort and color modes, shipped texture, stale counts)

## The last docs sync

- 8331e9f Docs: last sync before 2.3.0 (the README names Tool window scale)
- 8cd4d36 Docs: last sync before 2.3.0 (page count, profile keys, sort and color modes, shipped texture, stale counts)

Left by the owner until after 2.3.0, LibKa0s#193: `modules/Window_Header.lua:976-979`, `modules/Row.lua:994`, `settings/Schema_Paths.lua:534`

# The lists of the last record, carried

Where these name a count, a line or a HEAD, they speak of 1b3702b5.

## B8: smoke rows since 2.2.0-release, all cleared

Passed on the owner's word, 2027-01-01 (fac5a5c):
PANEL-71, PANEL-73, PANEL-74, PANEL-75, PANEL-76, PANEL-77, PANEL-78, PANEL-79, PANEL-80, PANEL-81, PANEL-82,
PANEL-83, PANEL-84, PANEL-85, PANEL-86, PANEL-87, PANEL-88, PANEL-89, PANEL-90, PANEL-91, STATE-13, STATE-14,
STATE-15, TIP-46, TIP-47, EXPORT-2, INSIGHTS-16, INSIGHTS-17, INSIGHTS-18, INSIGHTS-19, INSIGHTS-20, DIAG-55, DIAG-56,
DIAG-57, DIAG-58, DIAG-59, SIM-27, SIM-28, SIM-29.

Cleared earlier: PANEL-69, PANEL-70, WIN-34, GRID-12, EXPORT-66, EXPORT-67.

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
The owner waived the capture for this release, so the cost of these changes in a real fight is not measured.

Not hot paths: the library files under libs/LibKa0s/ add no `OnUpdate` and no event registration, and nothing in the addon's
code names TooltipBlockRoles.lua, which adds tooltip lines. SimWorld, SimDrivers and SimScenario run only during a simulation. Insights,
Export, the settings files, the defaults and the locale run on a click or a page open. The debug and diagnostics files run
only on request or with logging on.

## B13: what was read

Since the docs sync at 24ffbaf, only docs/automated-tests/, this record, the attempt file and `tests/perf_budgets.lua` changed.
`holds --step docs` names that last file, so this run read its diff: one ceiling and its comment. No living document quotes
either figure, and docs/performance.md:303-329 still describes the file correctly.
fac5a5c then changed only Result text in docs/smoke-tests.md. The first run of today read the rest, on files that have not changed since: relative links and backticked paths in the living documents, the Documentation map against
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

# MultiMeters: release checklist, 2026-12-31

Moment `check`, standard v2.153.1 (sibling checkout, clean, HEAD 2a41941 = `git ls-remote origin master`).
HEAD 137a724; last release 2.2.0-release (2026-12-26), 20 commits since without merges.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty (record left out); after `git fetch`, `git rev-list --count HEAD..origin/master` = 0. On the changeset branch feat/2026-12-30-pre-release |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:63 v1.150.0 = newest remote tag; byte identity proved by the commit gate in B4 |
| releasing-§2.B3 | Standard reference current | pass | all three places present; docs/midnight-quirks.md stamp v2.153.1 = current |
| releasing-§2.B4 | Four-suite battery | block | Quick gate at HEAD green: `ka0s-bounded lua tests/run.lua` 2862 passed, 0 failed, 1 skipped; `--jobs auto` the same (16 shards); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 210 files. Battery: `holds --step tests --version 2.3.0` prints "there is no release battery for 2.3.0 under docs/automated-tests/". It was held back for the seven questions listed below; the trial of this chain was green |
| releasing-§2.B5 | Interface numbers current | pass | MultiMeters.toc:1 `120107`, Clients Retail; Live Retail 120107 passed to this run as `retail=120107`; README.md:3 badge Midnight-12.1.7 matches (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md present, stamp v2.153.1; docs/forever-quirks.md absent and not expected |
| releasing-§2.B7 | Loads clean on each client | n/a | Clients is Retail |
| releasing-§2.B8 | No smoke debt since the last release | block | 9 checks new since 2.2.0-release: 4 cleared, 5 blank (listed below) |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/MultiMeters --state open --label bug` with severity:critical, then severity:high: both empty |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | `schema.changed` false: no migration or database file changed since the tag |
| releasing-§2.B11 | Changed hot paths have a fresh capture | n/a | No hot path changed since 2.2.0-release: the diffs of all changed Lua files were searched for OnUpdate, event registrations and tooltip fills (reasons below) |
| releasing-§2.B12 | Version named everywhere | owed | written by the bump |
| releasing-§2.B13 | No doc drift outside the README | block | 4 findings (below): three carry an unanswered question, one is a stale comment |
| releasing-§2.B14 | CurseForge page matches the repo | owed | docs/curseforge.json is at HEAD; after the bump (`/dev-copilot:wow-update-curseforge-project apply`) |
| releasing-§2.B15 | Test and sim re-look | block | No release bundle for 2.3.0 yet, so no `## Preview and simulation data` section to read. The re-look itself is done (docs/test-sim/2026-12-30/, 66aad73) and its fix list has no P1 row; the battery's write-up will record it |
| releasing-§2.B16 | README passes the README check | block | 2 findings, each with an unanswered question: README.md:56 (sorting by a column header) and README.md:59 (right-click leaves a breakdown). Everything else passes (below) |
| releasing-§2.B17 | No open MUST deviation at Medium or above | block | docs/audits/2026-12-30 (v2.153.1): MM-A-44 is Medium and open. No commit claims it, and at HEAD settings/Slash.lua:340 passes `isEnabled` and no `isPerfHeld` |
| releasing-§2.B18 | The log explains a bug, no unsafe line | block | `holds --step debug` prints `holds`. docs/debug-coverage/2026-12-30: 6 blocking rows open, DC-1 to DC-6 (listed below); 04_PLAN.md records no ruling |
| releasing-§2.W1 | Older smoke debt | warn | 13 older checks not cleared (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium 0, low 0; 8 open enhancements (below) |
| releasing-§2.W3 | Screenshots older than the look | warn | Newest media/screenshots commit 2026-12-27; later visual commits: c5c5e35 (a new row on General > Window) and ae039b3 (the strip on the export window). No published slide is about either. Showcase: captured at cebff71 (2026-12-13), 51 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |
| releasing-§2.W5 | Seed lists checked against the current build | n/a | no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | warn | 5: MM-A-44a (suites and docs pin the wrong refusal lines), MM-A-45 (two timers without a handle), MM-A-46 (two conformance steps check too little), MM-A-47 (Documentation map row), MM-A-48 (Insights without a settings mark) |
| releasing-§2.W7 | Noise and small gaps in the debug output | warn | 11 open: 8 missing (DC-7 to DC-14), 3 noise (DC-15 to DC-17), and one for LibKa0s. Lines: 131 in a normal session, 0 over a steady state of 100 passes, 169 in the report |

## B4 and B15: what the battery waits for

Each of these changes code the battery would measure:

- `MM-A-44` (settings/Slash.lua:340)
- `DEBUG:missing:core/Database_Migrations.lua:NS:RunMigrations` (core/Database_Migrations.lua:1161)
- `DEBUG:missing:modules/Window_Render.lua:WindowProto:Refresh` (modules/Window_Render.lua:321)
- `DEBUG:missing:modules/Window_Placement.lua:WindowProto:Show` (modules/Window_Placement.lua:449)
- `DEBUG:missing:modules/Insights_View.lua:View.Refresh` (modules/Insights_View.lua:614)
- `DEBUG:missing:modules/DrillDown.lua:DrillDown:BuildRows` (modules/DrillDown.lua:732)
- `DEBUG:unsafe:modules/Export.lua:refuse` (modules/Export.lua:712)

## B8: blank smoke rows new since 2.2.0-release

- PANEL-71, docs/smoke-tests.md:778, blank, new since the tag: Tool window scale names this addon's windows
- INSIGHTS-17, docs/smoke-tests.md:1986, blank, new since the tag: the cards look like the Farm Session boxes
- INSIGHTS-18, docs/smoke-tests.md:1991, blank, new since the tag: the bars reach close to their names and numbers
- SIM-27, docs/smoke-tests.md:2589, blank, new since the tag: the delve scenario's companion and guardian
- SIM-28, docs/smoke-tests.md:2596, blank, new since the tag: the raid night's billions and hours

Cleared on 2026-12-29: PANEL-69, PANEL-70, EXPORT-66, EXPORT-67.

## B11: why no changed file is a hot path

- modules/Export.lua: two message handlers that redraw an open export window when test or sim mode changes.
- modules/Insights_View.lua: a redraw of the open Insights window on a font or skin change.
- modules/SimWorld.lua, modules/SimDrivers.lua, modules/SimScenario.lua: run only while a simulation runs.
- modules/Aggregator_Preview.lua: comments only. locales/enUS.lua: strings.
- defaults/ and settings/: a default and settings rows.
- libs/LibKa0s/: no `OnUpdate` and no event registration in any changed line. TooltipBlockRoles.lua adds tooltip
  lines in new functions; nothing outside libs/ names the tooltip block. The charts draw in Insights only.

## B13: findings

- docs/ARCHITECTURE.md:408: no Documentation map row for docs/pre-release-checklist/. Asked as `MM-A-47`.
- core/Diagnostics.lua:209: `Diagnostics.SetEmit` has no caller. Asked as `DEAD:core/Diagnostics.lua:Diagnostics.SetEmit`.
- modules/SimDrivers.lua:55: `D.Disband` is called by tests only. Asked as `DEAD:modules/SimDrivers.lua:D.Disband`.
- MultiMeters.toc:194: a comment says five scenarios; modules/SimScenario.lua has eight. Not asked. A comment-only fix.

The docs step of this chain read the documents at 1e53b52; only README.md and the attempt file changed since. This run
checked again: relative links in the living documents, the Documentation map against docs/, and the counts of
cases, scenarios and the kit revision. The audit's note MM-A-49 (five comments say twenty-one game events, the addon registers
twenty-two) breaks no rule and is not counted here.

## B16: README check (documentation-§1, v2.153.1)

README.md, 146 lines. Usage by the counter:

| Part | Words |
|---|---|
| Lead | 0 |
| Getting started | 221 |
| Meter windows | 283 |
| Extra windows and profiles | 74 |
| Sim mode | 153 |
| Skins and motion | 248 |
| Insights and export | 175 |
| Configuration line (README.md:83) | 30 |
| Total | 1184 |

Pass: section order, H1, badges and their links (Tests 2862/2862 = docs/test-cases.md:3411), description and clients
sentence, Screenshots, budgets, headings, the skin sentence, the configuration line, How the grid works, FAQ,
Troubleshooting, Reporting a bug, Issues, Version History (top row 2.2.0 = the TOC), Credits, no numbered list, no
placeholder, slash names against settings/Slash.lua, links that resolve.

## B18: blocking rows open

- DC-1: `DEBUG:missing:core/Database_Migrations.lua:NS:RunMigrations`, core/Database_Migrations.lua:1161
- DC-2: `DEBUG:missing:modules/Window_Render.lua:WindowProto:Refresh`, modules/Window_Render.lua:321
- DC-3: `DEBUG:missing:modules/Window_Placement.lua:WindowProto:Show`, modules/Window_Placement.lua:449
- DC-4: `DEBUG:missing:modules/Insights_View.lua:View.Refresh`, modules/Insights_View.lua:614
- DC-5: `DEBUG:missing:modules/DrillDown.lua:DrillDown:BuildRows`, modules/DrillDown.lua:732
- DC-6: `DEBUG:unsafe:modules/Export.lua:refuse`, modules/Export.lua:712

## W1: older smoke debt (docs/smoke-tests.md)

- INSTALL-18, line 188: blank
- SLASH-11, line 241: blank
- PANEL-41, line 531: blank
- PANEL-58, line 657: blank
- PANEL-59, line 664: blank
- PANEL-60, line 671: blank
- PANEL-61, line 679: blank
- GRID-35, line 1410: not run
- SIM-13, line 2473: not run
- SKIN-4, line 2674: not cleared
- SKIN-34, line 2840: failed 2026-11-02, re-opened as R3-L3
- SKIN-43, line 2849: not run
- SKIN-44, line 2850: blank

## W2: open enhancements

- #57 Death recap: the two-pane window needs its own event capture
- #18 Date a death against the run it happened in
- #12 Keep snapped windows attached
- #11 Snap windows to each other and to the screen
- #10 Automatic screenshot of the end-of-dungeon summary
- #9 End-of-dungeon summary popup
- #8 Multiple class, role and spec icon sets
- #2 Enemy damage taken in its own window

## W7: rows open

- `DEBUG:missing:settings/Slash.lua:doWindow`, settings/Slash.lua:679
- `DEBUG:missing:settings/Schema_Paths.lua:NS.SetByPaths`, settings/Schema_Paths.lua:720
- `DEBUG:missing:core/MultiMeters.lua:NS:OnMeterReset`, core/MultiMeters.lua:603
- `DEBUG:missing:modules/Aggregator.lua:judgeDeath`, modules/Aggregator.lua:915
- `DEBUG:missing:modules/Aggregator.lua:logPass`, modules/Aggregator.lua:1136
- `DEBUG:missing:core/SkinSetup.lua:NS.MaybeShowSkinPicker`, core/SkinSetup.lua:649
- `DEBUG:missing:settings/Windows.lua:H.ActionDropdown`, settings/Windows.lua:95
- `DEBUG:missing:docs/debug.md:not-traced-on-purpose`, docs/debug.md:178
- `DEBUG:noise:modules/Aggregator.lua:logPass:insights`, modules/Aggregator.lua:1136
- `DEBUG:noise:modules/Sim.lua:STOP_STEPS`, modules/Sim.lua:300
- `DEBUG:noise:diagnostics:death recap`, core/Diagnostics.lua:999
- `DEBUG:noise:LibKa0s/Sim.lua:start`, libs/LibKa0s/Sim.lua:950

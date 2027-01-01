# MultiMeters: release checklist, 2027-01-02

HEAD 199dd25e on master. Moment: after-bump. Standard v2.154.0. Carried rows speak of the commit they were read at, and their lists are in the ready record: `git show 9d34a15e^:docs/pre-release-checklist/2027-01-02/01_CHECKLIST.md`.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current branch | pass | `git status --porcelain` empty; on master; HEAD and origin/master are both 199dd25e after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | carried from the ready record of 2027-01-02: CLAUDE.md:63 v1.152.0 = the newest remote tag; byte identity proved by the commit gate in B4 |
| releasing-§2.B3 | Standard reference current | pass | carried from the ready record of 2027-01-02: all three places present; docs/midnight-quirks.md stamp v2.154.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | The gate on this tree, in a clone (9d34a15e, the same tree as HEAD): Total: 0 warnings / 0 errors in 212 files; 2952 passed, 0 failed, 1 skipped, 2953 total (4 shards). The battery docs/automated-tests/20270101-125651 for 2.3.0 still covers it (`holds --step tests` prints `holds`) |
| releasing-§2.B5 | Interface number current | pass | carried from the ready record of 2027-01-02: MultiMeters.toc:1 `120107`, Clients Retail; Live Retail 120107 was passed to this run as `retail=120107`; README.md:3 badge Midnight-12.1.7 matches (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | carried from the ready record of 2027-01-02: docs/midnight-quirks.md present, stamp v2.154.0; docs/forever-quirks.md absent and not expected |
| releasing-§2.B7 | Loads clean on each client | n/a | carried from the ready record of 2027-01-02: Clients is Retail |
| releasing-§2.B8 | No smoke debt since the last release | pass | carried from the ready record of 2027-01-02: `smoke.blocking` is empty: 45 checks new or changed since 2.2.0-release, all cleared. 39 of them were recorded in fac5a5c as `pass (the owner's word, 2027-01-01)` |
| releasing-§2.B9 | No open critical or high bug | pass | `gh issue list --repo tusharsaxena/MultiMeters --state open --label bug` with `severity:critical`, then `severity:high`: both list nothing |
| releasing-§2.B10 | Changed schema has an upgrade test | n/a | carried from the ready record of 2027-01-02: core/Database.lua:71 `CURRENT_DB_VERSION` is 30 at the tag and at HEAD, and the diff of core/Database_Migrations.lua adds no step: it changes log lines only |
| releasing-§2.B11 | Changed hot paths have a fresh capture | block (waived by the owner 2027-01-01: "skip perf") | carried from the ready record of 2027-01-02: The tooltip fill and the meter windows' `OnUpdate` pass run changed code since the tag (below), and the newest capture, docs/perf-analysis/20261210-130818 (3beadc6, 2026-12-10), is older. The waiver is in the attempt file (12b3f7d) |
| releasing-§2.B12 | Version named everywhere | pass | `MultiMeters.toc` and the README Version History top row (2027-01-02) say 2.3.0, and so does `core/Namespace.lua:145` |
| releasing-§2.B13 | No doc drift outside the README | pass | Only the files changed since the ready record were looked at, 3 of them: each change is the version number (and its release date), the README row. None misstates the code |
| releasing-§2.B14 | CurseForge page matches the repo | pass | The live project, read on authors.curseforge.com after the last save, against master at 199dd25e: all 19 fields `same` (`preview` false) |
| releasing-§2.B15 | Test and sim re-look | pass | carried from the ready record of 2027-01-02: docs/automated-tests/20270101-125651/ANALYSIS.md, *Preview and simulation data*: Current. docs/test-sim/2027-01-01/03_FIX_LIST.md has no P1 row, and the one P1 before it, TS-36, was closed by a68ca82. |
| releasing-§2.B16 | README passes the README check | pass | carried from the ready record of 2027-01-02: No finding. Its changed lines were read against the code. 146 lines, Usage 1219 words (cap 1500), no sub-section over 300 |
| releasing-§2.B17 | No open MUST deviation at Medium or above | pass | carried from the ready record of 2027-01-02: docs/audits/2026-12-31-3 (v2.154.0) has one, MM-A-53, closed by a68ca82: core/LifecycleSetup.lua:202 ends test mode before the windows resume when a fight is on (modules/WindowManager.lua:823) |
| releasing-§2.B18 | The log explains a bug, no unsafe line | pass | carried from the ready record of 2027-01-02: `holds --step debug` prints `holds`; docs/debug-coverage/2027-01-01 has no blocking row |
| releasing-§2.W1 | Older smoke debt | warn | carried from the ready record of 2027-01-02: 17 older checks not cleared (below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | carried from the ready record of 2027-01-02: bugs medium 0, low 0; 8 open enhancements (below) |
| releasing-§2.W3 | Screenshots older than the look | warn | carried from the ready record of 2027-01-02: Newest media/screenshots commit a0cc4a4, 2026-12-27; later commits changed what a player sees (below). Showcase: captured at cebff71 (2026-12-13), 88 UI commits since. Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots. |
| releasing-§2.W4 | Nothing for players changed | pass | carried from the ready record of 2027-01-02: `pkgmeta.nothing_for_players` is false: player files changed |
| releasing-§2.W5 | Seed lists checked against the current build | n/a | carried from the ready record of 2027-01-02: no docs/validate-seeds.md |
| releasing-§2.W6 | Open MUST deviations graded Low | pass | carried from the ready record of 2027-01-02: none open. The one in the audit, MM-A-52, was closed by 4b03cfa: modules/Insights_View.lua:209 and modules/Export.lua:83 name the addon, and :831 builds the copy window's title from the same text |
| releasing-§2.W7 | Noise and small gaps in the debug output | warn | carried from the ready record of 2027-01-02: 1 open, missing: DC-1, modules/WindowManager.lua:823, test mode ending at a stand-up in a fight does not name the fight. Lines: 143 in a normal session, 0 over a steady state of 100 passes, 144 in the report |

## B13: the files changed since the ready record

- `MultiMeters.toc`
- `README.md`
- `core/Namespace.lua`

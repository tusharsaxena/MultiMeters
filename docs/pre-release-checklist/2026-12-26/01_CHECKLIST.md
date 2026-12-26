# MultiMeters: pre-release checklist, 2026-12-26

Standard v2.142.0 (sibling checkout ../WowAddonStandards, clean, HEAD 10ff37b = `git ls-remote origin master`; the
raw.githubusercontent.com STANDARDS.md fetched today is byte-identical). Run with dev-copilot 2.37.0,
`interface=120107`, `commit`: releasing-§4 step 7, after the 2.2.0 bump, its push and the CurseForge apply. HEAD
ebe7260 on master; last release 2.1.0-release (2026-12-17), 65 commits since.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | branch master = default; porcelain empty (record left out); 0 ahead, 0 behind origin/master after `git fetch` |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:63 v1.142.0 = newest remote tag v1.142.0; byte identity proved by the B4 commit gate |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); docs/midnight-quirks.md stamp v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | check: `ka0s-bounded lua tests/run.lua` 2847 passed, 0 failed, 1 skipped (2848); `--jobs auto` the same (16 shards); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 210 files. bump: docs/automated-tests/20261226-134104/manifest.json (release 2.2.0, git 6bdc384 clean, committed in ebe7260) verdict green, lint/tests/perf/complexity all `pass`, complexity warnings 0, maxCcn 15, blindFiles 0 |
| releasing-§2.B5 | Interface numbers current | pass | MultiMeters.toc `120107` (Clients Retail); Live Retail 120107 confirmed by the owner (`interface=120107`, Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md); badge Midnight-12.1.7 matches (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md present, stamp v2.142.0; docs/forever-quirks.md absent and not expected |
| releasing-§2.B7 | Loads clean on each client | n/a | Clients is Retail |
| releasing-§2.B8 | No smoke debt since last release | pass | 41 checks new since 2.1.0-release, all cleared; `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/MultiMeters --state open --label bug --label severity:critical` → none; severity:high → none |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` null; `git diff 2.1.0-release..HEAD -- core/Database_Migrations.lua` is comment-only (the migrations[3] doc block); `CURRENT_DB_VERSION` and the steps unchanged |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a (owner-waived) | owner waived B11 for this release (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md, *B11 waived for this release* names MultiMeters); hot paths changed since the tag listed below; newest capture docs/perf-analysis/20261210-130818 predates the tag |
| releasing-§2.B12 | Version named everywhere | pass | MultiMeters.toc:7 `## Version: 2.2.0`; README.md:131 top Version History row `2.2.0 \| 2026-12-26`; core/Namespace.lua `FALLBACK_VERSION = "2.2.0"`; no README badge carries the version; `git grep 2.1.1` outside frozen bundles finds nothing |
| releasing-§2.B13 | No doc drift outside README | pass | report-only sync-docs pass found nothing (below) |
| releasing-§2.B14 | CurseForge page matches repo | pass | published (MultiMeters.toc X-Curse-Project-ID 1690082); docs/curseforge.json present at HEAD; the lead's apply after the push, Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/CF_SYNC.md (*Second pass*): save PUT answered 200 with the 2.2.0 row, public page shows 2.2.0 dated 2026-12-26, name/slug/summary equal the repo, no other managed source changed since the 2026-12-24/25 sync (no browser opened by this run) |
| releasing-§2.B15 | Test and sim re-look | pass | docs/automated-tests/20261226-134104/ANALYSIS.md:67-76 `## Preview and simulation data`, Answer: Refreshed (TS3-31, df8202d; TS-30 deferred to LibKa0s#171), carried from the 2.1.1 run with no reviewed file changed since |
| releasing-§2.B16 | README passes wow-readme check | pass | no finding; README.md 146 lines; Usage 6 sub-sections, total 1171 (outline below) |
| releasing-§2.W1 | Older smoke debt | warn | 13 older checks not cleared (list below) |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bugs medium 0, low 0; 8 open enhancements (list below) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots commit 2026-12-13; visual commits since the tag below |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false (TOC, core/, modules/, settings/, libs/ changed) |

No id in the fetched releasing-§2 is missing from or new to the command's list; no description in the
command is stale against v2.142.0.

## B11: hot-path files and handlers (base 2.1.0-release), owner-waived

- modules/Tooltip_Builders.lua: `eventColumns`, `addDeathList`, `addTargetBreakdown` tooltip lines built through `NS.IconText` (tooltip fill).
- modules/Tooltip_Lines.lua: `addSpellLine` icon text (tooltip fill).
- modules/Row_NameCell.lua: `drawUnitIcon` crops through `NS.CropIcon` (row draw on every meter refresh).
- Judged not hot or debug-only: core/DebugLogSetup.lua and libs/LibKa0s/DebugLogTiming.lua (the long-frame watch OnUpdate, set only while the watch is wanted and logging is on); Insights_View/Insights (window open and redraw, not combat); Export, ColumnBlocks (e2f4027's `bindRow` split is settings-page paint), settings.
- ebe7260 (the 2.2.0 re-version) changes no Lua beyond the `FALLBACK_VERSION` string.
- The owner waived the capture for this release (no fresh in-game capture), so the row reads n/a with the ruling cited.

## B13: report-only pass

- The morning pass at 6182e7a: documentation map both ways (clean), slash verbs in docs/ against `NS.COMMANDS`
  (docs/slash-dispatch.md covers all), count claims against docs/test-cases.md (Total 2847; README badge
  2847/2847; no other doc quotes a count), comment citations (unresolved ones are cross-repo or historical).
- Commits since read: e2f4027 (settings/ColumnBlocks.lua, `paintLabel` and `paintRule` split out of `bindRow`;
  no doc names them), 7732df3 (2.1.1 bump), b263c9d and 6bdc384 (record only), ebe7260 (TOC, `FALLBACK_VERSION`,
  README row retitled 2.2.0, release bundle, docs/automated-tests/RESULTS.md row for 20261226-134104). No current
  doc quotes an older version; the counts still agree (2847).

## B16: README check (documentation-§1, v2.142.0)

| Rule | Result |
|---|---|
| Section order, no logo | pass |
| H1 (item 1) | pass, README.md:1 `# Multi Meters (Retail)` |
| Badge row and keep-in-sync (item 2, #59) | pass, Midnight-12.1.7 = TOC 120107; Tests 2847/2847 = docs/test-cases.md:3396 Total |
| Description and clients sentence (item 3) | pass |
| Screenshots (item 4) | pass |
| Usage (item 5, #148) | pass |
| How it works (item 6) | pass |
| FAQ, Troubleshooting (items 7, 8) | pass |
| Reporting a bug (item 9) | pass |
| Issues (item 10) | pass |
| Version History (item 11) | pass, top row 2.2.0 (2026-12-26) = TOC, bulleted highlights |
| Credits (item 12, #58) | pass |
| No numbered lists, no placeholders | pass |
| README-side slash parity | pass, README.md:83 names `/mm config` (owner ruling 2026-12-26 on probe, settings CLI, perf, version) |
| Links resolve | pass |
| de-AI (check mode) | pass |

Usage outline: (lead) 0; Getting started 221; Meter windows 283; Extra windows and profiles 74; Sim mode 140;
Skins and motion 248; Insights and export 175; (configuration line, README.md:83) 30; total 1171. Since the
morning check the README changed only in its Version History row (2.1.1 added, then retitled 2.2.0).

## W1: older smoke debt (13)

- Install and slash: INSTALL-18, SLASH-11 (no Result line).
- Settings panel: PANEL-41, PANEL-58, PANEL-59, PANEL-60, PANEL-61 (no Result line).
- Grid and sim: GRID-35, SIM-13 (not run).
- Skins: SKIN-4 (not run), SKIN-34 (failed 2026-11-02, re-opened), SKIN-43 (not run), SKIN-44 (no Result line).

## W2: open enhancements (8)

#57 Death recap two-pane window event capture; #18 Date a death against the run; #12 Keep snapped windows
attached; #11 Snap windows to each other and the screen; #10 Automatic screenshot of the end-of-dungeon summary;
#9 End-of-dungeon summary popup; #8 Multiple class/role/spec icon sets; #2 Enemy damage taken in its own window.

## W3: visual commits since the tag

0a6cd49e export window moved onto LibKa0s-Export-1.0's window; 1eb1bee5 Columns block editor on the pooled
reorder list; bf24efdc icon art cropped 0.08 through the library; the LibKa0s re-vendors v1.137.0 to v1.142.0
(skinned window titles, settings widgets). Fix: `/dev-copilot:wow-screenshot-showcase`.

## Smoke checks new since 2.1.0-release

41 checks, every one cleared: PANEL-67, PANEL-68, WIN-68, WIN-69, TIP-45, EXPORT-3, EXPORT-4, EXPORT-15..21,
EXPORT-38..47, EXPORT-49, EXPORT-61..65, INSIGHTS-14..16, DIAG-51..54, SKIN-35, SKIN-45, SKIN-59, SKIN-60; see
facts.json `smoke.since_tag`.

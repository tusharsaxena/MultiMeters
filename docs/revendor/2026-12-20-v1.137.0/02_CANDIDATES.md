# 02 — Candidates (MultiMeters, LibKa0s v1.135.0 -> v1.137.0)

From the CHANGELOG v1.136.0 and v1.137.0 blocks and the `Since` markers of the moved majors' documents.

## A — delivered on the re-vendor alone

- Skin 20: a skin change paints only shown frames (fewer primitive calls on a switch).
- Options 42 / OptionsScroll 14: `RefreshAllPanels` and friends flag a hidden page dirty (stated contract).
- OptionsSkinPicker 15 / Queue 4: the skin picker's first open builds lazily.
- DebugLogDiagnostics 18: the identity header names Stepper among the running majors.
- Kit 78: `test_foreverdb_loads` gate (declared, nothing to find) and `perf_budget.lua` available.

## B — host change required (all pre-decided by the run: adopt in `PL-R-MultiMeters`)

| # | Candidate | Evidence | Blast radius |
|---|---|---|---|
| 1 | `D:OpenTimer` around each window open and transition, `D:WatchLongFrames(true)`, `{ "timing", D.TimingSection }` | DebugLog 26 doc :25-34 | additive |
| 2 | `stepReports = true` and `D:CancelReport()` in standDown | DebugLog 26 doc :74 | additive |
| 3 | `fontPreload = "idle"` (and `skinPickerWarm = "idle"`), `Stepper.WhenIdle` for unasked login work | CHANGELOG X-7, X-8 | additive |
| 4 | Kept tabs: `keep = true`, `O.ViewSwitch` around the Windows page's own rail switch | Options 42 doc :28-35 | replaces a redraw path |
| 5 | `Skin:PaintPending(owner, frame)` before `PlaceFoldMarker` measures a hidden window's title (contract item, 01_DELTA 3g) | Skin 20 doc :42-47 | fix |
| 6 | `perf_budget.lua` budget scenarios in `tests/perf.lua` | CHANGELOG PL-LK-KIT | additive |
| 7 | `W.VirtualList`, `W.LoadingState`, `W.SearchBox` clear mark: only where the audit's MultiMeters fix list names a list, a wait or a search box | Widgets 34 doc | per the audit |

## C — whole-module adoption

- Stepper (new major): candidate through B-3 above (`PL-R-MultiMeters`).
- ForeverDB, Verdict, Feed, IconBrowser: deferred, out of scope for this run (this addon reads no ForeverDB data,
  judges no gear, draws no feed and no icon browser).

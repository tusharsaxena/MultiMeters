# Test and sim mode re-look, 2026-12-26: the fix list

Phase 2a. Matrix cells are `02_COVERAGE.md`'s. Every row is Retail, the only client. The ids continue
the earlier bundles' (TS-1 to TS-18 on 2026-12-09, TS-19 to TS-26 on 2026-12-14, TS-27 to TS-29 on
2026-12-16), so a Phase 2 commit subject never collides with an earlier run's.

**Status: proposed, awaiting the owner's rulings.** Nothing is approved; Phase 2 has not run.

**In one line:** the data, scenarios and sample people are current (nothing in them changed since
TS2, and Interface 120107 is unchanged); the release's changes add **two rows**: one standards
finding that needs the library first, and one cheap pin.

## P1: wrong or unsafe

### TS-30: the Export window and its copy window draw test or simulated rows with no marker

- **Closes.** X1, X2, X3 (the marker).
- **Evidence.** Opened from a meter window in test mode, the Export modal's dataset and Print to Chat
  read the placeholder grid, and its CSV copy window (`MultiMetersExportCopyWindow`) shows ten
  `Sample…` rows and invented numbers; in a session they show the simulated segment. Neither window
  carries the amber or cyan strip (`modules/Export.lua:815` `descriptor`, `:874` `Export.Handle`).
  This is **not a regression**: the old `modules/Export_Modal.lua` (at `8437fac`) had no strip either,
  and no earlier bundle graded it (the 2026-12-09 matrix marked E1 `T`). FU-MM-EXPORT (`0a6cd49`)
  made the window the library's, and `LibKa0s-Export-1.0`'s `ExportWindow.lua` (minor 4) takes no
  marker or strip field, so the host cannot fix it without reaching into the library's frames.
- **Rule.** preview-mode, *A test mode MUST say so on the display* (the paragraph on "every other
  preview that draws placeholder or synthetic data") and *Where the strip sits* ("Every window… that
  draws test or simulated data… marks it with `TestStrip`"); anti-pattern #97.
- **Fix kind.** Standard finding, **upstream first**. (1) A LibKa0s issue: an `ExportWindow`
  descriptor field, for example `marker = { mode = function() return "test" | "sim" | nil end }`,
  that docks a `TestStrip` (`dock = "title"`, amber or cyan) under the modal's and the copy window's
  title bars while the mode answers. (2) Then, in MultiMeters, one descriptor field reading
  `NS.State.testMode` and `NS.Sim:IsActive()`, and a refresh on `TEST_MODE_CHANGED` and `SIM_CHANGED`
  while the window is shown.
- **Files.** Upstream: `LibKa0s` `ExportWindow.lua`, its API document. Here: `modules/Export.lua`
  (the descriptor), `tests/test_export_modal.lua`, `docs/smoke-tests.md`.
- **Characterization test.** `tests/test_export_modal.lua`, "Export: in test mode the modal and the
  CSV window carry the amber strip; in a session the cyan one; live neither". `-- red under:` a
  descriptor with no `marker`.
- **Smoke.** New EXPORT-66: `/mm test`, open Export, then Export → both windows show the amber strip
  under the title; `/mm test` off with them open → the strip goes; the same in a `/mm sim start
  dungeon` session with the cyan strip. Result blank.
- **Effort.** M upstream (a field, the docking on two frames, the library's own tests), then S here.
- **Recommendation.** File the LibKa0s issue now. For this release, answer **Deferred** on this row
  and cite the issue: the window is a short-lived modal, the gap predates 2.1.0, and the fix cannot
  land here without a library tag and a re-vendor. LootHistory and BankLedger host the same window
  and owe the same check once the field exists.

## P3: depth

| ID | Gap | Fix kind | Files | Test that pins it (red under) | Smoke | Effort |
|---|---|---|---|---|---|---|
| TS-31 | **The Insights cache's mode key is pinned by nothing** (C2). `TEST_MODE_CHANGED` and `SIM_CHANGED` book `View.RefreshSoon` without `Insights.Invalidate` (`modules/Insights_View.lua:367-369`), so with Insights open over a cached live model, only `modeTag` in the key (`modules/Insights.lua:248-264`) stops test mode from redrawing the live model, and the end of test mode or a session from redrawing the placeholder or simulated one. Cases 307 and 625 open Insights fresh or check the strip and the stop only. A feature this release added (PL-R, W10) | suite-only case | `tests/test_insights.lua` | "Insights cache: test mode, a session and live each answer their own model with the window open": open Insights live (model cached), `SetTestMode(true)` → `state.model.preview` true and the placeholder players; `SetTestMode(false)` → the live players again with no meter event; the same across a `NS.Sim:Start{scenario="dungeon"}` and `Stop`. `-- red under:` a `targetKey` without `modeTag()` | None new: INSIGHTS-11 already unticks test mode with Insights open and expects the live redraw; its steps are unchanged, so it keeps its sign-off (re-running it once with the cache in place is worth it in the release smoke) | S |

## Side findings, reported and left alone

1. **A stale build number in a comment** (carried from 2026-12-16, side finding 2):
   `modules/SimWorld.lua:62-65` names "the 12.0.5 Map table". The ids are current on 12.1.7; only the
   comment is stale.
2. **Leaving test mode drops the strip before the fade-out** (carried from 2026-12-16, side finding 1).
   Unchanged; for the owner's eye only.

## Upstream items

- **New: the Export window's marker** (TS-30): a LibKa0s issue for an `ExportWindow` descriptor
  `marker` that docks the test and sim strips on the modal and the copy window.
- Carried from 2026-12-09 and 2026-12-14: the Sim API document's slash-only wording.

## Deferred carry-overs

| ID | Gap | Why it stays |
|---|---|---|
| TS-11 (2026-12-09) | Unowned ally and delve companion rows are K only | Deferred then; an older, unchanged feature |
| TS-12 (2026-12-09) | No number in the billions | Deferred then; an older, unchanged feature |
| TS-18 (2026-12-09) | The mid-pull view (identity keys, secrets) cannot be simulated | Declined then |

## Trade-offs, and the choice made

| Trade-off | Choice | Why |
|---|---|---|
| One data set against many states | No state word, no new data | The new rows are a window and a cache over the existing data set; the data already reaches the deaths page cap (about 15 deaths) |
| Overflow without noise | Not applicable | No new list; the deaths cap is reached by the default grid |
| Determinism | Unchanged | No builder moved |
| A scenario against a suite case | TS-31 is a case | A cache key is an edge a player never looks for; the toggle draws what a fresh open draws |
| Per-client scenarios | Not applicable | Retail only |
| Test churn | Additive: one new case (TS-31), one more once TS-30's field exists; the README badge and `docs/test-cases.md` move | |

## Open decisions (for the owner)

1. **TS-30**: file the LibKa0s issue now and answer *Deferred* for this release (recommended), or hold
   the release for a library tag and re-vendor.
2. **TS-31**: take it now (recommended; S, additive, on a feature this release adds).

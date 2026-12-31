# Debug coverage 2026-12-30: plan

Status: closed

The owner answered every row on 2026-12-31, and all 17 are built. The check was then run again: see
[2026-12-31](../2026-12-31/02_COVERAGE.md).

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:core/Database_Migrations.lua:NS:RunMigrations` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-55 | 92659ae |
| DC-2 | `DEBUG:missing:modules/Window_Render.lua:WindowProto:Refresh` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-55 | 92659ae |
| DC-3 | `DEBUG:missing:modules/Window_Placement.lua:WindowProto:Show` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-55 | 92659ae, 98f1c37 |
| DC-4 | `DEBUG:missing:modules/Insights_View.lua:View.Refresh` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-55 | 92659ae |
| DC-5 | `DEBUG:missing:modules/DrillDown.lua:DrillDown:BuildRows` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-55 | 92659ae |
| DC-6 | `DEBUG:unsafe:modules/Export.lua:refuse` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-56 | 8c88f2b |
| DC-7 | `DEBUG:missing:settings/Slash.lua:doWindow` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-56 | 8c88f2b |
| DC-8 | `DEBUG:missing:settings/Schema_Paths.lua:NS.SetByPaths` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-56 | 8c88f2b |
| DC-9 | `DEBUG:missing:core/MultiMeters.lua:NS:OnMeterReset` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-56 | 8c88f2b |
| DC-10 | `DEBUG:missing:modules/Aggregator.lua:judgeDeath` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-57 | 7a9c851 |
| DC-11 | `DEBUG:missing:modules/Aggregator.lua:logPass` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-57 | 7a9c851 |
| DC-12 | `DEBUG:missing:core/SkinSetup.lua:NS.MaybeShowSkinPicker` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-56 | 8c88f2b |
| DC-13 | `DEBUG:missing:settings/Windows.lua:H.ActionDropdown` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-56 | 8c88f2b |
| DC-14 | `DEBUG:missing:docs/debug.md:not-traced-on-purpose` | yes, as recommended (2026-12-31) | none, documentation | none, documentation | 7a9c851 |
| DC-15 | `DEBUG:noise:modules/Aggregator.lua:logPass:insights` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-57 | 7a9c851, 98f1c37 |
| DC-16 | `DEBUG:noise:modules/Sim.lua:STOP_STEPS` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-56 | 8c88f2b |
| DC-17 | `DEBUG:noise:diagnostics:death recap` | yes, as recommended (2026-12-31) | `tests/test_diagnostics_deathrecap.lua` | DIAG-57 | 7a9c851 |
| LibKa0s | `DEBUG:noise:LibKa0s/Sim.lua:start` | yes, as recommended (2026-12-31) | none here | none | none here |

| | Before | After |
|---|---|---|
| Lines in a normal session | 131 | 143 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report | 169 | 144 |

The normal session grew by 12 lines. The windows' `shown` lines added most of them (DC-3), then the refusals (DC-7, DC-8,
DC-12), the held start lines (DC-1), the Insights lines (DC-4) and the meter reset (DC-9). Insights on Current went from
24 to 13 (DC-15). The report lost the death-recap probe's lines (DC-17).

Built differently from the row as written:

- DC-1: a new install reads `v0 -> v30`, the stamp it really had, so it cannot be taken for an old account.
- DC-9: the breakdowns are counted before the caches are wiped, because the wipe is what closes them.
- DC-17 moved a line-list growth of 16384 bytes into the `simStart` performance check, which now empties the console before
  it measures. Its ceiling did not move.

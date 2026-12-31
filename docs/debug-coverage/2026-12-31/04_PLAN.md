# Debug coverage 2026-12-31: plan

Status: closed

The owner answered both rows on 2026-12-31, and both are built. The check was then run again: see
[2026-12-31, second run](../2026-12-31-2/02_COVERAGE.md).

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:core/LauncherSetup.lua:refused` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-58 | f1d1c9a |
| DC-2 | `DEBUG:missing:settings/Windows.lua:print_` | yes, as recommended (2026-12-31) | `tests/test_trace_coverage.lua` | DIAG-58 | f1d1c9a |

| | Before | After |
|---|---|---|
| Lines in a normal session | 143 | 143 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report | 144 | 144 |

No count moved: the new lines are written only when something is refused.

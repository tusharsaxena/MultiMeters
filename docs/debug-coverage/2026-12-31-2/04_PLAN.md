# Debug coverage 2026-12-31, second run: plan

Status: closed

The owner ruled on 2026-12-31: yes, as recommended. The answer is in `docs/pre-release-checklist/attempt.json`, marked
applied. The *After* counts are in [2026-12-31-3](../2026-12-31-3/02_COVERAGE.md).

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:settings/Windows.lua:doCopy` | Yes, 2026-12-31 | `test_trace_coverage.lua`: "Copy with no source window picked says so in chat and in the log, and copies nothing" | DIAG-59 | fd8fd0a |

| | Before | After |
|---|---|---|
| Lines in a normal session | 143 | 143 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report | 144 | 144 |

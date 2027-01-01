# Debug coverage 2027-01-01: plan

Status: closed

No answer was waiting under the `debug` step, and nothing was built. DC-1 is a small gap that blocks no release: it was
recorded, not asked, and no ruling exists for it.

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:modules/WindowManager.lua:EndTestModeIfFighting` | none, not asked | | | |

| | Before | After |
|---|---|---|
| Lines in a normal session | 143 | 143 |
| Lines in a steady state of 100 passes | 0 | 0 |
| Lines in the diagnostics report | 144 | 144 |

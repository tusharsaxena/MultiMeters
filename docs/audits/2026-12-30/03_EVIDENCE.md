# 03 — Evidence (Ka0s Multi Meters, 2026-12-30)

Every line cited here was read again at `14632f9` before writing. `B` is
`~/.claude/dev-copilot/bin/ka0s-bounded`.

## MM-A-44 — perf-hold refusals

| Citation | Text |
|---|---|
| `settings/Slash.lua:340` | `isEnabled = function() return not (NS.IsDisabled and NS.IsDisabled()) end,` |
| `settings/Slash.lua:275` | `-- surface. This addon passes no 'isPerfHeld', so nothing reaches it; it answers the` |
| `modules/Sim.lua:98` | `if NS.IsStoodDown() then return disabledLine(), "stoodDown" end` |
| `modules/Insights_View.lua:661` | `NS.Print(L["Insights is not available while Multi Meters is turned off."])` |
| `modules/WindowManager.lua:850` | `return false, L["Windows are suspended while a performance capture runs."]` |
| `libs/LibKa0s/Slash.lua:108` | `lib.PERF_HELD_LINE = "Not available during a performance capture."` |
| `tests/test_disabled.lua:1093` | `local want = NS.L["Windows are suspended while a performance capture runs."]` |
| `tests/test_launchersetup.lua:417` | the same line |
| `docs/slash-dispatch.md:206` | `/mm insights` while stood down by a perf capture → `Insights is not available while Multi Meters is turned off.` |
| `docs/disabled-state.md:56` | `WindowManager:Toggle` refuses first, with *Windows are suspended while a performance capture* |
| `docs/revendor/2026-12-08-v1.129.0/03_DECISIONS.md:17` | `B6 isPerfHeld | decline (register) | no workaround; behavior change` |

`grep -n 'isPerfHeld' docs/ARCHITECTURE.md docs/scope.md CLAUDE.md` prints nothing, so no ratified row exists.

**Measured, headless.** A `git archive HEAD` copy outside the repo got one added case. For each verb it
loads a fresh enabled instance, calls `NS.Perf.Suspend()`, dispatches the verb and prints the chat lines,
SavedVariables writes and shown frames. `NS.IsDisabled()` was false every time.

```
toggle             Windows are suspended while a performance capture runs.            sv=0    shown=0
insights           Insights is not available while Multi Meters is turned off.       sv=0    shown=0
sim start dungeon  Ka0s Multi Meters is disabled — enable it with /mm enable         sv=0    shown=0
sim                status and usage, 11 lines                                        sv=0    shown=0
test               test mode on — showing placeholder rows                           sv=0    shown=0
lock               Windows are locked.                                               sv=2    shown=0
window new Foo     Window 'Foo' created.                                             sv=488  shown=0
reset-positions    Moved 1 window back to the center.                                sv=0    shown=0
export             (no line)                                                         sv=0    shown=16
skin               (no line)                                                         sv=0    shown=17
```

The copy is not a git checkout, so suites that read git fail there. Only the printed lines above are used.

## MM-A-45 — uncancelable timers

Scope: authored Lua under `core/`, `modules/` and `settings/`, comment lines dropped.

```
$ grep -rn 'C_Timer.After' core modules settings
core/MultiMeters.lua:440:   if C_Timer and C_Timer.After then C_Timer.After(0, NS.ResumeSkinPicker) else NS.ResumeSkinPicker() end
modules/Insights_View.lua:595:    if not (C_Timer and C_Timer.After) then
modules/Insights_View.lua:600:    C_Timer.After(0, function()
settings/OptionsSetup.lua:263:        if C_Timer and C_Timer.After then C_Timer.After(delay, fn) end
```

Why neither does harm: `NS.HideSkinPicker` sets `pickerHeld = false` at stand-down and
`NS.ResumeSkinPicker` returns when it is false; the Insights callback returns when `NS.IsStoodDown()`.

## MM-A-46 — conformance steps

- `tests/test_disabled.lua:754`: `for _, prefix in ipairs({ "Locked", "Test mode", "Show window" }) do`
- `tests/test_disabled.lua:830-832`: walks `before` and asserts `after[key] ~= nil`; nothing walks `after`.
- `tests/test_launchersetup.lua:388` checks `{ "Locked", "Test mode", "Sim mode", "Show window" }`.

| Step | Case in `tests/test_disabled.lua` | Read as |
|---|---|---|
| 1 | "Disabled 1" `:190` | met |
| 2, 3 | "Disabled 3" `:204` | met, by count and name |
| 4 | "Disabled 4" `:274` to "4c" `:403` | met; the two timers of MM-A-45 are not driven |
| 5 | "Disabled 5" `:430` | met |
| 6 | "Disabled 6" `:483` | met; per-event reach, and `PLAYER_REGEN_DISABLED` asserted at `:519` |
| 7 | "Disabled 7" `:565` to `:660` | disabled half met; perf half missing (MM-A-44a) |
| 8 | "Disabled 8" `:700`, "8b" `:727`, "8c" `:766` | partial (MM-A-46, MM-A-44a) |
| 9 | "Disabled 9" `:821`, `:835` | partial (MM-A-46) |
| 10 | "Disabled 10" `:856`, `:887` | met |

## MM-A-47 — Documentation map

```
$ git ls-files docs/pre-release-checklist | wc -l
5
$ grep -c 'pre-release-checklist' docs/ARCHITECTURE.md
0
```

`docs/ARCHITECTURE.md:408` is the last store row: `reviews/`, "Frozen — one dated bundle per
`/dev-copilot:review` run".

## MM-A-48 — Insights

- `modules/Insights_View.lua:200`: `owner = addonName, frame = f, companion = true, close = function() NS.FadeHide(f) end,`
- Same headless copy: open Insights from the first meter window, then hide every meter window. Result:
  `WindowManager:AnyShown()` is false and the Insights frame is still shown.

## MM-A-06 and MM-A-49

- `wc -l docs/ARCHITECTURE.md` = 542. Longest mandated content sections: Settings schema 59, Event
  subscriptions 59, Known limitations 51.
- `grep -n 'twenty-one' core/*.lua settings/*.lua` = 5 lines, listed in `02_DEVIATIONS.md`. The event table
  at the top of `core/MultiMeters.lua` has 22 entries.

## Mechanical checks

| Check | Command or scope | Output |
|---|---|---|
| Lint | `$B luacheck .` | 0 warnings / 0 errors in 210 files |
| Tests | `$B lua tests/run.lua` | 2857 passed, 0 failed, 1 skipped, 2858 total |
| Complexity | `$B bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 62820 NLOC, 6868 functions, average CCN 2.5, highest 15 |
| Complexity drift | against `docs/automated-tests/20261226-134104/` | that run: 6844 functions, 0 warnings, highest 15. Nothing crossed a threshold |
| Offline perf | `$B lua tests/perf.lua` | 56 checks, 0 over (factor 2) |
| Library payload | `diff -r` against LibKa0s at tag v1.150.0 | only undeclared icons, `media/sounds/callout` and the Forever data files are absent |
| Test kit | `diff -r <LibKa0s v1.150.0>/testkit tests/_kit` | empty |
| Line endings | the playbook's byte check over `git ls-files`, nothing excluded | 0 files disagree with the pin |
| File cap | `git ls-files '*.lua'` without `libs/` and `tests/_kit/` | 210 files, 0 over 1500 |
| Re-vendor walk | vendored tags since 2026-08-25 against `docs/revendor/` | 104 vendored, none unrecorded |
| Rule citations | every `filename-§N` in 238 live files, frozen stores excluded | all resolve. Two `§2.x` hits cite a design document, not the standard |
| Issue store | `gh issue list --state all` | 64 issues, one state label each; 8 open |

**Not run:** nothing in the client. The dated smoke rows are the owner's and none was marked.

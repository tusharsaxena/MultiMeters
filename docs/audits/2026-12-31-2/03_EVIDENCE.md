# 03 — Evidence (Ka0s Multi Meters, 2026-12-31, second run)

Every line cited here was read at `79067c8`. `B` is `~/.claude/dev-copilot/bin/ka0s-bounded`.

**Headless measurements.** A `git clone` of HEAD outside the repo got one extra suite that loads a fresh enabled
instance per case, acts, and prints what it sees. Nothing was added to this repo, and nothing ran in the client.

## MM-A-50 — windows left on screen

Each case opens one window, then writes `NS.SetByPath("enabled", false)`. The simulator was read through its own
`IsPanelShown`, the copy window through its frame's `IsVisible`, the rest by a count of shown frames:

```
export             left=16   MultiMetersExportWindow and its children
export after a CSV export:   before export=true copy=true   after export=true copy=true
sim panel, idle              before shown=true              after shown=true
insights, test mode          left=0
skin picker                  left=1   a 1x1 unnamed helper frame, nothing drawn
debug console                left=16  (allowed: `debug` answers while disabled)
registrations                0 in every case
handle:Print("SELF") after the disable: 6 lines, first "[MM] Multi Meters — Damage — Overall (10:36)"
```

`NS.Perf.Suspend()` in place of the disable gave the same results. With the enabled flag off, all 37 baseline events were
fired: 0 saved writes, 0 chat lines, 0 frames shown.

| Citation | Text |
|---|---|
| `core/LifecycleSetup.lua:143` | `if NS.Sim then NS.Sim:Stop("standDown") end` |
| `modules/Export.lua:965` | `return handle ~= nil and handle:CancelSend() or false` |
| `docs/disabled-state.md:44` | the `Export.CancelSend()` row names the queued chat dump and no window |
| `tests/test_disabled.lua:468` | `test("Disabled 5: every frame that was shown is hidden", function()` |
| `libs/LibKa0s/ExportWindow.lua:978` | `function win.Hide(_)` |
| `libs/LibKa0s/SimPanel.lua:733` | `function sim.HidePanel()` |

## MM-A-48:followup — no minimize mark on Insights

- `modules/Insights_View.lua:211-214`: `W.HeaderButtons(bar, { owner = addonName, frame = f, close = …, settings =
  openSettings, settingsTip = L["Open settings"], })`. There is no `minimize`.
- The register (`docs/ARCHITECTURE.md` § *Documented deviations*, nine rows) has no row for Insights.

## MM-A-44 — closed

With `NS.Perf.Suspend()` only (`NS.IsDisabled()` false, `NS.IsStoodDown()` true), each of `skin`, `lock`, `test`,
`toggle`, `window new Foo`, `reset-positions`, `export`, `insights` and `sim start dungeon` printed one line, `Not available
during a performance capture.`, and showed nothing. `settings/Slash.lua:344` passes `isPerfHeld`.

With the addon disabled, the nine feature verbs each printed the one disabled line, and `help`, `config`, `list`, `get`,
`set`, `reset`, `resetall`, `debug`, `diagnostics`, `perf`, `version`, `probe` and `profile` answered normally.

## MM-A-45 — closed

`grep -rn C_Timer core modules settings`, comment lines dropped: `C_Timer.NewTimer` at `core/SkinSetup.lua:751` and
`modules/Insights_View.lua:649`, and one `C_Timer.After`, the exempt drag throttle at `settings/OptionsSetup.lua:263`.
The one timer left after closing the skin picker belongs to a LibKa0s stepper named `skin picker warm`.

## The conformance steps

| Step | Case in `tests/test_disabled.lua` | Read as |
|---|---|---|
| 1 | "Disabled 1" `:194` | met |
| 2, 3 | "Disabled 3" `:208`, through `NS.SetByPath` | met, by count and name |
| 4 | "Disabled 4" `:278` to "4e" `:442` | met |
| 5 | "Disabled 5" `:468` | met for the meter windows; the windows of MM-A-50 are never opened |
| 6 | "Disabled 6" `:521` | met, with per-event reach |
| 7 | "Disabled 7" `:603` to `:779` | met, both holds |
| 8 | "Disabled 8" `:811`, "8b" `:838`, "8c" `:877` | met |
| 9 | "Disabled 9" `:931`, `:949` | met |
| 10 | "Disabled 10" `:970`, `:1001` | met |

Steps 3, 6 and 10 each carry a `-- red under:` comment (`:214`, `:547`, `:977`).

## MM-A-06, 49, 42, 26, 51

- `wc -l docs/ARCHITECTURE.md` = 545.
- "twenty-one": `core/LifecycleSetup.lua:16` and `:59`, `core/MultiMeters.lua:683`, `core/PerfSetup.lua:144`,
  `settings/Schema_Compose.lua:709`. The `EVENTS` table at `core/MultiMeters.lua:135` has 22 entries.
- `core/DebugLogSetup.lua:178`: `local function DebugSteady(key, tag, fmt, ...)`.
- `git rev-list --count 6bdc384..HEAD` = 78, from the commit the newest test bundle measured.
- Citations: a script matched every `filename-§N` in 252 live tracked files (frozen stores, `libs/`, `tests/_kit/` and
  `media/` excluded) against the section files' numbered headings. 1383 citations, 0 unresolved.

## Mechanical checks

| Check | Command or scope | Output |
|---|---|---|
| Lint | `$B luacheck .` | 0 warnings / 0 errors in 212 files |
| Tests | `$B lua tests/run.lua --jobs 4` | 2934 passed, 0 failed, 1 skipped, 2935 total |
| Complexity | `$B bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 64418 NLOC, 7029 functions, average CCN 2.5, highest 15 |
| Complexity drift | against `20261226-134104` (6844 functions, highest 15) | nothing crossed a threshold |
| Offline perf | `$B lua tests/perf.lua` | exit 0; 56 checks, 0 over; `windowsTab_frame2` 249219 of 254200 bytes |
| Library payload | against LibKa0s at tag v1.152.0 (`91c9a84`) | 0 files differ; only undeclared icons, `media/sounds/callout` and the Forever files are absent |
| Test kit | `diff -r <LibKa0s v1.152.0>/testkit tests/_kit` | empty |
| Line endings | the playbook's byte check over `git ls-files`, nothing excluded | 0 |
| File cap | `git ls-files '*.lua'` without `libs/` and `tests/_kit/` | 212 files, 0 over 1500 |
| Re-vendor walk | the playbook's two listings, from the store's first bundle | 107 tags vendored, none unrecorded |
| Quirks block | the block in `docs/midnight-quirks.md` against `client-quirks.md` | identical |
| Watch list | `grep -c Accepted docs/automated-tests/RESULTS.md` | 0 |
| Issue store | `gh issue list --state all` | 64 issues, one state label each; 8 open |

**Not run:** nothing in the client. Smoke rows are the owner's and none was marked.

# 03 — Evidence (Ka0s Multi Meters, 2026-12-31)

Every line cited here was read at `5b07ab9`. `B` is `~/.claude/dev-copilot/bin/ka0s-bounded`.

**Headless measurements.** A `git clone` of HEAD outside the repo got one extra suite that loads a fresh enabled
instance per case, acts, and prints what it sees. Nothing was added to this repo. *Left on screen* counts frames whose
`IsVisible()` is true and that were not visible before the window was opened.

## MM-A-50 — windows left on screen

Each case opens one window, then writes `NS.SetByPath("enabled", false)`:

```
export     left on screen beyond baseline: 17   first: MultiMetersExportWindow  __shown=true
simpanel   left on screen beyond baseline: 21   first: MultiMetersSimPanel      __shown=true
skin       left on screen beyond baseline: 1    a 1x1 unnamed helper frame, nothing drawn
insights   back to 2 bare library frames, the same as with no window opened
sim start dungeon   back to the same 2
registrations after disabling: 0 in every case
```

After disabling with the export window open, its buttons were clicked:

```
click Print to Chat   lines=6   [MM] Multi Meters — Damage — Overall (10:36)
click Export to CSV   lines=0
```

In the simulator window: `click Start  lines=1  [MM] Ka0s Multi Meters is disabled — enable it with /mm enable`.

Export's copy window, opened by a CSV export before disabling:

```
before: MultiMetersWindow1Anchor MultiMetersWindow1 MultiMetersExportWindow MultiMetersExportCopyWindow
after:  MultiMetersExportWindow MultiMetersExportCopyWindow
```

With `NS.Perf.Suspend()` in place of the disable, the export window also stays (16 frames).

| Citation | Text |
|---|---|
| `core/LifecycleSetup.lua:143` | `if NS.Sim then NS.Sim:Stop("standDown") end` |
| `modules/Export.lua:965` | `return handle ~= nil and handle:CancelSend() or false` |
| `docs/disabled-state.md:44` | the `Export.CancelSend()` row names the queued chat dump and no window |
| `tests/test_disabled.lua:430` | `test("Disabled 5: every frame that was shown is hidden", function()` |
| `libs/LibKa0s/ExportWindow.lua:978` | `function win.Hide(_)` |
| `libs/LibKa0s/SimPanel.lua:733` | `function sim.HidePanel()` |

**The fix was tried in the clone.** Hiding the export handle and calling `NS.Sim:HidePanel()` in the stand-down took the
export and simulator counts to 0 with the suite green. The copy window stayed, so it needs its own hide.

## MM-A-44 — perf-hold refusals

With `NS.Perf.Suspend()` only (`NS.IsDisabled()` false, `NS.IsStoodDown()` true):

```
toggle             Windows are suspended while a performance capture runs.
insights           Insights is not available while Multi Meters is turned off.
sim start dungeon  Ka0s Multi Meters is disabled — enable it with /mm enable
test               test mode on — showing placeholder rows
lock               Windows are locked.
window new Foo     Window 'Foo' created.
reset-positions    Moved 1 window back to the center.
export             (no line; 16 frames shown)
skin               (no line; 17 frames shown)
```

With the addon disabled, the same verbs each print exactly the one disabled line and show nothing.

| Citation | Text |
|---|---|
| `settings/Slash.lua:340` | `isEnabled = function() return not (NS.IsDisabled and NS.IsDisabled()) end,` |
| `modules/Sim.lua:98` | `if NS.IsStoodDown() then return disabledLine(), "stoodDown" end` |
| `modules/Insights_View.lua:661` | prints `Insights is not available while Multi Meters is turned off.` |
| `modules/WindowManager.lua:850` | `return false, L["Windows are suspended while a performance capture runs."]` |
| `libs/LibKa0s/Slash.lua:108` | `lib.PERF_HELD_LINE = "Not available during a performance capture."` |
| `tests/test_disabled.lua:1093`, `tests/test_launchersetup.lua:417` | `local want = NS.L["Windows are suspended while a performance capture runs."]` |
| `docs/slash-dispatch.md:206` | the `/mm insights` row while stood down by a perf capture |
| `docs/disabled-state.md:56` | `WindowManager:Toggle` refuses first, with *Windows are suspended while a performance capture* |

`grep -rn isPerfHeld core modules settings docs/ARCHITECTURE.md` finds one line, the comment at
`settings/Slash.lua:275`, so nothing passes it and no register row covers it.

## MM-A-45 — uncancelable timers

Scope: the 77 files the TOC loads, comment lines dropped.

- `core/MultiMeters.lua:440`: `… C_Timer.After(0, NS.ResumeSkinPicker) …`
- `modules/Insights_View.lua:600`: `C_Timer.After(0, function()`
- `settings/OptionsSetup.lua:271`: the exempt drag throttle.

## MM-A-46 — conformance steps

- `tests/test_disabled.lua:754`: `for _, prefix in ipairs({ "Locked", "Test mode", "Show window" }) do`
- `tests/test_disabled.lua:830-832`: walks `before` and asserts `after[key] ~= nil`; nothing walks `after`.

| Step | Case in `tests/test_disabled.lua` | Read as |
|---|---|---|
| 1 | "Disabled 1" `:190` | met |
| 2, 3 | "Disabled 3" `:204`, through `NS.SetByPath` | met, by count and name |
| 4 | "Disabled 4" `:274` to "4c" `:403` | met; the timers of MM-A-45 are not driven |
| 5 | "Disabled 5" `:430` | met for the meter windows; the windows of MM-A-50 are never opened |
| 6 | "Disabled 6" `:483` | met, with per-event reach |
| 7 | "Disabled 7" `:565`, `:609`, `:632`, `:660` | disabled half met; perf half missing (MM-A-44a) |
| 8 | "Disabled 8" `:700`, "8b" `:727`, "8c" `:766` | partial |
| 9 | "Disabled 9" `:821`, `:835` | partial |
| 10 | "Disabled 10" `:856`, `:887` | met |

## MM-A-47, 48, 06, 49, 51

- `git ls-files docs/pre-release-checklist | wc -l` = 12; `grep -c 'pre-release-checklist' docs/ARCHITECTURE.md` = 0.
- `modules/Insights_View.lua:200` passes `companion = true`. In the clone, with Insights open and every meter window
  hidden: `anyShown=false insights=true`.
- `wc -l docs/ARCHITECTURE.md` = 544.
- "twenty-one": `core/LifecycleSetup.lua:16` and `:59`, `core/MultiMeters.lua:677`, `core/PerfSetup.lua:144`,
  `settings/Schema_Compose.lua:656`. The `EVENTS` table in `core/MultiMeters.lua` has 22 entries.
- Citations: a script matched every `filename-§N` in 248 live tracked files (frozen stores, `libs/`, `tests/_kit/` and
  `media/` excluded) against the section files' numbered headings. 1284 citations; the only one that does not resolve is
  `options-ui-§36`, 10 times: once each in `core/Database.lua:337`, `docs/profiles.md:74`, `docs/settings-panel.md:690`,
  `settings/Windows.lua:391`, `tests/run.lua:483`, `tests/test_database.lua:216`, `tests/test_options_panel.lua:182`,
  `tests/test_save_boxes.lua:3`, and twice in `settings/OptionsSetup.lua` (`:167`, `:497`).

## Mechanical checks

| Check | Command or scope | Output |
|---|---|---|
| Lint | `$B luacheck .` | 0 warnings / 0 errors in 212 files |
| Tests | `$B lua tests/run.lua --jobs 4` | 2876 passed, 0 failed, 1 skipped, 2877 total |
| Complexity | `$B bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 63295 NLOC, 6954 functions, average CCN 2.5, highest 15 |
| Complexity drift | against `20261226-134104` (6844 functions, highest 15) | nothing crossed a threshold |
| Offline perf | `$B lua tests/perf.lua` | exit 0 |
| Library payload | `diff -rq` against LibKa0s at tag v1.151.1 (`9c69504`) | 0 files differ; only undeclared icons, `media/sounds/callout` and the Forever files are absent |
| Test kit | `diff -r <LibKa0s v1.151.1>/testkit tests/_kit` | empty |
| Line endings | the playbook's byte check over `git ls-files`, nothing excluded | 0 |
| File cap | `git ls-files '*.lua'` without `libs/` and `tests/_kit/` | 212 files, 0 over 1500 |
| Re-vendor walk | the playbook's two listings, from the store's first bundle | 106 tags vendored, none unrecorded |
| Quirks block | the block in `docs/midnight-quirks.md` against `client-quirks.md` | identical |
| Issue store | `gh issue list --state all` | 64 issues, one state label each; 8 open |

**Not run:** nothing in the client. Smoke rows are the owner's and none was marked.

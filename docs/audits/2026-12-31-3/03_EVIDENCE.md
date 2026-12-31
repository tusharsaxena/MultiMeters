# 03 — Evidence (Ka0s Multi Meters, 2026-12-31, third run)

Every line cited here was read at `8fd5962`. `B` is `~/.claude/dev-copilot/bin/ka0s-bounded`.

## MM-A-53 — test mode after a stand-up in combat

Measured in the clone described below, on the real `/mm test`, `/mm disable` and `/mm enable`:

```
/mm test                              test strip visible
/mm disable, then combat starts       nothing shown, nothing printed
/mm enable, still in combat           IsTest true, in combat true, window shown, test strip visible
a second combat start                 test mode ends
```

`NS.Perf.Suspend()` and `NS.Perf.Resume()` in place of the two verbs gave the same result.

| Citation | Text |
|---|---|
| `core/MultiMeters.lua:436` | `if M and M.EndTestModeForCombat then M:EndTestModeForCombat() end`, under `PLAYER_REGEN_DISABLED` |
| `modules/WindowManager.lua:797` | refuses a **start** in combat, and is not asked at a stand-up |
| `core/LifecycleSetup.lua:180` | `local function standUp()`, which has no test mode step |

## MM-A-52 — titles without the addon's name

| Citation | Text |
|---|---|
| `modules/Insights_View.lua:209` | `caption:SetText(L["Insights"])` |
| `modules/Export.lua:807` | `title     = L["Export"],` |
| `modules/Export.lua:828` | `copyTitle  = L["Export"] .. EM_DASH .. L["Ctrl+C, then Esc"],` |
| `core/Constants.lua:43` | `Constants.BRAND_SHORT = "Multi Meters"` |
| `core/DebugLogSetup.lua:419` | `title = NS.Constants.BRAND_SHORT,` (compliant) |
| `core/PerfSetup.lua:84` | `title   = NS.Constants.BRAND_SHORT,` (compliant) |
| `modules/Sim.lua:343` | `P.title = L["Multi Meters - SIM"]` (compliant) |
| `modules/Window_Header.lua:421` | `local title = cfg.name or L["Multi Meters"]` (the player's own window name) |
| `tests/test_insights.lua:358` | asserts the title is `"Insights"` |
| `tests/test_skin_fix.lua:624` | asserts the export title is `NS.L["Export"]` |

`tests/test_window_titles.lua` covers the console and the perf panel only.

## Save boxes (v2.154.0) — compliant

`git ls-files '*.lua'` without `libs/` and `tests/`, searched for
`"EditBox"|InputBoxTemplate|OnEditFocusLost|OnEnterPressed|SaveBox|SearchBox|DropSaveDrafts`:

- `settings/Windows.lua:413` `AceGUI:Create("EditBox")`, stored by `:421` `OnEnterPressed`: the *Window name* row on a
  settings page, the shape `options-ui-§36` asks for.
- `settings/Schema.lua:165`, `settings/Schema_General.lua:318`, `settings/Schema_Skin.lua:73` and `:81`: schema rows with
  `dialogControl = "EditBox"`.
- `core/SkinSetup.lua:771`: a list of facade member names. The other two hits are comments.
- No `SaveBox`, no `OnEditFocusLost`, and no text box in `modules/`.

## The disabled state, measured again

A `git clone` of HEAD outside the repo got one extra suite. Each case loads a fresh enabled instance, opens a window, takes
the addon down by `NS.SetByPath("enabled", false)` or `NS.Perf.Suspend()`, and then fires every baseline event at every
former receiver. Nothing was added to this repo, and nothing ran in the client.

| Open before | Before: registrations, shown frames | After, either hold |
|---|---|---|
| Export and its copy window | 68, 50 | 0 registrations, 0 shown, 0 `OnUpdate`, 0 timers |
| Insights | 72, 36 | the same |
| Simulator, idle | 65, 25 | the same |
| Simulator, dungeon running | 65, 26 | the same |
| Test mode | 65, 26 | the same |
| Segment menu | 65, 32 | the same |
| Skin picker | 65, 42 | 0 registrations, 1 undrawn 1x1 frame, 1 library timer |
| Export, Insights, picker, menu and simulator together | 75, 76 | as for the skin picker |

Firing the events afterwards gave 0 SavedVariables writes and no new frame in all sixteen cases. It gave 0 chat lines in
fourteen. With test mode on, the forced fire of `PLAYER_REGEN_DISABLED` printed `Test mode off — combat started`. That line
came only from calling the handler by force: the ordinary fire, which reaches live registrations alone, printed nothing.

**Verbs while disabled.** `help`, `config`, the bare slash, `version`, `debug`, `diagnostics` (both forms), `perf`, `list`,
`get`, `set`, `reset`, `probe`, `profile` and `disable` answered. `skin`, `lock`, `test`, `toggle`, `window list`,
`reset-positions`, `export`, `insights` and `sim start dungeon` each printed the one disabled line. Under the capture hold
the same nine printed `Not available during a performance capture.` `resetall` was not in this run; "Disabled 7"
(`tests/test_disabled.lua:663`) covers it.

**Timers.** `grep -nE 'C_Timer\.|ScheduleTimer'` over the authored files, comments dropped: `NS:ScheduleTimer` in
`core/MultiMeters.lua` and `modules/Insights_View.lua`, all ended by `CancelAllTimers` (`core/LifecycleSetup.lua:63`);
`C_Timer.NewTimer` at `core/SkinSetup.lua:751` and `modules/Insights_View.lua:649`, both canceled; and one `C_Timer.After`,
the exempt settings drag throttle at `settings/OptionsSetup.lua:263`.

### The ten conformance steps

| Step | Case in `tests/test_disabled.lua` | Read as |
|---|---|---|
| 1 | "Disabled 1" `:194` | met |
| 2, 3 | "Disabled 3" `:208`, through `NS.SetByPath` | met, by count and name |
| 4 | "Disabled 4" `:278` to "4e" `:442` | met |
| 5 | "Disabled 5" `:468`, "5b" `:517`, "5c" `:525`, "5d" `:533` | met, now with the three windows of MM-A-50 |
| 6 | "Disabled 6" `:581` | met, with per-event reach |
| 7 | "Disabled 7" `:663` to `:839` | met, both holds |
| 8 | "Disabled 8" `:871`, "8b" `:898`, "8c" `:937` | met |
| 9 | "Disabled 9" `:991`, `:1009` | met |
| 10 | "Disabled 10" `:1030`, `:1061` | met |

Steps 3, 6 and 10 each carry a `-- red under:` comment (`:214`, `:607`, `:1037`).

## MM-A-50 and MM-A-48:followup — closed

- `core/LifecycleSetup.lua:101`: `if export and export.Hide then export.Hide() end`; `:151`: `NS.Sim:HidePanel()`.
- `core/SimSetup.lua:135` gives the library-absent simulator a `HidePanel` too, so the new call has an answer there.
- `docs/ARCHITECTURE.md:438` is the register row for Insights.

## MM-A-06, 49, 42, 26

- `wc -l docs/ARCHITECTURE.md` = 546.
- "twenty-one": `core/LifecycleSetup.lua:16` and `:59`, `core/MultiMeters.lua:683`, `core/PerfSetup.lua:144`,
  `settings/Schema_Compose.lua:709`. The `EVENTS` table in `core/MultiMeters.lua` has 22 entries.
- `core/DebugLogSetup.lua:178`: `local function DebugSteady(key, tag, fmt, ...)`.
- The runner's own line: `newest bundle 20261226-134104 measured 6bdc384, 89 commit(s) behind HEAD`.

## Mechanical checks

| Check | Command or scope | Output |
|---|---|---|
| Lint | `$B luacheck .` | 0 warnings / 0 errors in 212 files |
| Tests | `$B lua tests/run.lua --jobs 4` | 2946 passed, 0 failed, 1 skipped, 2947 total |
| Complexity | `$B bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` | 0 warnings, 64583 NLOC, 7060 functions, average CCN 2.5, highest 15 |
| Complexity drift | against `20261226-134104` (6844 functions, highest 15) | nothing crossed a threshold |
| Offline perf | `$B lua tests/perf.lua` | exit 0; 56 checks, 0 over |
| Library payload | `diff -rq` against LibKa0s at tag v1.152.0 | 0 files differ; nothing extra here; only undeclared icons, `callout` and the Forever files absent |
| Test kit | `diff -r <LibKa0s v1.152.0>/testkit tests/_kit` | empty |
| Line endings | the byte check over `git ls-files`, nothing excluded | 0 |
| File cap | `git ls-files '*.lua'` without `libs/` and `tests/_kit/` | 212 files, 0 over 1500 |
| Re-vendor walk | the playbook's two listings, from the store's first bundle | 107 tags vendored, none unrecorded |
| Section citations | every `filename-§N` in 245 live tracked files (frozen stores, `libs/`, `tests/_kit/`, `media/` excluded) | 1298 citations, 0 unresolved |
| Documentation map | every live `.md` under `docs/` against the map | each listed once; the three rows with no file are *Not applicable* |
| Quirks block | the block in `docs/midnight-quirks.md` against `client-quirks.md` | identical |
| Watch list | `grep -c Accepted docs/automated-tests/RESULTS.md` | 0 |
| Issue store | `gh issue list --state all` | 64 issues; 8 open |

**Not run:** nothing in the client. Smoke rows are the owner's and none was marked.

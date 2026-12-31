# Debug coverage 2026-12-31: fix list

2 findings, both missing. Neither blocks a release. Both apply to Retail, and the newest audit lists neither. The 17
findings of 2026-12-30 are gone. A smoke row is added when a row is built.

## DC-1: The menu, the key or Insights is refused while the addon is stood down

- **Id:** `DEBUG:missing:core/LauncherSetup.lua:refused`
- **Kind:** missing. **Blocks a release:** no. The report's `state` section shows the hold.
- **Where:** `core/LauncherSetup.lua:144`, `modules/Insights_View.lua:709`
- **Rule:** debug-logging-§8, Refusals
- **Before:** Chat says why, the log does not. Measured: the window key pressed while disabled, and Insights opened during a
  performance capture, each printed one chat line and wrote no log line. The same refusal typed as a command does write a
  `[Cmd]` line.
- **After:** `[Launcher] refused: Not available during a performance capture.` for the menu and the key, and
  `[Insights] refused: …` with the same sentence.
- **How often:** Once per refused click or key press; 0 in a normal session
- **Test:** `tests/test_trace_coverage.lua`: one line per refusal under each hold, none with logging off
- **Recommendation:** Build.

## DC-2: A settings page refuses an action

- **Id:** `DEBUG:missing:settings/Windows.lua:print_`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `settings/Windows.lua:204`, `settings/Columns.lua:66`
- **Rule:** debug-logging-§8, Refusals
- **Before:** Chat says why, the log does not. Measured: *Delete window…* on the only window printed "The last window cannot
  be deleted." and wrote no log line. Read from the code, not played: the Columns page does the same when a change comes in
  combat or would remove the last column.
- **After:** `[Cfg] refused: The last window cannot be deleted.` A refusal the settings writer already logs as `[Set] …
  refused` gets no second line.
- **How often:** Once per refused click; 0 in a normal session
- **Test:** `tests/test_trace_coverage.lua`: one line per refusal on both pages, none twice
- **Recommendation:** Build with DC-1.

## For LibKa0s

Nothing new. `DEBUG:noise:LibKa0s/Sim.lua:start` was answered on 2026-12-31 and is marked done; the vendored v1.151.1
still prints `size nil`.

## Side findings

- `tests/perf.lua` fails one check: `windowsTab_frame2` reads 254307 bytes against a ceiling of 254200. It read the same at
  f49a75a, where the settings step set that ceiling, so no debug line caused it. This step may not move it. It is saved as
  a question of its own.
- `tests/test_schema.lua:693` is one anonymous test at CCN 18, above the 15 a release allows. It is older than this step too.
- `core/Diagnostics_DeathRecap.lua` still ends its probe by pointing at issue #1, which is closed. Issue #57 is open for it.

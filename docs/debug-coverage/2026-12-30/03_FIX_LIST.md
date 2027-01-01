# Debug coverage 2026-12-30: fix list

17 findings: 13 missing, 1 unsafe, 3 noise. 6 block a release (DC-1 to DC-6). All apply to Retail. The newest audit lists
none of them. Smoke rows are added when a row is built.

## DC-1: A stored profile is migrated at login

- **Id:** `DEBUG:missing:core/Database_Migrations.lua:NS:RunMigrations`
- **Kind:** missing. **Blocks a release:** yes
- **Where:** `core/Database_Migrations.lua:1161`
- **Rule:** debug-logging-§8, Lifecycle
- **Before:** The [Migrate] line is written with NS.Debug at login, when logging is always off, so it never lands. Measured: a store moved from v27 to v30, then /mm debug on, shows no trace of it.
- **After:** One line through the at-enable queue: `[Migrate] v27 -> v30 (3 steps)`. The seeded first window (core/Database.lua:262) goes the same way. A login with nothing to migrate writes nothing.
- **How often:** Once after an update that moves the schema; +1 line then, 0 otherwise
- **Test:** tests/test_database_migrations.lua: migrate with logging off, turn it on, find one line; no line when no step ran
- **Recommendation:** Build. Without it, settings lost to an update cannot be told from settings never saved.

## DC-2: A window draws, and Blizzard's meter is unavailable

- **Id:** `DEBUG:missing:modules/Window_Render.lua:WindowProto:Refresh`
- **Kind:** missing. **Blocks a release:** yes
- **Where:** `modules/Window_Render.lua:321`
- **Rule:** debug-logging-§8, core flow
- **Before:** The answer is remembered from the first draw, before logging can be on, and the refresh then returns with no line. Measured: with the meter off, three hides and shows wrote only `hidden` lines. The diagnostics report does carry the reason.
- **After:** `[Render] window 1 drew nothing: meter unavailable (DISABLED_BY_CVAR)`, written on change only.
- **How often:** Once per window while it lasts; 0 in a normal session
- **Test:** tests/test_window.lua: meter off, logging on after the first draw, one line over 100 refreshes
- **Recommendation:** Build.

## DC-3: A meter window opens

- **Id:** `DEBUG:missing:modules/Window_Placement.lua:WindowProto:Show`
- **Kind:** missing. **Blocks a release:** yes
- **Where:** `modules/Window_Placement.lua:449`
- **Rule:** debug-logging-§8, View open
- **Before:** `[Window] 1 hidden (toggled)` has no partner. Measured: six shows by /mm toggle wrote six `hidden` lines and no `shown`.
- **After:** `[Window] 1 shown (toggled)`, and with the rule when a rule brings it back, `[Window] 1 shown (world)`; only when the window was hidden. Covers WindowProto:RefreshVisibility too.
- **How often:** Once per show; about +8 lines in the measured session
- **Test:** tests/test_window_placement.lua: hide and show writes one line each; a second show writes none
- **Recommendation:** Build.

## DC-4: Insights opens or redraws

- **Id:** `DEBUG:missing:modules/Insights_View.lua:View.Refresh`
- **Kind:** missing. **Blocks a release:** yes
- **Where:** `modules/Insights_View.lua:614`
- **Rule:** debug-logging-§8, View open and recompute
- **Before:** Opening it in combat shows 'Available after combat' and logs only a timing line. Neither the reason nor the segment is in the log or the report.
- **After:** `[Insights] segment=Overall players=3 deaths=1` or `[Insights] segment=Current notice: Available after combat`, written on change only.
- **How often:** One line per real change; +2 in the measured session
- **Test:** tests/test_insights.lua: open while restricted, find the reason; 100 refreshes unchanged stay at one line
- **Recommendation:** Build.

## DC-5: A breakdown opens and is empty

- **Id:** `DEBUG:missing:modules/DrillDown.lua:DrillDown:BuildRows`
- **Kind:** missing. **Blocks a release:** yes
- **Where:** `modules/DrillDown.lua:732`
- **Rule:** debug-logging-§8, no-op decisions
- **Before:** `[DrillDown] enter window=1 stat=DamageDone` then `rows window=1 stat=DamageDone n=0`. Whether the client had no source, sealed it, or sent no spells is not said.
- **After:** `rows window=1 stat=DamageDone n=0 (no source)`, or `(sealed)`, or `(no spells)`; the enter line also names its kind and segment. No player name is added, because it can be secret.
- **How often:** No new line; the same line says more
- **Test:** tests/test_drilldown.lua: a missing source and an empty source write different reasons
- **Recommendation:** Build.

## DC-6: A refused export; a simulation starting

- **Id:** `DEBUG:unsafe:modules/Export.lua:refuse`
- **Kind:** unsafe. **Blocks a release:** yes
- **Where:** `modules/Export.lua:712`
- **Rule:** debug-logging-§4
- **Before:** `refuse` calls NS.SafeToString on its sentence, and modules/Sim.lua:247 and :300 call tostring on their values, before the logging check. Measured with logging off: 3 tostring calls for one simulation. The cost is far too small to notice, but the rule has no exception.
- **After:** The plain values are passed and the sink formats them. The lines read the same.
- **How often:** Only on those two acts; no line added
- **Test:** tests/test_export.lua and tests/test_sim_session.lua: logging off, count the calls, expect 0
- **Recommendation:** Build. No secret and no private data is involved; it is listed as blocking only because the standard always blocks this kind.

## DC-7: A command the addon itself refuses

- **Id:** `DEBUG:missing:settings/Slash.lua:doWindow`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `settings/Slash.lua:679`
- **Rule:** debug-logging-§8, Refusals
- **Before:** Chat says why, the log does not: deleting the last window, an unknown window name, /mm export in combat, test mode during a simulation. The library's own refusals do write a [Cmd] line.
- **After:** `[Cmd] refused window delete: The last window cannot be deleted.` One helper for doWindow, doToggle, doExport and doInsights, and a [Test] line for the simulation case.
- **How often:** Once per refused command
- **Test:** tests/test_slash_refusal.lua: one line per refusal, none twice
- **Recommendation:** Build together with MM-A-44, which touches the same commands.

## DC-8: A batch settings write is refused

- **Id:** `DEBUG:missing:settings/Schema_Paths.lua:NS.SetByPaths`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `settings/Schema_Paths.lua:720`
- **Rule:** debug-logging-§8, Refusals
- **Before:** NS.SetByPath writes `[Set] <path> refused: <reason>`; NS.SetByPaths, used by resizing, sorting, segment picks and copying, writes nothing. docs/debug.md says every refused write is logged.
- **After:** `[Set] window.data.nope refused: Setting not found: window.data.nope`.
- **How often:** Only on a refusal, which is rare
- **Test:** tests/test_schema_batch.lua: a refused batch writes one line
- **Recommendation:** Build.

## DC-9: The client resets the meter

- **Id:** `DEBUG:missing:core/MultiMeters.lua:NS:OnMeterReset`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `core/MultiMeters.lua:603`
- **Rule:** debug-logging-§8, State edges
- **Before:** All numbers vanish and the only hint is `[Roster] forgot the remembered roster`. An open breakdown closes with no line (DrillDown:ExitAll).
- **After:** `[Event] DAMAGE_METER_RESET lockdown=false restricted=false`, and `[DrillDown] exit all (1 view)` when one was open.
- **How often:** Once per reset; +1 or +2 lines
- **Test:** tests/test_dispatch.lua: the event writes one line; the busy meter events still write none
- **Recommendation:** Build.

## DC-10: A death is left out as a feign

- **Id:** `DEBUG:missing:modules/Aggregator.lua:judgeDeath`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `modules/Aggregator.lua:915`
- **Rule:** debug-logging-§8, not-recorded decisions
- **Before:** `[Feign] noted <guid>` shows the cast. That a death was then left out is written nowhere, so a missing real death looks the same.
- **After:** The summary gains `feigned=1` when it is not zero.
- **How often:** No new line
- **Test:** tests/test_aggregator.lua: one feigned death gives feigned=1; none leaves the line as it is
- **Recommendation:** Build.

## DC-11: A window's numbers are compared with another meter

- **Id:** `DEBUG:missing:modules/Aggregator.lua:logPass`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `modules/Aggregator.lua:1136`
- **Rule:** debug-logging-§9, the pass summary
- **Before:** `[Aggregator] window=1 cols=8 rows=3 ... reason=no session`. Overall or Current is not on the line, the reason does not name its column, and the report prints `type=0`.
- **After:** `window=1 segment=Overall cols=8 rows=3 ... reason=no session (Absorbs)`, and `type=Overall` in the report's sessions section.
- **How often:** No new line in play; one when the segment changes
- **Test:** tests/test_aggregator.lua and tests/test_diagnostics_runtime.lua: both words are there
- **Recommendation:** Build. Overall against Current is the usual cause of numbers that do not match.

## DC-12: The first-run skin picker waits for combat to end

- **Id:** `DEBUG:missing:core/SkinSetup.lua:NS.MaybeShowSkinPicker`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `core/SkinSetup.lua:649`
- **Rule:** debug-logging-§8, Deferred work
- **Before:** It is held and shown later with no line at all.
- **After:** `[Skin] picker held: in combat`, then `[Skin] held picker released`.
- **How often:** At most twice per profile
- **Test:** tests/test_skin_picker.lua: one hold and one release line
- **Recommendation:** Build.

## DC-13: A choice on the Windows page raises an error

- **Id:** `DEBUG:missing:settings/Windows.lua:H.ActionDropdown`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `settings/Windows.lua:95`
- **Rule:** debug-logging-§8, Errors caught
- **Before:** `pcall(spec.onSelect, key)` drops the error: the dropdown does nothing and nobody learns why.
- **After:** `[Cfg] <label> failed: <error>`, once per distinct error.
- **How often:** Never in normal play
- **Test:** tests/test_windows_rail.lua: a raising handler writes one line for two clicks
- **Recommendation:** Build.

## DC-14: Flows left untraced by ruling

- **Id:** `DEBUG:missing:docs/debug.md:not-traced-on-purpose`
- **Kind:** missing. **Blocks a release:** no
- **Where:** `docs/debug.md:178`
- **Rule:** debug-logging-§8, Not traced on purpose
- **Before:** The mount, vehicle and form events, the cast, system-message and busy meter events, and the probes' pcalls are described under 'Deliberately not logged', without the required heading and dates.
- **After:** `## Not traced on purpose` with one row each: the flow, the reason, the date. Your yes is the ruling for those that have none. Documentation only.
- **How often:** No line
- **Test:** tests/test_doc_structure.lua stays green; no new case
- **Recommendation:** Build.

## DC-15: Insights re-reads its two segments

- **Id:** `DEBUG:noise:modules/Aggregator.lua:logPass:insights`
- **Kind:** noise. **Blocks a release:** no
- **Where:** `modules/Aggregator.lua:1136`
- **Rule:** debug-logging-§9, Quiet steady state
- **Before:** Insights reads its own segment and Overall under one key, so the two lines take turns and each looks like a change. Measured: opening it on Current plus 5 updates with the same data wrote 13 of them.
- **After:** The key includes the segment, so each is written once.
- **How often:** Two lines per segment update while Insights is open out of combat; -11 in the measured session
- **Test:** tests/test_insights.lua: 100 updates unchanged write nothing
- **Recommendation:** Build with DC-11.

## DC-16: A simulation stops

- **Id:** `DEBUG:noise:modules/Sim.lua:STOP_STEPS`
- **Kind:** noise. **Blocks a release:** no
- **Where:** `modules/Sim.lua:300`
- **Rule:** debug-logging-§4, duplicates
- **Before:** `[Sim] simulation stopped (stop): 3 events, 0 sends`, then the library's `[Sim] stopped (stop): 3 events`.
- **After:** `[Sim] sends: 0, segments: 0` beside the library's line.
- **How often:** No change in count; the text is no longer said twice
- **Test:** tests/test_sim_session.lua: the reason and event count appear once
- **Recommendation:** Build.

## DC-17: The diagnostics report

- **Id:** `DEBUG:noise:diagnostics:death recap`
- **Kind:** noise. **Blocks a release:** no
- **Where:** `core/Diagnostics.lua:999`
- **Rule:** debug-logging-§14; Step 1.5, noise
- **Before:** It takes 35 of the report's 169 lines, most of them a list of client functions, and ends by telling the reader to re-scope issue #1, which is closed. Issue #57 is still open for that.
- **After:** The report drops the section and keeps one line: `death recap: run /mm probe recap`. The probe itself is unchanged.
- **How often:** -34 lines per report
- **Test:** tests/test_diagnostics.lua: the section is gone and the probe still answers
- **Recommendation:** Build.

## For LibKa0s

- `DEBUG:noise:LibKa0s/Sim.lua:start` (`libs/LibKa0s/Sim.lua:950`): the start line prints a missing size as `nil`. Before: `[Sim] started contexts (size nil, seed 1349045814)`. After:
  `[Sim] started contexts (seed 1349045814)`. It does not block.

## Side findings

- `core/Diagnostics_DeathRecap.lua` ends its probe by pointing at issue #1, which is closed. Issue #57 is already open for it.
- `docs/debug.md` says the pcalls in four files are probes. The one at `modules/Tooltip.lua:585`,
  which places the tooltip, is a probe too and is not named there. DC-14 can add it.

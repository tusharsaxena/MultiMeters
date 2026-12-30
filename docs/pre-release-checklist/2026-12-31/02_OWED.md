# MultiMeters: owed before the release, 2026-12-31

## The owner, in game

- [ ] PANEL-71 (docs/smoke-tests.md:778), blank, new since 2.2.0-release: Tool window scale names this addon's windows
- [ ] INSIGHTS-17 (docs/smoke-tests.md:1986), blank, new since 2.2.0-release: the cards look like the Farm Session boxes
- [ ] INSIGHTS-18 (docs/smoke-tests.md:1991), blank, new since 2.2.0-release: the bars reach close to their names and numbers
- [ ] SIM-27 (docs/smoke-tests.md:2589), blank, new since 2.2.0-release: the delve scenario's companion and guardian
- [ ] SIM-28 (docs/smoke-tests.md:2596), blank, new since 2.2.0-release: the raid night's billions and hours

The debug and audit fixes add more rows once they are built.

## The owner, a decision

Questions marked **blocks** stop the release until the work is done. The others hold the verdict until they are answered.

### From the audit

- `MM-A-44` **blocks** (settings/Slash.lua:340): Fix MM-A-44 (05_EXECUTION_PLAN row 1, slash-commands-§7, Medium, with dependent MM-A-44a): should every feature command answer the one standard line during a performance capture, instead of three different lines, one of which wrongly says the addon is disabled? Recommendation: Yes. The 2026-12-08 re-vendor declined the library's isPerfHeld as a behavior change, but no register row records that.
- `MM-A-45` (core/MultiMeters.lua:440): Fix MM-A-45 (05_EXECUTION_PLAN row 2, slash-commands-§7, Low): should the two one-frame timers the stand-down cannot cancel move to cancelable ones? Recommendation: Yes, small and safe.
- `MM-A-46` (tests/test_disabled.lua:754): Fix MM-A-46 (05_EXECUTION_PLAN row 3, slash-commands-§7, Low): should the disabled-state test suite check the Sim mode menu entry and the exact set of restored registrations? Recommendation: Yes, tests only.
- `MM-A-47` (docs/ARCHITECTURE.md:408): Fix MM-A-47 (05_EXECUTION_PLAN row 4, documentation-§3, Low): should docs/pre-release-checklist/ get its row in the Documentation map? Recommendation: Yes, one line of documentation.
- `MM-A-48` (modules/Insights_View.lua:200): Rule on MM-A-48 (05_EXECUTION_PLAN row 6, standalone-windows Title-bar controls, Low): should the Insights window get a settings gear, since it stays open when its meter window hides and so is not a companion window? Recommendation: Option A. The standard lists the export window as a companion, and Insights was modeled on it, so C is defensible.
- `MM-A-06` (docs/ARCHITECTURE.md:542): Fix MM-A-06 (05_EXECUTION_PLAN row 7, documentation-§3 SHOULD, Low): should docs/ARCHITECTURE.md be trimmed toward 400 lines? Recommendation: Not now; it is optional and already much shorter.

### From the settings review

- `SETTINGS:gap:modules/Tooltip.lua:tooltip-contents` (modules/Tooltip.lua:707): Should the meter tooltip get two settings, Show tooltips (on or off) and Maximum deaths? Recommendation: Build. The spell and target lists already have a maximum.
- `SETTINGS:gap:core/Constants.lua:column-spacing` (core/Constants.lua:250): Should the space between columns become a setting, next to Row spacing? Recommendation: Build.
- `SETTINGS:gap:modules/Insights_View.lua:scale` (modules/Insights_View.lua:339): Should the Insights window get its own scale setting? Recommendation: Build. A row of its own, because following Master scale would resize the window for players who moved that.
- `SETTINGS:gap:docs/settings-panel.md:fixed-by-design` (docs/settings/2026-12-30/03_PROPOSAL.md): Should the 27 values that stay fixed be recorded in a Fixed by design table? Recommendation: Fixed, all rows as drafted. Name any row you would rather have as a setting.
- `SETTINGS:words:windows/General` (settings/Windows.lua:459): Should the Delete window button end in an ellipsis, because it asks for confirmation first? Recommendation: Fix. The standard requires it.
- `SETTINGS:words:frame/Size and position` (settings/Schema.lua:246): Should the wording on Windows > Frame > Size and position be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:frame/Background and border` (settings/Schema_Compose.lua:817): Should the wording on Windows > Frame > Background and border be fixed as proposed? Recommendation: Fix.
- `SETTINGS:words:frame/Rows` (settings/Schema.lua:394): Should the wording on Windows > Frame > Rows be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:header/Title bar` (settings/Schema.lua:511): Should the wording on Windows > Header > Title bar be fixed as proposed? Recommendation: Fix.
- `SETTINGS:words:header/Text` (settings/Schema_Compose.lua:850): Should the wording on Windows > Header > Text be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:header/Controls` (settings/Schema.lua:795): Should the wording on Windows > Header > Controls be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:bars/Bar` (settings/Schema_Compose.lua:1029): Should the wording on Windows > Bars > Bar be fixed as proposed? Recommendation: Fix.
- `SETTINGS:words:bars/Text` (settings/Schema.lua:870): Should the wording on Windows > Bars > Text be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:bars/Icons` (settings/Schema.lua:884): Should the wording on Windows > Bars > Icons be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:tooltip/General` (settings/Schema.lua:937): Should the wording on Windows > Tooltip > General be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:tooltip/Contents` (settings/Schema.lua:994): Should the wording on Windows > Tooltip > Contents be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:tooltip/Bar` (settings/Schema_Compose.lua:1200): Should the wording on Windows > Tooltip > Bar be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:tooltip/Text` (settings/Schema_Compose.lua:1236): Should the wording on Windows > Tooltip > Text be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:visibility/Rules` (settings/Schema_General.lua:58): Should the wording on Windows > Visibility > Rules be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:columns/Column header` (settings/Schema_Compose.lua:1330): Should the wording on Windows > Columns > Column header be fixed as proposed? Recommendation: Fix.
- `SETTINGS:words:general/Master controls` (settings/Schema_Compose.lua:620): Should the wording on General > Master controls be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.
- `SETTINGS:words:general/Behavior` (settings/Schema_General.lua:247): Should the wording on General > Behavior be fixed as proposed? Recommendation: Fix. Small, and it brings the tab in line with the standard.

### From the debug check

- `DEBUG:missing:core/Database_Migrations.lua:NS:RunMigrations` **blocks** (core/Database_Migrations.lua:1161): Should a schema migration at login show in the log? Recommendation: Build. Without it, settings lost to an update cannot be told from settings never saved.
- `DEBUG:missing:modules/Window_Render.lua:WindowProto:Refresh` **blocks** (modules/Window_Render.lua:321): Should a window that draws only the 'damage meter is not available' notice say so in the log? Recommendation: Build.
- `DEBUG:missing:modules/Window_Placement.lua:WindowProto:Show` **blocks** (modules/Window_Placement.lua:449): Should a meter window that opens say so, as one that hides does? Recommendation: Build.
- `DEBUG:missing:modules/Insights_View.lua:View.Refresh` **blocks** (modules/Insights_View.lua:614): Should Insights log what it drew, or the notice it showed instead? Recommendation: Build.
- `DEBUG:missing:modules/DrillDown.lua:DrillDown:BuildRows` **blocks** (modules/DrillDown.lua:732): Should an empty breakdown say why it is empty? Recommendation: Build.
- `DEBUG:unsafe:modules/Export.lua:refuse` **blocks** (modules/Export.lua:712): Should the last two spots that prepare log text while logging is off be moved behind the check? Recommendation: Build. No secret and no private data is involved; it is listed as blocking only because the standard always blocks this kind.
- `DEBUG:missing:settings/Slash.lua:doWindow` (settings/Slash.lua:679): Should commands this addon refuses itself leave a line in the log? Recommendation: Build together with MM-A-44, which touches the same commands.
- `DEBUG:missing:settings/Schema_Paths.lua:NS.SetByPaths` (settings/Schema_Paths.lua:720): Should a refused batch write be logged like a refused single write? Recommendation: Build.
- `DEBUG:missing:core/MultiMeters.lua:NS:OnMeterReset` (core/MultiMeters.lua:603): Should a meter reset by the game be named in the log? Recommendation: Build.
- `DEBUG:missing:modules/Aggregator.lua:judgeDeath` (modules/Aggregator.lua:915): Should the pass summary count the deaths it left out as Feign Death? Recommendation: Build.
- `DEBUG:missing:modules/Aggregator.lua:logPass` (modules/Aggregator.lua:1136): Should the pass summary name the segment it read, and the column a problem came from? Recommendation: Build. Overall against Current is the usual cause of numbers that do not match.
- `DEBUG:missing:core/SkinSetup.lua:NS.MaybeShowSkinPicker` (core/SkinSetup.lua:649): Should the skin picker held back by combat leave a hold line and a release line? Recommendation: Build.
- `DEBUG:missing:settings/Windows.lua:H.ActionDropdown` (settings/Windows.lua:95): Should an error in a Windows page dropdown be logged instead of swallowed? Recommendation: Build.
- `DEBUG:missing:docs/debug.md:not-traced-on-purpose` (docs/debug.md:178): Should docs/debug.md list the flows left untraced under the standard's heading, with dates? Recommendation: Build.
- `DEBUG:noise:modules/Aggregator.lua:logPass:insights` (modules/Aggregator.lua:1136): Should Insights stop repeating two unchanged summary lines on each update? Recommendation: Build with DC-11.
- `DEBUG:noise:modules/Sim.lua:STOP_STEPS` (modules/Sim.lua:300): Should the simulator stop repeating the library's stop line? Recommendation: Build.
- `DEBUG:noise:diagnostics:death recap` (core/Diagnostics.lua:999): Should the death-recap probe leave the diagnostics report and stay as /mm probe recap? Recommendation: Build.
- `DEBUG:noise:LibKa0s/Sim.lua:start` (does not hold the verdict) (libs/LibKa0s/Sim.lua:950): Report to LibKa0s that the simulator's start line prints 'size nil' when a scenario has no size? Recommendation: Yes, a small wording fix. A yes reports it upstream; nothing changes here.

### From the docs sync

- `DEAD:core/Diagnostics.lua:Diagnostics.SetEmit` (core/Diagnostics.lua:209): Remove Diagnostics.SetEmit, which nothing in the addon or its tests calls? Recommendation: Yes. It is unused and its comment is no longer true.
- `DEAD:modules/SimDrivers.lua:D.Disband` (modules/SimDrivers.lua:55): Remove the simulator's Disband driver, which only the tests call? Recommendation: No, keep it. It is five lines, it completes the group drivers and the tests use it.

### From the README check

- `README:sorting by a column header` (README.md:56 (code: modules/Window_Header.lua:983)): Should the README say that clicking a column header sorts the window by it? Recommendation: Yes.
- `README:right-click leaves a breakdown` (README.md:59 (code: modules/DrillDown.lua:477, modules/Window_Frame.lua:192)): Should the README say that a right-click takes you back out of a breakdown? Recommendation: Yes.

### Besides the questions

- Confirm version 2.3.0 or name another. Its notes are in 03_VERSION.md; accepted code changes mean a new draft.
- Read the warnings: W1 (13 older smoke rows), W2 (8 enhancements), W3 (screenshots), W6 (5 Low deviations), W7 (11
  debug rows). See 01_CHECKLIST.md.

## A command

- B17, W6: `/dev-copilot:wow-apply-fixes` with the accepted ids: MM-A-44 for B17, and MM-A-45 to MM-A-48.
- B18, W7: `/dev-copilot:wow-debug-coverage fix` with the approved rows, DC-1 to DC-6 first.
- B13: `/dev-copilot:sync-docs` for MultiMeters.toc:194, then the two dead exports as answered.
- B16: `/dev-copilot:wow-readme apply` for README.md:56 and README.md:59, as answered.
- B4, B15: `/dev-copilot:wow-automated-tests release=2.3.0 commit`, once the accepted work is in.
- W3: `/dev-copilot:wow-screenshot-showcase`, if wanted.

`/dev-copilot:wow-pre-release MultiMeters` runs all but the last in order, once the answers are saved. MultiMeters.toc:194
has no question of its own, so name it when it runs.

## The bump

- B12: `/dev-copilot:bump-version 2.3.0`.

## After the bump is merged and pushed

- B14: `/dev-copilot:wow-update-curseforge-project apply`, then this checklist again with `after-bump`.

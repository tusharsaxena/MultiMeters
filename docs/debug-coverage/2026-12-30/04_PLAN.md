# Debug coverage 2026-12-30: plan

Status: awaiting rulings

The questions are saved in `docs/pre-release-checklist/attempt.json` under the `debug` step. No ruling yet.

| Row | Id | Ruling | Test | Smoke row | Commit |
|---|---|---|---|---|---|
| DC-1 | `DEBUG:missing:core/Database_Migrations.lua:NS:RunMigrations` | | | | |
| DC-2 | `DEBUG:missing:modules/Window_Render.lua:WindowProto:Refresh` | | | | |
| DC-3 | `DEBUG:missing:modules/Window_Placement.lua:WindowProto:Show` | | | | |
| DC-4 | `DEBUG:missing:modules/Insights_View.lua:View.Refresh` | | | | |
| DC-5 | `DEBUG:missing:modules/DrillDown.lua:DrillDown:BuildRows` | | | | |
| DC-6 | `DEBUG:unsafe:modules/Export.lua:refuse` | | | | |
| DC-7 | `DEBUG:missing:settings/Slash.lua:doWindow` | | | | |
| DC-8 | `DEBUG:missing:settings/Schema_Paths.lua:NS.SetByPaths` | | | | |
| DC-9 | `DEBUG:missing:core/MultiMeters.lua:NS:OnMeterReset` | | | | |
| DC-10 | `DEBUG:missing:modules/Aggregator.lua:judgeDeath` | | | | |
| DC-11 | `DEBUG:missing:modules/Aggregator.lua:logPass` | | | | |
| DC-12 | `DEBUG:missing:core/SkinSetup.lua:NS.MaybeShowSkinPicker` | | | | |
| DC-13 | `DEBUG:missing:settings/Windows.lua:H.ActionDropdown` | | | | |
| DC-14 | `DEBUG:missing:docs/debug.md:not-traced-on-purpose` | | | | |
| DC-15 | `DEBUG:noise:modules/Aggregator.lua:logPass:insights` | | | | |
| DC-16 | `DEBUG:noise:modules/Sim.lua:STOP_STEPS` | | | | |
| DC-17 | `DEBUG:noise:diagnostics:death recap` | | | | |
| LibKa0s | `DEBUG:noise:LibKa0s/Sim.lua:start` | | none here | none | none here |

| | Before | After |
|---|---|---|
| Lines in a normal session | 131 | |
| Lines in a steady state of 100 passes | 0 | |
| Lines in the diagnostics report | 169 | |

# Debug coverage 2027-01-01: inventory

The fifth check of `/dev-copilot:wow-debug-coverage` for Ka0s Multi Meters, run by `/dev-copilot:wow-pre-release` after
the audit fixes MM-A-53 and MM-A-52.

- **Standard:** v2.154.0
- **Evaluated:** cdc2dca60154f4cbbe18d757668f2bcf20b7ee03
- **Clients:** Retail only. No code for another client was found or judged.
- **Library:** LibKa0s v1.152.0, as vendored
- **Earlier bundle:** `docs/debug-coverage/2026-12-31-3/`
- **Newest audit:** `docs/audits/2026-12-31-3/`. No row lists a missing line; MM-A-42 only notes that
  `NS.DebugSteady` stays, with its reason written down.

## Flows

One flow gained an end: test mode also ends when the addon is turned back on, or a performance capture lets go, during a
fight (`modules/WindowManager.lua:823`, called from `core/LifecycleSetup.lua:202`). The other changes to shipped Lua since
the last run are the addon's name in the Insights and Export titles, and comments. Everything else below was carried over
from the last run, and every `file:line` was checked again against this tree.

| Flow | Class | Starts at |
|---|---|---|
| Login, version, profile, window count | main | `core/DebugLogSetup.lua:476` |
| Stored data migrated, first window seeded | main | `core/Database_Migrations.lua:1134` |
| Profile switched, copied, reset | main | `core/Database.lua:389` |
| Enable, disable, performance capture hold | main | `core/LifecycleSetup.lua:145` |
| Events the client refuses | minor | `core/MultiMeters.lua:261` |
| World, zone, group, combat, restriction edges | main | `core/MultiMeters.lua:360` |
| Mount, vehicle, form, gliding, pet battle, death | minor | `core/MultiMeters.lua:468` |
| Busy meter updates, casts, system messages | minor | `core/MultiMeters.lua:585` |
| Meter reset by the game | minor | `core/MultiMeters.lua:604` |
| Meter reset by the player | main | `modules/Provider.lua:906` |
| Meter available or not | main | `modules/Provider.lua:164` |
| A pass: sources read, dropped, sorted | main | `modules/Aggregator.lua:1247` |
| Group cached, partial, retried, pruned | main | `modules/Roster.lua:466` |
| Feign Death noted, a death left out | minor | `modules/Feign.lua:148` |
| A window draws | main | `modules/Window_Render.lua:335` |
| A window opens or hides, and the rule behind it | main | `modules/Window_Placement.lua:439` |
| Window moved, resized, locked, folded | minor | `modules/Window_Placement.lua:78` |
| Window created, deleted, renamed, copied | main | `modules/WindowManager.lua:120` |
| Segment picked, stale segment dropped | main | `modules/Window_Header.lua:1094` |
| Header sort, refused sort | main | `modules/Window_Header.lua:983` |
| Breakdown opened, drawn, closed | main | `modules/DrillDown.lua:317` |
| Insights opened, redrawn, refused | main | `modules/Insights_View.lua:664` |
| Export opened, refused, sent, canceled | minor | `modules/Export.lua:922` |
| Row tooltips | minor | `modules/Tooltip_Builders.lua:805` |
| Settings written, refused, reset | main | `settings/Schema_Paths.lua:681` |
| Settings panel opened, combat lock | main | `settings/OptionsSetup.lua:156` |
| Slash commands refused | minor | `settings/Slash.lua:378` |
| Menu entry, key or Insights refused while stood down | minor | `core/LauncherSetup.lua:146` |
| Windows or Columns page action refused | minor | `settings/Windows.lua:112` |
| Test mode | main | `core/State.lua:113` |
| Simulator | main | `modules/Sim.lua:234` |
| Skin refused, first-run picker | minor | `core/SkinSetup.lua:653` |
| Number format degrades | minor | `modules/Format.lua:328` |
| Minimap and compartment button | minor | `core/LauncherSetup.lua:404` |
| Performance capture | minor | `core/PerfSetup.lua:162` |

## Debug lines

91 call sites write or forward a line, found by the greps of the command and by this addon's own helpers. When each
one fires, and whether it writes only on change, is the table in `docs/debug.md`, which was checked against these sites.

| Site | Tag |
|---|---|
| `core/Database.lua:279` | Init |
| `core/Database.lua:391` | Profile |
| `core/Database.lua:407` | Set |
| `core/Database.lua:416` | Set |
| `core/Database_Migrations.lua:1153` | Migrate |
| `core/Database_Migrations.lua:1169` | Migrate |
| `core/DebugLogSetup.lua:161` | as passed in |
| `core/DebugLogSetup.lua:190` | as passed in |
| `core/DebugLogSetup.lua:202` | as passed in |
| `core/LauncherSetup.lua:150` | Launcher |
| `core/LauncherSetup.lua:404` | as passed in |
| `core/LauncherSetup.lua:410` | as passed in |
| `core/LifecycleSetup.lua:269` | as passed in |
| `core/MultiMeters.lua:261` | Init |
| `core/MultiMeters.lua:355` | Event |
| `core/MultiMeters.lua:361` | Event |
| `core/MultiMeters.lua:373` | Event |
| `core/MultiMeters.lua:382` | Event |
| `core/MultiMeters.lua:432` | Event |
| `core/MultiMeters.lua:566` | Event |
| `core/MultiMeters.lua:605` | Event |
| `core/Namespace.lua:275` | Bus |
| `core/PerfSetup.lua:162` | Perf |
| `core/SimSetup.lua:148` | as passed in |
| `core/SkinSetup.lua:648` | Skin |
| `core/SkinSetup.lua:661` | Skin |
| `core/SkinSetup.lua:665` | Skin |
| `core/SkinSetup.lua:739` | Skin |
| `core/SkinSetup.lua:878` | Skin |
| `core/State.lua:113` | Test |
| `modules/Aggregator.lua:539` | Aggregator |
| `modules/Aggregator.lua:1157` | Aggregator |
| `modules/Aggregator_Identity.lua:691` | Aggregator |
| `modules/DrillDown.lua:339` | DrillDown |
| `modules/DrillDown.lua:356` | DrillDown |
| `modules/DrillDown.lua:371` | DrillDown |
| `modules/DrillDown.lua:429` | DrillDown |
| `modules/DrillDown.lua:500` | DrillDown |
| `modules/DrillDown.lua:754` | DrillDown |
| `modules/DrillDown.lua:766` | DrillDown |
| `modules/Export.lua:706` | Export |
| `modules/Export.lua:715` | Export |
| `modules/Export.lua:761` | Export |
| `modules/Export.lua:776` | Export |
| `modules/Feign.lua:169` | Feign |
| `modules/Format.lua:332` | Format |
| `modules/Format.lua:386` | Format |
| `modules/Format.lua:392` | Format |
| `modules/Format.lua:503` | Format |
| `modules/Format.lua:551` | Format |
| `modules/Insights_View.lua:586` | Insights |
| `modules/Insights_View.lua:590` | Insights |
| `modules/Insights_View.lua:714` | Insights |
| `modules/Provider.lua:179` | Provider |
| `modules/Provider.lua:912` | Provider |
| `modules/Provider.lua:1090` | Provider |
| `modules/Provider.lua:1100` | Provider |
| `modules/Roster.lua:223` | Roster |
| `modules/Roster.lua:428` | Roster |
| `modules/Roster.lua:726` | Roster |
| `modules/Row.lua:518` | Tooltip |
| `modules/Sim.lua:83` | Sim |
| `modules/Sim.lua:124` | Sim |
| `modules/Sim.lua:188` | Sim |
| `modules/Sim.lua:243` | Sim |
| `modules/Sim.lua:297` | Sim |
| `modules/Tooltip_Builders.lua:806` | Tooltip |
| `modules/Tooltip_Builders.lua:962` | Tooltip |
| `modules/Visibility.lua:447` | Visibility |
| `modules/Visibility.lua:449` | Visibility |
| `modules/WindowManager.lua:122` | Windows |
| `modules/WindowManager.lua:260` | as passed in |
| `modules/WindowManager.lua:758` | Test |
| `modules/Window_Header.lua:1012` | Window |
| `modules/Window_Header.lua:1110` | Window |
| `modules/Window_Placement.lua:89` | Window |
| `modules/Window_Placement.lua:436` | Window |
| `modules/Window_Placement.lua:508` | Window |
| `modules/Window_Render.lua:321` | Render |
| `modules/Window_Render.lua:565` | Render |
| `settings/ColumnBlocks.lua:255` | Blocks |
| `settings/ColumnBlocks.lua:310` | Blocks |
| `settings/Columns.lua:317` | Columns |
| `settings/OptionsSetup.lua:156` | as passed in |
| `settings/Schema_Paths.lua:609` | as passed in |
| `settings/Slash.lua:107` | as passed in |
| `settings/Slash.lua:378` | as passed in |
| `settings/Slash.lua:518` | Cmd |
| `settings/Slash.lua:885` | as passed in |
| `settings/Windows.lua:100` | Cfg |
| `settings/Windows.lua:114` | Cfg |

The library writes `Lifecycle`, `TIMING`, most of `Launcher`, `Cmd` and `Cfg`, and part of `Set`, `Sim`, `Export` and
`Skin`, through the `debug` fields the addon passes to Slash, Lifecycle, Options, Launcher, Schema, Sim, Export and the
login stepper.

## Diagnostics sections

In order: `state`, `settings`, `window settings`, `windows`, `sessions`, `aggregator`, `roster and caches`, `sim`, atlases,
number formatting, visibility, header, name column, first row's cells, tooltip font, tooltip width, targets, provider
order, one line naming `/mm probe recap`, events, timing. The line counts are in `02_COVERAGE.md`.

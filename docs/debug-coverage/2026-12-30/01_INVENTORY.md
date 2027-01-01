# Debug coverage 2026-12-30: inventory

The check of `/dev-copilot:wow-debug-coverage` for Ka0s Multi Meters, run by `/dev-copilot:wow-pre-release`.

- **Standard:** v2.153.1
- **Evaluated:** b5805ea689058a5f9ea3be133d5bf65bd7c0909f
- **Clients:** Retail only. No code for another client was found or judged.
- **Library:** LibKa0s v1.150.0, as vendored
- **Earlier bundle:** none
- **Newest audit:** `docs/audits/2026-12-30/`. MM-A-42 (this addon's own change gate) is accepted there and not raised
  here. No other row of it is about debug output.

## Flows

| Flow | Class | Starts at |
|---|---|---|
| Login, version, profile, window count | main | `core/DebugLogSetup.lua:474` |
| Stored data migrated, first window seeded | main | `core/Database_Migrations.lua:1134` |
| Profile switched, copied, reset | main | `core/Database.lua:370` |
| Enable, disable, performance capture hold | main | `core/LifecycleSetup.lua:140` |
| Events the client refuses | minor | `core/MultiMeters.lua:261` |
| World, zone, group, combat, restriction edges | main | `core/MultiMeters.lua:359` |
| Mount, vehicle, form, gliding, pet battle, death | minor | `core/MultiMeters.lua:467` |
| Busy meter updates, casts, system messages | minor | `core/MultiMeters.lua:584` |
| Meter reset by the game | minor | `core/MultiMeters.lua:603` |
| Meter reset by the player | main | `modules/Provider.lua:904` |
| Meter available or not | main | `modules/Provider.lua:164` |
| A pass: sources read, dropped, sorted | main | `modules/Aggregator.lua:1224` |
| Group cached, partial, retried, pruned | main | `modules/Roster.lua:466` |
| Feign Death noted, a death left out | minor | `modules/Feign.lua:148` |
| A window draws | main | `modules/Window_Render.lua:308` |
| A window opens or hides, and the rule behind it | main | `modules/Window_Placement.lua:428` |
| Window moved, resized, locked, folded | minor | `modules/Window_Placement.lua:78` |
| Window created, deleted, renamed, copied | main | `modules/WindowManager.lua:120` |
| Segment picked, stale segment dropped | main | `modules/Window_Header.lua:1094` |
| Header sort, refused sort | main | `modules/Window_Header.lua:983` |
| Breakdown opened, drawn, closed | main | `modules/DrillDown.lua:317` |
| Insights opened, redrawn, refused | main | `modules/Insights_View.lua:614` |
| Export opened, refused, sent, canceled | minor | `modules/Export.lua:919` |
| Row tooltips | minor | `modules/Tooltip_Builders.lua:804` |
| Settings written, refused, reset | main | `settings/Schema_Paths.lua:681` |
| Settings panel opened, combat lock | main | `settings/OptionsSetup.lua:156` |
| Slash commands refused | minor | `settings/Slash.lua:374` |
| Test mode | main | `core/State.lua:113` |
| Simulator | main | `modules/Sim.lua:238` |
| Skin refused, first-run picker | minor | `core/SkinSetup.lua:642` |
| Number format degrades | minor | `modules/Format.lua:328` |
| Minimap and compartment button | minor | `core/LauncherSetup.lua:394` |
| Performance capture | minor | `core/PerfSetup.lua:162` |

## Debug lines

66 call sites write or forward a line. When each one fires, and whether it writes only on change, is the table in
`docs/debug.md`, which was checked against these sites.

| Site | Tag |
|---|---|
| `core/Database.lua:262` | Init |
| `core/Database.lua:372` | Profile |
| `core/Database.lua:388` | Set |
| `core/Database.lua:397` | Set |
| `core/Database_Migrations.lua:1152` | Migrate |
| `core/Database_Migrations.lua:1161` | Migrate |
| `core/DebugLogSetup.lua:161` | see the line |
| `core/DebugLogSetup.lua:190` | see the line |
| `core/DebugLogSetup.lua:202` | see the line |
| `core/LauncherSetup.lua:400` | see the line |
| `core/MultiMeters.lua:261` | Init |
| `core/MultiMeters.lua:354` | Event |
| `core/MultiMeters.lua:360` | see the line |
| `core/MultiMeters.lua:372` | see the line |
| `core/MultiMeters.lua:381` | see the line |
| `core/MultiMeters.lua:431` | see the line |
| `core/MultiMeters.lua:565` | see the line |
| `core/Namespace.lua:275` | Bus |
| `core/State.lua:113` | Test |
| `modules/Aggregator.lua:525` | Aggregator |
| `modules/Aggregator.lua:1136` | Aggregator |
| `modules/Aggregator_Identity.lua:689` | Aggregator |
| `modules/DrillDown.lua:338` | DrillDown |
| `modules/DrillDown.lua:354` | DrillDown |
| `modules/DrillDown.lua:414` | DrillDown |
| `modules/DrillDown.lua:485` | DrillDown |
| `modules/DrillDown.lua:726` | DrillDown |
| `modules/DrillDown.lua:737` | DrillDown |
| `modules/Export.lua:703` | Export |
| `modules/Export.lua:712` | see the line |
| `modules/Export.lua:758` | see the line |
| `modules/Export.lua:773` | see the line |
| `modules/Feign.lua:169` | Feign |
| `modules/Format.lua:332` | Format |
| `modules/Format.lua:386` | Format |
| `modules/Format.lua:392` | Format |
| `modules/Format.lua:503` | Format |
| `modules/Format.lua:551` | Format |
| `modules/Provider.lua:179` | Provider |
| `modules/Provider.lua:910` | Provider |
| `modules/Provider.lua:1088` | Provider |
| `modules/Provider.lua:1098` | Provider |
| `modules/Roster.lua:223` | Roster |
| `modules/Roster.lua:426` | Roster |
| `modules/Roster.lua:428` | Roster |
| `modules/Roster.lua:726` | Roster |
| `modules/Row.lua:518` | Tooltip |
| `modules/Sim.lua:83` | Sim |
| `modules/Tooltip_Builders.lua:805` | Tooltip |
| `modules/Tooltip_Builders.lua:961` | Tooltip |
| `modules/Visibility.lua:447` | Visibility |
| `modules/Visibility.lua:449` | Visibility |
| `modules/WindowManager.lua:122` | Windows |
| `modules/WindowManager.lua:795` | Test |
| `modules/Window_Header.lua:1012` | Window |
| `modules/Window_Header.lua:1110` | Window |
| `modules/Window_Placement.lua:89` | Window |
| `modules/Window_Placement.lua:493` | Window |
| `modules/Window_Render.lua:537` | Render |
| `settings/ColumnBlocks.lua:255` | Blocks |
| `settings/ColumnBlocks.lua:310` | Blocks |
| `settings/Columns.lua:316` | Columns |
| `settings/Schema_Paths.lua:609` | see the line |
| `settings/Schema_Paths.lua:664` | Set |
| `settings/Schema_Paths.lua:684` | see the line |
| `settings/Schema_Paths.lua:688` | see the line |

The library writes `Cmd`, `Lifecycle`, `Cfg`, `Launcher`, `TIMING`, part of `Set`, `Sim`, `Export` and `Skin` through the
`debug` fields the addon passes to Slash, Lifecycle, Options, Launcher, Schema, Sim, Export and the login stepper.

## Diagnostics sections

In order: `state`, `settings`, `window settings`, `windows`, `sessions`, `aggregator`, `roster and caches`, `sim`, atlases,
number formatting, visibility, header, name column, first row's cells, tooltip font, tooltip width, targets, provider
order, death recap, events, timing. The line counts are in `02_COVERAGE.md`.

# Settings rework 2026-12-09: inventory and diagnosis

Phase 1 of `/dev-copilot:wow-settings-rework` for Ka0s Multi Meters. Read-only on addon code.

- **Standard:** Ka0s WoW Addon Standard **v2.128.0** (2026-12-08), fetched from
  `tusharsaxena/WowAddonStandards` master: `STANDARDS.md`, then `options-ui`, `skinning`,
  `preview-mode`, `launcher`, `savedvariables`, `localization`, `testing`, `documentation` and
  `anti-patterns`, each found through the index's Sections list.
- **Library:** LibKa0s **v1.129.0** as vendored under `libs/LibKa0s/` (the CLAUDE.md provenance line).
- **Earlier passes this builds on:** there is no earlier `docs/settings-rework/` bundle. The panel's
  last reorganization was item 020 (commit `d4fea8f`, *MM-LY: Regroup and relabel the settings
  panel*, 2026-10-24), which the owner accepted and which fed standard v2.88.0's settings vocabulary.
  The Windows nav rail is MultiMeters#55. This pass does not reopen their calls; it checks what has
  drifted since, and what the vocabulary ruled after item 020 asks of this addon.
- **Register read:** `docs/ARCHITECTURE.md` -> `## Documented deviations`. Three options-ui rows bear
  on the panel: the title bar background swatch with no color mode (`options-ui-§17`), the second
  `RAID_CLASS_COLORS` reader (`options-ui-§17`), and *Lock frame* as a view over every window's own
  lock (`options-ui-§15`). Nothing below conflicts with them.
- **Latest audit:** `docs/audits/2026-12-08/`. Its only settings finding, MM-A-36 (composed Master
  controls words), is already fixed on this branch (commit `49ccb56` and the `notes` table at
  `settings/Schema_Compose.lua:604-618`).

## How the inventory was taken

From the schema itself, not from `docs/settings-panel.md`: the addon was loaded headlessly through
`tests/_kit/loader.lua` with the TOC's own file list and LibKa0s's XML list, and `NS.Schema` was
walked row by row (a scratch script outside the repo). **205 rows across 8 page keys**: windows 1,
frame 30, header 36, bars 37, tooltip 39, visibility 17, columns 13, general 32. That matches the
count `docs/settings-panel.md` states.

- **Page** is the row's `page` key. The Windows page shows seven of them as nav-rail entries
  (`windows` is the rail's *General* entry); `general` is the General page.
- **Read by** is a grep of each path's last two segments under `core/` and `modules/`, with
  `Database*` (migrations and seeding) and `Diagnostics*` (the dump) left out because they read
  every setting. *(indirect)* means the value is read through a table the grep cannot see by name
  (for example `rules.hideOutOfCombat` in `modules/Visibility.lua:296`).
- **Flags:** `startsLine`, `solo`, `skipRender`, `hidden`, `session` (`sessionOnly`), `disabledIf`
  and `shownWhen`. No row carries `shownWhen` or `solo`.

## 1.1 The row inventory

| # | Path | Label | Page | Tab (`group`) | Subsection (`subgroup`) | Type | Flags | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `window.name` | Window name | windows | Window | - | string | - | Aggregator, Export, Provider, Row, SimWorld, Window, WindowManager, Window_Header | window identity (title, picker) |
| 2 | `window.frame.width` | Width | frame | Size and position | Geometry | number | - | State, Window, Window_Placement | window frame (size, place) |
| 3 | `window.frame.height` | Height | frame | Size and position | Geometry | number | - | Window, Window_Header, Window_Placement | window frame (size, place) |
| 4 | `window.frame.scale` | Window scale | frame | Size and position | Geometry | number | - | Tooltip, Window_Frame | window frame (size, place) |
| 5 | `window.frame.alpha` | Window opacity | frame | Size and position | Geometry | number | - | Window_Frame | window frame (size, place) |
| 6 | `window.frame.padding` | Padding | frame | Size and position | Geometry | number | - | Window | window frame (size, place) |
| 7 | `window.frame.locked` | Lock window | frame | Size and position | Placement | bool | - | HeaderControls, LauncherSetup, Window, WindowManager, Window_Placement | window frame (size, place) |
| 8 | `window.frame.clampToScreen` | Keep on screen | frame | Size and position | Placement | bool | - | (indirect) | window frame (size, place) |
| 9 | `window.frame.strata` | Frame strata | frame | Size and position | Placement | string | startsLine | (indirect) | window frame (size, place) |
| 10 | `window.colorMode` | Color mode (all surfaces) | frame | Quick style | All surfaces | string | - | Tooltip, Window_Header | every surface (write-only broadcast) |
| 11 | `window.barTexture` | Bar texture (all surfaces) | frame | Quick style | All surfaces | string | - | Tooltip | every surface (write-only broadcast) |
| 12 | `window.font` | Font (all surfaces) | frame | Quick style | All surfaces | string | - | Row, SkinSetup, Tooltip, Window, Window_Frame, Window_Header | every surface (write-only broadcast) |
| 13 | `window.fontOutline` | Font outline (all surfaces) | frame | Quick style | All surfaces | string | - | Tooltip | every surface (write-only broadcast) |
| 14 | `window.barTextureFromSkin` | Use the skin's texture (all surfaces) | frame | Quick style | All surfaces | bool | - | Tooltip | every surface (write-only broadcast) |
| 15 | `window.fontFromSkin` | Use the skin's font (all surfaces) | frame | Quick style | All surfaces | bool | - | Tooltip | every surface (write-only broadcast) |
| 16 | `window.frame.backdropColor` | Background color | frame | Background and border | Background | color | startsLine | (indirect) | window frame (look) |
| 17 | `window.frame.backdropColorMode` | Background color mode | frame | Background and border | Background | string | - | SkinSetup | window frame (look) |
| 18 | `window.frame.borderStyle` | Border style | frame | Background and border | Border | string | startsLine | Row_Border, Window_Frame | window frame (look) |
| 19 | `window.frame.borderSize` | Border thickness | frame | Background and border | Border | number | - | (indirect) | window frame (look) |
| 20 | `window.frame.borderColor` | Border color | frame | Background and border | Border | color | startsLine | (indirect) | window frame (look) |
| 21 | `window.frame.borderColorMode` | Border color mode | frame | Background and border | Border | string | - | Window_Frame | window frame (look) |
| 22 | `window.rows.height` | Row height | frame | Rows | Grid | number | - | Window | grid layout |
| 23 | `window.rows.spacing` | Row spacing | frame | Rows | Grid | number | - | Window | grid layout |
| 24 | `window.rows.maxRows` | Maximum rows | frame | Rows | Grid | number | - | Aggregator, Aggregator_Order, Window | grid layout; decision: how many rows |
| 25 | `window.rows.growthDirection` | Growth direction | frame | Rows | Grid | string | - | Window | grid layout |
| 26 | `window.rows.alwaysShowSelf` | Always show yourself | frame | Rows | Grid | bool | - | Aggregator, Aggregator_Order | decision: which rows are listed |
| 27 | `window.rows.highlightSelf` | Highlight yourself | frame | Rows | Highlighting | bool | - | Row | row look (cell background) |
| 28 | `window.rows.highlightSelfFromSkin` | Use the skin's row marker | frame | Rows | Highlighting | bool | - | Row | row look (cell background) |
| 29 | `window.rows.mouseoverHighlight` | Highlight on mouseover | frame | Rows | Highlighting | bool | - | Row | row look (cell background) |
| 30 | `window.rows.alternatingBackground` | Alternating background | frame | Rows | Highlighting | bool | - | Row | row look (cell background) |
| 31 | `window.rows.alternatingBackgroundFromSkin` | Use the skin's row stripe | frame | Rows | Highlighting | bool | - | Row | row look (cell background) |
| 32 | `window.header.show` | Show title bar | header | Title bar | Layout | bool | - | Visibility, Window, Window_Header | title bar |
| 33 | `window.header.height` | Title bar height | header | Title bar | Layout | number | - | Window | title bar |
| 34 | `window.header.bgColor` | Title bar background | header | Title bar | Background | color | startsLine | Window_Frame, Window_Header | title bar |
| 35 | `window.header.bgColorFromSkin` | Use the skin's background | header | Title bar | Background | bool | - | SkinSetup, Window_Header | title bar |
| 36 | `window.header.font` | Font | header | Title text | - | string | startsLine, disabledIf | Row, SkinSetup, Tooltip, Window, Window_Frame, Window_Header | title bar |
| 37 | `window.header.size` | Font size | header | Title text | - | number | - | Window_Header | title bar |
| 38 | `window.header.color` | Font color | header | Title text | - | color | startsLine | Window_Header | title bar |
| 39 | `window.header.colorMode` | Font color mode | header | Title text | - | string | - | SkinSetup, Tooltip, Window_Header | title bar |
| 40 | `window.header.outline` | Font flags | header | Title text | - | string | - | Window_Frame, Window_Header | title bar |
| 41 | `window.header.shadow` | Font shadow | header | Title text | - | bool | disabledIf | Window_Header | title bar |
| 42 | `window.header.fontFromSkin` | Use the skin's font | header | Title text | - | bool | startsLine | SkinSetup, Tooltip, Window_Frame, Window_Header | title bar |
| 43 | `window.header.shadowFromSkin` | Use the skin's shadow | header | Title text | - | bool | - | Window_Header | title bar |
| 44 | `window.header.align` | Text alignment | header | Title text | - | string | startsLine, disabledIf | Window_Header | title bar |
| 45 | `window.header.alignFromSkin` | Use the skin's alignment | header | Title text | - | bool | - | Window_Header | title bar |
| 46 | `window.frame.showSegmentText` | Show fight name | header | Controls | Shown | bool | - | (indirect) | title bar icon strip |
| 47 | `window.frame.showExport` | Show export | header | Controls | Shown | bool | - | HeaderControls | title bar icon strip |
| 48 | `window.frame.showReset` | Show reset | header | Controls | Shown | bool | - | HeaderControls | title bar icon strip |
| 49 | `window.frame.showSegment` | Show segment picker | header | Controls | Shown | bool | - | HeaderControls | title bar icon strip |
| 50 | `window.frame.showSettings` | Show settings | header | Controls | Shown | bool | - | HeaderControls | title bar icon strip |
| 51 | `window.frame.showLock` | Show lock | header | Controls | Shown | bool | - | HeaderControls | title bar icon strip |
| 52 | `window.frame.showMinimize` | Show minimize | header | Controls | Shown | bool | - | HeaderControls | title bar icon strip |
| 53 | `window.frame.closeButton` | Show close | header | Controls | Shown | bool | - | Export_Modal, HeaderControls | title bar icon strip |
| 54 | `window.frame.minimized` | Minimized | header | Controls | Shown | bool | hidden | HeaderControls, Window_Header | window state (written by header controls) |
| 55 | `window.data.sessionType` | Session | header | Controls | Shown | number | hidden | Aggregator, DrillDown, Export, Sim, Targets, Tooltip, Window, Window_Header | window state (written by header controls) |
| 56 | `window.data.sessionID` | Pinned segment | header | Controls | Shown | number | hidden | Sim, Window_Header | window state (written by header controls) |
| 57 | `window.data.sortColumn` | Sort column | header | Controls | Shown | string | hidden | Aggregator, Export, Export_Modal, Tooltip, Window, Window_Header | window state (written by header controls) |
| 58 | `window.data.sortMode` | Sort mode | header | Controls | Shown | string | hidden | Aggregator, Window_Header | window state (written by header controls) |
| 59 | `window.data.sortAscending` | Sort ascending | header | Controls | Shown | bool | hidden | Aggregator, Window_Header | window state (written by header controls) |
| 60 | `window.frame.controlSize` | Control size | header | Controls | Size | number | - | (indirect) | title bar icon strip |
| 61 | `window.frame.controlColor` | Control color | header | Controls | Color | color | startsLine | (indirect) | title bar icon strip |
| 62 | `window.frame.controlColorMode` | Control color mode | header | Controls | Color | string | - | SkinSetup | title bar icon strip |
| 63 | `window.frame.controlHoverColor` | Control hover color | header | Controls | Color | color | startsLine | (indirect) | title bar icon strip |
| 64 | `window.frame.controlHoverColorMode` | Control hover color mode | header | Controls | Color | string | - | SkinSetup | title bar icon strip |
| 65 | `window.frame.hoverReveal` | Reveal controls on hover | header | Controls | Opacity | bool | startsLine | (indirect) | title bar icon strip |
| 66 | `window.frame.controlAlpha` | Control opacity | header | Controls | Opacity | number | startsLine | (indirect) | title bar icon strip |
| 67 | `window.frame.controlHoverAlpha` | Control hover opacity | header | Controls | Opacity | number | - | (indirect) | title bar icon strip |
| 68 | `window.bars.texture` | Bar texture | bars | Bar | Fill | string | startsLine, disabledIf | Row | cell bar look |
| 69 | `window.bars.alpha` | Bar opacity | bars | Bar | Fill | number | - | Row, Window_Frame | cell bar look |
| 70 | `window.bars.customColor` | Bar color | bars | Bar | Fill | color | startsLine | HeaderControls, Row | cell bar look |
| 71 | `window.bars.colorMode` | Bar color mode | bars | Bar | Fill | string | - | Row, Tooltip, Tooltip_Builders, Window_Header | cell bar look |
| 72 | `window.bars.textureFromSkin` | Use the skin's texture | bars | Bar | Fill | bool | startsLine | Row | cell bar look |
| 73 | `window.bars.customColorFromSkin` | Use the skin's color | bars | Bar | Fill | bool | - | Row, SkinSetup | cell bar look |
| 74 | `window.bars.fillDirection` | Fill direction | bars | Bar | Fill | string | - | Row | cell bar look |
| 75 | `window.bars.animate` | Animate bar fills | bars | Bar | Fill | bool | - | Row | cell bar look |
| 76 | `window.bars.bgColor` | Bar background color | bars | Bar | Background | color | startsLine | Row | cell bar look |
| 77 | `window.bars.bgColorMode` | Bar background color mode | bars | Bar | Background | string | - | Row, Window_Header | cell bar look |
| 78 | `window.bars.bgColorFromSkin` | Use the skin's color | bars | Bar | Background | bool | startsLine | Row, SkinSetup, Window_Header | cell bar look |
| 79 | `window.bars.bgAlpha` | Bar background opacity | bars | Bar | Background | number | - | Row | cell bar look |
| 80 | `window.bars.border` | Show border | bars | Bar | Border | bool | startsLine, disabledIf | Row, Row_Border, SkinSetup, Tooltip_Lines, Window_Frame | cell bar look |
| 81 | `window.bars.borderStyle` | Border style | bars | Bar | Border | string | startsLine, disabledIf | Row, Row_Border | cell bar look |
| 82 | `window.bars.borderThickness` | Border thickness | bars | Bar | Border | number | disabledIf | Row_Border | cell bar look |
| 83 | `window.bars.borderColor` | Border color | bars | Bar | Border | color | startsLine | Row_Border | cell bar look |
| 84 | `window.bars.borderColorMode` | Border color mode | bars | Bar | Border | string | - | Row_Border | cell bar look |
| 85 | `window.bars.borderStyleFromSkin` | Use the skin's border | bars | Bar | Border | bool | startsLine | Row_Border | cell bar look |
| 86 | `window.bars.borderColorFromSkin` | Use the skin's color | bars | Bar | Border | bool | - | Row_Border, SkinSetup | cell bar look |
| 87 | `window.text.leftSlot` | Left text | bars | Text | Content | string | - | Row | cell text content |
| 88 | `window.text.rightSlot` | Right text | bars | Text | Content | string | - | Row | cell text content |
| 89 | `window.text.numberFormat` | Number format | bars | Text | Content | string | - | Format, Row, Tooltip | cell text AND tooltip numbers |
| 90 | `window.text.maxNameLength` | Maximum name length | bars | Text | Content | number | - | Row_NameCell, Window | cell text content |
| 91 | `window.text.font` | Font | bars | Text | Style | string | startsLine, disabledIf | Row, SkinSetup, Tooltip, Window, Window_Frame, Window_Header | cell text look |
| 92 | `window.text.size` | Font size | bars | Text | Style | number | - | Row, Window | cell text look |
| 93 | `window.text.color` | Font color | bars | Text | Style | color | startsLine | Row | cell text look |
| 94 | `window.text.colorMode` | Font color mode | bars | Text | Style | string | - | Row, Tooltip, Window_Header | cell text look |
| 95 | `window.text.outline` | Font flags | bars | Text | Style | string | - | Row | cell text look |
| 96 | `window.text.shadow` | Font shadow | bars | Text | Style | bool | disabledIf | Row | cell text look |
| 97 | `window.text.fontFromSkin` | Use the skin's font | bars | Text | Style | bool | startsLine | Row, Tooltip, Window | cell text look |
| 98 | `window.text.alpha` | Text opacity | bars | Text | Style | number | - | Row, Window_Frame | cell text look |
| 99 | `window.text.colorFromSkin` | Use the skin's color | bars | Text | Style | bool | - | Row, SkinSetup, Window_Header | cell text look |
| 100 | `window.text.shadowFromSkin` | Use the skin's shadow | bars | Text | Style | bool | - | Row | cell text look |
| 101 | `window.icons.showIcon` | Show icon | bars | Icons | - | bool | - | Row_NameCell, Window | cell icon |
| 102 | `window.icons.position` | Icon position | bars | Icons | - | string | - | Row_NameCell | cell icon |
| 103 | `window.icons.borderFromSkin` | Use the skin's icon border | bars | Icons | - | bool | - | Row_NameCell | cell icon |
| 104 | `window.icons.size` | Icon size | bars | Icons | - | number | - | Row_NameCell, Window | cell icon |
| 105 | `window.tooltip.anchor` | Tooltip side | tooltip | General | - | string | - | Tooltip | tooltip placement and timing |
| 106 | `window.tooltip.scale` | Tooltip scale | tooltip | General | - | number | - | Tooltip, Window_Frame | tooltip placement and timing |
| 107 | `window.tooltip.offsetX` | X offset | tooltip | General | - | number | - | Tooltip | tooltip placement and timing |
| 108 | `window.tooltip.offsetY` | Y offset | tooltip | General | - | number | - | Tooltip | tooltip placement and timing |
| 109 | `window.tooltip.hideInCombat` | Hide tooltips in combat | tooltip | General | - | bool | - | Tooltip | tooltip placement and timing |
| 110 | `window.tooltip.showSpells` | Show spell breakdown | tooltip | Contents | Breakdown | bool | - | Tooltip | tooltip content |
| 111 | `window.tooltip.maxSpells` | Maximum spells | tooltip | Contents | Breakdown | number | - | Tooltip | tooltip content |
| 112 | `window.tooltip.showTargets` | Show targets | tooltip | Contents | Breakdown | bool | - | Tooltip | tooltip content |
| 113 | `window.tooltip.maxTargets` | Maximum targets | tooltip | Contents | Breakdown | number | - | Tooltip | tooltip content |
| 114 | `window.text.deathTimeFormat` | Death timestamps | tooltip | Contents | Deaths | string | startsLine | DrillDown, Tooltip_Builders | Deaths tooltip AND drill-down death list |
| 115 | `window.tooltip.showDeathCaster` | Name the killer | tooltip | Contents | Deaths | bool | startsLine | Tooltip | tooltip content |
| 116 | `window.tooltip.showDeathSpell` | Name the killing spell | tooltip | Contents | Deaths | bool | - | Tooltip | tooltip content |
| 117 | `window.tooltip.showAllStatsOnName` | Show all statistics on name hover | tooltip | Contents | Player name | bool | - | Tooltip | tooltip content |
| 118 | `window.tooltip.barTexture` | Bar texture | tooltip | Bar | Fill | string | startsLine, disabledIf | Tooltip | tooltip look |
| 119 | `window.tooltip.barAlpha` | Bar opacity | tooltip | Bar | Fill | number | - | Tooltip | tooltip look |
| 120 | `window.tooltip.barColor` | Bar color | tooltip | Bar | Fill | color | startsLine | Tooltip | tooltip look |
| 121 | `window.tooltip.barColorMode` | Bar color mode | tooltip | Bar | Fill | string | - | Tooltip | tooltip look |
| 122 | `window.tooltip.barTextureFromSkin` | Use the skin's texture | tooltip | Bar | Fill | bool | startsLine | Tooltip | tooltip look |
| 123 | `window.tooltip.barColorFromSkin` | Use the skin's color | tooltip | Bar | Fill | bool | - | Tooltip | tooltip look |
| 124 | `window.tooltip.barSpacing` | Line spacing | tooltip | Bar | Fill | number | - | Tooltip | tooltip look |
| 125 | `window.tooltip.barBgColor` | Background color | tooltip | Bar | Background | color | startsLine | Tooltip | tooltip look |
| 126 | `window.tooltip.barBgColorMode` | Background color mode | tooltip | Bar | Background | string | - | Tooltip | tooltip look |
| 127 | `window.tooltip.barBgAlpha` | Background opacity | tooltip | Bar | Background | number | - | Tooltip | tooltip look |
| 128 | `window.tooltip.barBgColorFromSkin` | Use the skin's color | tooltip | Bar | Background | bool | - | Tooltip | tooltip look |
| 129 | `window.tooltip.barBorderStyle` | Border style | tooltip | Bar | Border | string | startsLine, disabledIf | Tooltip | tooltip look |
| 130 | `window.tooltip.barBorderSize` | Border thickness | tooltip | Bar | Border | number | disabledIf | Tooltip | tooltip look |
| 131 | `window.tooltip.barBorderColor` | Border color | tooltip | Bar | Border | color | startsLine | Tooltip | tooltip look |
| 132 | `window.tooltip.barBorderColorMode` | Border color mode | tooltip | Bar | Border | string | - | Tooltip | tooltip look |
| 133 | `window.tooltip.barBorderStyleFromSkin` | Use the skin's border | tooltip | Bar | Border | bool | startsLine | Tooltip | tooltip look |
| 134 | `window.tooltip.barBorderColorFromSkin` | Use the skin's color | tooltip | Bar | Border | bool | - | Tooltip | tooltip look |
| 135 | `window.tooltip.font` | Font | tooltip | Text | - | string | startsLine, disabledIf | Row, SkinSetup, Tooltip, Window, Window_Frame, Window_Header | tooltip look |
| 136 | `window.tooltip.fontSize` | Font size | tooltip | Text | - | number | - | Tooltip | tooltip look |
| 137 | `window.tooltip.textColor` | Font color | tooltip | Text | - | color | startsLine | Tooltip | tooltip look |
| 138 | `window.tooltip.colorMode` | Font color mode | tooltip | Text | - | string | - | Tooltip, Window_Header | tooltip look |
| 139 | `window.tooltip.fontOutline` | Font flags | tooltip | Text | - | string | - | Tooltip | tooltip look |
| 140 | `window.tooltip.fontShadow` | Font shadow | tooltip | Text | - | bool | disabledIf | Tooltip | tooltip look |
| 141 | `window.tooltip.fontFromSkin` | Use the skin's font | tooltip | Text | - | bool | startsLine | Tooltip | tooltip look |
| 142 | `window.tooltip.textColorFromSkin` | Use the skin's color | tooltip | Text | - | bool | - | Tooltip | tooltip look |
| 143 | `window.tooltip.fontShadowFromSkin` | Use the skin's shadow | tooltip | Text | - | bool | - | Tooltip | tooltip look |
| 144 | `window.visibility.dungeon` | Dungeons | visibility | Rules | Show in | bool | - | SimScenario, Visibility | decision: window shown or hidden |
| 145 | `window.visibility.raid` | Raids | visibility | Rules | Show in | bool | - | Roster, SimScenario, SimWorld, Visibility, WindowManager | decision: window shown or hidden |
| 146 | `window.visibility.arena` | Arenas | visibility | Rules | Show in | bool | - | Visibility | decision: window shown or hidden |
| 147 | `window.visibility.battleground` | Battlegrounds | visibility | Rules | Show in | bool | - | Visibility | decision: window shown or hidden |
| 148 | `window.visibility.delve` | Delves | visibility | Rules | Show in | bool | - | Visibility | decision: window shown or hidden |
| 149 | `window.visibility.scenario` | Scenarios | visibility | Rules | Show in | bool | - | Compat, Visibility | decision: window shown or hidden |
| 150 | `window.visibility.world` | Open world | visibility | Rules | Show in | bool | - | Sim, Visibility | decision: window shown or hidden |
| 151 | `window.visibility.hideWhenSolo` | Hide when solo | visibility | Rules | Hide when | bool | - | Visibility | decision: window shown or hidden |
| 152 | `window.visibility.hideInVehicle` | Hide in vehicles | visibility | Rules | Hide when | bool | - | Visibility | decision: window shown or hidden |
| 153 | `window.visibility.hideWhenMounted` | Hide when mounted | visibility | Rules | Hide when | bool | - | Visibility | decision: window shown or hidden |
| 154 | `window.visibility.hideWhenSkyriding` | Hide when skyriding | visibility | Rules | Hide when | bool | - | Visibility | decision: window shown or hidden |
| 155 | `window.visibility.hideOnTaxi` | Hide on flight paths | visibility | Rules | Hide when | bool | - | Visibility | decision: window shown or hidden |
| 156 | `window.visibility.hideInHousing` | Hide in player housing | visibility | Rules | Hide when | bool | - | Visibility | decision: window shown or hidden |
| 157 | `window.visibility.hideInPetBattle` | Hide in pet battles | visibility | Rules | Hide when | bool | - | Visibility | decision: window shown or hidden |
| 158 | `window.visibility.hideWhenDead` | Hide while dead | visibility | Rules | Hide when | bool | - | Visibility | decision: window shown or hidden |
| 159 | `window.visibility.hideInCombat` | Hide in combat | visibility | Rules | Combat | bool | - | Tooltip | decision: window shown or hidden |
| 160 | `window.visibility.hideOutOfCombat` | Hide out of combat | visibility | Rules | Combat | bool | - | (indirect) | decision: window shown or hidden |
| 161 | `window.columnHeader.font` | Font | columns | Column header | Text | string | startsLine, disabledIf | Row, SkinSetup, Tooltip, Window, Window_Frame, Window_Header | column header strip |
| 162 | `window.columnHeader.size` | Font size | columns | Column header | Text | number | - | (indirect) | column header strip |
| 163 | `window.columnHeader.color` | Font color | columns | Column header | Text | color | startsLine | (indirect) | column header strip |
| 164 | `window.columnHeader.colorMode` | Font color mode | columns | Column header | Text | string | - | Tooltip, Window_Header | column header strip |
| 165 | `window.columnHeader.outline` | Font flags | columns | Column header | Text | string | - | (indirect) | column header strip |
| 166 | `window.columnHeader.shadow` | Font shadow | columns | Column header | Text | bool | disabledIf | (indirect) | column header strip |
| 167 | `window.columnHeader.fontFromSkin` | Use the skin's font | columns | Column header | Text | bool | startsLine | Tooltip | column header strip |
| 168 | `window.columnHeader.colorFromSkin` | Use the skin's color | columns | Column header | Text | bool | - | SkinSetup, Window_Header | column header strip |
| 169 | `window.columnHeader.shadowFromSkin` | Use the skin's shadow | columns | Column header | Text | bool | - | (indirect) | column header strip |
| 170 | `window.columnHeader.bgColor` | Background color | columns | Column header | Background | color | startsLine | Window_Header | column header strip |
| 171 | `window.columnHeader.bgColorMode` | Background color mode | columns | Column header | Background | string | - | Window_Header | column header strip |
| 172 | `window.columnHeader.bgColorFromSkin` | Use the skin's color | columns | Column header | Background | bool | - | SkinSetup, Window_Header | column header strip |
| 173 | `enabled` | Enable Multi Meters | general | Master controls | - | bool | startsLine | Aggregator, Export, Export_Modal, HeaderControls, LauncherSetup, LifecycleSetup, Row, State, Window, WindowManager, Window_Frame | whole addon |
| 174 | `master.visibility` | General visibility | general | Master controls | - | string | - | MultiMeters, Sim, Visibility, WindowManager | decision: every window shown or hidden |
| 175 | `master.scale` | Master scale | general | Master controls | - | number | startsLine | Tooltip, Window_Frame | every window |
| 176 | `master.alpha` | Master opacity | general | Master controls | - | number | - | Window_Frame | every window |
| 177 | `master.locked` | Lock frame | general | Master controls | - | bool | startsLine, session | HeaderControls, Window_Placement | every window |
| 178 | `state.debugConsole` | Debug console | general | Master controls | - | bool | session | (indirect) | debug console window |
| 179 | `global.minimap.shown` | Minimap button | general | Master controls | - | bool | startsLine | MultiMeters, Window_Placement | minimap button |
| 180 | `state.testMode` | Test mode | general | Master controls | - | bool | session | LauncherSetup, Sim | every window (placeholder rows) |
| 181 | `state.sim` | Sim mode | general | Master controls | - | bool | startsLine, session | Window, Window_Frame | sim window and session |
| 182 | `data.mergePets` | Merge pets into their owner | general | Behavior | - | bool | - | Aggregator, Export | data source (aggregation, export) |
| 183 | `data.throttle` | Refresh interval | general | Behavior | - | number | - | Window, Window_Placement | refresh cadence of every window |
| 184 | `sim.stepDelay` | Simulation step delay (seconds) | general | Behavior | Simulator | number | - | Sim, SimScenario | simulator pace |
| 185 | `export.metric` | Metric | general | Export | - | string | hidden | Export_Modal | export window memory |
| 186 | `export.channel` | Default channel | general | Export | - | string | hidden | Export_Modal | export window memory |
| 187 | `export.whisperTo` | Whisper recipient | general | Export | - | string | hidden | Export_Modal | export window memory |
| 188 | `export.lines` | Chat lines | general | Export | - | number | hidden | Export_Modal | export window memory |
| 189 | `statColors.DamageDone` | Damage | general | Statistic colors | - | color | - | Export, SimWorld, Tooltip, Tooltip_Builders, Window, Window_Header | palette: bars, text, column header, tooltip |
| 190 | `statColors.HealingDone` | Healing | general | Statistic colors | - | color | - | SimWorld | palette: bars, text, column header, tooltip |
| 191 | `statColors.Absorbs` | Absorbs | general | Statistic colors | - | color | - | SimWorld | palette: bars, text, column header, tooltip |
| 192 | `statColors.Interrupts` | Interrupts | general | Statistic colors | - | color | - | SimWorld | palette: bars, text, column header, tooltip |
| 193 | `statColors.Dispels` | Dispels | general | Statistic colors | - | color | - | SimWorld | palette: bars, text, column header, tooltip |
| 194 | `statColors.DamageTaken` | Damage Taken | general | Statistic colors | - | color | - | SimWorld | palette: bars, text, column header, tooltip |
| 195 | `statColors.AvoidableDamageTaken` | Avoidable Damage | general | Statistic colors | - | color | - | Aggregator_Preview, SimWorld | palette: bars, text, column header, tooltip |
| 196 | `statColors.Deaths` | Deaths | general | Statistic colors | - | color | - | Aggregator_Preview, DrillDown, SimWorld, Tooltip_Builders | palette: bars, text, column header, tooltip |
| 197 | `skin.source` | Skin source | general | Appearance | - | string | skipRender | SkinSetup | every surface and the panel (skin) |
| 198 | `skin.skin` | Skin | general | Appearance | - | string | skipRender | HeaderControls, SkinSetup, Window_Frame, Window_Header | every surface and the panel (skin) |
| 199 | `skin.ignorePanel` | Ignore settings panel | general | Appearance | - | bool | skipRender | SkinSetup | every surface and the panel (skin) |
| 200 | `skin.ignoreFonts` | Ignore fonts | general | Appearance | - | bool | skipRender | SkinSetup | every surface and the panel (skin) |
| 201 | `skin.font` | Font | general | Appearance | - | string | skipRender | Row, SkinSetup, Tooltip, Window, Window_Frame, Window_Header | every surface and the panel (skin) |
| 202 | `skin.texture` | Texture | general | Appearance | - | string | skipRender | Row, SkinSetup | every surface and the panel (skin) |
| 203 | `skin.outline` | Font outline | general | Appearance | - | string | skipRender | SkinSetup | every surface and the panel (skin) |
| 204 | `skin.pickerSeen` | Skin picker seen | general | Appearance | - | bool | skipRender | SkinSetup | first-run skin picker memory |
| 205 | `window.columns` | Columns | columns | Columns | - | (array) | hidden | Aggregator, Tooltip_Builders, WindowManager | data: which statistics are columns |

Rows 54 to 59 (`hidden`) are the window's own header-control state (minimize, session, pinned
segment, sort) kept in the schema for `/mm list` and resets; `rowsForPage` drops `hidden` rows
(`settings/OptionsSetup.lua:188-195`), so no tab draws them and no page Defaults reaches them. Rows
185 to 188 (`export.*`) are the same shape on General. Row 205 (`window.columns`) is the column
array the Columns block editor writes.

### Rows per tab, as drawn

| Page / entry | Tabs (rows) |
|---|---|
| General page | Master controls (9 and the composer's Reset position / Reset all settings pair), Behavior (3), Statistic colors (8 and a note), Skin (host tab over the 8 `skipRender` Appearance rows), Keybindings (host tab) |
| Windows > General | General (bespoke: Window name, Duplicate window, Delete window, *Copy settings from*) |
| Windows > Frame | Size and position (8), Quick style (6), Background and border (6), Rows (10) |
| Windows > Header | Title bar (4), Title text (10), Controls (16 drawn and 6 `hidden`) |
| Windows > Bars | Bar (19), Text (14), Icons (4) |
| Windows > Tooltip | General (5), Contents (8), Bar (17), Text (9) |
| Windows > Visibility | Rules (17) |
| Windows > Columns | Columns (bespoke block editor over `window.columns`), Column header (12) |
| Profiles | AceDBOptions, untabbed (`options-ui-§13` exemption) |

Three sub-pages (General, Windows, Profiles), below `options-ui-§4`'s five. The Windows page's
largest strip is four tabs, inside `options-ui-§13`'s six for a railed page.

### Library drop-ins and where they take their words

| Drop-in | Where | `page` / `group` / words from |
|---|---|---|
| `MasterControls` composer | General > Master controls | `page = "general"`, `group = L["Master controls"]` passed by the host; labels and tooltips the composer's, host sentences through `notes` and `resetPositionTooltip` (`settings/Schema_Compose.lua:544-620`). The closing button pair is the composer's `afterGroup` hook, forwarded by `afterMaster` (`settings/General.lua:209-212`). |
| `FontGroup` | Header > Title text; Bars > Text > Style; Tooltip > Text; Columns > Column header > Text | host `page`, `group`, `subgroup`; canonical labels; host tooltips through `dress()` |
| `BarGroup` | Bars > Bar > Fill; Tooltip > Bar > Fill | as above; `labels` passed but equal to the canonical ones (`settings/Schema_Compose.lua:881-883`, `:1077-1079`) |
| `BorderGroup` | Frame > Background and border > Border; Bars > Bar > Border; Tooltip > Bar > Border | as above; `labels` override *Border thickness (px)* to *Border thickness* (`settings/Schema_Compose.lua:800`, `:982`, `:1159`) |
| `ColorPair` | Frame > Background and border > Background; Bars > Bar > Background; Tooltip > Bar > Background; Columns > Column header > Background | as above |
| `O.AppearanceTab` (Skin tab) | General, keyed `NS.SKIN_TAB` (`Appearance`) | the library's rows and words; the host's `get` / `set` seam (`settings/General.lua:264-267`) |
| `O.KeybindingsTab` | General, last | the library's words; rows from `NS.BINDINGS` (`settings/General.lua:268`) |
| `O.PageBanner` | Windows band | the Active window picker and *New window* in the `action` slot (`settings/Windows.lua:246-260`) |
| `O.NavRail` | Windows | entries from `NS.RegisterWindowSection`, order `SECTION_ORDER` (`settings/OptionsSetup.lua:115-128`) |

### Host tabs and hooks

- **General page:** `RenderTabbedSchema(c, "general", { [Master controls] = afterMaster,
  [Statistic colors] = afterStatColors }, nil, { tabs = { AppearanceTab, KeybindingsTab } })`
  (`settings/General.lua:259-272`). The Skin tab is keyed by the Appearance group, so it takes that
  group's slot, after Statistic colors; Keybindings has no `before`, so it lands last. The hidden
  Export group draws no tab. No `afterSubgroup`, no `beforeGroup`.
- **Windows > General and Windows > Columns** draw their own strips with `H.TabStrip`
  (`settings/Windows.lua:483-486`, `settings/Columns.lua:317-333`); Column header renders through
  `H.RenderRows(..., { noHeadings = true })` (`settings/Columns.lua:338`).
- **Frame, Header, Bars, Tooltip, Visibility** are one `H.RenderTabbedSchema(ctx, key)` each, with
  no hooks: a row move touches no entry file.
- **`beforeClear`:** none. The Windows page's renderer cancels the reorder controller before it
  clears the scroll (`NS.CancelReorder`, `Helpers.RenderWindowPage`).
- **Defaults tooltips:** General: *Restore the settings on this page to their shipped values. Key
  bindings are not changed.* (`settings/General.lua:196-197`). Windows: the railed sentence, then the
  Columns and General clauses (`settings/Windows.lua:508`).
- **Library-optional registration:** every Windows entry registers through `NS.RegisterWindowSection`
  above the library fork (`settings/OptionsSetup.lua:125`), so no host row hides behind an
  `if Library then`. Profiles opts out when AceDBOptions, AceConfig or AceGUI is missing
  (`settings/Profiles.lua:61-76`); it holds no host rows.

### Duplicates

None. Each setting is drawn once. The pairs that look alike are different settings, and each is
already ruled: *Lock frame* (General) over *Lock window* (Frame) is the ratified `options-ui-§15`
register row; *Hide tooltips in combat* (Tooltip > General) and *Hide in combat* (Visibility >
Rules > Combat) govern different surfaces and say so in their labels; the broadcast rows on Frame >
Quick style write the per-surface rows and are read by nothing (`options-ui-§16`'s broadcast
exemption). The sort and session state the header controls write are `hidden` rows, never drawn.

### Location strings

`grep ' > ' locales/enUS.lua`: every location string names a tab that exists today, and each uses
`the General page > ...` because the Windows rail also has a General entry (`options-ui-§21`):
`locales/enUS.lua:143` (Statistic colors note: Windows > Bars > Bar, Windows > Bars > Text,
Windows > Columns > Column header), `:214`, `:218` (Window scale and Window opacity: the General
page > Master controls), `:244`, `:383` (Windows > Columns > Column header), `:429`, `:453`
(Windows > Bars > Bar), `:872`, `:874`, `:876` (Master controls notes: Windows > Visibility > Rules,
Windows > Frame > Size and position) and `:902` (Profiles > Reset Profile). None names a tab or
subsection this proposal renames. Dependent-row tails (*Needs ...*) were not re-audited here; no
proposed move puts a dependent row on a different tab from its parent.

## 1.2 The renderer's rules, read from `libs/LibKa0s/`

- **Tab order.** `partition` (`libs/LibKa0s/OptionsTabbed.lua:45-55`) buckets a page's rows by
  `group` in declaration order across every row `rowsForPage` returns; `collectTabs` (`:93-117`)
  draws one tab per bucket in that order, then the host tabs. So the **first row declared** for a
  page decides its first tab. The schema is one array built in `settings/Schema.lua` (from the
  composed blocks in `settings/Schema_Compose.lua`), then `settings/Schema_General.lua` and
  `settings/Schema_Skin.lua` append in TOC order, so a page's tab order is its rows' array order.
- **Host tabs.** A host tab keyed by an existing group takes that group's slot and may relabel it;
  any other host tab goes before the tab its `before` names, or last (`placeTab`, `:83-88`). The
  Skin tab rides the Appearance group's slot this way.
- **Subsection headings.** `startSubgroup` (`libs/LibKa0s/OptionsFlow.lua:107-112`) draws a heading
  when a row's `subgroup` differs from the last one drawn in its group, and `startGroup` (`:80-92`)
  resets that tracker at each group. A subgroup that returns after another subgroup draws its
  heading a second time, so each subgroup's rows must stay contiguous.
- **Rows with no `subgroup`** draw no heading and do not reset the tracker, which is how a master
  switch leads a tab unheaded. It is also how General > Behavior's first two rows end up unheaded
  above the *Simulator* heading (diagnosis D-1).
- **Hooks.** `afterSubgroup` fires after a subgroup's last row, before `afterGroup`; `afterGroup`
  fires after a group's last row (`endSubgroup` `:181-191`, `endGroup` `:165-171`). Both run
  outside the `if not row.skipRender` branch (`:370`, `:384-385`), so a `skipRender` last row still
  fires them. The only hooks in use are General's two `afterGroup` hooks, keyed by group name.
- **Defaults.** `O.RestoreDefaults(pageKey)` (`libs/LibKa0s/Options.lua:921-942`) writes every row
  `rowsForPage` returns, `skipRender` rows included and `hidden` rows excluded, through the host's
  `applyDefault`. A session-only row's default is written through its own `set`.

## 1.3 Diagnosis

Item 020 already fixed the big confusions this command looks for (mis-filed rows, split decisions,
duplicate controls, overloaded tabs), and the inventory confirms they stayed fixed. What is left is
small drift since then, plus rules standard v2.88.0 named after item 020 was laid out.

**D-1. General > Behavior: two setting rows sit unheaded above a heading.** *Merge pets into their
owner* and *Refresh interval* (`settings/Schema_General.lua:242-255`) carry no `subgroup`; *Simulation
step delay (seconds)* (`:257-266`) carries `subgroup = Simulator`. The tab covers two subjects
(meter data, the simulator) and draws a heading for only one of them, so the first two read as
unlabeled. `options-ui-§7`: a leading master switch is the only setting row that may sit unheaded,
and neither row is one.

**D-2. The General page's Defaults does more than its tooltip says.** The tooltip says *Restore the
settings on this page to their shipped values* (`settings/General.lua:196`). Measured headlessly:
after locking every window, `Helpers.RestoreDefaults("general")` left `WindowManager:IsLocked()`
false, because *Lock frame*'s default is `false` and its `set` writes **every window's own stored
lock** (Frame > Size and position > Lock window). It also put the Skin tab's rows back (`skin.outline`
set to `all` read `hud` afterwards), stops test mode and the simulator, and leaves the minimap row
alone (the `applyDefault` veto, `settings/OptionsSetup.lua:94-96` and `:170-173`). A player resetting the
statistic colors loses their window locks and their skin, with nothing on the button to warn them.
`options-ui-§13`: the page Defaults tooltip says what it resets; `options-ui-§14`: a row reset by
another page's Defaults is named in both tooltips.

**D-3. Header > "Title text" is named for its surface, not for what the tab styles.** The tab holds
the title's font block and alignment (`settings/Schema_Compose.lua:830-845`, `settings/Schema.lua:551-561`).
Bars and Tooltip call their text tabs *Text*; this one adds the surface's name. `options-ui-§16`
(MUST): a tab styling a surface's text is named *Text*.

**D-4. Windows > Columns > "Columns": the tab repeats its rail entry.** `settings/Columns.lua:305`
labels the block editor tab with the entry's own name, so the breadcrumb reads *Columns > Columns*.
`options-ui-§13`: under a rail, tabs are named for what they hold, not after the entry. The panel
already calls this list *Column list* in the Copy settings from filter.

**D-5. Two one-row subsections.** Header > Controls > *Size* holds only *Control size*
(`settings/Schema.lua:723-726`), and Tooltip > Contents > *Player name* holds only *Show all
statistics on name hover* (`settings/Schema.lua:1044-1046`). Neither heading tells the player
anything the label does not. `options-ui-§7`: a one-row subsection SHOULD merge into a neighbor.

**D-6. A companion is split from its parent.** Frame > Rows > Highlighting is declared Highlight
yourself, Use the skin's row marker, Highlight on mouseover, Alternating background, Use the skin's
row stripe (`settings/Schema.lua:416-447`), so it lays out as [Highlight yourself][Use the skin's
row marker] / [Highlight on mouseover][Alternating background] / [Use the skin's row stripe]: the
skin's stripe lands alone on the next line, under a different switch from the Alternating background
it sits beside in meaning (its tooltip says it shades rows even with Alternating background off,
`settings/Schema.lua:444-447`, which is why it belongs next to it).

**D-7. A host row interleaved inside a composed font block.** Bars > Text > Style declares its
`extra` rows as Text opacity, Use the skin's color, Use the skin's shadow
(`settings/Schema_Compose.lua:1032-1042`), so *Text opacity* pairs beside *Use the skin's font* and
splits the block's companions. Header, Tooltip and Column header put all three companions together.
`options-ui-§16`: rows of the addon's own follow the block, never interleaved.

**D-8. Two tabs built to match do not match.** Tooltip > Bar mirrors Bars > Bar by design (item 020,
MUL-L12), but its Background block reads [Background color][mode] / [Background opacity][Use the
skin's color] (`settings/Schema_Compose.lua:1121-1137`) where Bars > Bar > Background reads [Bar
background color][mode] / [Use the skin's color][Bar background opacity]. A player comparing the two
sees the companion change sides.

**D-9. A row reaches a second surface its tooltip does not name.** *Number format* (Bars > Text >
Content, `settings/Schema.lua:852-853`) also sets the tooltip's numbers: `modules/Tooltip.lua:421-426`
reads `window.text.numberFormat` so the tooltip "reads the same way its cells do". The tooltip says
only how large numbers are written. (*Death timestamps* already names both of its surfaces.)

**D-10. The size-and-position vocabulary.** Frame > Size and position uses *Geometry* and
*Placement* (`settings/Schema.lua:194-254`), item 020's names. Standard v2.88.0, ruled the same day
from the cross-addon pass, names that tab's subsections *Size*, *Position* and *Layer*, with *Frame
strata* under *Layer* (`options-ui-§16`, SHOULD). Bars > Text > *Style* and Columns > Column header >
*Text* head a font block where the same bullet's block order calls it *Font*. Low stakes; it is the
collection's shared vocabulary.

**Checked and kept.**

- **Frame > Quick style** reaches every surface from the Frame entry. It is the one tab whose rows
  change other entries' surfaces, but it is named for what it does, its heading names the scope
  (`options-ui-§16`'s broadcast exemption), it sits second where item 020 put it (MUL-L03), and no
  single surface's entry is a better home. Its Defaults resets only the meta rows' stored values:
  `broadcast()` returns early while `NS.__restoring` is set (`settings/Schema_Compose.lua:176-177`).
- **Frame > Rows** (grid layout and highlighting) stays on Frame, where item 020 put it
  (MUL-L04/L05). *Highlighting* paints the row and *Grid* lays the window out; both are about the
  window's rows rather than one cell's bar.
- **Tooltip > General** is the entry's first tab and holds its basics, which `options-ui-§13` names
  *General* even under a rail.
- **Windows > Columns' Defaults** resets the column list with the Column header's cosmetics. The list
  is eight blocks and a drag, which is cheap to redo, and the tooltip already says so.
- **Page names, tab counts, the band, the rail, Keybindings, Skin, Master controls, Profiles and the
  landing page** all conform; nothing here changes them.

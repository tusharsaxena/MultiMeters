# Settings review 2027-01-01: inventory

The review step of `/dev-copilot:wow-settings` (coverage, layout, words) for Ka0s Multi Meters, run by
`/dev-copilot:wow-pre-release`. Read from the code, never from a screenshot.

- **Addon:** 2.2.0, branch `feat/2026-12-30-pre-release`, read at `4b03cfa`
- **Standard:** v2.154.0. Its `options-ui` file has not changed since the last review
- **Library:** LibKa0s v1.152.0, as vendored under `libs/LibKa0s/`; `LibKa0s forever: no`
- **Clients:** Retail only, so no row and no element below differs per client
- **Follows:** `docs/settings/2026-12-31-3/`, read at `84e046c`. What was done again: every row's label, section and tooltip
  was dumped from the running schema (215 rows, byte for byte the same dump), and the lines of addon code that set a look, a
  size, a timer or a named limit were searched at both commits (380 lines, no difference). Everything that changed in the
  addon's Lua between the two was read. Line numbers into changed files were checked. The marks and the *Read by* column are
  carried over
- **Asked for by players:** nothing new. Issue #8 (icon sets) stays open

## What changed since the last review

| Change | Commit | What it does to the panel |
|---|---|---|
| **Copy** with no source window picked says *Pick a source window first.* | `fd8fd0a` | none. A chat line; the picker and the button read as before |
| Test mode ends when the addon is turned back on during a fight | `a68ca82` | none. The tooltip of *Test mode* already says *Combat ends it* |
| The Insights and Export title bars name the addon | `4b03cfa` | none. The standard sets the text of a title bar, so it is not a player's choice |

## Text boxes on the settings pages

Checked against options-ui-§36. No page builds a save box, and nothing stores on leaving a box.

| Row | Where | How it stores | Result |
|---|---|---|---|
| `window.name`, *Window name* | `settings/Windows.lua:413` | AceGUI's EditBox, on Enter or Okay | passes |
| `export.whisperTo` | `settings/Schema_General.lua:318` | hidden: not drawn on a page | does not apply |
| `skin.font`, `skin.texture` | `settings/Schema_Skin.lua:73`, `:81` | `skipRender`: the library's Skin tab draws its own controls | does not apply |

## How the panel draws

Read from `libs/LibKa0s/Options*.lua` and this addon's `settings/`:

- A tab is one `group`, in declaration order. A `subgroup` draws a heading each time it changes; a row without one draws
  none.
- `hidden` rows stay out of the panel and reach `/mm get` and `/mm set` only. `skipRender` rows are drawn by a host tab.
- The library adds *Default: ...* to a tooltip when it is hovered (`OptionsDefaultLine.lua`): to every composed row, and to
  every row of this addon that the last pass of `settings/Schema_General.lua` stamps with `defaultAfter`.
- A row that needs another ends on *Needs ...* and grays out while it has no effect.
- Host tabs come from `opts.tabs`: **Skin** (`O.AppearanceTab`) and **Keybindings** (`O.KeybindingsTab`, last). The Columns
  entry and Windows > General draw their strip by hand (`H.TabStrip`).

## Settings rows

215 schema rows: 196 drawn, 19 not (header menus, the export window's memory, and the Skin tab, which the library draws).
**Read by** is carried over from the first run of the day: a search for the key outside the schema and the defaults, so it lists readers and is
not a call graph. Bare names are under `modules/`. `tests/test_defaults.lua` holds the rows' defaults to the AceDB defaults.

### Windows > General > Window

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.name` | string | Window name | 11 | Name shown in this picker and, optionally, in the window's own header. | Multi Meters | n/a | none | host | core/Compat.lua, core/DebugLogSetup.lua, core/Diagnostics.lua and 35 more | picker and title |

### Windows > Frame > Size and position

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Size | `window.frame.width` | number | Width (px) | 10 | Width of the window, in pixels. Default: 694 px. | 694 | 160 / 1400 / 10 | none | host | core/CoreSetup.lua, core/Diagnostics.lua, core/Diagnostics_Runtime.lua and 7 more | meter window |
| Size | `window.frame.height` | number | Height (px) | 11 | Height of the window, in pixels. Default: 228 px. | 228 | 60 / 900 / 10 | none | host | core/Diagnostics_Runtime.lua, Export.lua, Window.lua and 3 more | meter window |
| Size | `window.frame.scale` | number | Window scale | 12 | Scale of the whole window. Default: 1. Multiplied by Master scale on the General page > Master controls. | 1 | 0.5 / 2 / 0.05 | none | host | core/Diagnostics_Runtime.lua, Tooltip.lua, Window_Frame.lua | meter window |
| Size | `window.frame.alpha` | number | Window opacity | 14 | Opacity of the whole window. Default: 100%. Multiplied by Master opacity on the General page > Master controls. | 1 | 0 / 1 / 0.01 | none | host | core/Diagnostics.lua, Row.lua, Window_Frame.lua | meter window |
| Size | `window.frame.padding` | number | Padding (px) | 12 | Gap between the window's edge and the rows inside it, in pixels. Default: 6 px. | 6 | 0 / 32 / 1 | none | host | core/Diagnostics.lua, Tooltip_Lines.lua, Window.lua and 2 more | meter window |
| Position | `window.frame.locked` | bool | Lock this window | 16 | Stop this window being dragged or resized. Lock frame on the General page > Master controls does the same for every window at once. Default: off. | false | n/a | none | host | core/Diagnostics_Runtime.lua, HeaderControls.lua, Window.lua and 3 more | meter window |
| Position | `window.frame.clampToScreen` | bool | Keep on screen | 14 | Keep the window from being dragged off the edge of the screen. Default: on. | true | n/a | none | host | Window_Frame.lua | meter window |
| Layer | `window.frame.strata` | string | Frame strata | 12 | The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Dialog and above also cover confirmation dialogs, this addon's debug console and the Settings window, so a frame placed there can hide them. Default: Medium. | MEDIUM (Medium) | n/a | startsLine | host | Export.lua, Window_Frame.lua | meter window |

### Windows > Frame > Quick style

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| All surfaces | `window.colorMode` | string | Color mode (all surfaces) | 25 | Set the color mode of every bar and header in this window at once. Text colors are left alone — they sit on top of these surfaces and have to contrast with them. Each surface is still its own setting, so you can change one afterwards without changing the rest. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | nothing (write-only) | broadcast to six color modes |
| All surfaces | `window.barTexture` | string | Bar texture (all surfaces) | 26 | Set the bar texture for the grid and the tooltip at once. Each of them is still its own setting. | Ka0s Default | n/a | none | host | nothing (write-only) | broadcast to grid and tooltip |
| All surfaces | `window.font` | string | Font (all surfaces) | 19 | Set the font for the cell text, both header strips and the tooltip at once. Each of them is still its own setting. | Ka0s Prototype | n/a | none | host | nothing (write-only) | broadcast to four text surfaces |
| All surfaces | `window.fontOutline` | string | Font outline (all surfaces) | 27 | Set the font outline for the cell text, both header strips and the tooltip at once. Each of them is still its own setting. | @skin (From skin) | n/a | none | host | nothing (write-only) | broadcast to four text surfaces |
| All surfaces | `window.barTextureFromSkin` | bool | Use the skin's texture (all surfaces) | 37 | Turn Use the skin's texture on or off for the grid and the tooltip at once. Each of them is still its own setting. | true | n/a | none | host | nothing (write-only) | broadcast to grid and tooltip |
| All surfaces | `window.fontFromSkin` | bool | Use the skin's font (all surfaces) | 34 | Turn Use the skin's font on or off for the cell text, both header strips and the tooltip at once. Each of them is still its own setting. | true | n/a | none | host | nothing (write-only) | broadcast to four text surfaces |

### Windows > Frame > Background and border

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Background | `window.frame.backdropColor` | color | Background color | 16 | Color drawn behind the rows. Not read while the mode beside it is Skin. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 0.75 | n/a | startsLine | library composer | Window_Frame.lua | meter window |
| Background | `window.frame.backdropColorMode` | string | Background color mode | 21 | What colors the fill inside the window. Skin is the skin's own window fill. Class color is your own class. Default: Skin. | skin (Skin) | n/a | none | host | Window_Frame.lua | meter window |
| Border | `window.frame.borderStyle` | string | Border style | 12 | Border texture drawn around the window. Default: Blizzard Tooltip. Needs Border color mode set to Class color or Custom color. | Blizzard Tooltip | n/a | startsLine, disabledIf fn | library composer | Row_Border.lua, Tooltip.lua, Window_Frame.lua | meter window |
| Border | `window.frame.borderSize` | number | Border thickness (px) | 21 | Thickness of the window's border, in pixels. Default: 2 px. Needs Border color mode set to Class color or Custom color. | 2 | 0 / 32 / 1 | disabledIf fn | library composer | core/SkinSetup.lua, Tooltip_Lines.lua, Window_Frame.lua | meter window |
| Border | `window.frame.borderColor` | color | Border color | 12 | Color of the window border. Not read while the mode beside it is Skin. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Row_Border.lua, Tooltip_Lines.lua, Window_Frame.lua | meter window |
| Border | `window.frame.borderColorMode` | string | Border color mode | 17 | What draws the edge around the window. Skin is the skin's own edge, with its style, thickness and color. Class color is your own class. Default: Skin. | skin (Skin) | n/a | none | host | Row_Border.lua, Window_Frame.lua | meter window |

### Windows > Frame > Rows

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Grid | `window.rows.height` | number | Row height (px) | 15 | Height of one row, in pixels. The column header strip is as tall as a row. Default: 16 px. | 16 | 8 / 40 / 1 | none | host | core/Diagnostics_Runtime.lua, Export.lua, Window.lua and 3 more | meter rows |
| Grid | `window.rows.spacing` | number | Row spacing (px) | 16 | Gap between the rows, in pixels. Default: 1 px. | 1 | 0 / 10 / 1 | none | host | Tooltip.lua, Window.lua | meter rows |
| Grid | `window.rows.columnSpacing` | number | Column spacing (px) | 19 | Gap between the columns, in pixels. Default: 2 px. | 2 | 0 / 10 / 1 | none | host | Window.lua | grid geometry |
| Grid | `window.rows.maxRows` | number | Maximum rows (0 = as many as fit) | 33 | The most rows this window draws, up to 40. Default: 0. | 0 | 0 / 40 / 1 | none | host | Aggregator_Order.lua, Export.lua, Insights.lua and 2 more | which rows draw |
| Grid | `window.rows.growthDirection` | string | Growth direction | 16 | Whether rows stack downward from the header or upward from the bottom. Default: Down. | DOWN (Down) | n/a | none | host | Window.lua | meter rows |
| Grid | `window.rows.alwaysShowSelf` | bool | Always show yourself | 20 | Keep your own row visible even when it would fall outside the maximum row count. Default: on. | true | n/a | none | host | Aggregator_Order.lua | which rows draw |
| Highlighting | `window.rows.highlightSelf` | bool | Highlight yourself | 18 | Mark your own row so it stands out at a glance. Default: off. | false | n/a | none | host | Row.lua | meter rows |
| Highlighting | `window.rows.highlightSelfFromSkin` | bool | Use the skin's row marker | 25 | Mark your own row in a skin that draws a marker, even with Highlight yourself off. Ka0s Default draws none. Default: on. | true | n/a | none | host | Row.lua | meter rows |
| Highlighting | `window.rows.alternatingBackground` | bool | Alternating background | 22 | Shade every other row slightly so the grid is easier to read across. Sits behind each cell's bar background (Windows > Bars > Bar), so a strong tint there will hide it. Default: off. | false | n/a | none | host | Row.lua | meter rows |
| Highlighting | `window.rows.alternatingBackgroundFromSkin` | bool | Use the skin's row stripe | 25 | Shade every other row in a skin that draws a stripe, even with Alternating background off. Ka0s Default draws none. Default: on. | true | n/a | none | host | Row.lua | meter rows |
| Highlighting | `window.rows.mouseoverHighlight` | bool | Highlight on mouseover | 22 | Brighten the row under the cursor. Default: on. | true | n/a | none | host | Row.lua | meter rows |

### Windows > Header > Title bar

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.header.height` | number | Title bar height (px) | 21 | Height of the title bar, in pixels. Default: 26 px. | 26 | 8 / 48 / 1 | none | host | Window.lua, Window_Frame.lua, Window_Header.lua and 1 more | title bar |
| none | `window.header.bgColor` | color | Background color | 16 | Color drawn behind the title bar. The column header strip has its own, on Windows > Columns > Column header. Not read while Use the skin's background is on. | rgba 0.00 0.00 0.00 0.50 | n/a | startsLine | host | Window_Header.lua | title bar |
| none | `window.header.bgColorFromSkin` | bool | Use the skin's background | 25 | Draw the title bar in the skin's title bar color. Background color is kept but not read while this is on. Default: on. | true | n/a | none | host | Window_Header.lua | title bar |

### Windows > Header > Text

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.header.font` | string | Font | 4 | Font for the window's title and the fight name beside it. Default: the skin's font. | Ka0s Prototype | n/a | startsLine, disabledIf window.header.fontFromSkin | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | title bar |
| none | `window.header.size` | number | Font size | 9 | Height of the text, in points. Default: 12. | 12 | 6 / 32 / 1 | none | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | title bar |
| none | `window.header.color` | color | Font color | 10 | Color of the window's title and the fight name beside it. Not read while the mode beside it is Skin. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 0.82 0.00 1.00 | n/a | startsLine | library composer | Window_Header.lua | title bar |
| none | `window.header.colorMode` | string | Font color mode | 15 | What colors the window's title and the fight name beside it. Skin is the skin's title color. Class color is your own class. Default: Skin. | skin (Skin) | n/a | none | host | Window_Header.lua | title bar |
| none | `window.header.outline` | string | Font flags | 10 | Outline and monochrome flags applied to the text. From skin follows the Font outline on the Skin tab. Default: From skin. | @skin (From skin) | n/a | none | library composer | Window_Frame.lua, Window_Header.lua | title bar |
| none | `window.header.shadow` | bool | Font shadow | 11 | Draw a drop shadow behind the header text so it stays readable over a bright backdrop. Default: on. | true | n/a | disabledIf window.header.shadowFromSkin | library composer | Window_Header.lua | title bar |
| none | `window.header.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab. Default: on. | true | n/a | startsLine | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | title bar |
| none | `window.header.shadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the title in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on. | true | n/a | none | library composer | Window_Header.lua | title bar |
| none | `window.header.align` | string | Text alignment | 14 | Where the window's title and the fight name beside it sit in the title bar. Not read while Use the skin's alignment is on. Default: Left. | LEFT (Left) | n/a | startsLine, disabledIf window.header.alignFromSkin | host | Window_Header.lua | title bar |
| none | `window.header.alignFromSkin` | bool | Use the skin's alignment | 24 | Place the title where the skin places a title. Text alignment is kept but not read while this is on. Default: off. | false | n/a | none | host | Window_Header.lua | title bar |

### Windows > Header > Controls

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Shown | `window.frame.showSegmentText` | bool | Show fight name | 15 | Name the fight this window is showing, in the header to the left of the controls. Default: on. | true | n/a | none | host | core/Diagnostics.lua, Window_Header.lua | header controls |
| Shown | `window.frame.showExport` | bool | Show export | 11 | Export this window's segment to CSV or to chat. Default: on. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showReset` | bool | Show reset | 10 | Clear every recorded combat session. It asks first, because the game's own meter data goes too. Default: on. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showSegment` | bool | Show segment picker | 19 | Choose which fight this window shows. The fight name beside the buttons is turned on and off by Show fight name. Default: on. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showSettings` | bool | Show settings | 13 | Open this addon's settings at the window you clicked. Default: on. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showLock` | bool | Show lock | 9 | Lock or unlock the window for dragging. Default: on. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showMinimize` | bool | Show minimize | 13 | Collapse the window to its title bar and back. Default: on. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.closeButton` | bool | Show close | 10 | Draw a close button in the title bar. Default: on. | true | n/a | none | host | HeaderControls.lua, Insights_View.lua | header controls |
| Shown | `window.frame.minimized` | bool | Minimized | 9 | Collapsed to the title bar. The window's stored height is untouched, so expanding restores it exactly. | false | n/a | hidden | host | core/Diagnostics_Runtime.lua, HeaderControls.lua, Window_Header.lua and 2 more | meter window |
| Shown | `window.data.sessionType` | number | Session | 7 | Read the current pull, or the accumulated totals for the whole run. Chosen from the header's segment menu. | 0 | n/a | hidden | host | core/Compat.lua, core/Diagnostics.lua, core/Diagnostics_DeathRecap.lua and 17 more | the window's query (header menus) |
| Shown | `window.data.sessionID` | number | Pinned segment | 14 | A stored fight to read instead of the session, picked from the header's segment menu. 0 pins none. | 0 | n/a | hidden | host | core/Compat.lua, core/Diagnostics.lua, core/Diagnostics_DeathRecap.lua and 16 more | the window's query (header menus) |
| Shown | `window.data.sortColumn` | string | Sort column | 11 | Which column's numbers decide the row order. Chosen by clicking a column header. | DamageDone | n/a | hidden | host | core/Diagnostics_Identity.lua, Aggregator.lua, Aggregator_Identity.lua and 6 more | the window's query (header menus) |
| Shown | `window.data.sortMode` | string | Sort mode | 9 | How rows are ordered: by value, by name, in the game's order or in group order. The Player header chooses by name. | value | n/a | hidden | host | Aggregator.lua, Export.lua, Insights.lua and 1 more | the window's query (header menus) |
| Shown | `window.data.sortAscending` | bool | Sort ascending | 14 | Put the smallest numbers at the top. Clicking the sort column's header again flips it. | false | n/a | hidden | host | Aggregator.lua, Export.lua, Insights.lua and 1 more | the window's query (header menus) |
| Color | `window.frame.controlColor` | color | Control color | 13 | Color the header controls are drawn in. Not read while the mode beside it is Skin. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.70 0.70 0.72 1.00 | n/a | startsLine | host | HeaderControls.lua | header controls |
| Color | `window.frame.controlColorMode` | string | Control color mode | 18 | What colors the header controls at rest. Skin is the skin's icon color. Default: Skin. | skin (Skin) | n/a | none | host | HeaderControls.lua | header controls |
| Color | `window.frame.controlHoverColor` | color | Control hover color | 19 | Color the control under the pointer is drawn in. Not read while the mode beside it is Skin. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 0.82 0.00 1.00 | n/a | startsLine | host | HeaderControls.lua | header controls |
| Color | `window.frame.controlHoverColorMode` | string | Control hover color mode | 24 | What colors a header control while the pointer is over it. Skin is the skin's hover color. Default: Skin. | skin (Skin) | n/a | none | host | HeaderControls.lua | header controls |
| Size and opacity | `window.frame.controlSize` | number | Control size (px) | 17 | Size of each header control, in pixels. Default: 18 px. | 18 | 10 / 32 / 1 | startsLine | host | HeaderControls.lua | header controls |
| Size and opacity | `window.frame.hoverReveal` | bool | Reveal controls on hover | 24 | Fade every control except the one under the pointer. Off keeps them all visible. Default: off. | false | n/a | startsLine | host | HeaderControls.lua | header controls |
| Size and opacity | `window.frame.controlAlpha` | number | Control opacity | 15 | Opacity of the controls the pointer is not over. Default: 25%. Needs Reveal controls on hover. | 0.25 | 0 / 1 / 0.01 | startsLine, disabledIf fn | host | HeaderControls.lua | header controls |
| Size and opacity | `window.frame.controlHoverAlpha` | number | Control hover opacity | 21 | Opacity of the control under the pointer. With Reveal controls on hover off, every control is drawn at this. Default: 100%. | 1 | 0 / 1 / 0.01 | none | host | HeaderControls.lua | header controls |

### Windows > Bars > Bar

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Fill | `window.bars.texture` | string | Bar texture | 11 | LibSharedMedia statusbar texture used for every cell's bar. Default: the skin's texture. | Ka0s Default | n/a | startsLine, disabledIf window.bars.textureFromSkin | library composer | Row.lua | cell bars |
| Fill | `window.bars.alpha` | number | Bar opacity | 11 | Opacity of the filled part of each bar. Default: 100%. | 1 | 0 / 1 / 0.01 | none | library composer | Row.lua | cell bars |
| Fill | `window.bars.customColor` | color | Bar color | 9 | Fill color used when the color mode is set to Custom color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.35 0.55 0.85 1.00 | n/a | startsLine | library composer | Row.lua | cell bars |
| Fill | `window.bars.colorMode` | string | Bar color mode | 14 | Color bars by the player's class, by which statistic the column shows, or with one color everywhere. Default: Class color. Per-statistic colors are set on the General page > Statistic colors. | class (Class color) | n/a | none | host | Row.lua | cell bars |
| Fill | `window.bars.textureFromSkin` | bool | Use the skin's texture | 22 | Draw these bars in the skin's texture. The texture picker is kept but not read while this is on. Default: on. | true | n/a | startsLine | library composer | Row.lua | cell bars |
| Fill | `window.bars.customColorFromSkin` | bool | Use the skin's color | 20 | Draw the bars in the skin's bar fill color while the mode is Custom. The bar color is kept but not read while this is on. Default: off. | false | n/a | none | library composer | Row.lua | cell bars |
| Fill | `window.bars.fillDirection` | string | Fill direction | 14 | Which edge of the cell each bar grows from. Default: Left. | LEFT (Left) | n/a | none | library composer | Row.lua | cell bars |
| Fill | `window.bars.animate` | bool | Animate bar fills | 17 | Slide each bar to its new length between refreshes instead of jumping. It works in combat. Default: on. | true | n/a | none | library composer | Row.lua | cell bars |
| Fill | `window.bars.animateRank` | bool | Slide rows to new ranks | 23 | When the order changes, each row glides from its old place to its new one instead of jumping. In combat a row is followed by class and spec, so two players of the same class and spec do not slide. Watch it with /mm sim start ranks. Default: on. | true | n/a | none | library composer | Row_Anim.lua | cell bars |
| Fill | `window.bars.animateFade` | bool | Fade rows in and out | 20 | A player who joins the list fades in, and one who leaves it fades out. Watch it with /mm sim start ranks. Default: on. | true | n/a | none | library composer | Row_Anim.lua | cell bars |
| Fill | `window.bars.animatePulse` | bool | Flash changed values | 20 | Briefly light up a cell when its number changes. Out of combat only: in combat the game hides the numbers from addons, so nothing can tell that one changed. Watch it with /mm sim start ranks. Default: off. | false | n/a | none | library composer | Row_Anim.lua | cell bars |
| Background | `window.bars.bgColor` | color | Bar background color | 20 | Color drawn behind the unfilled part of each bar. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Row.lua | cell bars |
| Background | `window.bars.bgColorMode` | string | Bar background color mode | 25 | What colors the tint behind each bar. Class color works in combat too. Default: Class color. Per-statistic colors are set on the General page > Statistic colors. | class (Class color) | n/a | none | host | Row.lua | cell bars |
| Background | `window.bars.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the unfilled part in the skin's bar background color while the mode is Custom. The background color is kept but not read while this is on; the opacity stays yours. Default: off. | false | n/a | startsLine | library composer | Row.lua | cell bars |
| Background | `window.bars.bgAlpha` | number | Bar background opacity | 22 | Opacity of the unfilled part of each bar. Default: 15%. | 0.15 | 0 / 1 / 0.01 | none | library composer | Row.lua | cell bars |
| Border | `window.bars.border` | bool | Show border | 11 | Draw an outline around each bar. Default: off. | false | n/a | startsLine, disabledIf fn | library composer | Row.lua, Row_Border.lua | cell bars |
| Border | `window.bars.borderStyle` | string | Border style | 12 | Border texture drawn around each bar. None is a flat outline in the border color. Default: the skin's border. Needs Show border. | None | n/a | startsLine, disabledIf fn | library composer | Row_Border.lua | cell bars |
| Border | `window.bars.borderThickness` | number | Border thickness (px) | 21 | Thickness of the border around each bar, in pixels. Default: 1 px. Needs Show border. | 1 | 1 / 8 / 1 | disabledIf fn | library composer | Row_Border.lua | cell bars |
| Border | `window.bars.borderColor` | color | Border color | 12 | Color of the border around each bar. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Row_Border.lua | cell bars |
| Border | `window.bars.borderColorMode` | string | Border color mode | 17 | What colors the border around each bar. Class color is the class of the player in the row. Default: Custom color. | custom (Custom color) | n/a | none | host | Row_Border.lua | cell bars |
| Border | `window.bars.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. Both are kept but not read while this is on. Default: on. Needs Show border. | true | n/a | startsLine, disabledIf fn | library composer | Row_Border.lua | cell bars |
| Border | `window.bars.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw the outline in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on. Default: on. | true | n/a | none | library composer | Row_Border.lua | cell bars |

### Windows > Bars > Text

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Content | `window.text.leftSlot` | string | Left text | 9 | What to show on the left of each cell. The first smart value shows the per-second figure where the column has one, and the total elsewhere. The other shows both side by side. None leaves it empty. Default: Smart value (Per Second or Absolute). | smart (Smart value (Per Second or Absolute)) | n/a | none | host | Row.lua | cell text |
| Content | `window.text.rightSlot` | string | Right text | 10 | What to show on the right of each cell. Only Damage and Healing have a per-second figure, and a column without one shows nothing here. Default: None. | none (None) | n/a | none | host | Row.lua | cell text |
| Content | `window.text.numberFormat` | string | Number format | 13 | How large numbers are written, in the cells and in the tooltip. The three short forms differ in how many decimals they keep. Full writes every digit, without separators. Default: Abbreviated (12.4M). | abbreviated (Abbreviated (12.4M)) | n/a | none | host | Row.lua, Tooltip.lua | cell text |
| Content | `window.text.maxNameLength` | number | Maximum name length (0 = no limit) | 34 | The most characters of a player's name to show. The realm is never shown. Default: 15. | 15 | 0 / 40 / 1 | none | host | Row_NameCell.lua, Window.lua | cell text |
| Font | `window.text.font` | string | Font | 4 | Font used for every number in the grid. A monospace font such as JetBrains Mono keeps columns from shifting as the numbers change; the default matches the window header. Default: the skin's font. | Ka0s Prototype | n/a | startsLine, disabledIf window.text.fontFromSkin | library composer | core/DebugLogSetup.lua, core/Diagnostics.lua, core/SkinSetup.lua and 6 more | cell text |
| Font | `window.text.size` | number | Font size | 9 | Height of the text, in points. Default: 11. | 11 | 6 / 32 / 1 | none | library composer | core/CoreSetup.lua, core/Diagnostics.lua, core/Diagnostics_Runtime.lua and 14 more | cell text |
| Font | `window.text.color` | color | Font color | 10 | Color of the numbers and names. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 1.00 1.00 1.00 | n/a | startsLine | library composer | core/SkinSetup.lua, HeaderControls.lua, Insights_View.lua and 5 more | cell text |
| Font | `window.text.colorMode` | string | Font color mode | 15 | What colors the numbers and names. Class is the class of the row being drawn; Per-statistic is the color of the column each cell sits in. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Row.lua, Tooltip.lua, Tooltip_Lines.lua and 1 more | cell text |
| Font | `window.text.outline` | string | Font flags | 10 | Outline and monochrome flags applied to the text. From skin follows the Font outline on the Skin tab. Default: From skin. | @skin (From skin) | n/a | none | library composer | core/SkinSetup.lua, Row.lua, Window_Frame.lua and 1 more | cell text |
| Font | `window.text.shadow` | bool | Font shadow | 11 | Draw a drop shadow behind the text so it stays readable over a bright bar. Default: on. | true | n/a | disabledIf window.text.shadowFromSkin | library composer | core/SkinSetup.lua, Row.lua, Tooltip.lua and 2 more | cell text |
| Font | `window.text.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab. Default: on. | true | n/a | startsLine | library composer | core/SkinSetup.lua, Row.lua, Tooltip.lua and 3 more | cell text |
| Font | `window.text.colorFromSkin` | bool | Use the skin's color | 20 | Draw the numbers in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on. Default: on. | true | n/a | none | library composer | Row.lua, Window_Header.lua | cell text |
| Font | `window.text.shadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the numbers and names in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on. | true | n/a | none | library composer | core/SkinSetup.lua, Row.lua, Tooltip.lua and 2 more | cell text |
| Font | `window.text.alpha` | number | Text opacity | 12 | Opacity of the numbers and names. Default: 100%. | 1 | 0 / 1 / 0.01 | none | library composer | core/Diagnostics.lua, Row.lua, Window_Frame.lua | cell text |

### Windows > Bars > Icons

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.icons.showIcon` | bool | Show icon | 9 | Show one icon beside each player's name: their specialization where it is known, and their class where it is not. Default: on. | true | n/a | none | host | Row_NameCell.lua | name cell icon |
| none | `window.icons.position` | string | Icon position | 13 | Which side of the player's name the icon sits on. Default: Left. Needs Show icon. | LEFT (Left) | n/a | disabledIf fn | host | Row_NameCell.lua | name cell icon |
| none | `window.icons.borderFromSkin` | bool | Use the skin's icon border | 26 | Draw the skin's icon border around the icon. Off, the icon has no border. Default: on. Needs Show icon. | true | n/a | disabledIf fn | host | Row_NameCell.lua | name cell icon |
| none | `window.icons.size` | number | Icon size (px) | 14 | Size of the icon, in pixels. Default: 14 px. Needs Show icon. | 14 | 8 / 32 / 1 | disabledIf fn | host | Row.lua, Row_Border.lua, Row_NameCell.lua | name cell icon |

### Windows > Tooltip > General

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.tooltip.show` | bool | Show tooltips | 13 | Show a tooltip when you hover a cell or a name in this window. Default: on. | true | n/a | none | host | Tooltip.lua | meter tooltip |
| none | `window.tooltip.anchor` | string | Tooltip side | 12 | The tooltip opens beside the window, so it never covers the rows. Choose which side it tries first; with no room there it opens on the other side. Default: Beside the window. Needs Show tooltips. | BESIDE (Beside the window) | n/a | disabledIf fn | host | Tooltip.lua | meter tooltip |
| none | `window.tooltip.scale` | number | Tooltip scale | 13 | Scale of the tooltip. Other addons' tooltips and the game's are not changed. Default: 1. Needs Show tooltips. | 1 | 0.5 / 2 / 0.05 | disabledIf fn | host | Tooltip.lua | meter tooltip |
| none | `window.tooltip.offsetX` | number | X offset (px) | 13 | Horizontal offset from where the tooltip opens beside the window, in pixels. Positive is right, negative is left. It never moves over the window. Default: 0 px. Needs Show tooltips. | 0 | -400 / 400 / 1 | disabledIf fn | host | Tooltip.lua | meter tooltip |
| none | `window.tooltip.offsetY` | number | Y offset (px) | 13 | Vertical offset from where the tooltip opens beside the window, in pixels. Positive is up, negative is down. Default: 0 px. Needs Show tooltips. | 0 | -400 / 400 / 1 | disabledIf fn | host | Tooltip.lua | meter tooltip |
| none | `window.tooltip.hideInCombat` | bool | Hide tooltips in combat | 23 | Show no tooltips over the meter while you are in combat. Default: off. Needs Show tooltips. | false | n/a | disabledIf fn | host | Tooltip.lua | meter tooltip |

### Windows > Tooltip > Contents

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Breakdown | `window.tooltip.showSpells` | bool | Show spell breakdown | 20 | List the individual spells behind a cell's number when you hover it. Default: on. | true | n/a | none | host | Tooltip.lua, Tooltip_Builders.lua | meter tooltip |
| Breakdown | `window.tooltip.maxSpells` | number | Maximum spells (0 = all) | 24 | The most spells the breakdown lists. Default: 10. Needs Show spell breakdown. | 10 | 0 / 30 / 1 | disabledIf fn | host | Tooltip.lua | meter tooltip |
| Breakdown | `window.tooltip.showTargets` | bool | Show targets | 12 | On a Damage cell, list the enemies this player hit. Not available while you are in combat. Default: off. | false | n/a | none | host | Tooltip.lua, Tooltip_Builders.lua | meter tooltip |
| Breakdown | `window.tooltip.maxTargets` | number | Maximum targets | 15 | The most enemies the list shows. Default: 3. Needs Show targets. | 3 | 1 / 10 / 1 | disabledIf fn | host | Tooltip.lua, Tooltip_Builders.lua | meter tooltip |
| Breakdown | `window.tooltip.showAllStatsOnName` | bool | Show all statistics on name hover | 33 | Hovering a player's name shows every enabled statistic for that player at once. Default: on. | true | n/a | startsLine | host | Tooltip.lua, Tooltip_Builders.lua | meter tooltip |
| Deaths | `window.tooltip.maxDeaths` | number | Maximum deaths (0 = all) | 24 | The most deaths the Deaths tooltip lists. Default: 12. | 12 | 0 / 40 / 1 | startsLine | host | Tooltip.lua | meter tooltip |
| Deaths | `window.text.deathTimeFormat` | string | Death timestamps | 16 | How a death is labeled in the Deaths tooltip. Also used by the death list in the window's breakdown. Default: Time of day. | clock (Time of day) | n/a | startsLine | host | core/Diagnostics_DeathRecap.lua, DrillDown.lua, Tooltip_Builders.lua | Deaths tooltip and the breakdown |
| Deaths | `window.tooltip.showDeathCaster` | bool | Name the killer | 15 | Add whoever landed the killing blow to each line of the Deaths list. Left off a death with no caster to name, such as a fall or a fire. Default: on. | true | n/a | startsLine | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Deaths | `window.tooltip.showDeathSpell` | bool | Name the killing spell | 22 | Add the spell that landed the killing blow to each line of the Deaths list. A melee swing is named Melee; a spell the client cannot name is left off. Default: off. | false | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |

### Windows > Tooltip > Bar

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Fill | `window.tooltip.barTexture` | string | Bar texture | 11 | LibSharedMedia statusbar texture drawn behind each spell line. Default: the skin's texture. | Ka0s Default | n/a | startsLine, disabledIf window.tooltip.barTextureFromSkin | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barAlpha` | number | Bar opacity | 11 | Opacity of the filled part of each tooltip bar. Default: 85%. | 0.85 | 0 / 1 / 0.01 | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barColor` | color | Bar color | 9 | Color of the filled part, when the mode beside it is Custom. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.60 0.60 0.60 1.00 | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barColorMode` | string | Bar color mode | 14 | What colors the filled part of each tooltip bar. Class is the player you are hovering; Per-statistic is the color of the column the grid is sorted by. Default: Class color. Per-statistic colors are set on the General page > Statistic colors. | class (Class color) | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw these bars in the skin's texture. The texture picker is kept but not read while this is on. Default: on. | true | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barColorFromSkin` | bool | Use the skin's color | 20 | Draw the filled part in the skin's bar fill color while the mode is Custom, and for a row with no class. The bar color is kept but not read while this is on. Default: off. | false | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barSpacing` | number | Line spacing (px) | 17 | Gap between the tooltip's lines, in pixels. Default: 1 px. | 1 | 0 / 12 / 1 | none | library composer | Tooltip.lua | meter tooltip |
| Background | `window.tooltip.barBgColor` | color | Background color | 16 | Color of the unfilled part, when the mode beside it is Custom. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Background | `window.tooltip.barBgColorMode` | string | Background color mode | 21 | What colors the unfilled part of each tooltip bar. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Background | `window.tooltip.barBgColorFromSkin` | bool | Use the skin's color | 20 | Draw the unfilled part in the skin's bar background while the mode is Custom. The background color and opacity are kept but not read while this is on. Default: on. | true | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Background | `window.tooltip.barBgAlpha` | number | Background opacity | 18 | Opacity of the unfilled part of each tooltip bar. Default: 10%. | 0.1 | 0 / 1 / 0.01 | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderStyle` | string | Border style | 12 | Border texture drawn around each spell bar. Most border textures are made for windows and look heavy on a bar. Default: the skin's border. | None | n/a | startsLine, disabledIf fn | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderSize` | number | Border thickness (px) | 21 | Thickness of the border around each spell bar, in pixels. Default: 1 px. | 1 | 0 / 16 / 1 | disabledIf fn | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderColor` | color | Border color | 12 | Color of the border around each spell bar. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderColorMode` | string | Border color mode | 17 | What colors the border around each spell bar. Class is the player you are hovering. Default: Custom color. | custom (Custom color) | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. Both are kept but not read while this is on. Default: on. | true | n/a | startsLine | library composer | Tooltip.lua | meter tooltip |
| Border | `window.tooltip.barBorderColorFromSkin` | bool | Use the skin's color | 20 | Draw the border in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on. Default: on. | true | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |

### Windows > Tooltip > Text

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.tooltip.font` | string | Font | 4 | Font used for the tooltip's spell names and numbers. Default: the skin's font. | Ka0s Prototype | n/a | startsLine, disabledIf window.tooltip.fontFromSkin | library composer | Tooltip.lua | meter tooltip |
| none | `window.tooltip.fontSize` | number | Font size | 9 | Height of the text, in points. Default: 12. | 12 | 6 / 32 / 1 | none | library composer | Tooltip.lua, Tooltip_Builders.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.textColor` | color | Font color | 10 | Color of the amount and percentage on each tooltip line. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 1.00 1.00 1.00 | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.colorMode` | string | Font color mode | 15 | What colors the tooltip's text. Class is the class of the player you are hovering; Per-statistic is the color of the column the grid is sorted by. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.fontOutline` | string | Font flags | 10 | Outline and monochrome flags applied to the tooltip text. From skin follows the Font outline on the Skin tab. Default: From skin. | @skin (From skin) | n/a | none | library composer | Tooltip.lua | meter tooltip |
| none | `window.tooltip.fontShadow` | bool | Font shadow | 11 | Draw a drop shadow behind the tooltip text so it stays readable over a bright bar. Default: off. | false | n/a | disabledIf window.tooltip.fontShadowFromSkin | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab. Default: on. | true | n/a | startsLine | library composer | Tooltip.lua | meter tooltip |
| none | `window.tooltip.textColorFromSkin` | bool | Use the skin's color | 20 | Draw the tooltip's text in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on. Default: on. | true | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the tooltip's text in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on. | true | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |

### Windows > Visibility > Rules

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Show in | `window.visibility.dungeon` | bool | Dungeons | 8 | Show this window in five-player dungeons, including Mythic+. Default: on. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.raid` | bool | Raids | 5 | Show this window in raid instances. Default: on. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.arena` | bool | Arenas | 6 | Show this window in arena matches. Default: on. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.battleground` | bool | Battlegrounds | 13 | Show this window in battlegrounds. Default: on. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.delve` | bool | Delves | 6 | Show this window inside delves. Default: on. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.scenario` | bool | Scenarios | 9 | Show this window in scenarios and follower dungeons. Delves have their own setting. Default: on. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.world` | bool | Open world | 10 | Show this window outside instances. Default: on. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideWhenSolo` | bool | Hide when solo | 14 | Hide the window whenever you are not in a party or raid. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideInVehicle` | bool | Hide in vehicles | 16 | Hide the window while you are controlling a vehicle. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideWhenMounted` | bool | Hide when mounted | 17 | Hide the window while you are mounted, including a druid's travel forms. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideWhenSkyriding` | bool | Hide when skyriding | 19 | Hide the window while you are on a skyriding mount, from the moment it can glide rather than once you are airborne. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideOnTaxi` | bool | Hide on flight paths | 20 | Hide the window while you are riding a flight path. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideInHousing` | bool | Hide in player housing | 22 | Hide the window while you are inside your house or on your plot. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideInPetBattle` | bool | Hide in pet battles | 19 | Hide the window while a pet battle is on screen. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideWhenDead` | bool | Hide while dead | 15 | Hide the window while you are dead or a ghost. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Combat | `window.visibility.hideInCombat` | bool | Hide in combat | 14 | Hide the window while you are fighting. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Combat | `window.visibility.hideOutOfCombat` | bool | Hide out of combat | 18 | Hide the window whenever you are not fighting. Default: off. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |

### Windows > Columns > Column header

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Font | `window.columnHeader.font` | string | Font | 4 | Font used for the column header strip above the rows. Default: the skin's font. | Ka0s Prototype | n/a | startsLine, disabledIf window.columnHeader.fontFromSkin | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | column header strip |
| Font | `window.columnHeader.size` | number | Font size | 9 | Height of the text, in points. Default: 11. | 11 | 6 / 32 / 1 | none | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | column header strip |
| Font | `window.columnHeader.color` | color | Font color | 10 | Color of the column header labels. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 0.82 0.00 1.00 | n/a | startsLine | library composer | Window_Header.lua | column header strip |
| Font | `window.columnHeader.colorMode` | string | Font color mode | 15 | What colors the column labels. Per-statistic draws each label in its own column's color. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Window_Header.lua | column header strip |
| Font | `window.columnHeader.outline` | string | Font flags | 10 | Outline and monochrome flags applied to the column headers. From skin follows the Font outline on the Skin tab. Default: From skin. | @skin (From skin) | n/a | none | library composer | Window_Frame.lua, Window_Header.lua | column header strip |
| Font | `window.columnHeader.shadow` | bool | Font shadow | 11 | Draw a drop shadow behind the column labels so they stay readable over a bright backdrop. Default: off. | false | n/a | disabledIf window.columnHeader.shadowFromSkin | library composer | Window_Header.lua | column header strip |
| Font | `window.columnHeader.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab. Default: on. | true | n/a | startsLine | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | column header strip |
| Font | `window.columnHeader.colorFromSkin` | bool | Use the skin's color | 20 | Draw the column labels in the skin's HUD label color while the mode is Custom. The font color is kept but not read while this is on. Default: on. | true | n/a | none | library composer | Window_Header.lua | column header strip |
| Font | `window.columnHeader.shadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the column labels in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on. | true | n/a | none | library composer | Window_Header.lua | column header strip |
| Background | `window.columnHeader.bgColor` | color | Background color | 16 | Color drawn behind the column header strip. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 0.00 | n/a | startsLine | library composer | Window_Header.lua | column header strip |
| Background | `window.columnHeader.bgColorMode` | string | Background color mode | 21 | What colors the strip behind the column labels. Per-statistic tints the strip behind each label in its own column's color. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Window_Header.lua | column header strip |
| Background | `window.columnHeader.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the strip in the skin's list header color while the mode is Custom. The background color is kept but not read while this is on. Default: on. | true | n/a | none | library composer | Window_Header.lua | column header strip |

### General > Master controls

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `enabled` | bool | Enable Multi Meters | 19 | Turn the addon off without unloading it. When off, every event it registered is unregistered and every timer is canceled, not merely ignored. Default: on. | true | n/a | startsLine | library composer | core/Diagnostics.lua, core/Diagnostics_Runtime.lua, core/LifecycleSetup.lua and 6 more | the whole addon |
| none | `master.visibility` | string | General visibility | 18 | When this addon's display is shown at all. It is read above each window's own Windows > Visibility > Rules, and Test mode still forces a window on. Default: Always. | always (Always) | n/a | none | library composer | core/Diagnostics.lua, core/Diagnostics_Runtime.lua, core/MultiMeters.lua and 4 more | every meter window |
| none | `master.scale` | number | Master scale | 12 | Scales the whole addon's display. It multiplies into each window's own Window scale under Windows > Frame > Size and position. Default: 1. | 1 | 0.5 / 2 / 0.05 | startsLine | library composer | core/Diagnostics_Runtime.lua, Tooltip.lua, Window_Frame.lua | every meter window |
| none | `master.alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. It multiplies into each window's own Window opacity under Windows > Frame > Size and position. Default: 100%. | 1 | 0 / 1 / 0.05 | none | library composer | core/Diagnostics.lua, Row.lua, Window_Frame.lua | every meter window |
| none | `master.locked` | bool | Lock frame | 10 | Stop the frame being dragged or resized. It locks or unlocks every window at once, the same as /mm lock, and reads ticked only while every window is locked. Default: off. | false | n/a | startsLine, sessionOnly | library composer | core/Diagnostics_Runtime.lua, HeaderControls.lua, Window.lua and 3 more | every meter window |
| none | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. It does not turn debug logging on. Default: off. | false | n/a | sessionOnly | library composer | the library | session tools |
| none | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. Account-wide: shared by every profile. Default: on. | true | n/a | startsLine | library composer | core/Diagnostics.lua, core/Diagnostics_DeathRecap.lua, core/Diagnostics_Feign.lua and 8 more | minimap button |
| none | `state.testMode` | bool | Test mode | 9 | Show placeholder content, so the display can be seen and placed without waiting for the real thing. Combat ends it, and /mm test does the same. Default: off. | false | n/a | sessionOnly | library composer | core/Diagnostics.lua, core/Diagnostics_Runtime.lua, core/LauncherSetup.lua and 13 more | session tools |
| none | `state.sim` | bool | Sim mode | 8 | Run the addon's simulation, the same as its sim slash command, so the display plays scripted data. Untick it to stop the simulation. Session state: a reload ends it. Ticking it is /mm sim and opens the sim panel; combat, a group, an instance or a reload ends a fight. Default: off. | false | n/a | startsLine, sessionOnly | library composer | core/Diagnostics.lua, core/Diagnostics_Runtime.lua, core/SimSetup.lua and 8 more | session tools |

### General > Behavior

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Meter data | `data.mergePets` | bool | Merge pets into their owner | 27 | Add a pet's numbers to its owner's row instead of giving the pet a row of its own. In combat the game hides the numbers, so a merged pet's part is missing until the fight ends. Default: off. | false | n/a | none | host | core/Diagnostics_Runtime.lua, Aggregator.lua, Export.lua and 1 more | which rows draw |
| Meter data | `data.throttle` | number | Refresh interval (seconds) | 26 | How often the windows redraw, in seconds. Lower follows the fight more closely and costs more. Default: 0.25 seconds. | 0.25 | 0.05 / 2 / 0.05 | none | host | Row_Anim.lua, Window.lua, Window_Lifecycle.lua and 2 more | refresh pace |
| Simulator | `sim.stepDelay` | number | Simulation step delay (seconds) | 31 | Paces /mm sim: how long the simulator waits between two steps, in seconds. A change takes effect from the next step. Default: 1 second. | 1 | 0.5 / 10 / 0.5 | none | host | Sim.lua | the simulator |

### General > Export

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `export.metric` | string | Metric | 6 | Which statistic Print to Chat ranks by. Opening the export from a window picks that window's sort column. | DamageDone | n/a | hidden | host | Export.lua | Print to Chat (the export window) |
| none | `export.channel` | string | Default channel | 15 | Where 'Print to Chat' sends its lines. Self only prints to your own chat frame and sends nothing to the group, which is why it is the default: a misclick cannot reach a raid. | SELF (Self only) | n/a | hidden | host | core/Constants.lua, Export.lua | Print to Chat (the export window) |
| none | `export.whisperTo` | string | Whisper recipient | 17 | Who to whisper when the channel is Whisper. Cross-realm names need the realm, as Name-Realm. |  | n/a | hidden | host | Export.lua | Print to Chat (the export window) |
| none | `export.lines` | number | Chat lines | 10 | How many ranked lines 'Print to Chat' sends, after the header line. The meter never holds more than 40 rows, so that is the ceiling. | 5 | 1 / 40 / 1 | hidden | host | core/DebugLogSetup.lua, Export.lua, WindowManager.lua and 1 more | Print to Chat (the export window) |

### General > Statistic colors

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `statColors.DamageDone` | color | Damage | 6 | Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list. | rgba 0.78 0.25 0.25 1.00 | n/a | none | host | `NS.StatColor` | every per-statistic color |
| none | `statColors.HealingDone` | color | Healing | 7 | Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list. | rgba 0.25 0.70 0.35 1.00 | n/a | none | host | `NS.StatColor` | every per-statistic color |
| none | `statColors.Absorbs` | color | Absorbs | 7 | Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list. | rgba 0.45 0.65 0.80 1.00 | n/a | none | host | `NS.StatColor` | every per-statistic color |
| none | `statColors.Interrupts` | color | Interrupts | 10 | Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list. | rgba 0.85 0.65 0.20 1.00 | n/a | none | host | `NS.StatColor` | every per-statistic color |
| none | `statColors.Dispels` | color | Dispels | 7 | Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list. | rgba 0.55 0.45 0.80 1.00 | n/a | none | host | `NS.StatColor` | every per-statistic color |
| none | `statColors.DamageTaken` | color | Damage Taken | 12 | Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list. | rgba 0.25 0.78 0.75 1.00 | n/a | none | host | `NS.StatColor` | every per-statistic color |
| none | `statColors.AvoidableDamageTaken` | color | Avoidable Damage | 16 | Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list. | rgba 0.80 0.45 0.15 1.00 | n/a | none | host | `NS.StatColor` | every per-statistic color |
| none | `statColors.Deaths` | color | Deaths | 6 | Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list. | rgba 0.92 0.25 0.68 1.00 | n/a | none | host | `NS.StatColor` | every per-statistic color |

### General > Window

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `general.fade` | bool | Fade windows and displays | 25 | Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once. Default: on. | true | n/a | none | library composer | Row_Anim.lua | window fades |
| none | `general.fadeIn` | number | Fade-in duration (s) | 20 | How long a window or display takes to fade in, in seconds. 0 shows it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | disabledIf fn | library composer | the library | window fades |
| none | `general.fadeOut` | number | Fade-out duration (s) | 21 | How long a window or display takes to fade out, in seconds. 0 hides it at once. Default: 0.2 seconds. | 0.2 | 0 / 1 / 0.05 | disabledIf fn | library composer | the library | window fades |
| none | `general.toolScale` | number | Tool window scale | 17 | Scales this addon's debug console, copy, export, simulator, performance and skin picker windows. Separate from Master scale. Default: 1. | 1 | 0.5 / 2 / 0.05 | none | library composer | the library | library tool windows |
| none | `insights.scale` | number | Insights window scale | 21 | Scale of the Insights window. Separate from Master scale. Default: 1. | 1 | 0.5 / 2 / 0.05 | none | host | Insights_View.lua | the Insights window |

### General > Appearance

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `skin.source` | string | Skin source | 11 | Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI. | ka0s (Ka0s skins) | n/a | skipRender | host | core/SkinSetup.lua, the library | every surface (the skin) |
| none | `skin.skin` | string | Skin | 4 | The Ka0s skin this addon wears. Changes every window and panel right away. | ka0s (Ka0s Default) | n/a | skipRender | host | core/SkinSetup.lua, the library | every surface (the skin) |
| none | `skin.ignorePanel` | bool | Ignore settings panel | 21 | Keep this addon's settings panel in the game's own look. Its windows still wear the skin. | true | n/a | skipRender | host | core/SkinSetup.lua, the library | every surface (the skin) |
| none | `skin.ignoreFonts` | bool | Ignore fonts | 12 | Keep every font in this addon as the game draws it. The skin still colors the text. | false | n/a | skipRender | host | core/SkinSetup.lua, the library | every surface (the skin) |
| none | `skin.font` | string | Font | 4 | The font this addon's text uses, over the skin's own. Empty keeps the skin's. |  | n/a | skipRender | host | core/SkinSetup.lua, the library | every surface (the skin) |
| none | `skin.texture` | string | Texture | 7 | The texture this addon's bars use, over the skin's own. Empty keeps the skin's. |  | n/a | skipRender | host | core/SkinSetup.lua, the library | every surface (the skin) |
| none | `skin.outline` | string | Font outline | 12 | Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere. | hud (HUD text only) | n/a | skipRender | host | core/SkinSetup.lua, the library | every surface (the skin) |
| none | `skin.pickerSeen` | bool | Skin picker seen | 16 | Whether the first-run skin picker was closed on this profile. | false | n/a | skipRender | host | core/SkinSetup.lua, the library | every surface (the skin) |

### Windows > Columns > Column list

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.columns` | list | Columns | 7 | none | the shipped column list | n/a | hidden | host | core/Diagnostics.lua, core/Diagnostics_Identity.lua, core/Diagnostics_Runtime.lua and 9 more | which columns draw |

## Host tabs and widgets

| Where | What | Kind | Note |
|---|---|---|---|
| General > Master controls | Reset position, Reset all settings | library | `settings/Schema_Compose.lua`, the composer's closing pair |
| General > Skin | Skin source, skins, font and texture, scope, copy | library | `settings/General.lua`; draws the eight `skipRender` rows |
| General > Keybindings | Toggle meter windows | library | stored by the game, so no Defaults button touches it; drawn once, on one page |
| General > Statistic colors | A note under the swatches | host widget | says where the colors are worn |
| General page | Defaults | library | its tooltip names the six tabs it restores and what else it does |
| Windows page | Active window picker, New window | host widget | the band above the rail |
| Windows > General | Window name, Duplicate window, Delete window… | host widget | `settings/Windows.lua`; the last opens a confirmation |
| Windows > General | Source window, Settings to copy, Copy | host widget | the *Copy settings from* block |
| Windows > Columns > Columns | The column editor | host widget | `settings/ColumnBlocks.lua`; writes `window.columns` |
| Windows page | Defaults | library | restores the entry selected on the rail, for the window in the band |
| Profiles | AceDBOptions' own page | Ace3 | no strip, as the standard allows |

## Density

| Tab | Sections | Rows per section | Rows |
|---|---|---|---|
| Windows > General > Window | 1 | no heading 1 | 1 |
| Windows > Frame > Size and position | 3 | Size 5, Position 2, Layer 1 | 8 |
| Windows > Frame > Quick style | 1 | All surfaces 6 | 6 |
| Windows > Frame > Background and border | 2 | Background 2, Border 4 | 6 |
| Windows > Frame > Rows | 2 | Grid 6, Highlighting 5 | 11 |
| Windows > Header > Title bar | 1 | no heading 3 | 3 |
| Windows > Header > Text | 1 | no heading 10 | 10 |
| Windows > Header > Controls | 3 | Shown 8, Color 4, Size and opacity 4 | 16 |
| Windows > Bars > Bar | 3 | Fill 11, Background 4, Border 7 | 22 |
| Windows > Bars > Text | 2 | Content 4, Font 10 | 14 |
| Windows > Bars > Icons | 1 | no heading 4 | 4 |
| Windows > Tooltip > General | 1 | no heading 6 | 6 |
| Windows > Tooltip > Contents | 2 | Breakdown 5, Deaths 4 | 9 |
| Windows > Tooltip > Bar | 3 | Fill 7, Background 4, Border 6 | 17 |
| Windows > Tooltip > Text | 1 | no heading 9 | 9 |
| Windows > Visibility > Rules | 3 | Show in 7, Hide when 8, Combat 2 | 17 |
| Windows > Columns > Column header | 2 | Font 9, Background 3 | 12 |
| General > Master controls | 1 | no heading 9 | 9 |
| General > Behavior | 2 | Meter data 2, Simulator 1 | 3 |
| General > Statistic colors | 1 | no heading 8 | 8 |
| General > Window | 1 | no heading 5 | 5 |

The fullest section holds 11 rows (at most 12) and no tab has more than 3 sections (at most 6). The longest label
is 37 characters (at most 40). No row uses `shownWhen`.

## Elements a player sees

Marks: `R:` a row, `T:` a skin token, `L:` a library field or composed row, `F` a row under *Fixed by design* in
`docs/settings-panel.md`, `n/a` cannot apply, `—` not covered and not registered. `hot` is read on a refresh, a hover or an update. Colors and textures the tests allow as literals are in
`tests/skin_facts.lua` (the `K` rows) and are not repeated.

| Surface | Element | Where | Value today | Kind | Mark | Hot |
|---|---|---|---|---|---|---|
| Meter window | Width, height | `modules/Window_Frame.lua` | profile | size | R:window.frame.width, .height | no |
| Meter window | Scale and opacity | `modules/Window_Frame.lua:529` | 1, 100%, times Master | size | R:window.frame.scale, .alpha, master.scale, master.alpha | no |
| Meter window | Position | `modules/WindowManager.lua` | a drag, saved per window | position | n/a (dragged; Reset position and /mm reset-positions restore it) | no |
| Meter window | Fill and edge | `modules/Window_Frame.lua:649` | the skin's | look | R:window.frame.backdrop*, .border*; T:win.bg, win.border* | no |
| Meter window | Padding, strata, clamp | `modules/Window_Frame.lua` | 6 px, Medium, on | position | R:window.frame.padding, .strata, .clampToScreen | no |
| Meter window | Resize grip | `modules/Window_Frame.lua` | drawn while unlocked | what shows | R:window.frame.locked | no |
| Meter window | Smallest window size | `modules/Window_Placement.lua:141` | name column plus 50 px a column | geometry | F | no |
| Title bar | Height, background, title font and color | `modules/Window_Header.lua` | 26 px, the skin's look | look, size | R:window.header.*; T:title.* | no |
| Title bar | Always drawn | `modules/Window_Header.lua` | on | what shows | F | no |
| Title bar | Fight name beside the title | `modules/Window_Header.lua` | shown | what shows | R:window.frame.showSegmentText | no |
| Title bar | Fight name's widest width | `modules/Window_Header.lua:75` | 220 px | geometry | F | no |
| Title bar | Fold marker's gap | `modules/Window_Header.lua:79` | 12 px | geometry | F | no |
| Header controls | Which show, size, color, opacity, reveal | `modules/HeaderControls.lua` | profile | look, what shows | R:window.frame.show*, .control*, .hoverReveal | hot |
| Header controls | Art size inside a button | `modules/HeaderControls.lua:131` | 0.72 of the button | geometry | F | no |
| Column header strip | Font, color, background | `modules/Window_Header.lua` | the skin's | look | R:window.columnHeader.*; T:hud.*, list.* | no |
| Column header strip | Always drawn | `modules/Window_Header.lua` | on | what shows | F | no |
| Column header strip | Height | `modules/Window.lua:113` | one row's height | size | F | no |
| Columns | Which show, and their order | `modules/Window.lua` | the shipped set | what shows | R:window.columns | no |
| Columns | Space between two columns | `modules/Window.lua` | 2 px | size | R:window.rows.columnSpacing | no |
| Columns | Narrowest column | `core/Constants.lua:258` | 50 px | geometry | F | no |
| Columns | Equal widths; the Player column follows the name length | `core/Constants.lua:438` | 118 px reference, 46 px floor, 9 px pad | geometry | F | no |
| Rows | Height, spacing, count, direction | `modules/Window.lua` | 16 px, 1 px, fits the window, down | size | R:window.rows.height, .spacing, .maxRows, .growthDirection | no |
| Rows | Most rows a window draws | `core/Constants.lua:644` | 40 | limit | F | no |
| Rows | Own-row pin, highlight, stripe, mouseover | `modules/Row.lua` | profile | what shows | R:window.rows.*; T:row.* | hot |
| Rows | Width of the own-row edge | `modules/Row.lua:1064` | 3 px | geometry | F | hot |
| Cells | Bar texture, color, opacity, background, border | `modules/Row.lua` | profile or the skin | look | R:window.bars.*; T:bar.* | hot |
| Cells | Text slots, format, font, color, opacity | `modules/Row_Cells.lua` | profile or the skin | look, what shows | R:window.text.*; T:hud.* | hot |
| Cells | Percent shown to one decimal | `modules/Format.lua:713` | 0.1% | what shows | F | hot |
| Name cell | Icon shown, side, size, border | `modules/Row_NameCell.lua` | on, left, 14 px, the skin's | what shows | R:window.icons.* | hot |
| Name cell | Which icon and which art | `modules/Row_NameCell.lua:414` | specialization, else class; the game's art | what shows | — (open issue #8) | hot |
| Row motion | Bar slide, rank slide, fade, flash | `modules/Row_Anim.lua` | on, on, on, off | what shows | R:window.bars.animate* | hot |
| Row motion | Length, share of a refresh, smallest slide, flash strength | `core/Constants.lua:657` | 0.2 s, 80%, 0.5 px, 30% | timing | F | hot |
| Meter tooltip | Side, scale, offsets, hidden in combat | `modules/Tooltip.lua:718` | beside, 1, 0, 0, off | position | R:window.tooltip.anchor, .scale, .offsetX, .offsetY, .hideInCombat | hot |
| Meter tooltip | Shown at all | `modules/Tooltip.lua` | on | what shows | R:window.tooltip.show, .hideInCombat | hot |
| Meter tooltip | Spell list and target list lengths | `modules/Tooltip_Builders.lua` | 10, 3 | limit | R:window.tooltip.maxSpells, .maxTargets | hot |
| Meter tooltip | Deaths list length | `modules/Tooltip.lua` | 12 | limit | R:window.tooltip.maxDeaths | hot |
| Meter tooltip | Bars, border, text | `modules/Tooltip_Lines.lua` | profile or the skin | look | R:window.tooltip.bar*, .font*, .textColor; T:bar.*, hud.* | hot |
| Meter tooltip | Icon and bar height | `modules/Tooltip.lua:112` | 14 px | geometry | F | hot |
| Meter tooltip | Name, spell and killer columns | `modules/Tooltip.lua:936` | 25, 22 and 16 characters | geometry | F | hot |
| Meter tooltip | Spells and enemies read per tooltip | `modules/Tooltip.lua:120` | 64 (enemies the same, modules/Targets.lua) | limit | F | hot |
| Export window | Metric, channel, recipient, lines | `modules/Export.lua` | remembered | what shows | R:export.* (hidden, set in the window) | no |
| Export window | Line choices offered | `modules/Export.lua:631` | 3, 5, 10, 20, 40 | limit | R:export.lines (/mm set takes 1 to 40) | no |
| Export window | Closes with the addon | `modules/Export.lua` | when the addon is turned off | what shows | R:enabled | no |
| Export window | Scale and fade | `modules/Export.lua` | 1, 0.2 s | size | R:general.toolScale, .fade* | no |
| Print to Chat | What a line carries | `modules/Export.lua:487` | rank, name, total, then per second and percent | what shows | F | no |
| Insights window | Size | `modules/Insights_View.lua:59` | 600 by 640 px | geometry | F | no |
| Insights window | Scale | `modules/Insights_View.lua` | 1 | size | R:insights.scale | no |
| Insights window | Settings and close marks | `modules/Insights_View.lua` | drawn, as on every window | what shows | L:LibKa0s-Skin-1.0 title band | no |
| Insights window | Position | `modules/Insights_View.lua:352` | centered at the first open of a session; can be dragged, not remembered | position | F | no |
| Insights window | Look | `modules/Insights_View.lua` | the skin's | look | T:win.*, title.*, hud.*; L:LibKa0s-Charts-1.0 | no |
| Insights window | Fade | `modules/Insights_View.lua` | 0.2 s | timing | R:general.fade* | no |
| Insights window | Cards in a line, padding, wheel step, cause column | `modules/Insights_View.lua:63` | 4, 10 px, 40 px, 150 px | geometry | F | no |
| Sim panel, debug console, perf panel, skin picker | Size and look | the library | 1 | size | L:LibKa0s-Skin-1.0; R:general.toolScale | no |
| Launcher | Minimap button, its tooltip and menu | `core/LauncherSetup.lua` | on | what shows | R:global.minimap.shown; L:LibKa0s-Launcher-1.0 | no |
| Strips | Test mode and sim strips | `modules/Window_Header.lua` | drawn while the mode runs | what shows | L:LibKa0s strip; R:state.testMode, state.sim | no |

## Knobs the addon decides by

| Knob | Where | Value today | Mark |
|---|---|---|---|
| Refresh interval | `core/MultiMeters.lua` | 0.25 s, 0.05 to 2 | R:data.throttle |
| Simulation step delay | `modules/Sim.lua` | 1 s | R:sim.stepDelay |
| Merge pets into owners | `modules/Aggregator_Order.lua` | off | R:data.mergePets |
| Show and hide rules (17) | `core/MultiMeters.lua` | by row | R:window.visibility.* |
| Settle time after mounting, dying or a zone change | `core/Constants.lua:619` | 0.5 s | F |
| Insights refresh delay | `modules/Insights_View.lua:69` | 0.2 s | F |
| Players remembered for names and roles | `modules/Roster.lua:200` | 160 | F |
| Spells listed in a breakdown | `modules/DrillDown.lua:126` | 40 | F |
| Wheel step in a meter window | `modules/Window_Frame.lua:203` | one row | F |
| Clicks on a row | `modules/Row.lua:545` | left opens the breakdown, right leaves it | F |
| First-run skin picker delay | `core/MultiMeters.lua:368` | 2 s, once | F |
| Key bindings | `core/LauncherSetup.lua:180` | none bound | L:LibKa0s-Options-1.0.KeybindingsTab |

Read and left out as internal, with no meaning for a player: the frame pool's growth step, the secret-value walk limit
(`core/Secrets.lua`), the diagnostics dump limit (`core/Diagnostics_DeathRecap.lua`), and zero-second timers.

Every `/mm` verb was read. None changes a display or a decision that has no row in the panel.

## Baseline

At `4b03cfa`: `lua tests/run.lua` 2952 passed, 0 failed, 1 skipped, serial and on 4 jobs; `luacheck` 0 warnings and 0 errors in
212 files. `tests/perf.lua` 56 checks, 0 over; `refresh20x7` 8 API calls and 297,226 bytes a pass, the same as in the last
review.

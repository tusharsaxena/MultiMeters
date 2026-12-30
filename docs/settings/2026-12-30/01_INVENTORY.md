# Settings review 2026-12-30: inventory

The review step of `/dev-copilot:wow-settings` (coverage, layout, words) for Ka0s Multi Meters, run by
`/dev-copilot:wow-pre-release`. Read-only on addon code: everything here is read from the code, never from a screenshot.

- **Addon:** 2.2.0, branch `feat/2026-12-30-pre-release`, read at `2485377`
- **Standard:** v2.153.1
- **Library:** LibKa0s v1.150.0, as vendored under `libs/LibKa0s/`; `LibKa0s forever: no`
- **Clients:** Retail only, so no row and no element below differs per client
- **Follows:** no earlier `docs/settings/` bundle. The panel's last arrangement is `docs/settings-rework/2026-12-09/`, whose
  rulings (Q1a, Q2c, Q3a, Q4a) are kept and not asked again
- **Asked for by players:** 8 open GitHub issues read; one touches this panel (#8, icon sets). The addon's CurseForge
  comments ask for no setting

## How the panel draws

Read from `libs/LibKa0s/Options*.lua` and this addon's `settings/`:

- A tab is one `group`, in declaration order. A `subgroup` draws a heading each time it changes; a row without one draws
  none.
- `hidden` rows stay out of the panel and reach `/mm get` and `/mm set` only. `skipRender` rows are drawn by a host tab.
- The library adds *Default: ...* to a composed row's tooltip when it is hovered (`OptionsDefaultLine.lua`). It adds
  nothing to a row this addon writes itself, so those need the sentence in their own text.
- Host tabs come from `opts.tabs`: **Skin** (`O.AppearanceTab`) and **Keybindings** (`O.KeybindingsTab`, last). The Columns
  entry and Windows > General draw their strip by hand (`H.TabStrip`).

## Settings rows

211 schema rows: 192 drawn, 19 not (header menus, the export window's memory, and the Skin tab, which the library draws).
**Read by** is a search for the key outside the schema and the defaults, so it lists readers and is not a call graph. Bare names are under `modules/`.
Every default agrees with the AceDB defaults; `window.columns` and `global.minimap.shown` declare theirs outside the row.

### Windows > General > Window

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.name` | string | Window name | 11 | Name shown in this picker and, optionally, in the window's own header. | Multi Meters | n/a | none | host | core/Compat.lua, core/DebugLogSetup.lua, core/Diagnostics.lua and 35 more | picker and title |

### Windows > Frame > Size and position

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Size | `window.frame.width` | number | Width (px) | 10 | Window width in pixels. | 694 | 160 / 1400 / 10 | none | host | core/CoreSetup.lua, core/Diagnostics.lua, core/Diagnostics_Runtime.lua and 7 more | meter window |
| Size | `window.frame.height` | number | Height (px) | 11 | Window height in pixels. | 228 | 60 / 900 / 10 | none | host | core/Diagnostics_Runtime.lua, Export.lua, Window.lua and 3 more | meter window |
| Size | `window.frame.scale` | number | Window scale | 12 | Scale multiplier applied to the whole window. Multiplied by Master scale on the General page > Master controls. | 1 | 0.5 / 2 / 0.05 | none | host | core/Diagnostics_Runtime.lua, Tooltip.lua, Window_Frame.lua | meter window |
| Size | `window.frame.alpha` | number | Window opacity | 14 | Overall opacity of the window. Multiplied by Master opacity on the General page > Master controls. | 1 | 0 / 1 / 0.01 | none | host | core/Diagnostics.lua, Row.lua, Window_Frame.lua | meter window |
| Size | `window.frame.padding` | number | Padding (px) | 12 | Gap in pixels between the window edge and the rows inside it. | 6 | 0 / 32 / 1 | none | host | core/Diagnostics.lua, Tooltip_Lines.lua, Window.lua and 2 more | meter window |
| Position | `window.frame.locked` | bool | Lock window | 11 | When unlocked you can drag the window to reposition it and drag its corner to resize. Nothing else changes — for placeholder rows use Test mode (the General page > Master controls). Lock frame there locks or unlocks every window at once. | false | n/a | none | host | core/Diagnostics_Runtime.lua, HeaderControls.lua, Window.lua and 3 more | meter window |
| Position | `window.frame.clampToScreen` | bool | Keep on screen | 14 | Prevent the window from being dragged off the edge of the screen. | true | n/a | none | host | Window_Frame.lua | meter window |
| Layer | `window.frame.strata` | string | Frame strata | 12 | The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Dialog and above also cover confirmation dialogs, this addon's debug console and the Settings window, so a frame placed there can hide them. | MEDIUM (Medium) | n/a | startsLine | host | Export.lua, Window_Frame.lua | meter window |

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
| Background | `window.frame.backdropColorMode` | string | Background color mode | 21 | What colors the fill inside the window. Skin is the skin's own window fill; Class color is your own -- a window is not about any one row. | skin (Skin) | n/a | none | host | Window_Frame.lua | meter window |
| Border | `window.frame.borderStyle` | string | Border style | 12 | LibSharedMedia border texture drawn around the window. Read only under Class or Custom color. Default: Blizzard Tooltip. | Blizzard Tooltip | n/a | startsLine | library composer | Row_Border.lua, Tooltip.lua, Window_Frame.lua | meter window |
| Border | `window.frame.borderSize` | number | Border thickness (px) | 21 | Border edge size in pixels. Read only under Class or Custom color. Default: 2 px. | 2 | 0 / 32 / 1 | none | library composer | core/SkinSetup.lua, Tooltip_Lines.lua, Window_Frame.lua | meter window |
| Border | `window.frame.borderColor` | color | Border color | 12 | Color of the window border. Not read while the mode beside it is Skin. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Row_Border.lua, Tooltip_Lines.lua, Window_Frame.lua | meter window |
| Border | `window.frame.borderColorMode` | string | Border color mode | 17 | What draws the edge around the window. Skin is the skin's own edge -- its style, thickness and color -- and the style and thickness above apply under Class or Custom color. Class color is your own. | skin (Skin) | n/a | none | host | Row_Border.lua, Window_Frame.lua | meter window |

### Windows > Frame > Rows

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Grid | `window.rows.height` | number | Row height (px) | 15 | Height of one row in pixels. | 16 | 8 / 40 / 1 | none | host | core/Diagnostics_Runtime.lua, Export.lua, Window.lua and 3 more | meter rows |
| Grid | `window.rows.spacing` | number | Row spacing (px) | 16 | Gap in pixels between adjacent rows. | 1 | 0 / 10 / 1 | none | host | Tooltip.lua, Window.lua | meter rows |
| Grid | `window.rows.maxRows` | number | Maximum rows | 12 | Largest number of rows to draw. Set to 0 to draw as many as the window has room for. | 0 | 0 / 40 / 1 | none | host | Aggregator_Order.lua, Export.lua, Insights.lua and 2 more | which rows draw |
| Grid | `window.rows.growthDirection` | string | Growth direction | 16 | Whether rows stack downward from the header or upward from the bottom. | DOWN (Down) | n/a | none | host | Window.lua | meter rows |
| Grid | `window.rows.alwaysShowSelf` | bool | Always show yourself | 20 | Keep your own row visible even when it would fall outside the maximum row count. | true | n/a | none | host | Aggregator_Order.lua | which rows draw |
| Highlighting | `window.rows.highlightSelf` | bool | Highlight yourself | 18 | Mark your own row so it stands out at a glance. | false | n/a | none | host | Row.lua | meter rows |
| Highlighting | `window.rows.highlightSelfFromSkin` | bool | Use the skin's row marker | 25 | Mark your own row in a skin that draws a marker, even with Highlight yourself off. Ka0s Default draws none. | true | n/a | none | host | Row.lua | meter rows |
| Highlighting | `window.rows.alternatingBackground` | bool | Alternating background | 22 | Shade every other row slightly so the grid is easier to read across. Sits behind each cell's bar background (Windows > Bars > Bar), so a strong tint there will hide it. | false | n/a | none | host | Row.lua | meter rows |
| Highlighting | `window.rows.alternatingBackgroundFromSkin` | bool | Use the skin's row stripe | 25 | Shade every other row in a skin that draws a stripe, even with Alternating background off. Ka0s Default draws none. | true | n/a | none | host | Row.lua | meter rows |
| Highlighting | `window.rows.mouseoverHighlight` | bool | Highlight on mouseover | 22 | Brighten the row under the cursor. | true | n/a | none | host | Row.lua | meter rows |

### Windows > Header > Title bar

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Layout | `window.header.height` | number | Title bar height (px) | 21 | Height of the title bar in pixels. | 26 | 8 / 48 / 1 | none | host | Window.lua, Window_Frame.lua, Window_Header.lua and 1 more | title bar |
| Background | `window.header.bgColor` | color | Title bar background | 20 | Color drawn behind the title bar. The column-header strip has its own, under Windows > Columns > Column header. Not read while Use the skin's background is on. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 0.50 | n/a | startsLine | host | Window_Header.lua | title bar |
| Background | `window.header.bgColorFromSkin` | bool | Use the skin's background | 25 | Draw the title bar in the skin's title bar color. The color above is kept but not read while this is on. | true | n/a | none | host | Window_Header.lua | title bar |

### Windows > Header > Text

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.header.font` | string | Font | 4 | Font for the window's title and the fight name beside it. Default: the skin's font. | Ka0s Prototype | n/a | startsLine, disabledIf window.header.fontFromSkin | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | title bar |
| none | `window.header.size` | number | Font size | 9 | Text size in pixels. Default: 12. | 12 | 6 / 32 / 1 | none | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | title bar |
| none | `window.header.color` | color | Font color | 10 | Color of the window's title and the fight name beside it. Not read while the mode beside it is Skin. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 0.82 0.00 1.00 | n/a | startsLine | library composer | Window_Header.lua | title bar |
| none | `window.header.colorMode` | string | Font color mode | 15 | What colors the window's title and the fight name beside it. Skin is the skin's title color; Class color is your own -- a window-wide strip has no other class it could mean. | skin (Skin) | n/a | none | host | Window_Header.lua | title bar |
| none | `window.header.outline` | string | Font flags | 10 | Outline and monochrome flags applied to the text. From skin follows the Font outline on the Skin tab. Default: From skin. | @skin (From skin) | n/a | none | library composer | Window_Frame.lua, Window_Header.lua | title bar |
| none | `window.header.shadow` | bool | Font shadow | 11 | Draw a drop shadow behind the header text so it stays readable over a bright backdrop. Default: on. | true | n/a | disabledIf window.header.shadowFromSkin | library composer | Window_Header.lua | title bar |
| none | `window.header.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab. Default: on. | true | n/a | startsLine | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | title bar |
| none | `window.header.shadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the title in the skin's text shadow. Draw shadow is kept but not read while this is on. | true | n/a | none | library composer | Window_Header.lua | title bar |
| none | `window.header.align` | string | Text alignment | 14 | Where the window's title and the fight name beside it sit horizontally. | LEFT (Left) | n/a | startsLine, disabledIf window.header.alignFromSkin | host | Window_Header.lua | title bar |
| none | `window.header.alignFromSkin` | bool | Use the skin's alignment | 24 | Place the title where the skin places a title. The alignment above is kept but not read while this is on. | false | n/a | none | host | Window_Header.lua | title bar |

### Windows > Header > Controls

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Shown | `window.frame.showSegmentText` | bool | Show fight name | 15 | Name the fight this window is showing, in the header to the left of the controls. | true | n/a | none | host | core/Diagnostics.lua, Window_Header.lua | header controls |
| Shown | `window.frame.showExport` | bool | Show export | 11 | Export this window's segment to CSV or to chat. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showReset` | bool | Show reset | 10 | Clear every recorded combat session. Asks first -- it wipes the game's own meter data too, not just this addon's. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showSegment` | bool | Show segment picker | 19 | Choose which fight this window shows. The fight name beside the buttons is turned on and off by Show fight name. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showSettings` | bool | Show settings | 13 | Open this addon's settings at the window you clicked. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showLock` | bool | Show lock | 9 | Lock or unlock the window for dragging. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.showMinimize` | bool | Show minimize | 13 | Collapse the window to its title bar and back. | true | n/a | none | host | HeaderControls.lua | header controls |
| Shown | `window.frame.closeButton` | bool | Show close | 10 | Draw a close button in the title bar. | true | n/a | none | host | HeaderControls.lua, Insights_View.lua | header controls |
| Shown | `window.frame.minimized` | bool | Minimized | 9 | Collapsed to the title bar. The window's stored height is untouched, so expanding restores it exactly. | false | n/a | hidden | host | core/Diagnostics_Runtime.lua, HeaderControls.lua, Window_Header.lua and 2 more | meter window |
| Shown | `window.data.sessionType` | number | Session | 7 | Read the current pull, or the accumulated totals for the whole run. Chosen from the header's segment menu. | 0 | n/a | hidden | host | core/Compat.lua, core/Diagnostics.lua, core/Diagnostics_DeathRecap.lua and 17 more | the window's query (header menus) |
| Shown | `window.data.sessionID` | number | Pinned segment | 14 | A stored fight to read instead of the session, picked from the header's segment menu. 0 pins none. | 0 | n/a | hidden | host | core/Compat.lua, core/Diagnostics.lua, core/Diagnostics_DeathRecap.lua and 16 more | the window's query (header menus) |
| Shown | `window.data.sortColumn` | string | Sort column | 11 | Which column's numbers decide the row order. Chosen by clicking a column header. | DamageDone | n/a | hidden | host | core/Diagnostics_Identity.lua, Aggregator.lua, Aggregator_Identity.lua and 6 more | the window's query (header menus) |
| Shown | `window.data.sortMode` | string | Sort mode | 9 | How rows are ordered: by value, by name, in the game's order or in group order. The Player header chooses by name. | value | n/a | hidden | host | Aggregator.lua, Export.lua, Insights.lua and 1 more | the window's query (header menus) |
| Shown | `window.data.sortAscending` | bool | Sort ascending | 14 | Put the smallest numbers at the top. Clicking the sort column's header again flips it. | false | n/a | hidden | host | Aggregator.lua, Export.lua, Insights.lua and 1 more | the window's query (header menus) |
| Color | `window.frame.controlColor` | color | Control color | 13 | Color the header controls are drawn in. Not read while the mode beside it is Skin. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.70 0.70 0.72 1.00 | n/a | startsLine | host | HeaderControls.lua | header controls |
| Color | `window.frame.controlColorMode` | string | Control color mode | 18 | What colors the header controls at rest. Skin is the skin's icon color. | skin (Skin) | n/a | none | host | HeaderControls.lua | header controls |
| Color | `window.frame.controlHoverColor` | color | Control hover color | 19 | Color the control under the pointer is drawn in. Not read while the mode beside it is Skin. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 0.82 0.00 1.00 | n/a | startsLine | host | HeaderControls.lua | header controls |
| Color | `window.frame.controlHoverColorMode` | string | Control hover color mode | 24 | What colors a header control while the pointer is over it. Skin is the skin's hover color. | skin (Skin) | n/a | none | host | HeaderControls.lua | header controls |
| Size and opacity | `window.frame.controlSize` | number | Control size (px) | 17 | How large each header control is drawn, in pixels. | 18 | 10 / 32 / 1 | startsLine | host | HeaderControls.lua | header controls |
| Size and opacity | `window.frame.hoverReveal` | bool | Reveal controls on hover | 24 | Fade every control except the one under the pointer. Off keeps them all visible. | false | n/a | startsLine | host | HeaderControls.lua | header controls |
| Size and opacity | `window.frame.controlAlpha` | number | Control opacity | 15 | How faint a control NOT under the pointer is drawn, while Reveal controls on hover is on. With the reveal off there is nothing faded and this is not read. | 0.25 | 0 / 1 / 0.01 | startsLine | host | HeaderControls.lua | header controls |
| Size and opacity | `window.frame.controlHoverAlpha` | number | Control hover opacity | 21 | How opaque the control under the pointer is drawn. With Reveal controls on hover off, every control sits at this. | 1 | 0 / 1 / 0.01 | none | host | HeaderControls.lua | header controls |

### Windows > Bars > Bar

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Fill | `window.bars.texture` | string | Bar texture | 11 | LibSharedMedia statusbar texture used for every cell's bar. Default: the skin's texture. | Ka0s Default | n/a | startsLine, disabledIf window.bars.textureFromSkin | library composer | Row.lua | cell bars |
| Fill | `window.bars.alpha` | number | Bar opacity | 11 | Opacity of the filled part of each bar. Default: 100%. | 1 | 0 / 1 / 0.01 | none | library composer | Row.lua | cell bars |
| Fill | `window.bars.customColor` | color | Bar color | 9 | Fill color used when the color mode is set to Custom color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.35 0.55 0.85 1.00 | n/a | startsLine | library composer | Row.lua | cell bars |
| Fill | `window.bars.colorMode` | string | Bar color mode | 14 | Color bars by the player's class, by which statistic the column shows, or with one color everywhere. Per-statistic colors are set on the General page > Statistic colors. | class (Class color) | n/a | none | host | Row.lua | cell bars |
| Fill | `window.bars.textureFromSkin` | bool | Use the skin's texture | 22 | Draw these bars in the skin's texture. The texture picker is kept but not read while this is on. Default: on. | true | n/a | startsLine | library composer | Row.lua | cell bars |
| Fill | `window.bars.customColorFromSkin` | bool | Use the skin's color | 20 | Draw the bars in the skin's bar fill color while the mode is Custom. The bar color is kept but not read while this is on. Default: off. | false | n/a | none | library composer | Row.lua | cell bars |
| Fill | `window.bars.fillDirection` | string | Fill direction | 14 | Which edge of the cell each bar grows from. | LEFT (Left) | n/a | none | library composer | Row.lua | cell bars |
| Fill | `window.bars.animate` | bool | Animate bar fills | 17 | Slide each bar to its new length between refreshes instead of jumping. The game draws the motion itself, so it works in combat and costs no extra updates. | true | n/a | none | library composer | Row.lua | cell bars |
| Fill | `window.bars.animateRank` | bool | Slide rows to new ranks | 23 | When the order changes, each row glides from its old place to its new one instead of jumping. In combat a row is followed by class and spec, so two players of the same class and spec do not slide. Watch it with /mm sim start ranks. | true | n/a | none | library composer | Row_Anim.lua | cell bars |
| Fill | `window.bars.animateFade` | bool | Fade rows in and out | 20 | A player who joins the list fades in, and one who leaves it fades out. Watch it with /mm sim start ranks. | true | n/a | none | library composer | Row_Anim.lua | cell bars |
| Fill | `window.bars.animatePulse` | bool | Flash changed values | 20 | Briefly light up a cell when its number changes. Out of combat only: in combat the game hides the numbers from addons, so nothing can tell that one changed. Watch it with /mm sim start ranks. | false | n/a | none | library composer | Row_Anim.lua | cell bars |
| Background | `window.bars.bgColor` | color | Bar background color | 20 | Color drawn behind the unfilled part of each bar. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Row.lua | cell bars |
| Background | `window.bars.bgColorMode` | string | Bar background color mode | 25 | What colors the tint behind each bar. Class is the default and keeps working mid-fight, because a class is never hidden the way a number is. Per-statistic colors are set on the General page > Statistic colors. | class (Class color) | n/a | none | host | Row.lua | cell bars |
| Background | `window.bars.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the unfilled part in the skin's bar background color while the mode is Custom. The background color is kept but not read while this is on; the opacity stays yours. Default: off. | false | n/a | startsLine | library composer | Row.lua | cell bars |
| Background | `window.bars.bgAlpha` | number | Bar background opacity | 22 | Opacity of the unfilled part of each bar. | 0.15 | 0 / 1 / 0.01 | none | library composer | Row.lua | cell bars |
| Border | `window.bars.border` | bool | Show border | 11 | Draw an outline around each bar. Default: off. | false | n/a | startsLine, disabledIf fn | library composer | Row.lua, Row_Border.lua | cell bars |
| Border | `window.bars.borderStyle` | string | Border style | 12 | Edge art drawn around each bar. None is a flat outline in the color below, which is what this setting has always drawn. Default: the skin's border. | None | n/a | startsLine, disabledIf fn | library composer | Row_Border.lua | cell bars |
| Border | `window.bars.borderThickness` | number | Border thickness (px) | 21 | How thick the outline around each bar is, in pixels. Default: 1 px. | 1 | 1 / 8 / 1 | disabledIf fn | library composer | Row_Border.lua | cell bars |
| Border | `window.bars.borderColor` | color | Border color | 12 | Color of the outline around each bar. It used to be the skin's own edge color, which no setting could reach. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Row_Border.lua | cell bars |
| Border | `window.bars.borderColorMode` | string | Border color mode | 17 | What colors the outline around each bar. Class is the class of the row being drawn. | custom (Custom color) | n/a | none | host | Row_Border.lua | cell bars |
| Border | `window.bars.borderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. Both are kept but not read while this is on. Default: on. | true | n/a | startsLine | library composer | Row_Border.lua | cell bars |
| Border | `window.bars.borderColorFromSkin` | bool | Use the skin's color | 20 | Draw the outline in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on. | true | n/a | none | library composer | Row_Border.lua | cell bars |

### Windows > Bars > Text

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Content | `window.text.leftSlot` | string | Left text | 9 | What to show on the left of each cell. The two smart values both follow the column: one shows the per-second figure where there is one and the absolute figure everywhere else, the other shows both side by side and falls back to the absolute alone. None means none: the cell is left empty. | smart (Smart value (Per Second or Absolute)) | n/a | none | host | Row.lua | cell text |
| Content | `window.text.rightSlot` | string | Right text | 10 | What to show on the right of each cell, beside the left figure. Per-second figures exist only for Damage and Healing; a column without one renders nothing rather than substituting its total. | none (None) | n/a | none | host | Row.lua | cell text |
| Content | `window.text.numberFormat` | string | Number format | 13 | How large numbers are written. The three abbreviated forms differ only in how many decimal places they keep; Full writes every digit. There is no thousands-separated form -- separating digits means reading them, and a meter value cannot be read while a pull is running. The tooltip's numbers use it too. | abbreviated (Abbreviated (12.4M)) | n/a | none | host | Row.lua, Tooltip.lua | cell text |
| Content | `window.text.maxNameLength` | number | Maximum name length (characters) | 32 | Truncate a name past this many characters. 0 shows the whole name. The realm is always stripped. | 15 | 0 / 40 / 1 | none | host | Row_NameCell.lua, Window.lua | cell text |
| Font | `window.text.font` | string | Font | 4 | Font used for every number in the grid. A monospace font such as JetBrains Mono keeps columns from shifting as the numbers change; the default matches the window header. Default: the skin's font. | Ka0s Prototype | n/a | startsLine, disabledIf window.text.fontFromSkin | library composer | core/DebugLogSetup.lua, core/Diagnostics.lua, core/SkinSetup.lua and 6 more | cell text |
| Font | `window.text.size` | number | Font size | 9 | Text size in pixels. Default: 11. | 11 | 6 / 32 / 1 | none | library composer | core/CoreSetup.lua, core/Diagnostics.lua, core/Diagnostics_Runtime.lua and 14 more | cell text |
| Font | `window.text.color` | color | Font color | 10 | Color of the numbers and names. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 1.00 1.00 1.00 | n/a | startsLine | library composer | core/SkinSetup.lua, HeaderControls.lua, Insights_View.lua and 5 more | cell text |
| Font | `window.text.colorMode` | string | Font color mode | 15 | What colors the numbers and names. Class is the class of the row being drawn; Per-statistic is the color of the column each cell sits in. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Row.lua, Tooltip.lua, Tooltip_Lines.lua and 1 more | cell text |
| Font | `window.text.outline` | string | Font flags | 10 | Outline and monochrome flags applied to the text. From skin follows the Font outline on the Skin tab. Default: From skin. | @skin (From skin) | n/a | none | library composer | core/SkinSetup.lua, Row.lua, Window_Frame.lua and 1 more | cell text |
| Font | `window.text.shadow` | bool | Font shadow | 11 | Draw a drop shadow behind the text so it stays readable over a bright bar. Default: on. | true | n/a | disabledIf window.text.shadowFromSkin | library composer | core/SkinSetup.lua, Row.lua, Tooltip.lua and 2 more | cell text |
| Font | `window.text.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab. Default: on. | true | n/a | startsLine | library composer | core/SkinSetup.lua, Row.lua, Tooltip.lua and 3 more | cell text |
| Font | `window.text.colorFromSkin` | bool | Use the skin's color | 20 | Draw the numbers in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on. | true | n/a | none | library composer | Row.lua, Window_Header.lua | cell text |
| Font | `window.text.shadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the numbers and names in the skin's text shadow. Draw shadow is kept but not read while this is on. | true | n/a | none | library composer | core/SkinSetup.lua, Row.lua, Tooltip.lua and 2 more | cell text |
| Font | `window.text.alpha` | number | Text opacity | 12 | Opacity of the numbers and names. | 1 | 0 / 1 / 0.01 | none | library composer | core/Diagnostics.lua, Row.lua, Window_Frame.lua | cell text |

### Windows > Bars > Icons

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.icons.showIcon` | bool | Show icon | 9 | Show one icon beside each player's name: their specialization where it is known, and their class where it is not. | true | n/a | none | host | Row_NameCell.lua | name cell icon |
| none | `window.icons.position` | string | Icon position | 13 | Which side of the player's name the icons sit on. | LEFT (Left) | n/a | none | host | Row_NameCell.lua | name cell icon |
| none | `window.icons.borderFromSkin` | bool | Use the skin's icon border | 26 | Draw the skin's icon border around the icon. Off, the icon has no border. | true | n/a | none | host | Row_NameCell.lua | name cell icon |
| none | `window.icons.size` | number | Icon size (px) | 14 | Size of the row icons in pixels. | 14 | 8 / 32 / 1 | none | host | Row.lua, Row_Border.lua, Row_NameCell.lua | name cell icon |

### Windows > Tooltip > General

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.tooltip.anchor` | string | Tooltip side | 12 | The tooltip opens beside the window, so it never covers the rows. Choose which side it tries first; with no room there it opens on the other side. | BESIDE (Beside the window) | n/a | none | host | Tooltip.lua | meter tooltip |
| none | `window.tooltip.scale` | number | Tooltip scale | 13 | How large the tooltip is drawn. It is put back to normal when the tooltip closes, so nothing else in the interface inherits it. | 1 | 0.5 / 2 / 0.05 | none | host | Tooltip.lua | meter tooltip |
| none | `window.tooltip.offsetX` | number | X offset (px) | 13 | Nudge the tooltip sideways from where it opens beside the window. Positive moves it right, negative left. It never moves over the window: the nudge only pushes a tooltip further out on the side it points to. | 0 | -400 / 400 / 1 | none | host | Tooltip.lua | meter tooltip |
| none | `window.tooltip.offsetY` | number | Y offset (px) | 13 | Nudge the tooltip up or down from where it opens beside the window. Positive moves it up. | 0 | -400 / 400 / 1 | none | host | Tooltip.lua | meter tooltip |
| none | `window.tooltip.hideInCombat` | bool | Hide tooltips in combat | 23 | Suppress tooltips while you are in combat so nothing sits under your cursor mid-pull. | false | n/a | none | host | Tooltip.lua | meter tooltip |

### Windows > Tooltip > Contents

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Breakdown | `window.tooltip.showSpells` | bool | Show spell breakdown | 20 | List the individual spells behind a cell's number when you hover it. | true | n/a | none | host | Tooltip.lua, Tooltip_Builders.lua | meter tooltip |
| Breakdown | `window.tooltip.maxSpells` | number | Maximum spells (0 = all) | 24 | How many spells to list in the breakdown before stopping. 0 lists every spell the breakdown found. | 10 | 0 / 30 / 1 | none | host | Tooltip.lua | meter tooltip |
| Breakdown | `window.tooltip.showTargets` | bool | Show targets | 12 | On a Damage cell, list which enemies this player hit. Cross-referenced from the enemy damage taken column, so it is unavailable while a pull is in progress. | false | n/a | none | host | Tooltip.lua, Tooltip_Builders.lua | meter tooltip |
| Breakdown | `window.tooltip.maxTargets` | number | Maximum targets | 15 | How many enemies to list before stopping. | 3 | 1 / 10 / 1 | none | host | Tooltip.lua, Tooltip_Builders.lua | meter tooltip |
| Breakdown | `window.tooltip.showAllStatsOnName` | bool | Show all statistics on name hover | 33 | Hovering a player's name shows every enabled statistic for that player at once. | true | n/a | startsLine | host | Tooltip.lua, Tooltip_Builders.lua | meter tooltip |
| Deaths | `window.text.deathTimeFormat` | string | Death timestamps | 16 | How a death is labeled in the Deaths tooltip. Also used by the death list in the window's breakdown. | clock (Time of day) | n/a | startsLine | host | core/Diagnostics_DeathRecap.lua, DrillDown.lua, Tooltip_Builders.lua | Deaths tooltip and the breakdown |
| Deaths | `window.tooltip.showDeathCaster` | bool | Name the killer | 15 | Add whoever landed the killing blow to each line of the Deaths list. Left off a death with no caster to name, such as a fall or a fire. | true | n/a | startsLine | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Deaths | `window.tooltip.showDeathSpell` | bool | Name the killing spell | 22 | Add the spell that landed the killing blow to each line of the Deaths list. A melee swing is named Melee; a spell the client cannot name is left off. | false | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |

### Windows > Tooltip > Bar

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Fill | `window.tooltip.barTexture` | string | Bar texture | 11 | LibSharedMedia statusbar texture drawn behind each spell line. Default: the skin's texture. | Ka0s Default | n/a | startsLine, disabledIf window.tooltip.barTextureFromSkin | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barAlpha` | number | Bar opacity | 11 | Opacity of the filled part of each tooltip bar. Default: 85%. | 0.85 | 0 / 1 / 0.01 | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barColor` | color | Bar color | 9 | Color of the filled part, when the mode beside it is Custom. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.60 0.60 0.60 1.00 | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barColorMode` | string | Bar color mode | 14 | What colors the filled part of each tooltip bar. Class is the player you are hovering; Per-statistic is the color of the column the grid is sorted by. Per-statistic colors are set on the General page > Statistic colors. | class (Class color) | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barTextureFromSkin` | bool | Use the skin's texture | 22 | Draw these bars in the skin's texture. The texture picker is kept but not read while this is on. Default: on. | true | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barColorFromSkin` | bool | Use the skin's color | 20 | Draw the filled part in the skin's bar fill color while the mode is Custom, and for a row with no class. The bar color is kept but not read while this is on. Default: off. | false | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Fill | `window.tooltip.barSpacing` | number | Line spacing (px) | 17 | Gap in pixels between one tooltip line and the next. | 1 | 0 / 12 / 1 | none | library composer | Tooltip.lua | meter tooltip |
| Background | `window.tooltip.barBgColor` | color | Background color | 16 | Color of the unfilled part, when the mode beside it is Custom. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Background | `window.tooltip.barBgColorMode` | string | Background color mode | 21 | What colors the unfilled part of each tooltip bar. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Background | `window.tooltip.barBgColorFromSkin` | bool | Use the skin's color | 20 | Draw the unfilled part in the skin's bar background while the mode is Custom. The background color and opacity are kept but not read while this is on. | true | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Background | `window.tooltip.barBgAlpha` | number | Background opacity | 18 | Opacity of the unfilled part of each tooltip bar. | 0.1 | 0 / 1 / 0.01 | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderStyle` | string | Border style | 12 | LibSharedMedia border drawn around each spell bar. Most border art is cut for a window rather than a 14px line, so it may look heavy here. Default: the skin's border. | None | n/a | startsLine, disabledIf fn | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderSize` | number | Border thickness (px) | 21 | Border edge size in pixels. Default: 1 px. | 1 | 0 / 16 / 1 | disabledIf fn | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderColor` | color | Border color | 12 | Color of the border around each spell bar. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 1.00 | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderColorMode` | string | Border color mode | 17 | What colors the border around each spell bar. Class is the player you are hovering. | custom (Custom color) | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| Border | `window.tooltip.barBorderStyleFromSkin` | bool | Use the skin's border | 21 | Draw this border in the skin's border style and thickness. Both are kept but not read while this is on. Default: on. | true | n/a | startsLine | library composer | Tooltip.lua | meter tooltip |
| Border | `window.tooltip.barBorderColorFromSkin` | bool | Use the skin's color | 20 | Draw the border in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on. | true | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |

### Windows > Tooltip > Text

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `window.tooltip.font` | string | Font | 4 | Font used for the tooltip's spell names and numbers. Default: the skin's font. | Ka0s Prototype | n/a | startsLine, disabledIf window.tooltip.fontFromSkin | library composer | Tooltip.lua | meter tooltip |
| none | `window.tooltip.fontSize` | number | Font size | 9 | Tooltip text size in pixels. Default: 12. | 12 | 6 / 32 / 1 | none | library composer | Tooltip.lua, Tooltip_Builders.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.textColor` | color | Font color | 10 | Color of the amount and percentage on each tooltip line. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 1.00 1.00 1.00 | n/a | startsLine | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.colorMode` | string | Font color mode | 15 | What colors the tooltip's text. Class is the class of the player you are hovering; Per-statistic is the color of the column the grid is sorted by. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.fontOutline` | string | Font flags | 10 | Outline and monochrome flags applied to the tooltip text. From skin follows the Font outline on the Skin tab. Default: From skin. | @skin (From skin) | n/a | none | library composer | Tooltip.lua | meter tooltip |
| none | `window.tooltip.fontShadow` | bool | Font shadow | 11 | Draw a drop shadow behind the tooltip text so it stays readable over a bright bar. Default: off. | false | n/a | disabledIf window.tooltip.fontShadowFromSkin | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab. Default: on. | true | n/a | startsLine | library composer | Tooltip.lua | meter tooltip |
| none | `window.tooltip.textColorFromSkin` | bool | Use the skin's color | 20 | Draw the tooltip's text in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on. | true | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |
| none | `window.tooltip.fontShadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the tooltip's text in the skin's text shadow. Draw shadow is kept but not read while this is on. | true | n/a | none | library composer | Tooltip.lua, Tooltip_Lines.lua | meter tooltip |

### Windows > Visibility > Rules

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Show in | `window.visibility.dungeon` | bool | Dungeons | 8 | Show this window in five-player dungeons, including Mythic+. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.raid` | bool | Raids | 5 | Show this window in raid instances. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.arena` | bool | Arenas | 6 | Show this window in arena matches. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.battleground` | bool | Battlegrounds | 13 | Show this window in battlegrounds. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.delve` | bool | Delves | 6 | Show this window inside delves. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.scenario` | bool | Scenarios | 9 | Show this window in scenarios and follower dungeons. Delves have their own setting. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Show in | `window.visibility.world` | bool | Open world | 10 | Show this window outside instances. | true | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideWhenSolo` | bool | Hide when solo | 14 | Hide the window whenever you are not in a party or raid. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideInVehicle` | bool | Hide in vehicles | 16 | Hide the window while you are controlling a vehicle. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideWhenMounted` | bool | Hide when mounted | 17 | Hide the window while you are mounted, including a druid's travel forms. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideWhenSkyriding` | bool | Hide when skyriding | 19 | Hide the window while you are on a skyriding mount, from the moment it can glide rather than once you are airborne. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideOnTaxi` | bool | Hide on flight paths | 20 | Hide the window while you are riding a flight path. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideInHousing` | bool | Hide in player housing | 22 | Hide the window while you are inside your house or on your plot. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideInPetBattle` | bool | Hide in pet battles | 19 | Hide the window while a pet battle is on screen. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Hide when | `window.visibility.hideWhenDead` | bool | Hide while dead | 15 | Hide the window while you are dead or a ghost. Off by default: reading the meter while dead is most of what it is for. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Combat | `window.visibility.hideInCombat` | bool | Hide in combat | 14 | Hide the window while you are fighting. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |
| Combat | `window.visibility.hideOutOfCombat` | bool | Hide out of combat | 18 | Hide the window whenever you are not fighting. | false | n/a | none | host | core/MultiMeters.lua | when the window shows |

### Windows > Columns > Column header

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Font | `window.columnHeader.font` | string | Font | 4 | Font used for the column header strip above the rows. Default: the skin's font. | Ka0s Prototype | n/a | startsLine, disabledIf window.columnHeader.fontFromSkin | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | column header strip |
| Font | `window.columnHeader.size` | number | Font size | 9 | Column header text size in pixels. Default: 11. | 11 | 6 / 32 / 1 | none | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | column header strip |
| Font | `window.columnHeader.color` | color | Font color | 10 | Color of the column header labels. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 1.00 0.82 0.00 1.00 | n/a | startsLine | library composer | Window_Header.lua | column header strip |
| Font | `window.columnHeader.colorMode` | string | Font color mode | 15 | What colors the column labels. Per-statistic gives each label its own column's color, which is the one surface where that is literally per column. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Window_Header.lua | column header strip |
| Font | `window.columnHeader.outline` | string | Font flags | 10 | Outline and monochrome flags applied to the column headers. From skin follows the Font outline on the Skin tab. Default: From skin. | @skin (From skin) | n/a | none | library composer | Window_Frame.lua, Window_Header.lua | column header strip |
| Font | `window.columnHeader.shadow` | bool | Font shadow | 11 | Draw a drop shadow behind the column labels so they stay readable over a bright backdrop. Default: off. | false | n/a | disabledIf window.columnHeader.shadowFromSkin | library composer | Window_Header.lua | column header strip |
| Font | `window.columnHeader.fontFromSkin` | bool | Use the skin's font | 19 | Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab. Default: on. | true | n/a | startsLine | library composer | Window.lua, Window_Frame.lua, Window_Header.lua | column header strip |
| Font | `window.columnHeader.colorFromSkin` | bool | Use the skin's color | 20 | Draw the column labels in the skin's HUD label color while the mode is Custom. The font color is kept but not read while this is on. | true | n/a | none | library composer | Window_Header.lua | column header strip |
| Font | `window.columnHeader.shadowFromSkin` | bool | Use the skin's shadow | 21 | Draw the column labels in the skin's text shadow. Draw shadow is kept but not read while this is on. | true | n/a | none | library composer | Window_Header.lua | column header strip |
| Background | `window.columnHeader.bgColor` | color | Background color | 16 | Color drawn behind the column header strip. Transparent by default — the strip has never had a backdrop. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. | rgba 0.00 0.00 0.00 0.00 | n/a | startsLine | library composer | Window_Header.lua | column header strip |
| Background | `window.columnHeader.bgColorMode` | string | Background color mode | 21 | What colors the strip behind the column labels. Per-statistic tints each label's own cell with that column's color, which is the one surface where that is literally per column. Per-statistic colors are set on the General page > Statistic colors. | custom (Custom color) | n/a | none | host | Window_Header.lua | column header strip |
| Background | `window.columnHeader.bgColorFromSkin` | bool | Use the skin's color | 20 | Draw the strip in the skin's list header color while the mode is Custom. The background color is kept but not read while this is on. | true | n/a | none | library composer | Window_Header.lua | column header strip |

### General > Master controls

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none | `enabled` | bool | Enable Multi Meters | 19 | Turn the addon off without unloading it. When off, every event it registered is unregistered and every timer is canceled, not merely ignored. Default: on. | true | n/a | startsLine | library composer | core/Diagnostics.lua, core/Diagnostics_Runtime.lua, core/LifecycleSetup.lua and 6 more | the whole addon |
| none | `master.visibility` | string | General visibility | 18 | When this addon's display is shown at all. It is read above each window's own Windows > Visibility > Rules, and Test mode still forces a window on. Default: Always. | always (Always) | n/a | none | library composer | core/Diagnostics.lua, core/Diagnostics_Runtime.lua, core/MultiMeters.lua and 4 more | every meter window |
| none | `master.scale` | number | Master scale | 12 | Scales the whole addon's display. It multiplies into each window's own Window scale under Windows > Frame > Size and position. Default: 1. | 1 | 0.5 / 2 / 0.05 | startsLine | library composer | core/Diagnostics_Runtime.lua, Tooltip.lua, Window_Frame.lua | every meter window |
| none | `master.alpha` | number | Master opacity | 14 | Opacity of the whole addon's display. It multiplies into each window's own Window opacity under Windows > Frame > Size and position. Default: 100%. | 1 | 0 / 1 / 0.05 | none | library composer | core/Diagnostics.lua, Row.lua, Window_Frame.lua | every meter window |
| none | `master.locked` | bool | Lock frame | 10 | Stop the frame being dragged or resized. It locks or unlocks every window at once, the same as /mm lock, and reads ticked only while every window is locked. Default: off. | false | n/a | startsLine, sessionOnly | library composer | core/Diagnostics_Runtime.lua, HeaderControls.lua, Window.lua and 3 more | every meter window |
| none | `state.debugConsole` | bool | Debug console | 13 | Show this session's developer log window. It does not turn debug logging on. Default: off. | false | n/a | sessionOnly | library composer | the library | session tools |
| none | `global.minimap.shown` | bool | Minimap button | 14 | Show this addon's button on the minimap. Shared by every profile, because the button belongs to the installation rather than to one character's layout. Default: on. | true | n/a | startsLine | library composer | core/Diagnostics.lua, core/Diagnostics_DeathRecap.lua, core/Diagnostics_Feign.lua and 8 more | minimap button |
| none | `state.testMode` | bool | Test mode | 9 | Show placeholder content, so the display can be seen and placed without waiting for the real thing. Combat ends it, and /mm test does the same. Default: off. | false | n/a | sessionOnly | library composer | core/Diagnostics.lua, core/Diagnostics_Runtime.lua, core/LauncherSetup.lua and 13 more | session tools |
| none | `state.sim` | bool | Sim mode | 8 | Run the addon's simulation, the same as its sim slash command, so the display plays scripted data. Untick it to stop the simulation. Session state: a reload ends it. Ticking it is /mm sim and opens the sim panel; combat, a group, an instance or a reload ends a fight. Default: off. | false | n/a | startsLine, sessionOnly | library composer | core/Diagnostics.lua, core/Diagnostics_Runtime.lua, core/SimSetup.lua and 8 more | session tools |

### General > Behavior

| Section | Path | Type | Label | Label chars | Tooltip as a player reads it | Default | min / max / step | Flags | Composed by | Read by | Surface it changes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Meter data | `data.mergePets` | bool | Merge pets into their owner | 27 | Add a pet's numbers to its owner's row instead of giving it its own. Blizzard's combat restriction forbids the addition while you are fighting, so a merged pet's numbers are missing until the pull ends. | false | n/a | none | host | core/Diagnostics_Runtime.lua, Aggregator.lua, Export.lua and 1 more | which rows draw |
| Meter data | `data.throttle` | number | Refresh interval (seconds) | 26 | Seconds between refreshes. Lower is more responsive and costs more; the display updates at most this often no matter how fast the game reports numbers. | 0.25 | 0.05 / 2 / 0.05 | none | host | Row_Anim.lua, Window.lua, Window_Lifecycle.lua and 2 more | refresh pace |
| Simulator | `sim.stepDelay` | number | Simulation step delay (seconds) | 31 | Paces /mm sim: how many seconds the simulator waits between steps as it plays. A change takes effect from the next step. | 1 | 0.5 / 10 / 0.5 | none | host | Sim.lua | the simulator |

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
| Windows > General | Window name, Duplicate window, Delete window | host widget | `settings/Windows.lua`; Delete window opens a confirmation |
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
| Windows > Frame > Rows | 2 | Grid 5, Highlighting 5 | 10 |
| Windows > Header > Title bar | 2 | Layout 1, Background 2 | 3 |
| Windows > Header > Text | 1 | no heading 10 | 10 |
| Windows > Header > Controls | 3 | Shown 8, Color 4, Size and opacity 4 | 16 |
| Windows > Bars > Bar | 3 | Fill 11, Background 4, Border 7 | 22 |
| Windows > Bars > Text | 2 | Content 4, Font 10 | 14 |
| Windows > Bars > Icons | 1 | no heading 4 | 4 |
| Windows > Tooltip > General | 1 | no heading 5 | 5 |
| Windows > Tooltip > Contents | 2 | Breakdown 5, Deaths 3 | 8 |
| Windows > Tooltip > Bar | 3 | Fill 7, Background 4, Border 6 | 17 |
| Windows > Tooltip > Text | 1 | no heading 9 | 9 |
| Windows > Visibility > Rules | 3 | Show in 7, Hide when 8, Combat 2 | 17 |
| Windows > Columns > Column header | 2 | Font 9, Background 3 | 12 |
| General > Master controls | 1 | no heading 9 | 9 |
| General > Behavior | 2 | Meter data 2, Simulator 1 | 3 |
| General > Statistic colors | 1 | no heading 8 | 8 |
| General > Window | 1 | no heading 4 | 4 |

The fullest section holds 11 rows (at most 12) and no tab has more than 3 sections (at most 6). The longest label
is 37 characters (at most 40). No row uses `shownWhen`.

## Elements a player sees

Marks: `R:` a row, `T:` a skin token, `L:` a library field or composed row, `n/a` cannot apply, `—` not covered and
not registered. `hot` is read on a refresh, a hover or an update. Colors and textures the tests allow as literals are in
`tests/skin_facts.lua` (the `K` rows) and are not repeated.

| Surface | Element | Where | Value today | Kind | Mark | Hot |
|---|---|---|---|---|---|---|
| Meter window | Width, height | `modules/Window_Frame.lua` | profile | size | R:window.frame.width, .height | no |
| Meter window | Scale and opacity | `modules/Window_Frame.lua:529` | 1, 100%, times Master | size | R:window.frame.scale, .alpha, master.scale, master.alpha | no |
| Meter window | Position | `modules/WindowManager.lua` | a drag, saved per window | position | n/a (dragged; Reset position and /mm reset-positions restore it) | no |
| Meter window | Fill and edge | `modules/Window_Frame.lua:649` | the skin's | look | R:window.frame.backdrop*, .border*; T:win.bg, win.border* | no |
| Meter window | Padding, strata, clamp | `modules/Window_Frame.lua` | 6 px, Medium, on | position | R:window.frame.padding, .strata, .clampToScreen | no |
| Meter window | Resize grip | `modules/Window_Frame.lua` | drawn while unlocked | what shows | R:window.frame.locked | no |
| Meter window | Smallest window size | `modules/Window_Placement.lua:141` | name column plus 50 px a column | geometry | — | no |
| Title bar | Height, background, title font and color | `modules/Window_Header.lua` | 26 px, the skin's look | look, size | R:window.header.*; T:title.* | no |
| Title bar | Always drawn | `modules/Window_Header.lua` | on | what shows | — | no |
| Title bar | Fight name beside the title | `modules/Window_Header.lua` | shown | what shows | R:window.frame.showSegmentText | no |
| Title bar | Fight name's widest width | `modules/Window_Header.lua:75` | 220 px | geometry | — | no |
| Title bar | Fold marker's gap | `modules/Window_Header.lua:79` | 12 px | geometry | — | no |
| Header controls | Which show, size, color, opacity, reveal | `modules/HeaderControls.lua` | profile | look, what shows | R:window.frame.show*, .control*, .hoverReveal | hot |
| Header controls | Art size inside a button | `modules/HeaderControls.lua:131` | 0.72 of the button | geometry | — | no |
| Column header strip | Font, color, background | `modules/Window_Header.lua` | the skin's | look | R:window.columnHeader.*; T:hud.*, list.* | no |
| Column header strip | Always drawn | `modules/Window_Header.lua` | on | what shows | — | no |
| Column header strip | Height | `modules/Window.lua:112` | one row's height | size | — | no |
| Columns | Which show, and their order | `modules/Window.lua` | the shipped set | what shows | R:window.columns | no |
| Columns | Space between two columns | `core/Constants.lua:250` | 2 px | size | — | no |
| Columns | Narrowest column | `core/Constants.lua:259` | 50 px | geometry | — | no |
| Columns | Equal widths; the Player column follows the name length | `core/Constants.lua:439` | 118 px reference, 46 px floor, 9 px pad | geometry | — | no |
| Rows | Height, spacing, count, direction | `modules/Window.lua` | 16 px, 1 px, fits the window, down | size | R:window.rows.height, .spacing, .maxRows, .growthDirection | no |
| Rows | Most rows a window draws | `core/Constants.lua:645` | 40 | limit | — | no |
| Rows | Own-row pin, highlight, stripe, mouseover | `modules/Row.lua` | profile | what shows | R:window.rows.*; T:row.* | hot |
| Rows | Width of the own-row edge | `modules/Row.lua:1064` | 3 px | geometry | — | hot |
| Cells | Bar texture, color, opacity, background, border | `modules/Row.lua` | profile or the skin | look | R:window.bars.*; T:bar.* | hot |
| Cells | Text slots, format, font, color, opacity | `modules/Row_Cells.lua` | profile or the skin | look, what shows | R:window.text.*; T:hud.* | hot |
| Cells | Percent shown to one decimal | `modules/Format.lua:713` | 0.1% | what shows | — | hot |
| Name cell | Icon shown, side, size, border | `modules/Row_NameCell.lua` | on, left, 14 px, the skin's | what shows | R:window.icons.* | hot |
| Name cell | Which icon and which art | `modules/Row_NameCell.lua:414` | specialization, else class; the game's art | what shows | — (open issue #8) | hot |
| Row motion | Bar slide, rank slide, fade, flash | `modules/Row_Anim.lua` | on, on, on, off | what shows | R:window.bars.animate* | hot |
| Row motion | Length, share of a refresh, smallest slide, flash strength | `core/Constants.lua:658` | 0.2 s, 80%, 0.5 px, 30% | timing | — | hot |
| Meter tooltip | Side, scale, offsets, hidden in combat | `modules/Tooltip.lua:707` | beside, 1, 0, 0, off | position | R:window.tooltip.anchor, .scale, .offsetX, .offsetY, .hideInCombat | hot |
| Meter tooltip | Shown at all outside combat | `modules/Tooltip.lua:707` | always | what shows | — | hot |
| Meter tooltip | Spell list and target list lengths | `modules/Tooltip_Builders.lua` | 10, 3 | limit | R:window.tooltip.maxSpells, .maxTargets | hot |
| Meter tooltip | Deaths list length | `modules/Tooltip_Lines.lua:754` | 12 | limit | — | hot |
| Meter tooltip | Bars, border, text | `modules/Tooltip_Lines.lua` | profile or the skin | look | R:window.tooltip.bar*, .font*, .textColor; T:bar.*, hud.* | hot |
| Meter tooltip | Icon and bar height | `modules/Tooltip.lua:112` | 14 px | geometry | — | hot |
| Meter tooltip | Name, spell and killer columns | `modules/Tooltip.lua:924` | 25, 22 and 16 characters | geometry | — | hot |
| Meter tooltip | Spells and enemies read per tooltip | `modules/Tooltip.lua:120` | 64 (enemies the same, modules/Targets.lua) | limit | — | hot |
| Export window | Metric, channel, recipient, lines | `modules/Export.lua` | remembered | what shows | R:export.* (hidden, set in the window) | no |
| Export window | Line choices offered | `modules/Export.lua:628` | 3, 5, 10, 20, 40 | limit | R:export.lines (/mm set takes 1 to 40) | no |
| Export window | Scale and fade | `modules/Export.lua` | 1, 0.2 s | size | R:general.toolScale, .fade* | no |
| Print to Chat | What a line carries | `modules/Export.lua:484` | rank, name, total, then per second and percent | what shows | — | no |
| Insights window | Size | `modules/Insights_View.lua:58` | 600 by 640 px | geometry | — | no |
| Insights window | Scale | `modules/Insights_View.lua:339` | 1, and no setting reaches it | size | — | no |
| Insights window | Position | `modules/Insights_View.lua:339` | centered at every open; can be dragged | position | — | no |
| Insights window | Look | `modules/Insights_View.lua` | the skin's | look | T:win.*, title.*, hud.*; L:LibKa0s-Charts-1.0 | no |
| Insights window | Fade | `modules/Insights_View.lua` | 0.2 s | timing | R:general.fade* | no |
| Insights window | Cards in a line, padding, wheel step, cause column | `modules/Insights_View.lua:62` | 4, 10 px, 40 px, 150 px | geometry | — | no |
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
| Settle time after mounting, dying or a zone change | `core/Constants.lua:620` | 0.5 s | — |
| Insights refresh delay | `modules/Insights_View.lua:68` | 0.2 s | — |
| Players remembered for names and roles | `modules/Roster.lua:200` | 160 | — |
| Spells listed in a breakdown | `modules/DrillDown.lua:126` | 40 | — |
| Wheel step in a meter window | `modules/Window_Frame.lua:203` | one row | — |
| Clicks on a row | `modules/Row.lua:557` | left opens the breakdown, right leaves it | — |
| First-run skin picker delay | `core/MultiMeters.lua:367` | 2 s, once | — |
| Key bindings | `core/LauncherSetup.lua:173` | none bound | L:LibKa0s-Options-1.0.KeybindingsTab |

Read and left out as internal, with no meaning for a player: the frame pool's growth step, the secret-value walk limit
(`core/Secrets.lua`), the diagnostics dump limit (`core/Diagnostics_DeathRecap.lua`), and zero-second timers.

Every `/mm` verb was read. None changes a display or a decision that has no row in the panel.

## Baseline

At `2485377`, before this bundle: `lua tests/run.lua` 2857 passed, 0 failed, 1 skipped; `luacheck` 0 warnings and 0 errors in
210 files. The offline performance run (`tests/perf.lua`) measured `refresh20x7` at 1.33 ms, 8 API calls and 297,226 bytes
a pass. Compare a later run on the same machine only.

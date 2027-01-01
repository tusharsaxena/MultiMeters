# Settings review 2026-12-30: the proposal

Four new settings, one table of what stays fixed, and clearer words on 18 tabs. No row moves to another tab, no stored
path changes, and every new default draws exactly what the addon draws today.

## The target panel

Pages, rail entries and tabs stay as they are. **New** and **re-worded** rows are marked; every other row stays.

| Page and tab | Rows after | What changes |
|---|---|---|
| Windows > General | 1 | the Delete button re-worded (D-5) |
| Windows > Frame > Size and position | 8 | 8 re-worded (D-6) |
| Windows > Frame > Quick style | 6 | nothing |
| Windows > Frame > Background and border | 6 | 4 re-worded (D-7) |
| Windows > Frame > Rows | 11 | **new** *Column spacing (px)* (D-2); 10 re-worded (D-8) |
| Windows > Header > Title bar | 3 | 3 re-worded (D-9); the *Layout* heading goes |
| Windows > Header > Text | 10 | 5 re-worded (D-10) |
| Windows > Header > Controls | 16 | 14 re-worded (D-11) |
| Windows > Bars > Bar | 22 | 14 re-worded (D-12) |
| Windows > Bars > Text | 14 | 9 re-worded (D-13) |
| Windows > Bars > Icons | 4 | 4 re-worded (D-14) |
| Windows > Tooltip > General | 6 | **new** *Show tooltips* (D-1); 5 re-worded (D-15) |
| Windows > Tooltip > Contents | 9 | **new** *Maximum deaths (0 = all)* (D-1); 8 re-worded (D-16) |
| Windows > Tooltip > Bar | 17 | 9 re-worded (D-17) |
| Windows > Tooltip > Text | 9 | 4 re-worded (D-18) |
| Windows > Visibility > Rules | 17 | 17 re-worded (D-19) |
| Windows > Columns > Column header | 12 | 7 re-worded (D-20) |
| General > Master controls | 9 | 1 re-worded (D-21) |
| General > Behavior | 3 | 3 re-worded (D-22) |
| General > Statistic colors | 8 | nothing |
| General > Window | 5 | **new** *Insights window scale* (D-3) |

General > Skin, General > Keybindings and Windows > Columns > Columns stay as they are: the library or the column editor
draws them.

Fixed by the standard, and so not up for a ruling: Master controls' set and order (options-ui-§15), Skin and Keybindings
last on General (options-ui-§20), one tab strip per rail entry (options-ui-§13).

## Decisions

### D-1. The meter tooltip: show it at all, and how long its Deaths list is

Question id `SETTINGS:gap:modules/Tooltip.lua:tooltip-contents`. Findings: SC-16 and SC-17. Options: **build**, fixed, later.

A player can hide the tooltip in combat only. With every list switched off it still opens, with a name and a heading.
The Deaths list stops at 12 lines, while the spell and target lists beside it each have a Maximum.
Consequences: *Show tooltips* leads Windows > Tooltip > General, and the five rows under it gray out while it is off.
Both rows join the Tooltip entry's Defaults and the *Copy settings from* tooltip group.

| Field | Show tooltips | Maximum deaths |
|---|---|---|
| Element | The tooltip over a cell or a name, `modules/Tooltip.lua:707` | The Deaths tooltip's list, `modules/Tooltip_Lines.lua:754` |
| Kind | row | row |
| Control | checkbox | slider |
| Label and tooltip | **Show tooltips.** Show a tooltip when you hover a cell or a name in this window. Default: on. | **Maximum deaths (0 = all).** The most deaths the Deaths tooltip lists. Default: 12. |
| Default | on | 12 |
| Range | n/a | 0 to 40, step 1; 0 lists every death |
| Scope | profile, per window like its neighbors | profile, per window like its neighbors |
| Placement | Windows > Tooltip > General, first row | Windows > Tooltip > Contents > Deaths, first row |
| Hot path | hot: both are read once per tooltip into the table `tooltipConfig` already builds | hot: both are read once per tooltip into the table `tooltipConfig` already builds |
| Apply | live, at the next hover | live, at the next hover |
| Stored key | new, `window.tooltip.show` | new, `window.tooltip.maxDeaths` |
| Test | `test_tooltip`: on draws as today; off never owns `GameTooltip`, for a cell, a name, a spell and a death | `test_tooltip`: 12 of 15 by default; 0 lists 15; `/mm set` holds the bounds |
| Smoke | Untick it and hover a cell: nothing opens. Tick it: the tooltip is back | Set 3 and hover a Deaths cell in test mode: three lines |
| Clients | Retail | Retail |
| Follow-ups | header control tooltips are not touched | test mode already holds about 15 deaths, so no new sample data |

### D-2. The space between two columns

Question id `SETTINGS:gap:core/Constants.lua:column-spacing`. Finding: SC-8. Options: **build**, fixed, later.

Row spacing is a setting and column spacing is not, so a player can make a grid airy one way only.
Consequences: a wider space makes the columns narrower, because the window keeps its width; the smallest window width
grows with it, so a narrow window may widen once.

| Field | Column spacing |
|---|---|
| Element | The space between two columns, `core/Constants.lua:250` |
| Kind | row |
| Control | slider |
| Label and tooltip | **Column spacing (px).** Gap between the columns, in pixels. Default: 2 px. |
| Default | 2 |
| Range | 0 to 10, step 1, as Row spacing |
| Scope | profile, per window |
| Placement | Windows > Frame > Rows > Grid, after Row spacing |
| Hot path | no: read once when the layout is built, and kept on `layout` |
| Apply | live, through the layout pass Row spacing uses |
| Stored key | new, `window.rows.columnSpacing`; the migration keeps the constant 2 |
| Test | `test_window`: 2 gives today's column positions exactly; 0 and 10 move them; the smallest width follows |
| Smoke | Set 10: the columns move apart, and the header labels stay over them |
| Clients | Retail |
| Follow-ups | none |

### D-3. A scale for the Insights window

Question id `SETTINGS:gap:modules/Insights_View.lua:scale`. Finding: SC-23. Options: **build**, fixed, later.

Master scale resizes the meter windows, and Tool window scale resizes the library's windows. The Insights window follows
neither, so on a large screen it cannot be made bigger. `docs/settings-panel.md` says it keeps Master scale, which the code
does not do.
Consequences: its own row, so nobody's window changes size on update. Making it follow Master scale instead would need no
row, but would resize it for everyone who has moved Master scale. The document is corrected with either answer.

| Field | Insights window scale |
|---|---|
| Element | The Insights window, `modules/Insights_View.lua:339` |
| Kind | row |
| Control | slider |
| Label and tooltip | **Insights window scale.** Scale of the Insights window. Separate from Master scale. Default: 1. |
| Default | 1 |
| Range | 0.5 to 2, step 0.05, as Tool window scale |
| Scope | profile |
| Placement | General > Window, after Tool window scale |
| Hot path | no: read when the window opens and when the row changes |
| Apply | live, on an open window too |
| Stored key | new, `insights.scale` |
| Test | `test_insights`: 1 leaves the frame's scale at 1; 1.5 reaches `SetScale`; `/mm set` holds the bounds |
| Smoke | Open Insights, set 1.5: it grows at once and stays on screen |
| Clients | Retail |
| Follow-ups | none |

### D-4. The fixed-by-design register

Question id `SETTINGS:gap:docs/settings-panel.md:fixed-by-design`. Findings: the 27 P3 rows of `02_FINDINGS.md`. Options: **fixed** (all rows
as drafted), or name the rows to build or leave.

The standard asks for a *Fixed by design* section at the end of `docs/settings-panel.md` (options-ui-§27), and there is none.
The draft is at the end of this file. Consequence: documentation only, no code.

### D-5. Words: Windows > General

Question id `SETTINGS:words:windows/General`. Findings: SR-1. Options: **fix**, keep.

The button *Delete window* becomes *Delete window…*, as every button that asks first (options-ui-§21).

### D-6. Words: Windows > Frame > Size and position

Question id `SETTINGS:words:frame/Size and position`. Findings: SR-2. Options: **fix**, keep.

*Lock window* is *Lock this window* in the standard's glossary, and its text explains test mode instead of the lock. *Window scale* and *Window opacity* end on how they combine, in different words from the pattern.

| Row | Label | Tooltip after |
|---|---|---|
| `window.frame.width` | Width (px) | Width of the window, in pixels. Default: 694 px. |
| `window.frame.height` | Height (px) | Height of the window, in pixels. Default: 228 px. |
| `window.frame.scale` | Window scale | Scale of the whole window. Default: 1. Multiplied by Master scale on the General page > Master controls. |
| `window.frame.alpha` | Window opacity | Opacity of the whole window. Default: 100%. Multiplied by Master opacity on the General page > Master controls. |
| `window.frame.padding` | Padding (px) | Gap between the window's edge and the rows inside it, in pixels. Default: 6 px. |
| `window.frame.locked` | Lock window → **Lock this window** | Stop this window being dragged or resized. Lock frame on the General page > Master controls does the same for every window at once. Default: off. |
| `window.frame.clampToScreen` | Keep on screen | Keep the window from being dragged off the edge of the screen. Default: on. |
| `window.frame.strata` | Frame strata | The layer this frame draws in. Background and Low draw under most of the interface, Medium is the default for displays, and High draws over other windows, in the same layer as the game's Settings window. Dialog and above also cover confirmation dialogs, this addon's debug console and the Settings window, so a frame placed there can hide them. Default: Medium. |

### D-7. Words: Windows > Frame > Background and border

Question id `SETTINGS:words:frame/Background and border`. Findings: SR-3. Options: **fix**, keep.

Border style and Border thickness do nothing while Border color mode is Skin, which is the default, yet they stay live and do not say so in the usual words.

**Also.** Border style and Border thickness gray out while Border color mode is Skin.

| Row | Label | Tooltip after |
|---|---|---|
| `window.frame.backdropColorMode` | Background color mode | What colors the fill inside the window. Skin is the skin's own window fill. Class color is your own class. Default: Skin. |
| `window.frame.borderStyle` | Border style | Border texture drawn around the window. Default: Blizzard Tooltip. Needs Border color mode set to Class color or Custom color. |
| `window.frame.borderSize` | Border thickness (px) | Thickness of the window's border, in pixels. Default: 2 px. Needs Border color mode set to Class color or Custom color. |
| `window.frame.borderColorMode` | Border color mode | What draws the edge around the window. Skin is the skin's own edge, with its style, thickness and color. Class color is your own class. Default: Skin. |

### D-8. Words: Windows > Frame > Rows

Question id `SETTINGS:words:frame/Rows`. Findings: SR-4. Options: **fix**, keep.

*Maximum rows* hides what 0 means, and does not say that 40 is the ceiling.

| Row | Label | Tooltip after |
|---|---|---|
| `window.rows.height` | Row height (px) | Height of one row, in pixels. The column header strip is as tall as a row. Default: 16 px. |
| `window.rows.spacing` | Row spacing (px) | Gap between the rows, in pixels. Default: 1 px. |
| `window.rows.maxRows` | Maximum rows → **Maximum rows (0 = as many as fit)** | The most rows this window draws, up to 40. Default: 0. |
| `window.rows.growthDirection` | Growth direction | Whether rows stack downward from the header or upward from the bottom. Default: Down. |
| `window.rows.alwaysShowSelf` | Always show yourself | Keep your own row visible even when it would fall outside the maximum row count. Default: on. |
| `window.rows.highlightSelf` | Highlight yourself | Mark your own row so it stands out at a glance. Default: off. |
| `window.rows.highlightSelfFromSkin` | Use the skin's row marker | Mark your own row in a skin that draws a marker, even with Highlight yourself off. Ka0s Default draws none. Default: on. |
| `window.rows.alternatingBackground` | Alternating background | Shade every other row slightly so the grid is easier to read across. Sits behind each cell's bar background (Windows > Bars > Bar), so a strong tint there will hide it. Default: off. |
| `window.rows.alternatingBackgroundFromSkin` | Use the skin's row stripe | Shade every other row in a skin that draws a stripe, even with Alternating background off. Ka0s Default draws none. Default: on. |
| `window.rows.mouseoverHighlight` | Highlight on mouseover | Brighten the row under the cursor. Default: on. |

### D-9. Words: Windows > Header > Title bar

Question id `SETTINGS:words:header/Title bar`. Findings: SR-5, SL-1. Options: **fix**, keep.

The Background swatch says it is "not read while the color mode beside it is anything but Custom color", and there is no color mode beside it. It is called *Title bar background* where every other swatch is *Background color*. *Layout* is a heading over one row.

**Also.** The *Layout* heading goes, and the tab's three rows stand under no heading: they are one subject.

| Row | Label | Tooltip after |
|---|---|---|
| `window.header.height` | Title bar height (px) | Height of the title bar, in pixels. Default: 26 px. |
| `window.header.bgColor` | Title bar background → **Background color** | Color drawn behind the title bar. The column header strip has its own, on Windows > Columns > Column header. Not read while Use the skin's background is on. |
| `window.header.bgColorFromSkin` | Use the skin's background | Draw the title bar in the skin's title bar color. Background color is kept but not read while this is on. Default: on. |

### D-10. Words: Windows > Header > Text

Question id `SETTINGS:words:header/Text`. Findings: SR-6. Options: **fix**, keep.

*Use the skin's shadow* names a row called *Draw shadow*. The row is called *Font shadow*.

| Row | Label | Tooltip after |
|---|---|---|
| `window.header.size` | Font size | Height of the text, in points. Default: 12. |
| `window.header.colorMode` | Font color mode | What colors the window's title and the fight name beside it. Skin is the skin's title color. Class color is your own class. Default: Skin. |
| `window.header.shadowFromSkin` | Use the skin's shadow | Draw the title in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on. |
| `window.header.align` | Text alignment | Where the window's title and the fight name beside it sit in the title bar. Not read while Use the skin's alignment is on. Default: Left. |
| `window.header.alignFromSkin` | Use the skin's alignment | Place the title where the skin places a title. Text alignment is kept but not read while this is on. Default: off. |

### D-11. Words: Windows > Header > Controls

Question id `SETTINGS:words:header/Controls`. Findings: SR-7. Options: **fix**, keep.

*Control opacity* does nothing while Reveal controls on hover is off, and stays live. The code chose that on purpose ("a two-visit job", `modules/HeaderControls.lua`); no ruling records it.

**Also.** Control opacity grays out while Reveal controls on hover is off.

| Row | Label | Tooltip after |
|---|---|---|
| `window.frame.showSegmentText` | Show fight name | Name the fight this window is showing, in the header to the left of the controls. Default: on. |
| `window.frame.showExport` | Show export | Export this window's segment to CSV or to chat. Default: on. |
| `window.frame.showReset` | Show reset | Clear every recorded combat session. It asks first, because the game's own meter data goes too. Default: on. |
| `window.frame.showSegment` | Show segment picker | Choose which fight this window shows. The fight name beside the buttons is turned on and off by Show fight name. Default: on. |
| `window.frame.showSettings` | Show settings | Open this addon's settings at the window you clicked. Default: on. |
| `window.frame.showLock` | Show lock | Lock or unlock the window for dragging. Default: on. |
| `window.frame.showMinimize` | Show minimize | Collapse the window to its title bar and back. Default: on. |
| `window.frame.closeButton` | Show close | Draw a close button in the title bar. Default: on. |
| `window.frame.controlColorMode` | Control color mode | What colors the header controls at rest. Skin is the skin's icon color. Default: Skin. |
| `window.frame.controlHoverColorMode` | Control hover color mode | What colors a header control while the pointer is over it. Skin is the skin's hover color. Default: Skin. |
| `window.frame.controlSize` | Control size (px) | Size of each header control, in pixels. Default: 18 px. |
| `window.frame.hoverReveal` | Reveal controls on hover | Fade every control except the one under the pointer. Off keeps them all visible. Default: off. |
| `window.frame.controlAlpha` | Control opacity | Opacity of the controls the pointer is not over. Default: 25%. Needs Reveal controls on hover. |
| `window.frame.controlHoverAlpha` | Control hover opacity | Opacity of the control under the pointer. With Reveal controls on hover off, every control is drawn at this. Default: 100%. |

### D-12. Words: Windows > Bars > Bar

Question id `SETTINGS:words:bars/Bar`. Findings: SR-8. Options: **fix**, keep.

Two tooltips tell the setting's history ("which is what this setting has always drawn", "It used to be the skin's own edge color, which no setting could reach"). The rows that need Show border do not say so.

**Also.** Use the skin's border grays out while Show border is off; its style and thickness already gray out while the skin draws them, and now also while no border shows. A skin that draws its own bar border counts as Show border on, as it does today.

| Row | Label | Tooltip after |
|---|---|---|
| `window.bars.colorMode` | Bar color mode | Color bars by the player's class, by which statistic the column shows, or with one color everywhere. Default: Class color. Per-statistic colors are set on the General page > Statistic colors. |
| `window.bars.fillDirection` | Fill direction | Which edge of the cell each bar grows from. Default: Left. |
| `window.bars.animate` | Animate bar fills | Slide each bar to its new length between refreshes instead of jumping. It works in combat. Default: on. |
| `window.bars.animateRank` | Slide rows to new ranks | When the order changes, each row glides from its old place to its new one instead of jumping. In combat a row is followed by class and spec, so two players of the same class and spec do not slide. Watch it with /mm sim start ranks. Default: on. |
| `window.bars.animateFade` | Fade rows in and out | A player who joins the list fades in, and one who leaves it fades out. Watch it with /mm sim start ranks. Default: on. |
| `window.bars.animatePulse` | Flash changed values | Briefly light up a cell when its number changes. Out of combat only: in combat the game hides the numbers from addons, so nothing can tell that one changed. Watch it with /mm sim start ranks. Default: off. |
| `window.bars.bgColorMode` | Bar background color mode | What colors the tint behind each bar. Class color works in combat too. Default: Class color. Per-statistic colors are set on the General page > Statistic colors. |
| `window.bars.bgAlpha` | Bar background opacity | Opacity of the unfilled part of each bar. Default: 15%. |
| `window.bars.borderStyle` | Border style | Border texture drawn around each bar. None is a flat outline in the border color. Default: the skin's border. Needs Show border. |
| `window.bars.borderThickness` | Border thickness (px) | Thickness of the border around each bar, in pixels. Default: 1 px. Needs Show border. |
| `window.bars.borderColor` | Border color | Color of the border around each bar. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. |
| `window.bars.borderColorMode` | Border color mode | What colors the border around each bar. Class color is the class of the player in the row. Default: Custom color. |
| `window.bars.borderStyleFromSkin` | Use the skin's border | Draw this border in the skin's border style and thickness. Both are kept but not read while this is on. Default: on. Needs Show border. |
| `window.bars.borderColorFromSkin` | Use the skin's color | Draw the outline in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on. Default: on. |

### D-13. Words: Windows > Bars > Text

Question id `SETTINGS:words:bars/Text`. Findings: SR-9. Options: **fix**, keep.

*Use the skin's shadow* names a row called *Draw shadow*. *Maximum name length* hides what 0 means. *Number format* argues its design.

| Row | Label | Tooltip after |
|---|---|---|
| `window.text.leftSlot` | Left text | What to show on the left of each cell. The first smart value shows the per-second figure where the column has one, and the total elsewhere. The other shows both side by side. None leaves it empty. Default: Smart value (Per Second or Absolute). |
| `window.text.rightSlot` | Right text | What to show on the right of each cell. Only Damage and Healing have a per-second figure, and a column without one shows nothing here. Default: None. |
| `window.text.numberFormat` | Number format | How large numbers are written, in the cells and in the tooltip. The three short forms differ in how many decimals they keep. Full writes every digit, without separators. Default: Abbreviated (12.4M). |
| `window.text.maxNameLength` | Maximum name length (characters) → **Maximum name length (0 = no limit)** | The most characters of a player's name to show. The realm is never shown. Default: 15. |
| `window.text.size` | Font size | Height of the text, in points. Default: 11. |
| `window.text.colorMode` | Font color mode | What colors the numbers and names. Class is the class of the row being drawn; Per-statistic is the color of the column each cell sits in. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. |
| `window.text.colorFromSkin` | Use the skin's color | Draw the numbers in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on. Default: on. |
| `window.text.shadowFromSkin` | Use the skin's shadow | Draw the numbers and names in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on. |
| `window.text.alpha` | Text opacity | Opacity of the numbers and names. Default: 100%. |

### D-14. Words: Windows > Bars > Icons

Question id `SETTINGS:words:bars/Icons`. Findings: SR-10. Options: **fix**, keep.

Position, border and size do nothing while Show icon is off, and stay live.

**Also.** The three rows gray out while Show icon is off.

| Row | Label | Tooltip after |
|---|---|---|
| `window.icons.showIcon` | Show icon | Show one icon beside each player's name: their specialization where it is known, and their class where it is not. Default: on. |
| `window.icons.position` | Icon position | Which side of the player's name the icon sits on. Default: Left. Needs Show icon. |
| `window.icons.borderFromSkin` | Use the skin's icon border | Draw the skin's icon border around the icon. Off, the icon has no border. Default: on. Needs Show icon. |
| `window.icons.size` | Icon size (px) | Size of the icon, in pixels. Default: 14 px. Needs Show icon. |

### D-15. Words: Windows > Tooltip > General

Question id `SETTINGS:words:tooltip/General`. Findings: SR-11. Options: **fix**, keep.

The offsets say *Nudge*, a word the glossary rules out, and *Hide tooltips in combat* argues its case.

| Row | Label | Tooltip after |
|---|---|---|
| `window.tooltip.anchor` | Tooltip side | The tooltip opens beside the window, so it never covers the rows. Choose which side it tries first; with no room there it opens on the other side. Default: Beside the window. |
| `window.tooltip.scale` | Tooltip scale | Scale of the tooltip. Other addons' tooltips and the game's are not changed. Default: 1. |
| `window.tooltip.offsetX` | X offset (px) | Horizontal offset from where the tooltip opens beside the window, in pixels. Positive is right, negative is left. It never moves over the window. Default: 0 px. |
| `window.tooltip.offsetY` | Y offset (px) | Vertical offset from where the tooltip opens beside the window, in pixels. Positive is up, negative is down. Default: 0 px. |
| `window.tooltip.hideInCombat` | Hide tooltips in combat | Show no tooltips over the meter while you are in combat. Default: off. |

### D-16. Words: Windows > Tooltip > Contents

Question id `SETTINGS:words:tooltip/Contents`. Findings: SR-12. Options: **fix**, keep.

Maximum spells and Maximum targets do nothing while their lists are off, and stay live. *Show targets* is off by default, so its slider is dead as shipped.

**Also.** Each Maximum row grays out while its list is off.

| Row | Label | Tooltip after |
|---|---|---|
| `window.tooltip.showSpells` | Show spell breakdown | List the individual spells behind a cell's number when you hover it. Default: on. |
| `window.tooltip.maxSpells` | Maximum spells (0 = all) | The most spells the breakdown lists. Default: 10. Needs Show spell breakdown. |
| `window.tooltip.showTargets` | Show targets | On a Damage cell, list the enemies this player hit. Not available while you are in combat. Default: off. |
| `window.tooltip.maxTargets` | Maximum targets | The most enemies the list shows. Default: 3. Needs Show targets. |
| `window.tooltip.showAllStatsOnName` | Show all statistics on name hover | Hovering a player's name shows every enabled statistic for that player at once. Default: on. |
| `window.text.deathTimeFormat` | Death timestamps | How a death is labeled in the Deaths tooltip. Also used by the death list in the window's breakdown. Default: Time of day. |
| `window.tooltip.showDeathCaster` | Name the killer | Add whoever landed the killing blow to each line of the Deaths list. Left off a death with no caster to name, such as a fall or a fire. Default: on. |
| `window.tooltip.showDeathSpell` | Name the killing spell | Add the spell that landed the killing blow to each line of the Deaths list. A melee swing is named Melee; a spell the client cannot name is left off. Default: off. |

### D-17. Words: Windows > Tooltip > Bar

Question id `SETTINGS:words:tooltip/Bar`. Findings: SR-13. Options: **fix**, keep.

Units are missing from the thickness and spacing texts, and Border style explains a pixel height.

| Row | Label | Tooltip after |
|---|---|---|
| `window.tooltip.barColorMode` | Bar color mode | What colors the filled part of each tooltip bar. Class is the player you are hovering; Per-statistic is the color of the column the grid is sorted by. Default: Class color. Per-statistic colors are set on the General page > Statistic colors. |
| `window.tooltip.barSpacing` | Line spacing (px) | Gap between the tooltip's lines, in pixels. Default: 1 px. |
| `window.tooltip.barBgColorMode` | Background color mode | What colors the unfilled part of each tooltip bar. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. |
| `window.tooltip.barBgColorFromSkin` | Use the skin's color | Draw the unfilled part in the skin's bar background while the mode is Custom. The background color and opacity are kept but not read while this is on. Default: on. |
| `window.tooltip.barBgAlpha` | Background opacity | Opacity of the unfilled part of each tooltip bar. Default: 10%. |
| `window.tooltip.barBorderStyle` | Border style | Border texture drawn around each spell bar. Most border textures are made for windows and look heavy on a bar. Default: the skin's border. |
| `window.tooltip.barBorderSize` | Border thickness (px) | Thickness of the border around each spell bar, in pixels. Default: 1 px. |
| `window.tooltip.barBorderColorMode` | Border color mode | What colors the border around each spell bar. Class is the player you are hovering. Default: Custom color. |
| `window.tooltip.barBorderColorFromSkin` | Use the skin's color | Draw the border in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on. Default: on. |

### D-18. Words: Windows > Tooltip > Text

Question id `SETTINGS:words:tooltip/Text`. Findings: SR-14. Options: **fix**, keep.

*Use the skin's shadow* names a row called *Draw shadow*. Font size is described in pixels; the glossary says points.

| Row | Label | Tooltip after |
|---|---|---|
| `window.tooltip.fontSize` | Font size | Height of the text, in points. Default: 12. |
| `window.tooltip.colorMode` | Font color mode | What colors the tooltip's text. Class is the class of the player you are hovering; Per-statistic is the color of the column the grid is sorted by. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. |
| `window.tooltip.textColorFromSkin` | Use the skin's color | Draw the tooltip's text in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on. Default: on. |
| `window.tooltip.fontShadowFromSkin` | Use the skin's shadow | Draw the tooltip's text in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on. |

### D-19. Words: Windows > Visibility > Rules

Question id `SETTINGS:words:visibility/Rules`. Findings: SR-15. Options: **fix**, keep.

None of the 17 rows says its default, and *Hide while dead* argues for its own.

| Row | Label | Tooltip after |
|---|---|---|
| `window.visibility.dungeon` | Dungeons | Show this window in five-player dungeons, including Mythic+. Default: on. |
| `window.visibility.raid` | Raids | Show this window in raid instances. Default: on. |
| `window.visibility.arena` | Arenas | Show this window in arena matches. Default: on. |
| `window.visibility.battleground` | Battlegrounds | Show this window in battlegrounds. Default: on. |
| `window.visibility.delve` | Delves | Show this window inside delves. Default: on. |
| `window.visibility.scenario` | Scenarios | Show this window in scenarios and follower dungeons. Delves have their own setting. Default: on. |
| `window.visibility.world` | Open world | Show this window outside instances. Default: on. |
| `window.visibility.hideWhenSolo` | Hide when solo | Hide the window whenever you are not in a party or raid. Default: off. |
| `window.visibility.hideInVehicle` | Hide in vehicles | Hide the window while you are controlling a vehicle. Default: off. |
| `window.visibility.hideWhenMounted` | Hide when mounted | Hide the window while you are mounted, including a druid's travel forms. Default: off. |
| `window.visibility.hideWhenSkyriding` | Hide when skyriding | Hide the window while you are on a skyriding mount, from the moment it can glide rather than once you are airborne. Default: off. |
| `window.visibility.hideOnTaxi` | Hide on flight paths | Hide the window while you are riding a flight path. Default: off. |
| `window.visibility.hideInHousing` | Hide in player housing | Hide the window while you are inside your house or on your plot. Default: off. |
| `window.visibility.hideInPetBattle` | Hide in pet battles | Hide the window while a pet battle is on screen. Default: off. |
| `window.visibility.hideWhenDead` | Hide while dead | Hide the window while you are dead or a ghost. Default: off. |
| `window.visibility.hideInCombat` | Hide in combat | Hide the window while you are fighting. Default: off. |
| `window.visibility.hideOutOfCombat` | Hide out of combat | Hide the window whenever you are not fighting. Default: off. |

### D-20. Words: Windows > Columns > Column header

Question id `SETTINGS:words:columns/Column header`. Findings: SR-16. Options: **fix**, keep.

*Use the skin's shadow* names a row called *Draw shadow*. Background color says "Transparent by default" and "Default: the skin's color" in one text, and tells the strip's history.

| Row | Label | Tooltip after |
|---|---|---|
| `window.columnHeader.size` | Font size | Height of the text, in points. Default: 11. |
| `window.columnHeader.colorMode` | Font color mode | What colors the column labels. Per-statistic draws each label in its own column's color. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. |
| `window.columnHeader.colorFromSkin` | Use the skin's color | Draw the column labels in the skin's HUD label color while the mode is Custom. The font color is kept but not read while this is on. Default: on. |
| `window.columnHeader.shadowFromSkin` | Use the skin's shadow | Draw the column labels in the skin's text shadow. Font shadow is kept but not read while this is on. Default: on. |
| `window.columnHeader.bgColor` | Background color | Color drawn behind the column header strip. Default: the skin's color. Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies. |
| `window.columnHeader.bgColorMode` | Background color mode | What colors the strip behind the column labels. Per-statistic tints the strip behind each label in its own column's color. Default: Custom color. Per-statistic colors are set on the General page > Statistic colors. |
| `window.columnHeader.bgColorFromSkin` | Use the skin's color | Draw the strip in the skin's list header color while the mode is Custom. The background color is kept but not read while this is on. Default: on. |

### D-21. Words: General > Master controls

Question id `SETTINGS:words:general/Master controls`. Findings: SR-17. Options: **fix**, keep.

*Minimap button* is stored for the whole account. The standard opens such a row with *Account-wide: shared by every profile.*; this one says it later and in other words.

| Row | Label | Tooltip after |
|---|---|---|
| `global.minimap.shown` | Minimap button | Account-wide: shared by every profile. Show this addon's button on the minimap. Default: on. |

### D-22. Words: General > Behavior

Question id `SETTINGS:words:general/Behavior`. Findings: SR-18. Options: **fix**, keep.

None of the three rows says its default, and Refresh interval describes the engine.

| Row | Label | Tooltip after |
|---|---|---|
| `data.mergePets` | Merge pets into their owner | Add a pet's numbers to its owner's row instead of giving the pet a row of its own. In combat the game hides the numbers, so a merged pet's part is missing until the fight ends. Default: off. |
| `data.throttle` | Refresh interval (seconds) | How often the windows redraw, in seconds. Lower follows the fight more closely and costs more. Default: 0.25 seconds. |
| `sim.stepDelay` | Simulation step delay (seconds) | Paces /mm sim: how long the simulator waits between two steps, in seconds. A change takes effect from the next step. Default: 1 second. |

## Standards check

- **Labels** stay within 40 characters, sentinels sit in the label's parenthesis, and units are in the label
  (options-ui-§21, §32).
- **Tooltips** run in the standard's order: scope, what it changes, side effect, default, then *Needs ...* or
  *Multiplied by ...* (options-ui-§32).
- **Color swatches** are never grayed out, because their opacity always applies (options-ui-§17). Only the other
  dependent rows are.
- **New defaults** are today's values, exactly (options-ui-§26). No migration is needed.
- **Composed rows** get their new words through the composer's own fields, not by patching a finished row
  (anti-pattern #106). Where `dress()` patches one today, the change moves it.
- **Density** stays inside the limits: Frame > Rows > Grid goes to 6 rows and Tooltip > General to 6.

## Trade-offs

- **Control opacity.** Graying it out while the reveal is off means turning the reveal on first. The code argued for the
  other way. The proposal follows the standard, and *keep* on that tab's decision is a fair answer.
- **A row for the Insights scale** adds a third scale to General. Folding it into Master scale is tidier and changes what
  some players see on update, so it was not chosen.
- **The column header strip** stays always drawn. Hiding it would leave a grid with unnamed numbers and no way to sort.

## Mockups

Windows > Tooltip > General (one new row, no headings):

```
[x] Show tooltips   NEW
Tooltip side      [Beside the window v]   Tooltip scale     [----|----] 1
X offset (px)     [----|----] 0           Y offset (px)     [----|----] 0
[ ] Hide tooltips in combat
```

Windows > Tooltip > Contents > Deaths:

```
Maximum deaths (0 = all)  [--|------] 12   NEW    Death timestamps  [Time of day v]
[x] Name the killer                               [ ] Name the killing spell
```

Windows > Frame > Rows > Grid:

```
Row height (px)   [--|------] 16          Row spacing (px)                  [|--------] 1
Column spacing (px) [-|-----] 2   NEW     Maximum rows (0 = as many as fit) [|--------] 0
Growth direction  [Down v]                [x] Always show yourself
```

Column spacing at 0, at its default of 2, and at 10:

```
|412.0K|96.1K|12|     | 412.0K | 96.1K | 12 |     |   412.0K   |   96.1K   |   12   |
```

General > Window:

```
[x] Fade windows and displays
Fade-in duration (s)  [--|----] 0.2       Fade-out duration (s)  [--|----] 0.2
Tool window scale     [---|---] 1         Insights window scale  [---|---] 1   NEW
```

## Fixed by design: the draft

| Finding | Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|---|
| SC-1 | Meter window: Smallest window size | `modules/Window_Placement.lua:141` | name column plus 50 px a column | Below it a number no longer fits its column | A column can hold a shorter number format | pending |
| SC-2 | Title bar: Always drawn | `modules/Window_Header.lua` | on | The owner ruled on 2026-12-14 that the title bar always draws; it carries the drag, the menus and the controls | A player asks for a bar-free window | pending |
| SC-3 | Title bar: Fight name's widest width | `modules/Window_Header.lua:75` | 220 px | Title bar geometry: a longer name would push the controls out | The title bar gets a second line | pending |
| SC-4 | Title bar: Fold marker's gap | `modules/Window_Header.lua:79` | 12 px | Title bar geometry | The title bar is laid out again | pending |
| SC-5 | Header controls: Art size inside a button | `modules/HeaderControls.lua:131` | 0.72 of the button | Button geometry; Control size sets the size a player sees | The icon set changes its padding | pending |
| SC-6 | Column header strip: Always drawn | `modules/Window_Header.lua` | on | The strip names each number and is where sorting is chosen | Sorting gets another control, or a player asks for a bare grid | pending |
| SC-7 | Column header strip: Height | `modules/Window.lua:112` | one row's height | It follows Row height, so the grid keeps one rhythm | The header font no longer fits a row at a size a player uses | pending |
| SC-9 | Columns: Narrowest column | `core/Constants.lua:259` | 50 px | Below it a number is cut | A column can hold a shorter number format | pending |
| SC-10 | Columns: Equal widths; the Player column follows the name length | `core/Constants.lua:439` | 118 px reference, 46 px floor, 9 px pad | Column geometry; Width and Maximum name length already move it | A player asks to size one column | pending |
| SC-11 | Rows: Most rows a window draws | `core/Constants.lua:645` | 40 | The largest group is 40 players, and the cap bounds the frame pool | The game adds a larger group | pending |
| SC-12 | Rows: Width of the own-row edge | `modules/Row.lua:1064` | 3 px | Row geometry; the skin draws its own marker | A player reports the edge is hard to see | pending |
| SC-13 | Cells: Percent shown to one decimal | `modules/Format.lua:713` | 0.1% | Column width is measured against it | A player asks for whole percents | pending |
| SC-15 | Row motion: Length, share of a refresh, smallest slide, flash strength | `core/Constants.lua:658` | 0.2 s, 80%, 0.5 px, 30% | A motion must end before the next refresh; a longer one would show old numbers | The refresh no longer redraws the whole grid | pending |
| SC-18 | Meter tooltip: Icon and bar height | `modules/Tooltip.lua:112` | 14 px | Tooltip line geometry: icon, bar and text share one line height | Tooltip font size grows past the line | pending |
| SC-19 | Meter tooltip: Name, spell and killer columns | `modules/Tooltip.lua:924` | 25, 22 and 16 characters | Tooltip geometry: it keeps the number columns lined up | A player reports a cut name that matters | pending |
| SC-20 | Meter tooltip: Spells and enemies read per tooltip | `modules/Tooltip.lua:120` | 64 (enemies the same, modules/Targets.lua) | A limit on work per hover; the lists shown are far shorter | A Maximum row is allowed past 40 | pending |
| SC-21 | Print to Chat: What a line carries | `modules/Export.lua:484` | rank, name, total, then per second and percent | The game limits a chat line's length, and hidden numbers cannot be measured first | A player asks for a shorter line | pending |
| SC-22 | Insights window: Size | `modules/Insights_View.lua:58` | 600 by 640 px | The charts and cards are laid out for this width | Insights gains a second layout | pending |
| SC-24 | Insights window: Position | `modules/Insights_View.lua:339` | centered at every open; can be dragged | It is opened, read and closed; it is not part of the display | A player asks for it to stay where they put it | pending |
| SC-25 | Insights window: Cards in a line, padding, wheel step, cause column | `modules/Insights_View.lua:62` | 4, 10 px, 40 px, 150 px | Geometry of a complex window | Insights is laid out again | pending |
| SC-26 | Settle time after mounting, dying or a zone change | `core/Constants.lua:620` | 0.5 s | The game reports the old state for a moment; a shorter wait reads it wrong | The game sends a settled event | pending |
| SC-27 | Insights refresh delay | `modules/Insights_View.lua:68` | 0.2 s | It gathers one fight's burst of updates into one rebuild | Insights shows live numbers in combat | pending |
| SC-28 | Players remembered for names and roles | `modules/Roster.lua:200` | 160 | A memory limit with no meaning for a player | Names go missing in a large group | pending |
| SC-29 | Spells listed in a breakdown | `modules/DrillDown.lua:126` | 40 | The same cap as the rows of a window; the list scrolls | A player uses more than 40 spells in one fight | pending |
| SC-30 | Wheel step in a meter window | `modules/Window_Frame.lua:203` | one row | The list moves in whole rows, so a step is one row | A player asks for faster scrolling | pending |
| SC-31 | Clicks on a row | `modules/Row.lua:557` | left opens the breakdown, right leaves it | The one way in and the one way out of a breakdown | A second action is added to a row | pending |
| SC-32 | First-run skin picker delay | `core/MultiMeters.lua:367` | 2 s, once | It runs once, after the loading screen | The picker is opened from the idle queue (LibKa0s#182) | pending |

The register itself has no *Finding* column. It is here to tie each row to `02_FINDINGS.md`.

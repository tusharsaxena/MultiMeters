# Settings review 2026-12-30: findings

## Coverage now

65 lines of elements and knobs, Retail only:

| Mark | Lines |
|---|---|
| R | 28 |
| T | 1 |
| L | 3 |
| n/a | 1 |
| — | 32 |

There is no `## Fixed by design` section in `docs/settings-panel.md`, so no line carries `F`. No line is slash-only.
Of the 32 open lines, 4 are proposed as settings (3 decisions), 1 is already tracked as an issue, and the rest are drafted
for the register.

## Missing (SC)

| Id | Priority | What | Where | Value today | Rule | Decision |
|---|---|---|---|---|---|---|
| SC-1 | P3 | Meter window: Smallest window size | `modules/Window_Placement.lua:141` | name column plus 50 px a column | options-ui-§27 | D-4 |
| SC-2 | P3 | Title bar: Always drawn | `modules/Window_Header.lua` | on | options-ui-§27 | D-4 |
| SC-3 | P3 | Title bar: Fight name's widest width | `modules/Window_Header.lua:75` | 220 px | options-ui-§27 | D-4 |
| SC-4 | P3 | Title bar: Fold marker's gap | `modules/Window_Header.lua:79` | 12 px | options-ui-§27 | D-4 |
| SC-5 | P3 | Header controls: Art size inside a button | `modules/HeaderControls.lua:131` | 0.72 of the button | options-ui-§27 | D-4 |
| SC-6 | P3 | Column header strip: Always drawn | `modules/Window_Header.lua` | on | options-ui-§27 | D-4 |
| SC-7 | P3 | Column header strip: Height | `modules/Window.lua:112` | one row's height | options-ui-§27 | D-4 |
| SC-8 | P2 | Columns: Space between two columns | `core/Constants.lua:250` | 2 px | options-ui-§25 | D-2 |
| SC-9 | P3 | Columns: Narrowest column | `core/Constants.lua:259` | 50 px | options-ui-§27 | D-4 |
| SC-10 | P3 | Columns: Equal widths; the Player column follows the name length | `core/Constants.lua:439` | 118 px reference, 46 px floor, 9 px pad | options-ui-§27 | D-4 |
| SC-11 | P3 | Rows: Most rows a window draws | `core/Constants.lua:645` | 40 | options-ui-§27 | D-4 |
| SC-12 | P3 | Rows: Width of the own-row edge | `modules/Row.lua:1064` | 3 px | options-ui-§27 | D-4 |
| SC-13 | P3 | Cells: Percent shown to one decimal | `modules/Format.lua:713` | 0.1% | options-ui-§27 | D-4 |
| SC-14 | P1 | Name cell: Which icon and which art | `modules/Row_NameCell.lua:414` | specialization, else class; the game's art | options-ui-§25 | none: tracked in issue #8, already triaged |
| SC-15 | P3 | Row motion: Length, share of a refresh, smallest slide, flash strength | `core/Constants.lua:658` | 0.2 s, 80%, 0.5 px, 30% | options-ui-§27 | D-4 |
| SC-16 | P2 | Meter tooltip: Shown at all outside combat | `modules/Tooltip.lua:707` | always | options-ui-§25 | D-1 |
| SC-17 | P2 | Meter tooltip: Deaths list length | `modules/Tooltip_Lines.lua:754` | 12 | options-ui-§25 | D-1 |
| SC-18 | P3 | Meter tooltip: Icon and bar height | `modules/Tooltip.lua:112` | 14 px | options-ui-§27 | D-4 |
| SC-19 | P3 | Meter tooltip: Name, spell and killer columns | `modules/Tooltip.lua:924` | 25, 22 and 16 characters | options-ui-§27 | D-4 |
| SC-20 | P3 | Meter tooltip: Spells and enemies read per tooltip | `modules/Tooltip.lua:120` | 64 (enemies the same, modules/Targets.lua) | options-ui-§27 | D-4 |
| SC-21 | P3 | Print to Chat: What a line carries | `modules/Export.lua:484` | rank, name, total, then per second and percent | options-ui-§27 | D-4 |
| SC-22 | P3 | Insights window: Size | `modules/Insights_View.lua:58` | 600 by 640 px | options-ui-§27 | D-4 |
| SC-23 | P2 | Insights window: Scale | `modules/Insights_View.lua:339` | 1, and no setting reaches it | options-ui-§25 | D-3 |
| SC-24 | P3 | Insights window: Position | `modules/Insights_View.lua:339` | centered at every open; can be dragged | options-ui-§27 | D-4 |
| SC-25 | P3 | Insights window: Cards in a line, padding, wheel step, cause column | `modules/Insights_View.lua:62` | 4, 10 px, 40 px, 150 px | options-ui-§27 | D-4 |
| SC-26 | P3 | Settle time after mounting, dying or a zone change | `core/Constants.lua:620` | 0.5 s | options-ui-§27 | D-4 |
| SC-27 | P3 | Insights refresh delay | `modules/Insights_View.lua:68` | 0.2 s | options-ui-§27 | D-4 |
| SC-28 | P3 | Players remembered for names and roles | `modules/Roster.lua:200` | 160 | options-ui-§27 | D-4 |
| SC-29 | P3 | Spells listed in a breakdown | `modules/DrillDown.lua:126` | 40 | options-ui-§27 | D-4 |
| SC-30 | P3 | Wheel step in a meter window | `modules/Window_Frame.lua:203` | one row | options-ui-§27 | D-4 |
| SC-31 | P3 | Clicks on a row | `modules/Row.lua:557` | left opens the breakdown, right leaves it | options-ui-§27 | D-4 |
| SC-32 | P3 | First-run skin picker delay | `core/MultiMeters.lua:367` | 2 s, once | options-ui-§27 | D-4 |

SC for the look: none. Every color, font and texture a player sees comes from a row, a skin token or a listed test
exception, and every look row with a skin value has its *Use the skin's ...* companion.

## Misplaced (SL)

- **SL-1.** Windows > Header > Title bar heads one row with *Layout* (`settings/Schema.lua`; options-ui-§7, a one-row
  section should merge). Part of the Title bar wording decision, because it is one edit.

Nothing else is out of place. The 2026-12-09 rework arranged this panel, and every tab passes the density rules. *Layer*
(one row) is the standard's own exception, and *Simulator* (one row) is the shape the standard names.

## Badly worded (SR)

**Across the panel.** 134 of the 192 drawn rows have no *Default: ...* sentence. 17 are color swatches, which may leave it out,
and the six *Quick style* rows only broadcast a value, so a default would mislead there. The rest should have it
(options-ui-§32). They are counted in their own tab below and not repeated as findings.

| Id | Tab | Severity | What reads badly | Rows re-worded | Where |
|---|---|---|---|---|---|
| SR-1 | Windows > General | Low | *Delete window* opens a confirmation, and its label does not end in an ellipsis (options-ui-§21, a MUST). | 1 | `settings/Windows.lua:459` |
| SR-2 | Windows > Frame > Size and position | Low | *Lock window* is *Lock this window* in the standard's glossary, and its text explains test mode instead of the lock. *Window scale* and *Window opacity* end on how they combine, in different words from the pattern. | 8 | `settings/Schema.lua:246` |
| SR-3 | Windows > Frame > Background and border | Medium | Border style and Border thickness do nothing while Border color mode is Skin, which is the default, yet they stay live and do not say so in the usual words. | 4 | `settings/Schema_Compose.lua:817` |
| SR-4 | Windows > Frame > Rows | Low | *Maximum rows* hides what 0 means, and does not say that 40 is the ceiling. | 10 | `settings/Schema.lua:394` |
| SR-5 | Windows > Header > Title bar | Medium | The Background swatch says it is "not read while the color mode beside it is anything but Custom color", and there is no color mode beside it. It is called *Title bar background* where every other swatch is *Background color*. *Layout* is a heading over one row. | 3 | `settings/Schema.lua:511` |
| SR-6 | Windows > Header > Text | Low | *Use the skin's shadow* names a row called *Draw shadow*. The row is called *Font shadow*. | 5 | `settings/Schema_Compose.lua:850` |
| SR-7 | Windows > Header > Controls | Low | *Control opacity* does nothing while Reveal controls on hover is off, and stays live. The code chose that on purpose ("a two-visit job", `modules/HeaderControls.lua`); no ruling records it. | 14 | `settings/Schema.lua:795` |
| SR-8 | Windows > Bars > Bar | Medium | Two tooltips tell the setting's history ("which is what this setting has always drawn", "It used to be the skin's own edge color, which no setting could reach"). The rows that need Show border do not say so. | 14 | `settings/Schema_Compose.lua:1029` |
| SR-9 | Windows > Bars > Text | Low | *Use the skin's shadow* names a row called *Draw shadow*. *Maximum name length* hides what 0 means. *Number format* argues its design. | 9 | `settings/Schema.lua:870` |
| SR-10 | Windows > Bars > Icons | Low | Position, border and size do nothing while Show icon is off, and stay live. | 4 | `settings/Schema.lua:884` |
| SR-11 | Windows > Tooltip > General | Low | The offsets say *Nudge*, a word the glossary rules out, and *Hide tooltips in combat* argues its case. | 5 | `settings/Schema.lua:937` |
| SR-12 | Windows > Tooltip > Contents | Low | Maximum spells and Maximum targets do nothing while their lists are off, and stay live. *Show targets* is off by default, so its slider is dead as shipped. | 8 | `settings/Schema.lua:994` |
| SR-13 | Windows > Tooltip > Bar | Low | Units are missing from the thickness and spacing texts, and Border style explains a pixel height. | 9 | `settings/Schema_Compose.lua:1200` |
| SR-14 | Windows > Tooltip > Text | Low | *Use the skin's shadow* names a row called *Draw shadow*. Font size is described in pixels; the glossary says points. | 4 | `settings/Schema_Compose.lua:1236` |
| SR-15 | Windows > Visibility > Rules | Low | None of the 17 rows says its default, and *Hide while dead* argues for its own. | 17 | `settings/Schema_General.lua:58` |
| SR-16 | Windows > Columns > Column header | Medium | *Use the skin's shadow* names a row called *Draw shadow*. Background color says "Transparent by default" and "Default: the skin's color" in one text, and tells the strip's history. | 7 | `settings/Schema_Compose.lua:1330` |
| SR-17 | General > Master controls | Low | *Minimap button* is stored for the whole account. The standard opens such a row with *Account-wide: shared by every profile.*; this one says it later and in other words. | 1 | `settings/Schema_Compose.lua:620` |
| SR-18 | General > Behavior | Low | None of the three rows says its default, and Refresh interval describes the engine. | 3 | `settings/Schema_General.lua:247` |

## Upstream items

None. Everything found is in this addon's own text or layout.

## Side findings

Noticed on the way. Changed only if the owner says so; `/dev-copilot:review` is their home.

- `docs/settings-panel.md` says the Insights window keeps Master scale. It has no scale at all: only
  `modules/Window_Frame.lua` reads `NS.MasterSetting("scale")`. D-3 corrects the sentence either way it is ruled.
- `modules/Row.lua` carries a `role` bar color mode (`ROLE_COLORS`, `roleModeColor`) that no dropdown offers.
- `Tooltip.lua` falls back to `showDeathSpell` on, while the shipped default is off. Only a window without the key would
  show the difference.
- `COLUMN_GAP` is also read by a migration (`core/Database_Migrations.lua`). D-2 has to leave that use at 2.

## Taste notes

- *Use the skin's color* appears twice on three tabs, once for the bar and once for its border. The headings keep them
  apart.
- *General visibility* and the *Visibility* entry sit on two pages. The tooltips point at each other.

## For another part

All three parts ran, so nothing is handed over.

## Carried forward

Nothing: there is no earlier bundle under `docs/settings/`. The audit's open rows (MM-A-44 to MM-A-48, MM-A-06) are asked by
the audit and are not repeated. MM-A-48 is about the Insights window's title bar controls, not its scale.

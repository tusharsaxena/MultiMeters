-- locales/enUS.lua
--
-- The default (and currently only) localization. `L` carries the metatable
-- fallback the standard mandates (anti-patterns #2): any missing key returns the
-- KEY ITSELF, so a module can ship `L["Some New String"]` without this file
-- having been updated first, and a partial translation degrades to English one
-- string at a time rather than rendering nil.
--
-- Keys ARE the English string. Translators copy this file, change the
-- right-hand sides, and rename it (deDE.lua, frFR.lua); the left-hand sides
-- never change, which is what keeps a call site stable across every locale.
--
-- ORGANIZATION mirrors the settings panel, page by page — but "the order the
-- pages appear" is not one order, and this file does not pretend it is.
-- `MultiMeters.toc` registers General before Windows, so the TREE reads
-- General · Windows · Frame · Header · Bars · Tooltip · Visibility · Columns ·
-- Profiles; `settings/Schema.lua` declares its rows Windows · Frame · Header ·
-- Bars · Tooltip · Visibility · Columns · General, General second-to-last. This
-- file's own page-name block and section comments follow the SCHEMA order,
-- because that is the file whose neighboring rows this file's neighboring
-- strings exist to translate — a reader adding a Bars string wants Bars
-- strings around it, not General's. Do not take either order as the one true
-- order; they answer different questions and have differed since before this
-- file's settings-panel-redesign pass. Within a page, `group` is now a TAB
-- label — the flow engine emits one tab per group, partitioned in declaration
-- order — rather than a section heading on a scrolling page. Shared
-- vocabulary (anchor points, font flags, yes/no) is collected at the end so
-- it is not duplicated into each page's block.
--
-- NOTE FOR LIBKA0S ADOPTERS: never pass this table as a library descriptor's
-- `L`. The fallback makes it answer a string for EVERY key, which shadows the
-- library's own strings entirely. Pass a plain table of just the keys you
-- actually translate (see the "L trap" section of LibKa0s' README).
--
-- locales/ loads FIRST in the TOC, ahead of core/, so this file bootstraps the
-- namespace itself.

local _, NS = ...

local L = setmetatable({}, {
    __index = function(_, k) return k end,
})
NS.L = L

-- ---------------------------------------------------------------------------
-- Addon shell
-- ---------------------------------------------------------------------------

-- The Show window key's label in this addon's section of Options -> Keybindings, and its row on the
-- General page's Keybindings tab, with the row's tooltip (core/LauncherSetup.lua's NS.BINDINGS,
-- launcher-§6).
L["Toggle meter windows"] = "Toggle meter windows"
L["Shows or hides every meter window, as /mm toggle does."] =
    "Shows or hides every meter window, as /mm toggle does."
-- The General page's Defaults tooltip; settings/General.lua appends the library's "Key bindings are
-- not changed." (options-ui-§20). It names what the press does beyond the page (the 2026-12-09
-- settings rework, C-2): Lock frame unlocks every window, and the minimap row is vetoed.
L["Restore Master controls, Behavior, Statistic colors, Window and Skin to their shipped values. This unlocks every window and ends Test mode and Sim mode. Minimap button is kept."] =
    "Restore Master controls, Behavior, Statistic colors, Window and Skin to their shipped values. This unlocks every window and ends Test mode and Sim mode. Minimap button is kept."
L["A multi-column group meter: one row per player, one column per statistic."] =
    "A multi-column group meter: one row per player, one column per statistic."
L["Multi Meters"] = "Multi Meters"
-- The shipped name of a window, numbered off how many exist.
L["Multi Meters #%d"] = "Multi Meters #%d"

-- ---------------------------------------------------------------------------
-- Statistics — the column catalog (core/Constants.lua's STATS[].label)
-- ---------------------------------------------------------------------------

L["Damage"] = "Damage"
L["Healing"] = "Healing"
L["Absorbs"] = "Absorbs"
L["Interrupts"] = "Interrupts"
L["Dispels"] = "Dispels"
L["Damage Taken"] = "Damage Taken"
L["Avoidable Damage"] = "Avoidable Damage"
L["Deaths"] = "Deaths"
L["Enemy Damage Taken"] = "Enemy Damage Taken"

-- Short column headers, at the width a default column gives them.
L["DMG"] = "DMG"
L["HEAL"] = "HEAL"
L["ABS"] = "ABS"
L["INT"] = "INT"
L["DIS"] = "DIS"
L["DTK"] = "DTK"
L["AVD"] = "AVD"
-- Column-header forms, for the stats whose full label does not fit a column.
L["Avoidable"] = "Avoidable"
L["Taken"] = "Taken"
L["Enemy Taken"] = "Enemy Taken"
L["DTH"] = "DTH"
L["EDT"] = "EDT"

L["Player"] = "Player"
L["Total"] = "Total"
L["Per second"] = "Per second"
L["Smart value (Per Second or Absolute)"] = "Smart value (Per Second or Absolute)"
L["Smart value (Absolute | Per Second)"] = "Smart value (Absolute | Per Second)"
L["Absolute value"] = "Absolute value"
L["Per second value"] = "Per second value"
L["Percent"] = "Percent"

-- ---------------------------------------------------------------------------
-- Page names
-- ---------------------------------------------------------------------------

L["Windows"] = "Windows"
L["Frame"] = "Frame"
L["Header"] = "Header"
L["Rows"] = "Rows"
L["Bars"] = "Bars"
L["Text"] = "Text"
L["Icons"] = "Icons"
L["Tooltip"] = "Tooltip"
L["Visibility"] = "Visibility"
L["Columns"] = "Columns"
L["Sort and segment"] = "Sort and segment"
L["Frame and header buttons"] = "Frame and header buttons"
L["Title bar and title text"] = "Title bar and title text"
L["Bar text and death timestamps"] = "Bar text and death timestamps"
L["Column list"] = "Column list"
L["General"] = "General"
L["Master controls"] = "Master controls"
L["Behavior"] = "Behavior"
L["Statistic colors"] = "Statistic colors"

-- ---------------------------------------------------------------------------
-- Subsection headings (options-ui-§7)
-- ---------------------------------------------------------------------------
--
-- A tab that mixes control types names each kind between them. These are the KIND
-- of control, never a repeat of the tab's own name, and they are drawn by the flow
-- engine whenever a row's `subgroup` changes -- declared by the row, exactly as a
-- tab is.
--
-- "Background" and "Border" are not repeated here: they are already declared
-- below, and one key is one string whichever surface asks for it. Since item 020
-- they are subsection headings on Bars > Bar and Tooltip > Bar.
L["Layout"] = "Layout"
L["Color"] = "Color"
-- General > Behavior's two data rows (the 2026-12-09 settings rework, C-1), and Header >
-- Controls' merged size-and-fade heading (C-5).
L["Meter data"] = "Meter data"
L["Size and opacity"] = "Size and opacity"
L["Icon"] = "Icon"
L["All surfaces"] = "All surfaces"
L["These colors are worn wherever an element's color mode is set to Per-statistic \226\128\148 a cell's bar and its background (Windows > Bars > Bar), the numbers on it (Windows > Bars > Text), and the column header strip (Windows > Columns > Column header). The name tooltip's all-statistics list always uses them, whatever those modes say."] =
    "These colors are worn wherever an element's color mode is set to Per-statistic \226\128\148 a cell's bar and its background (Windows > Bars > Bar), the numbers on it (Windows > Bars > Text), and the column header strip (Windows > Columns > Column header). The name tooltip's all-statistics list always uses them, whatever those modes say."
L["Profiles"] = "Profiles"

-- ---------------------------------------------------------------------------
-- Windows page
-- ---------------------------------------------------------------------------

L["Active window"] = "Active window"
L["Which window every section of this page applies to. Each window is configured independently."] =
    "Which window every section of this page applies to. Each window is configured independently."
L["Window"] = "Window"
-- The General page's Window tab (LibKa0s#98, LibKa0s-Options-1.0's FadeRows): the library's words,
-- passed back to it as `strings` so a translation reaches them.
L["Fade windows and displays"] = "Fade windows and displays"
L["Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once."] =
    "Fade this addon's windows and displays in when they open and out when they close, instead of showing and hiding them at once."
L["Fade-in duration (s)"] = "Fade-in duration (s)"
L["How long a window or display takes to fade in, in seconds. 0 shows it at once."] =
    "How long a window or display takes to fade in, in seconds. 0 shows it at once."
L["Fade-out duration (s)"] = "Fade-out duration (s)"
L["How long a window or display takes to fade out, in seconds. 0 hides it at once."] =
    "How long a window or display takes to fade out, in seconds. 0 hides it at once."
L["Tool window scale"] = "Tool window scale"
L["Insights window scale"] = "Insights window scale"
L["Scale of the Insights window. Separate from Master scale."] = "Scale of the Insights window. Separate from Master scale."
L["Window name"] = "Window name"
-- A rename to a blank (or all-whitespace) name, answered by WindowManager:Rename.
L["A window name cannot be empty."] = "A window name cannot be empty."
L["Name shown in this picker and, optionally, in the window's own header."] =
    "Name shown in this picker and, optionally, in the window's own header."
L["New window"] = "New window"
L["Create a new window with the default settings."] =
    "Create a new window with the default settings."
L["Duplicate window"] = "Duplicate window"
L["Create a copy of the active window, including every setting and column."] =
    "Create a copy of the active window, including every setting and column."
L["Delete window…"] = "Delete window…"
L["Delete the active window. This cannot be undone."] =
    "Delete the active window. This cannot be undone."
L["Delete the window '%s'?"] = "Delete the window '%s'?"
L["Copy settings from"] = "Copy settings from"
L["The window to copy from. Pick what to copy beside it, then press Copy."] =
    "The window to copy from. Pick what to copy beside it, then press Copy."
L["Settings to copy"] = "Settings to copy"
L["Copy every setting, or just one group. Groups follow where a setting is stored, so header buttons copy with the frame."] = "Copy every setting, or just one group. Groups follow where a setting is stored, so header buttons copy with the frame."
L["Everything"] = "Everything"
L["Copy"] = "Copy"
L["Copy the chosen settings from the source window onto this one."] =
    "Copy the chosen settings from the source window onto this one."
L["The last window cannot be deleted."] = "The last window cannot be deleted."
L["Source window"] = "Source window"
L["General has no settings to restore. The window's name is kept."] =
    "General has no settings to restore. The window's name is kept."
L["Restore every tab of the entry selected on the left, for the window in the band, to its defaults. On Columns that includes the shipped column list. General has nothing to restore: the window's name is kept. The General page's Defaults also unlocks every window."] =
    "Restore every tab of the entry selected on the left, for the window in the band, to its defaults. On Columns that includes the shipped column list. General has nothing to restore: the window's name is kept. The General page's Defaults also unlocks every window."
-- The Windows page's rail (MultiMeters#55): one tooltip per entry.
L["Rename, duplicate or delete this window, and copy settings from another window. New window is beside the picker above."] =
    "Rename, duplicate or delete this window, and copy settings from another window. New window is beside the picker above."
L["This window's size, position, quick style, background, border and rows."] =
    "This window's size, position, quick style, background, border and rows."
L["This window's title bar, its text and its buttons."] = "This window's title bar, its text and its buttons."
L["How this window's bars, their text and their icons look."] =
    "How this window's bars, their text and their icons look."
L["What this window's tooltip shows, and how it looks."] = "What this window's tooltip shows, and how it looks."
L["Where and when this window is shown."] = "Where and when this window is shown."
L["Which statistics this window shows, in what order, and how the column headers look."] =
    "Which statistics this window shows, in what order, and how the column headers look."
L["Window '%s' created."] = "Window '%s' created."
L["Window '%s' deleted."] = "Window '%s' deleted."
L["Copied %s from '%s'."] = "Copied %s from '%s'."

-- ---------------------------------------------------------------------------
-- Frame page
-- ---------------------------------------------------------------------------

L["Size and position"] = "Size and position"
-- Size and position's three headings, options-ui-§16's own names (the 2026-12-09 settings
-- rework, C-10; Geometry and Placement before it). Size is declared on the Header page below.
L["Position"] = "Position"
L["Layer"] = "Layer"
L["Quick style"] = "Quick style"
L["Width (px)"] = "Width (px)"
L["Window width in pixels."] = "Window width in pixels."
L["Height (px)"] = "Height (px)"
L["Window height in pixels."] = "Window height in pixels."
L["Window scale"] = "Window scale"
L["Scale multiplier applied to the whole window."] = "Scale multiplier applied to the whole window."
L["Multiplied by Master scale on the General page > Master controls."] =
    "Multiplied by Master scale on the General page > Master controls."
L["Window opacity"] = "Window opacity"
L["Overall opacity of the window."] = "Overall opacity of the window."
L["Multiplied by Master opacity on the General page > Master controls."] =
    "Multiplied by Master opacity on the General page > Master controls."
L["Frame strata"] = "Frame strata"
L["Which layer the window sits in relative to the rest of your interface."] =
    "Which layer the window sits in relative to the rest of your interface."
L["Low"] = "Low"
L["Medium"] = "Medium"
L["High"] = "High"
L["Dialog"] = "Dialog"
L["Background color"] = "Background color"
L["Color drawn behind the rows. Not read while the mode beside it is Skin."] =
    "Color drawn behind the rows. Not read while the mode beside it is Skin."
L["Border style"] = "Border style"
L["LibSharedMedia border texture drawn around the window. Read only under Class or Custom color."] =
    "LibSharedMedia border texture drawn around the window. Read only under Class or Custom color."
L["Border thickness (px)"] = "Border thickness (px)"
L["Border edge size in pixels."] = "Border edge size in pixels."
L["Border edge size in pixels. Read only under Class or Custom color."] =
    "Border edge size in pixels. Read only under Class or Custom color."
L["Border color"] = "Border color"
L["Color of the window border. Not read while the mode beside it is Skin."] =
    "Color of the window border. Not read while the mode beside it is Skin."
L["Background and border"] = "Background and border"
L["Padding (px)"] = "Padding (px)"
L["Gap in pixels between the window edge and the rows inside it."] =
    "Gap in pixels between the window edge and the rows inside it."
L["Lock window"] = "Lock window"
L["When unlocked you can drag the window to reposition it and drag its corner to resize. Nothing else changes \226\128\148 for placeholder rows use Test mode (the General page > Master controls). Lock frame there locks or unlocks every window at once."] =
    "When unlocked you can drag the window to reposition it and drag its corner to resize. Nothing else changes \226\128\148 for placeholder rows use Test mode (the General page > Master controls). Lock frame there locks or unlocks every window at once."
L["When unlocked you can drag the window to reposition it, and it fills with placeholder data so you can see the layout."] =
    "When unlocked you can drag the window to reposition it, and it fills with placeholder data so you can see the layout."
L["Keep on screen"] = "Keep on screen"
L["Prevent the window from being dragged off the edge of the screen."] =
    "Prevent the window from being dragged off the edge of the screen."
L["Show close button"] = "Show close button"
L["Draw a close button in the title bar."] = "Draw a close button in the title bar."
L["Show close"] = "Show close"
L["Show minimize"] = "Show minimize"
L["Collapse the window to its title bar and back."] = "Collapse the window to its title bar and back."
L["Show lock"] = "Show lock"
L["Lock or unlock the window for dragging."] = "Lock or unlock the window for dragging."
L["Show settings"] = "Show settings"
L["Open this addon's settings at the window you clicked."] = "Open this addon's settings at the window you clicked."
L["Show fight name"] = "Show fight name"
L["Name the fight this window is showing, in the header to the left of the controls."] =
    "Name the fight this window is showing, in the header to the left of the controls."
L["Show segment picker"] = "Show segment picker"
L["Choose which fight this window shows. The fight name beside the buttons is turned on and off by Show fight name."] = "Choose which fight this window shows. The fight name beside the buttons is turned on and off by Show fight name."
L["Show reset"] = "Show reset"
L["Clear every recorded combat session. Asks first -- it wipes the game's own meter data too, not just this addon's."] = "Clear every recorded combat session. Asks first -- it wipes the game's own meter data too, not just this addon's."
L["Show export"] = "Show export"
L["Export this window's segment to CSV or to chat."] = "Export this window's segment to CSV or to chat."
L["Reveal controls on hover"] = "Reveal controls on hover"
L["Fade every control except the one under the pointer. Off keeps them all visible."] = "Fade every control except the one under the pointer. Off keeps them all visible."
L["Minimized"] = "Minimized"
L["Collapsed to the title bar. The window's stored height is untouched, so expanding restores it exactly."] = "Collapsed to the title bar. The window's stored height is untouched, so expanding restores it exactly."
-- The four hidden rows the window's own header controls write (issue #50): the
-- segment menu's Current / Overall entries, and a click on a column header.
L["Read the current pull, or the accumulated totals for the whole run. Chosen from the header's segment menu."] =
    "Read the current pull, or the accumulated totals for the whole run. Chosen from the header's segment menu."
L["Which column's numbers decide the row order. Chosen by clicking a column header."] =
    "Which column's numbers decide the row order. Chosen by clicking a column header."
L["A stored fight to read instead of the session, picked from the header's segment menu. 0 pins none."] =
    "A stored fight to read instead of the session, picked from the header's segment menu. 0 pins none."
L["How rows are ordered: by value, by name, in the game's order or in group order. The Player header chooses by name."] =
    "How rows are ordered: by value, by name, in the game's order or in group order. The Player header chooses by name."
L["Put the smallest numbers at the top. Clicking the sort column's header again flips it."] =
    "Put the smallest numbers at the top. Clicking the sort column's header again flips it."
L["Control color mode"] = "Control color mode"
L["What colors the header controls at rest. Skin is the skin's icon color."] =
    "What colors the header controls at rest. Skin is the skin's icon color."
L["Control color"] = "Control color"
L["Color the header controls are drawn in. Not read while the mode beside it is Skin."] =
    "Color the header controls are drawn in. Not read while the mode beside it is Skin."
L["Control hover color mode"] = "Control hover color mode"
L["What colors a header control while the pointer is over it. Skin is the skin's hover color."] =
    "What colors a header control while the pointer is over it. Skin is the skin's hover color."
L["Control hover color"] = "Control hover color"
L["Color the control under the pointer is drawn in. Not read while the mode beside it is Skin."] =
    "Color the control under the pointer is drawn in. Not read while the mode beside it is Skin."
L["Control opacity"] = "Control opacity"
L["How faint a control NOT under the pointer is drawn, while Reveal controls on hover is on. With the reveal off there is nothing faded and this is not read."] =
    "How faint a control NOT under the pointer is drawn, while Reveal controls on hover is on. With the reveal off there is nothing faded and this is not read."
L["Control hover opacity"] = "Control hover opacity"
L["How opaque the control under the pointer is drawn. With Reveal controls on hover off, every control sits at this."] =
    "How opaque the control under the pointer is drawn. With Reveal controls on hover off, every control sits at this."
L["Control size (px)"] = "Control size (px)"
L["How large each header control is drawn, in pixels."] = "How large each header control is drawn, in pixels."
L["Show resize grip"] = "Show resize grip"
L["Draw a drag handle in the bottom-right corner for resizing."] =
    "Draw a drag handle in the bottom-right corner for resizing."
L["Reset position"] = "Reset position"
L["Move the window selected on the Windows page back to the center of the screen. Only that window moves."] =
    "Move the window selected on the Windows page back to the center of the screen. Only that window moves."

-- ---------------------------------------------------------------------------
-- Header page
-- ---------------------------------------------------------------------------

L["Title bar"] = "Title bar"
L["Font for the window's title and the fight name beside it."] =
    "Font for the window's title and the fight name beside it."
L["What colors the window's title and the fight name beside it. Skin is the skin's title color; Class color is your own -- a window-wide strip has no other class it could mean."] =
    "What colors the window's title and the fight name beside it. Skin is the skin's title color; Class color is your own -- a window-wide strip has no other class it could mean."
L["Color of the window's title and the fight name beside it. Not read while the mode beside it is Skin."] =
    "Color of the window's title and the fight name beside it. Not read while the mode beside it is Skin."
L["Controls"] = "Controls"
L["Shown"] = "Shown"
L["Size"] = "Size"

L["Font color mode"] = "Font color mode"
L["Background color mode"] = "Background color mode"
-- The three color modes options-ui-§17 asked this addon to add beside swatches
-- that had none. No "per statistic", because a border and a window backdrop are the
-- surfaces it cannot say anything true about; the window's two take Skin, Class color
-- and Custom color (MM-A1), the bar borders' Class color and Custom color.
L["Border color mode"] = "Border color mode"
L["What colors the fill inside the window. Skin is the skin's own window fill; Class color is your own -- a window is not about any one row."] =
    "What colors the fill inside the window. Skin is the skin's own window fill; Class color is your own -- a window is not about any one row."
L["What draws the edge around the window. Skin is the skin's own edge -- its style, thickness and color -- and the style and thickness above apply under Class or Custom color. Class color is your own."] =
    "What draws the edge around the window. Skin is the skin's own edge -- its style, thickness and color -- and the style and thickness above apply under Class or Custom color. Class color is your own."
L["What colors the outline around each bar. Class is the class of the row being drawn."] =
    "What colors the outline around each bar. Class is the class of the row being drawn."
L["What colors the border around each spell bar. Class is the player you are hovering."] =
    "What colors the border around each spell bar. Class is the player you are hovering."
L["What colors the column labels. Per-statistic gives each label its own column's color, which is the one surface where that is literally per column."] =
    "What colors the column labels. Per-statistic gives each label its own column's color, which is the one surface where that is literally per column."
L["What colors the strip behind the column labels. Per-statistic tints each label's own cell with that column's color, which is the one surface where that is literally per column."] =
    "What colors the strip behind the column labels. Per-statistic tints each label's own cell with that column's color, which is the one surface where that is literally per column."
L["What colors the numbers and names. Class is the class of the row being drawn; Per-statistic is the color of the column each cell sits in."] =
    "What colors the numbers and names. Class is the class of the row being drawn; Per-statistic is the color of the column each cell sits in."
L["What colors the tooltip's text. Class is the class of the player you are hovering; Per-statistic is the color of the column the grid is sorted by."] =
    "What colors the tooltip's text. Class is the class of the player you are hovering; Per-statistic is the color of the column the grid is sorted by."

-- TWO tabs for the title bar now: "Title bar" for whether it shows, its height
-- and its background, and "Text" ("Title text" until the 2026-12-09 settings
-- rework) for the face drawn on it and its alignment. The column-label strip below it moved to its own page (the
-- Columns page it labels), and the meter's own controls (close, minimize,
-- segment picker...) and how they are drawn share one Controls tab.
L["Color mode (all surfaces)"] = "Color mode (all surfaces)"
L["Set the color mode of every bar and header in this window at once. Text colors are left alone — they sit on top of these surfaces and have to contrast with them. Each surface is still its own setting, so you can change one afterwards without changing the rest."] =
    "Set the color mode of every bar and header in this window at once. Text colors are left alone — they sit on top of these surfaces and have to contrast with them. Each surface is still its own setting, so you can change one afterwards without changing the rest."

L["Bar texture (all surfaces)"] = "Bar texture (all surfaces)"
L["Set the bar texture for the grid and the tooltip at once. Each of them is still its own setting."] =
    "Set the bar texture for the grid and the tooltip at once. Each of them is still its own setting."
L["Font (all surfaces)"] = "Font (all surfaces)"
L["Set the font for the cell text, both header strips and the tooltip at once. Each of them is still its own setting."] =
    "Set the font for the cell text, both header strips and the tooltip at once. Each of them is still its own setting."
L["Font outline (all surfaces)"] = "Font outline (all surfaces)"
L["Set the font outline for the cell text, both header strips and the tooltip at once. Each of them is still its own setting."] =
    "Set the font outline for the cell text, both header strips and the tooltip at once. Each of them is still its own setting."

-- The header's own Title box and its three "show this too" checkboxes are gone
-- with the strings that labeled them: each said something already on screen.
-- The header draws the window's name now.
L["Title bar height (px)"] = "Title bar height (px)"
L["Height of the title bar in pixels."] = "Height of the title bar in pixels."
L["Title bar background"] = "Title bar background"
L["Use the skin's background"] = "Use the skin's background"
L["Draw the title bar in the skin's title bar color. The color above is kept but not read while this is on."] =
    "Draw the title bar in the skin's title bar color. The color above is kept but not read while this is on."
L["Color drawn behind the title bar. The column-header strip has its own, under Windows > Columns > Column header. Not read while Use the skin's background is on."] =
    "Color drawn behind the title bar. The column-header strip has its own, under Windows > Columns > Column header. Not read while Use the skin's background is on."
L["Text alignment"] = "Text alignment"
L["Where the window's title and the fight name beside it sit horizontally."] = "Where the window's title and the fight name beside it sit horizontally."

-- ---------------------------------------------------------------------------
-- Rows page
-- ---------------------------------------------------------------------------

L["Maximum rows"] = "Maximum rows"
L["Largest number of rows to draw. Set to 0 to draw as many as the window has room for."] =
    "Largest number of rows to draw. Set to 0 to draw as many as the window has room for."
L["Row height (px)"] = "Row height (px)"
L["Height of one row in pixels."] = "Height of one row in pixels."
L["Row spacing (px)"] = "Row spacing (px)"
L["Column spacing (px)"] = "Column spacing (px)"
L["Gap in pixels between adjacent rows."] = "Gap in pixels between adjacent rows."
L["Gap between the columns, in pixels."] = "Gap between the columns, in pixels."
L["Growth direction"] = "Growth direction"
L["Whether rows stack downward from the header or upward from the bottom."] =
    "Whether rows stack downward from the header or upward from the bottom."
L["Grid"] = "Grid"
L["Highlighting"] = "Highlighting"
L["Always show yourself"] = "Always show yourself"
L["Keep your own row visible even when it would fall outside the maximum row count."] =
    "Keep your own row visible even when it would fall outside the maximum row count."
L["Highlight yourself"] = "Highlight yourself"
L["Mark your own row so it stands out at a glance."] =
    "Mark your own row so it stands out at a glance."
L["Alternating background"] = "Alternating background"
L["Shade every other row slightly so the grid is easier to read across."] =
    "Shade every other row slightly so the grid is easier to read across."
L["Highlight on mouseover"] = "Highlight on mouseover"
L["Brighten the row under the cursor."] = "Brighten the row under the cursor."

-- ---------------------------------------------------------------------------
-- Bars page
-- ---------------------------------------------------------------------------

L["Bar"] = "Bar"
L["Bar texture"] = "Bar texture"
L["LibSharedMedia statusbar texture used for every cell's bar."] =
    "LibSharedMedia statusbar texture used for every cell's bar."
L["Bar color mode"] = "Bar color mode"
L["Color bars by the player's class, by which statistic the column shows, or with one color everywhere."] =
    "Color bars by the player's class, by which statistic the column shows, or with one color everywhere."
L["Class color"] = "Class color"
L["Per-statistic color"] = "Per-statistic color"
L["Per-statistic colors are set on the General page > Statistic colors."] =
    "Per-statistic colors are set on the General page > Statistic colors."
L["Custom color"] = "Custom color"
L["Bar color"] = "Bar color"
L["Fill color used when the color mode is set to Custom color."] =
    "Fill color used when the color mode is set to Custom color."
L["Background"] = "Background"
L["Fill"] = "Fill"
L["Bar background color"] = "Bar background color"
L["Color drawn behind the unfilled part of each bar."] =
    "Color drawn behind the unfilled part of each bar."
L["Bar background opacity"] = "Bar background opacity"
L["Background opacity"] = "Background opacity"
L["Opacity of the unfilled part of each bar."] =
    "Opacity of the unfilled part of each bar."
L["Bar opacity"] = "Bar opacity"
L["Opacity of the filled part of each bar."] = "Opacity of the filled part of each bar."
L["Border"] = "Border"
L["Show border"] = "Show border"
L["Draw an outline around each bar."] = "Draw an outline around each bar."
L["How thick the outline around each bar is, in pixels."] =
    "How thick the outline around each bar is, in pixels."
L["Color of the outline around each bar. It used to be the skin's own edge color, which no setting could reach."] =
    "Color of the outline around each bar. It used to be the skin's own edge color, which no setting could reach."
L["Shade every other row slightly so the grid is easier to read across. Sits behind each cell's bar background (Windows > Bars > Bar), so a strong tint there will hide it."] =
    "Shade every other row slightly so the grid is easier to read across. Sits behind each cell's bar background (Windows > Bars > Bar), so a strong tint there will hide it."
L["Draw a thin outline around each bar."] = "Draw a thin outline around each bar."
L["Fill direction"] = "Fill direction"
L["Which edge of the cell each bar grows from."] =
    "Which edge of the cell each bar grows from."
-- The animated fill (issue #23): the client interpolates the bar, so it is legal
-- on a secret and needs no OnUpdate of ours.
L["Animate bar fills"] = "Animate bar fills"
L["Slide each bar to its new length between refreshes instead of jumping. The game draws the motion itself, so it works in combat and costs no extra updates."] =
    "Slide each bar to its new length between refreshes instead of jumping. The game draws the motion itself, so it works in combat and costs no extra updates."
-- The row animations (issue #62, modules/Row_Anim.lua), one switch each. Test mode is static, so each
-- description names the scenario that plays it (test-sim 2026-12-14, TS-25).
L["Slide rows to new ranks"] = "Slide rows to new ranks"
L["When the order changes, each row glides from its old place to its new one instead of jumping. In combat a row is followed by class and spec, so two players of the same class and spec do not slide. Watch it with /mm sim start ranks."] =
    "When the order changes, each row glides from its old place to its new one instead of jumping. In combat a row is followed by class and spec, so two players of the same class and spec do not slide. Watch it with /mm sim start ranks."
L["Fade rows in and out"] = "Fade rows in and out"
L["A player who joins the list fades in, and one who leaves it fades out. Watch it with /mm sim start ranks."] =
    "A player who joins the list fades in, and one who leaves it fades out. Watch it with /mm sim start ranks."
L["Flash changed values"] = "Flash changed values"
L["Briefly light up a cell when its number changes. Out of combat only: in combat the game hides the numbers from addons, so nothing can tell that one changed. Watch it with /mm sim start ranks."] =
    "Briefly light up a cell when its number changes. Out of combat only: in combat the game hides the numbers from addons, so nothing can tell that one changed. Watch it with /mm sim start ranks."

-- ---------------------------------------------------------------------------
-- Text page
-- ---------------------------------------------------------------------------

L["Content"] = "Content"
L["Left text"] = "Left text"
L["What to show on the left of each cell. Set it to Total for the `1.41M  83.2K` pair; leave it empty for the per-second figure alone."] =
    "What to show on the left of each cell. Set it to Total for the `1.41M  83.2K` pair; leave it empty for the per-second figure alone."
L["Right text"] = "Right text"
L["What to show on the right of each cell. Per-second figures are only shown for Damage and Healing."] =
    "What to show on the right of each cell. Per-second figures are only shown for Damage and Healing."
L["Number format"] = "Number format"
L["Abbreviate large numbers (12.4M) or show them in full (12,400,000)."] =
    "Abbreviate large numbers (12.4M) or show them in full (12,400,000)."
L["Abbreviated (12.4M)"] = "Abbreviated (12.4M)"
L["Abbreviated, no decimals (12M)"] = "Abbreviated, no decimals (12M)"
L["Abbreviated, two decimals (12.40M)"] = "Abbreviated, two decimals (12.40M)"
L["Full (12400000)"] = "Full (12400000)"
L["Maximum name length (characters)"] = "Maximum name length (characters)"
L["Truncate a name past this many characters. 0 shows the whole name. The realm is always stripped."] =
    "Truncate a name past this many characters. 0 shows the whole name. The realm is always stripped."
L["Font"] = "Font"
L["Font used for every number in the grid. A monospace font keeps the columns from shifting as the numbers change."] =
    "Font used for every number in the grid. A monospace font keeps the columns from shifting as the numbers change."
L["Font size"] = "Font size"
L["Text size in pixels."] = "Text size in pixels."
L["Font flags"] = "Font flags"
L["Outline and monochrome flags applied to the text. From skin follows the Font outline on the Skin tab."] =
    "Outline and monochrome flags applied to the text. From skin follows the Font outline on the Skin tab."
L["Font shadow"] = "Font shadow"
L["Use class color"] = "Use class color"
L["Draw a drop shadow behind the text so it stays readable over a bright bar."] =
    "Draw a drop shadow behind the text so it stays readable over a bright bar."
L["Font color"] = "Font color"
L["Color of the numbers and names."] = "Color of the numbers and names."
L["Text opacity"] = "Text opacity"
L["Opacity of the numbers and names."] = "Opacity of the numbers and names."

-- ---------------------------------------------------------------------------
-- Icons page
-- ---------------------------------------------------------------------------

L["Show icon"] = "Show icon"
L["Show one icon beside each player's name: their specialization where it is known, and their class where it is not."] =
    "Show one icon beside each player's name: their specialization where it is known, and their class where it is not."
L["Icon size (px)"] = "Icon size (px)"
L["Size of the row icons in pixels."] = "Size of the row icons in pixels."
L["Icon position"] = "Icon position"
L["Which side of the player's name the icons sit on."] =
    "Which side of the player's name the icons sit on."

-- ---------------------------------------------------------------------------
-- Tooltip page
-- ---------------------------------------------------------------------------

L["Tooltip scale"] = "Tooltip scale"
L["How large the tooltip is drawn. It is put back to normal when the tooltip closes, so nothing else in the interface inherits it."] =
    "How large the tooltip is drawn. It is put back to normal when the tooltip closes, so nothing else in the interface inherits it."
L["What colors the filled part of each tooltip bar. Class is the player you are hovering; Per-statistic is the color of the column the grid is sorted by."] =
    "What colors the filled part of each tooltip bar. Class is the player you are hovering; Per-statistic is the color of the column the grid is sorted by."
L["Color of the filled part, when the mode above is Custom."] =
    "Color of the filled part, when the mode above is Custom."
L["Opacity of the filled part of each tooltip bar."] =
    "Opacity of the filled part of each tooltip bar."
L["What colors the unfilled part of each tooltip bar."] =
    "What colors the unfilled part of each tooltip bar."
L["Color of the unfilled part, when the mode above is Custom."] =
    "Color of the unfilled part, when the mode above is Custom."
L["Opacity of the unfilled part of each tooltip bar."] =
    "Opacity of the unfilled part of each tooltip bar."

L["Tooltip side"] = "Tooltip side"
L["Show tooltips"] = "Show tooltips"
L["Show a tooltip when you hover a cell or a name in this window."] =
    "Show a tooltip when you hover a cell or a name in this window."
L["Needs Show tooltips."] = "Needs Show tooltips."
L["The tooltip opens beside the window, so it never covers the rows. Choose which side it tries first; with no room there it opens on the other side."] =
    "The tooltip opens beside the window, so it never covers the rows. Choose which side it tries first; with no room there it opens on the other side."
-- The two choices (AD-92-MM): the rule's own order, right then left, and its mirror.
L["Beside the window"] = "Beside the window"
L["Beside, prefer left"] = "Beside, prefer left"
L["Contents"] = "Contents"
L["Breakdown"] = "Breakdown"
L["Show spell breakdown"] = "Show spell breakdown"
L["List the individual spells behind a cell's number when you hover it."] =
    "List the individual spells behind a cell's number when you hover it."
L["X offset (px)"] = "X offset (px)"
L["Nudge the tooltip sideways from where it opens beside the window. Positive moves it right, negative left. It never moves over the window: the nudge only pushes a tooltip further out on the side it points to."] =
    "Nudge the tooltip sideways from where it opens beside the window. Positive moves it right, negative left. It never moves over the window: the nudge only pushes a tooltip further out on the side it points to."
L["Y offset (px)"] = "Y offset (px)"
L["Nudge the tooltip up or down from where it opens beside the window. Positive moves it up."] =
    "Nudge the tooltip up or down from where it opens beside the window. Positive moves it up."
L["Maximum spells (0 = all)"] = "Maximum spells (0 = all)"
L["How many spells to list in the breakdown before stopping. 0 lists every spell the breakdown found."] =
    "How many spells to list in the breakdown before stopping. 0 lists every spell the breakdown found."
L["Show all statistics on name hover"] = "Show all statistics on name hover"
L["Hovering a player's name shows every enabled statistic for that player at once."] =
    "Hovering a player's name shows every enabled statistic for that player at once."
L["Hide tooltips in combat"] = "Hide tooltips in combat"
L["Suppress tooltips while you are in combat so nothing sits under your cursor mid-pull."] =
    "Suppress tooltips while you are in combat so nothing sits under your cursor mid-pull."

L["LibSharedMedia statusbar texture drawn behind each spell line."] =
    "LibSharedMedia statusbar texture drawn behind each spell line."
L["Line spacing (px)"] = "Line spacing (px)"
L["Gap in pixels between one tooltip line and the next."] =
    "Gap in pixels between one tooltip line and the next."
L["LibSharedMedia border drawn around each spell bar. Most border art is cut for a window rather than a 14px line, so it may look heavy here."] =
    "LibSharedMedia border drawn around each spell bar. Most border art is cut for a window rather than a 14px line, so it may look heavy here."
L["Color of the border around each spell bar."] =
    "Color of the border around each spell bar."

L["Font used for the tooltip's spell names and numbers."] =
    "Font used for the tooltip's spell names and numbers."
L["Tooltip text size in pixels."] = "Tooltip text size in pixels."
L["Outline and monochrome flags applied to the tooltip text. From skin follows the Font outline on the Skin tab."] =
    "Outline and monochrome flags applied to the tooltip text. From skin follows the Font outline on the Skin tab."

L["Tooltip targets"] = "Tooltip targets"
L["Show targets"] = "Show targets"
L["Name the killer"] = "Name the killer"
L["Add whoever landed the killing blow to each line of the Deaths list. Left off a death with no caster to name, such as a fall or a fire."] =
    "Add whoever landed the killing blow to each line of the Deaths list. Left off a death with no caster to name, such as a fall or a fire."
L["Name the killing spell"] = "Name the killing spell"
L["Add the spell that landed the killing blow to each line of the Deaths list. A melee swing is named Melee; a spell the client cannot name is left off."] =
    "Add the spell that landed the killing blow to each line of the Deaths list. A melee swing is named Melee; a spell the client cannot name is left off."
L["On a Damage cell, list which enemies this player hit. Cross-referenced from the enemy damage taken column, so it is unavailable while a pull is in progress."] =
    "On a Damage cell, list which enemies this player hit. Cross-referenced from the enemy damage taken column, so it is unavailable while a pull is in progress."
L["Maximum targets"] = "Maximum targets"
L["How many enemies to list before stopping."] =
    "How many enemies to list before stopping."

-- ---------------------------------------------------------------------------
-- Columns page
-- ---------------------------------------------------------------------------
-- No rows of its own in settings/Schema.lua (the column array is one hidden row,
-- written whole, appended by settings/Schema_Paths.lua). The column-header strip's styling lives here too,
-- under window.columnHeader.* — it LABELS the columns, so it belongs on the
-- page where the columns are chosen. Its paths stay under window.columnHeader,
-- unchanged: a row's page is where it is edited, its path where it is stored.

L["Column header"] = "Column header"
L["Font used for the column header strip above the rows."] =
    "Font used for the column header strip above the rows."
L["Column header text size in pixels."] = "Column header text size in pixels."
L["Outline and monochrome flags applied to the column headers. From skin follows the Font outline on the Skin tab."] =
    "Outline and monochrome flags applied to the column headers. From skin follows the Font outline on the Skin tab."
L["Color of the column header labels."] = "Color of the column header labels."
L["Color drawn behind the column header strip. Transparent by default \226\128\148 the strip has never had a backdrop."] =
    "Color drawn behind the column header strip. Transparent by default \226\128\148 the strip has never had a backdrop."
L["Color of the amount and percentage on each tooltip line."] =
    "Color of the amount and percentage on each tooltip line."

-- Tooltip headers and rows, rendered at runtime.
L["Spell breakdown"] = "Spell breakdown"
L["Targets"] = "Targets"
L["Unknown"] = "Unknown"
L["All statistics"] = "All statistics"
L["Overkill"] = "Overkill"
L["Deadly"] = "Deadly"
L["Death recap"] = "Death recap"
L["Died at %s"] = "Died at %s"
L["Click for details"] = "Click for details"
L["Shift-click to open the death recap"] = "Shift-click to open the death recap"
L["and %d more"] = "and %d more"
L["No data yet"] = "No data yet"

-- ---------------------------------------------------------------------------
-- Visibility page
-- ---------------------------------------------------------------------------

L["Show in"] = "Show in"
L["Rules"] = "Rules"
L["Dungeons"] = "Dungeons"
L["Show this window in five-player dungeons, including Mythic+."] =
    "Show this window in five-player dungeons, including Mythic+."
L["Raids"] = "Raids"
L["Show this window in raid instances."] = "Show this window in raid instances."
L["Arenas"] = "Arenas"
L["Show this window in arena matches."] = "Show this window in arena matches."
L["Battlegrounds"] = "Battlegrounds"
L["Show this window in battlegrounds."] = "Show this window in battlegrounds."
L["Open world"] = "Open world"
L["Show this window outside instances."] = "Show this window outside instances."
L["Hide when"] = "Hide when"
L["Hide when solo"] = "Hide when solo"
L["Hide the window whenever you are not in a party or raid."] =
    "Hide the window whenever you are not in a party or raid."
L["Hide in vehicles"] = "Hide in vehicles"
L["Hide the window while you are controlling a vehicle."] =
    "Hide the window while you are controlling a vehicle."
L["Delves"] = "Delves"
L["Show this window inside delves."] = "Show this window inside delves."
L["Scenarios"] = "Scenarios"
L["Show this window in scenarios and follower dungeons. Delves have their own setting."] =
    "Show this window in scenarios and follower dungeons. Delves have their own setting."
L["Hide when mounted"] = "Hide when mounted"
L["Hide the window while you are mounted, including a druid's travel forms."] =
    "Hide the window while you are mounted, including a druid's travel forms."
L["Hide when skyriding"] = "Hide when skyriding"
L["Hide the window while you are on a skyriding mount, from the moment it can glide rather than once you are airborne."] =
    "Hide the window while you are on a skyriding mount, from the moment it can glide rather than once you are airborne."
L["Hide on flight paths"] = "Hide on flight paths"
L["Hide the window while you are riding a flight path."] =
    "Hide the window while you are riding a flight path."
L["Hide in player housing"] = "Hide in player housing"
L["Hide the window while you are inside your house or on your plot."] =
    "Hide the window while you are inside your house or on your plot."
L["Hide in pet battles"] = "Hide in pet battles"
L["Hide the window while a pet battle is on screen."] =
    "Hide the window while a pet battle is on screen."
L["Hide while dead"] = "Hide while dead"
L["Hide the window while you are dead or a ghost. Off by default: reading the meter while dead is most of what it is for."] =
    "Hide the window while you are dead or a ghost. Off by default: reading the meter while dead is most of what it is for."
L["Combat"] = "Combat"
L["Hide in combat"] = "Hide in combat"
L["Hide the window while you are fighting."] = "Hide the window while you are fighting."
L["Hide out of combat"] = "Hide out of combat"
L["Hide the window whenever you are not fighting."] =
    "Hide the window whenever you are not fighting."

-- ---------------------------------------------------------------------------
-- Columns page
-- ---------------------------------------------------------------------------

L["Columns cannot be changed during combat."] =
    "Columns cannot be changed during combat."
L["A window must keep at least one column."] =
    "A window must keep at least one column."

L["Click to hide this column"] = "Click to hide this column"
L["Click to show this column"] = "Click to show this column"
L["Drag to reorder"] = "Drag to reorder"
L["Every statistic this build offers. Ticked ones are the columns this window shows, left to right, top to bottom. Drag a block by its handle to reorder them. Columns can only be changed out of combat."] =
    "Every statistic this build offers. Ticked ones are the columns this window shows, left to right, top to bottom. Drag a block by its handle to reorder them. Columns can only be changed out of combat."

-- ---------------------------------------------------------------------------
-- Data page
-- ---------------------------------------------------------------------------

L["Data source"] = "Data source"
L["Session"] = "Session"
L["Read the current pull, or the accumulated totals for the whole run."] =
    "Read the current pull, or the accumulated totals for the whole run."
L["Current"] = "Current"
L["Overall"] = "Overall"
-- The header dropdown's title, and the label a window falls back to when it is
-- pinned to a segment whose name the client is not giving us.
L["Segment"] = "Segment"
L["Expired"] = "Expired"
L["Sort mode"] = "Sort mode"
L["How rows are ordered. Sorting by value is not possible while Blizzard's combat restriction is active, and falls back to the game's own order for the rest of the pull."] =
    "How rows are ordered. Sorting by value is not possible while Blizzard's combat restriction is active, and falls back to the game's own order for the rest of the pull."
L["By value"] = "By value"
-- Sorting by the Player column, which is what clicking that header does.
L["By name"] = "By name"
L["Game order"] = "Game order"
L["Group order"] = "Group order"
L["Sort column"] = "Sort column"
L["Pinned segment"] = "Pinned segment"
L["Class-colored row background"] = "Class-colored row background"
L["Tint each row with the player's class color. Rows with no class fall back to the alternating stripe."] =
    "Tint each row with the player's class color. Rows with no class fall back to the alternating stripe."
L["Row background opacity"] = "Row background opacity"
L["How strong the class tint is. Low values read as a tint rather than as a second bar."] =
    "How strong the class tint is. Low values read as a tint rather than as a second bar."
L["Bar background color mode"] = "Bar background color mode"
L["What colors the tint behind each bar. Class is the default and keeps working mid-fight, because a class is never hidden the way a number is."] =
    "What colors the tint behind each bar. Class is the default and keeps working mid-fight, because a class is never hidden the way a number is."
L["Sort ascending"] = "Sort ascending"
L["Merge pets into their owner"] = "Merge pets into their owner"
L["Add a pet's numbers to its owner's row instead of giving it its own. Blizzard's combat restriction forbids the addition while you are fighting, so a merged pet's numbers are missing until the pull ends."] =
    "Add a pet's numbers to its owner's row instead of giving it its own. Blizzard's combat restriction forbids the addition while you are fighting, so a merged pet's numbers are missing until the pull ends."
L["Put the smallest numbers at the top. Off means largest first, which is what a meter is usually read for."] =
    "Put the smallest numbers at the top. Off means largest first, which is what a meter is usually read for."
L["Which column's numbers decide the row order."] =
    "Which column's numbers decide the row order."
L["Refresh interval (seconds)"] = "Refresh interval (seconds)"
L["Seconds between refreshes. Lower is more responsive and costs more; the display updates at most this often no matter how fast the game reports numbers."] =
    "Seconds between refreshes. Lower is more responsive and costs more; the display updates at most this often no matter how fast the game reports numbers."
-- The simulator's pace (R3-SIM-MM): the General page's Behavior tab, under its own heading.
L["Simulator"] = "Simulator"
L["Simulation step delay (seconds)"] = "Simulation step delay (seconds)"
L["Paces /mm sim: how many seconds the simulator waits between steps as it plays. A change takes effect from the next step."] =
    "Paces /mm sim: how many seconds the simulator waits between steps as it plays. A change takes effect from the next step."
-- The confirmation the header's reset control opens. Its BUTTON label and
-- tooltip went with the settings-page button that used to sit beside it: the
-- one way to reach this now is the control on the window whose numbers you are
-- looking at, which is the deliberate place for a reset that wipes the sessions
-- Blizzard's own meter is reading.
L["Clear every recorded combat session?"] = "Clear every recorded combat session?"

-- ---------------------------------------------------------------------------
-- General page
-- ---------------------------------------------------------------------------

-- The Skin tab (skinning-§3): the seven skin rows' labels and tooltips (settings/Schema_Skin.lua,
-- every one drawn by the library's own tab, so these reach `/mm list` and the CLI), the source
-- row's one value of this addon's own, and the reload line core/SkinSetup.lua prints when a
-- profile event leaves an EllesmereUI that painted this session. "Font" is declared with the
-- shared vocabulary below.
L["Skin source"] = "Skin source"
L["Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."] =
    "Where this addon's look comes from: the Ka0s skin chosen below, or EllesmereUI."
L["Ka0s skins"] = "Ka0s skins"
L["Skin"] = "Skin"
L["The Ka0s skin this addon wears. Changes every window and panel right away."] =
    "The Ka0s skin this addon wears. Changes every window and panel right away."
L["Ignore settings panel"] = "Ignore settings panel"
L["Keep this addon's settings panel in the game's own look. Its windows still wear the skin."] =
    "Keep this addon's settings panel in the game's own look. Its windows still wear the skin."
L["Ignore fonts"] = "Ignore fonts"
L["Keep every font in this addon as the game draws it. The skin still colors the text."] =
    "Keep every font in this addon as the game draws it. The skin still colors the text."
L["The font this addon's text uses, over the skin's own. Empty keeps the skin's."] =
    "The font this addon's text uses, over the skin's own. Empty keeps the skin's."
L["Texture"] = "Texture"
L["The texture this addon's bars use, over the skin's own. Empty keeps the skin's."] =
    "The texture this addon's bars use, over the skin's own. Empty keeps the skin's."
-- The Font outline row (LibKa0s v1.82.0, Skin minor 9): its label, tooltip and three modes, the
-- Skin tab's own words.
L["Font outline"] = "Font outline"
-- The reserved `/mm skin` verb's help: LibKa0s's SKIN_PICKER_STRINGS.VERB_HELP, one wording for every
-- host (settings/Slash.lua).
L["Choose a skin: open the skin picker"] = "Choose a skin: open the skin picker"
L["Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."] =
    "Where the skin outlines this addon's text: all of it, its HUD text only, or nowhere."
L["All text"] = "All text"
L["HUD text only"] = "HUD text only"
L["Off"] = "Off"
L["Skin picker seen"] = "Skin picker seen"
L["Whether the first-run skin picker was closed on this profile."] =
    "Whether the first-run skin picker was closed on this profile."
L["Reload your interface (/reload) to finish changing the skin."] =
    "Reload your interface (/reload) to finish changing the skin."

-- Following the skin on the HUD (skinning-§6): the composed "Use the skin's ..." companions
-- (settings/Schema_Compose.lua's FROM_SKIN_ROWS) and their meta pair on Frame > Quick style.
L["Use the skin's font"] = "Use the skin's font"
L["Use the skin's texture"] = "Use the skin's texture"
L["Use the skin's border"] = "Use the skin's border"
-- The title alignment, icon border and header band companions (FS-MM-FIX).
L["Use the skin's alignment"] = "Use the skin's alignment"
L["Use the skin's icon border"] = "Use the skin's icon border"
L["Place the title where the skin places a title. The alignment above is kept but not read while this is on."] =
    "Place the title where the skin places a title. The alignment above is kept but not read while this is on."
L["Draw the skin's icon border around the icon. Off, the icon has no border."] =
    "Draw the skin's icon border around the icon. Off, the icon has no border."
L["Draw the strip in the skin's list header color while the mode is Custom. The background color is kept but not read while this is on."] =
    "Draw the strip in the skin's list header color while the mode is Custom. The background color is kept but not read while this is on."
-- The row marker and stripe companions (cause D4).
L["Use the skin's row marker"] = "Use the skin's row marker"
L["Use the skin's row stripe"] = "Use the skin's row stripe"
L["Mark your own row in a skin that draws a marker, even with Highlight yourself off. Ka0s Default draws none."] =
    "Mark your own row in a skin that draws a marker, even with Highlight yourself off. Ka0s Default draws none."
L["Shade every other row in a skin that draws a stripe, even with Alternating background off. Ka0s Default draws none."] =
    "Shade every other row in a skin that draws a stripe, even with Alternating background off. Ka0s Default draws none."
-- The colors' and shadows' companions (FS-MM-FLIP).
L["Use the skin's color"] = "Use the skin's color"
L["Use the skin's shadow"] = "Use the skin's shadow"
L["Draw this border in the skin's border style and thickness. Both are kept but not read while this is on."] =
    "Draw this border in the skin's border style and thickness. Both are kept but not read while this is on."
L["Draw the title in the skin's text shadow. Draw shadow is kept but not read while this is on."] =
    "Draw the title in the skin's text shadow. Draw shadow is kept but not read while this is on."
L["Draw the outline in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on."] =
    "Draw the outline in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on."
L["Draw the bars in the skin's bar fill color while the mode is Custom. The bar color is kept but not read while this is on."] =
    "Draw the bars in the skin's bar fill color while the mode is Custom. The bar color is kept but not read while this is on."
L["Draw the unfilled part in the skin's bar background color while the mode is Custom. The background color is kept but not read while this is on; the opacity stays yours."] =
    "Draw the unfilled part in the skin's bar background color while the mode is Custom. The background color is kept but not read while this is on; the opacity stays yours."
L["Draw the filled part in the skin's bar fill color while the mode is Custom, and for a row with no class. The bar color is kept but not read while this is on."] =
    "Draw the filled part in the skin's bar fill color while the mode is Custom, and for a row with no class. The bar color is kept but not read while this is on."
L["Draw the numbers in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on."] =
    "Draw the numbers in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on."
L["Draw the numbers and names in the skin's text shadow. Draw shadow is kept but not read while this is on."] =
    "Draw the numbers and names in the skin's text shadow. Draw shadow is kept but not read while this is on."
L["Draw the unfilled part in the skin's bar background while the mode is Custom. The background color and opacity are kept but not read while this is on."] =
    "Draw the unfilled part in the skin's bar background while the mode is Custom. The background color and opacity are kept but not read while this is on."
L["Draw the border in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on."] =
    "Draw the border in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on."
L["Draw the tooltip's text in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on."] =
    "Draw the tooltip's text in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on."
L["Draw the tooltip's text in the skin's text shadow. Draw shadow is kept but not read while this is on."] =
    "Draw the tooltip's text in the skin's text shadow. Draw shadow is kept but not read while this is on."
L["Draw the column labels in the skin's HUD label color while the mode is Custom. The font color is kept but not read while this is on."] =
    "Draw the column labels in the skin's HUD label color while the mode is Custom. The font color is kept but not read while this is on."
L["Draw the column labels in the skin's text shadow. Draw shadow is kept but not read while this is on."] =
    "Draw the column labels in the skin's text shadow. Draw shadow is kept but not read while this is on."
L["Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab."] =
    "Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab."
L["Draw these bars in the skin's texture. The texture picker is kept but not read while this is on."] =
    "Draw these bars in the skin's texture. The texture picker is kept but not read while this is on."
L["Draw this border in the skin's border style. The style picker is kept but not read while this is on; the thickness and the color stay yours."] =
    "Draw this border in the skin's border style. The style picker is kept but not read while this is on; the thickness and the color stay yours."
L["Use the skin's texture (all surfaces)"] = "Use the skin's texture (all surfaces)"
L["Turn Use the skin's texture on or off for the grid and the tooltip at once. Each of them is still its own setting."] =
    "Turn Use the skin's texture on or off for the grid and the tooltip at once. Each of them is still its own setting."
L["Use the skin's font (all surfaces)"] = "Use the skin's font (all surfaces)"
L["Turn Use the skin's font on or off for the cell text, both header strips and the tooltip at once. Each of them is still its own setting."] =
    "Turn Use the skin's font on or off for the cell text, both header strips and the tooltip at once. Each of them is still its own setting."

-- The Master controls tab (options-ui-§15). The canonical set is composed by
-- LibKa0s-Options-1.0 and its labels and tooltips are the composer's own words
-- (anti-pattern #106), so the row names are not declared here. What is: the one
-- sentence per row this addon appends through the composer's `notes`, the
-- Reset position tooltip it passes as `resetPositionTooltip`, and the General
-- visibility answers it passes as the dropdown's values.
L["When off, every event it registered is unregistered and every timer is canceled, not merely ignored."] =
    "When off, every event it registered is unregistered and every timer is canceled, not merely ignored."
L["It is read above each window's own Windows > Visibility > Rules, and Test mode still forces a window on."] =
    "It is read above each window's own Windows > Visibility > Rules, and Test mode still forces a window on."
L["It multiplies into each window's own Window scale under Windows > Frame > Size and position."] =
    "It multiplies into each window's own Window scale under Windows > Frame > Size and position."
L["It multiplies into each window's own Window opacity under Windows > Frame > Size and position."] =
    "It multiplies into each window's own Window opacity under Windows > Frame > Size and position."
L["It locks or unlocks every window at once, the same as /mm lock, and reads ticked only while every window is locked."] =
    "It locks or unlocks every window at once, the same as /mm lock, and reads ticked only while every window is locked."
L["It does not turn debug logging on."] =
    "It does not turn debug logging on."
L["Shared by every profile, because the button belongs to the installation rather than to one character's layout."] =
    "Shared by every profile, because the button belongs to the installation rather than to one character's layout."
L["Combat ends it, and /mm test does the same."] =
    "Combat ends it, and /mm test does the same."
L["Ticking it is /mm sim and opens the sim panel; combat, a group, an instance or a reload ends a fight."] =
    "Ticking it is /mm sim and opens the sim panel; combat, a group, an instance or a reload ends a fight."
L["Move the window selected on the Windows page back to where it started."] =
    "Move the window selected on the Windows page back to where it started."
L["Only in combat"] = "Only in combat"
L["Only out of combat"] = "Only out of combat"
-- Said once, appended to every non-palette color swatch's tooltip
-- (settings/Schema.lua's SWATCH_NOTE). options-ui-§17 forbids graying a swatch
-- out under a non-custom mode, because its ALPHA is still read.
L["Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies."] =
    "Not read while the color mode beside it is anything but Custom color, except for its opacity, which always applies."
L["Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list."] =
    "Color for this statistic wherever it identifies a column: bars set to Per-statistic, the column header, and the tooltip's all-statistics list."
L["Test mode off \226\128\148 combat started"] = "Test mode off \226\128\148 combat started"
L["Cannot start test mode during combat"] = "Cannot start test mode during combat"
L["Reset all settings"] = "Reset all settings"
L["Start over: reset the active profile to the addon defaults, which deletes every window but one. The same thing Profiles > Reset Profile does. Your other profiles are left alone."] =
    "Start over: reset the active profile to the addon defaults, which deletes every window but one. The same thing Profiles > Reset Profile does. Your other profiles are left alone."
L["Reset this profile to the addon defaults? Every setting goes back to its shipped value and your extra windows are DELETED \226\128\148 you come back with one fresh window, exactly as if you had made a new profile. Your other profiles are not affected."] =
    "Reset this profile to the addon defaults? Every setting goes back to its shipped value and your extra windows are DELETED \226\128\148 you come back with one fresh window, exactly as if you had made a new profile. Your other profiles are not affected."
L["Defaults"] = "Defaults"

-- Export defaults. These four are what the export modal opens showing; every
-- choice made in the modal writes straight back here, so the panel and the modal
-- are two views of one setting rather than two settings that drift apart.
L["Export"] = "Export"
L["Default channel"] = "Default channel"
L["Where 'Print to Chat' sends its lines. Self only prints to your own chat frame and sends nothing to the group, which is why it is the default: a misclick cannot reach a raid."] =
    "Where 'Print to Chat' sends its lines. Self only prints to your own chat frame and sends nothing to the group, which is why it is the default: a misclick cannot reach a raid."
L["Whisper recipient"] = "Whisper recipient"
L["Who to whisper when the channel is Whisper. Cross-realm names need the realm, as Name-Realm."] =
    "Who to whisper when the channel is Whisper. Cross-realm names need the realm, as Name-Realm."
L["Chat lines"] = "Chat lines"
L["How many ranked lines 'Print to Chat' sends, after the header line. The meter never holds more than %d rows, so that is the ceiling."] =
    "How many ranked lines 'Print to Chat' sends, after the header line. The meter never holds more than %d rows, so that is the ceiling."

-- ---------------------------------------------------------------------------
-- The meter itself — availability and status
-- ---------------------------------------------------------------------------

L["Blizzard's damage meter is not available."] =
    "Blizzard's damage meter is not available."
L["Multi Meters reads every number from the game's built-in damage meter. Enable it to see data here."] =
    "Multi Meters reads every number from the game's built-in damage meter. Enable it to see data here."
L["Reason: %s"] = "Reason: %s"
L["No combat data yet"] = "No combat data yet"
L["Your group's numbers appear here once combat starts."] = "Your group's numbers appear here once combat starts."
-- Shown in gray on the header line for the whole of a pull. The grid is built a
-- different way while the game restricts combat data — rows come from the
-- engine's own ranking, and only the sort column and the player's own row are
-- filled (R4) — and the player is owed the reason a cell can be blank.
-- Printed for the ONE header still refused mid-pull: the Player column. Ordering
-- by name compares a ConditionalSecret, which raises, and unlike a stat column
-- there is no engine ranking behind it to fall back on. Picking a stat column
-- and reversing the grid are both honored during a pull and print nothing.
L["Sorting is not possible while the game restricts combat data."] =
    "Sorting is not possible while the game restricts combat data."
L["restricted"] = "restricted"
-- Shown instead of the bare word while cells are withheld mid-fight (owner ruling
-- R4, 2026-11-23): only the sort column and the player's own row are certain, so
-- every other player's other cells stay blank until combat ends. The first %d is
-- how many ROWS wait, the second how many rows there are.
--
-- THE COUNT IS THE POINT (issue #22): a player who can see 10 in the header can
-- match it to the 10 rows in front of them; a player told "some" cannot.
--
-- NO LONGER THAN THE STRING IT REPLACED, and that is a constraint rather than a
-- preference. modules/Window_Header.lua's SESSION_LINE_WIDTH is a fixed 220px --
-- a constant, because rule R3 forbids measuring the widget -- and its comment
-- says the number only has to be wide enough for the longest string it can hold.
-- "blank till combat ends" is as long as the "blank: duplicate specs" it
-- replaced. A translator with a longer phrase should check that constant.
--
-- PLAIN SPECIFIERS, NOT POSITIONAL ONES. The client accepts `%1$d`; the headless
-- harness runs stock Lua 5.1, which answers `invalid option '%$' to 'format'` --
-- so a positional string would ship untested and raise nowhere the suite could
-- see. Every other format key in this file is plain for the same reason.
L["restricted \226\128\148 %d of %d blank till combat ends"] =
    "restricted \226\128\148 %d of %d blank till combat ends"
-- The fallback for an ambiguous grid whose row count did not reach the header --
-- an aggregate from a build older than the count. Kept rather than deleted so a
-- reader is never told "0 of 0".
L["restricted \226\128\148 some rows cannot be told apart"] =
    "restricted \226\128\148 some rows cannot be told apart"
L["Test"] = "Test"
-- The red marker in a window's title bar while test mode is on. Upper case in
-- English on purpose; a translator may lower it.
L["TEST MODE"] = "TEST MODE"
-- The test-mode strip across the top of every window (W.TestStrip, MultiMeters#59).
-- The ending clause is true: combat start ends test mode (M:EndTestModeForCombat).
L["TEST MODE: placeholder numbers, not your fight. Combat ends it."] =
    "TEST MODE: placeholder numbers, not your fight. Combat ends it."
-- The simulation strip in the same slot (W.TestStrip kind "sim", MultiMeters#60),
-- shown while a /mm sim session runs.
L["SIM: a scripted fight, not your data. /mm sim stop ends it."] =
    "SIM: a scripted fight, not your data. /mm sim stop ends it."
-- The cyan marker in a MINIMIZED window's title while a /mm sim session runs, where the
-- strip is folded away with the body (test-sim 2026-12-14, TS-21). The strip's own word.
L["SIM"] = "SIM"

-- ---------------------------------------------------------------------------
-- Export window
-- ---------------------------------------------------------------------------
--
-- The modal behind a window's export glyph, and the copy-paste window it opens
-- on top of itself. "Export" itself is declared with the settings rows above;
-- the modal reuses it as its title, because it is the same word for the same
-- feature.

-- The tooltip on the header glyph that opens the modal, left of the lock.
L["Export a segment to CSV or to chat"] = "Export a segment to CSV or to chat"

-- The other header controls' tooltips (smoke round 1, SR-MM; modules/HeaderControls.lua). The
-- lock and the minimize name the click they make now, so each has two lines. "Lock window" and
-- "Reset meter data" are declared with their settings rows; the close says LibKa0s' own "Close".
L["Unlock window"] = "Unlock window"
L["Minimize window"] = "Minimize window"
L["Expand window"] = "Expand window"
L["Open settings"] = "Open settings"
L["Choose a segment"] = "Choose a segment"

-- SPEC §10. Printed instead of opening the modal when LibKa0s-Export-1.0's window
-- (or the LibKa0s-Widgets-1.0 dropdowns it draws) is absent: a modal with
-- three labels that open nothing reads as a broken addon rather than as a
-- missing library.
L["The export window needs LibKa0s."] = "The export window needs LibKa0s."

-- The three selectors' prefixes. The library's export window (LibKa0s-Export-1.0,
-- ExportWindow 4) draws each as "<prefix><value>", so a translation can move or
-- drop the colon but not the value: it always follows.
L["Metric: "] = "Metric: "
L["Channel: "] = "Channel: "
L["Lines: "] = "Lines: "

L["Export to CSV"] = "Export to CSV"
L["Print to Chat"] = "Print to Chat"
L["Metric"] = "Metric"
L["Which statistic Print to Chat ranks by. Opening the export from a window picks that window's sort column."] =
    "Which statistic Print to Chat ranks by. Opening the export from a window picks that window's sort column."
L["Channel"] = "Channel"
L["Lines"] = "Lines"
L["Whisper to:"] = "Whisper to:"

-- The copy window's title IS its instructions: there is no file I/O in WoW, so
-- the only way out of the addon is the player's own clipboard. Em dash written
-- as a decimal escape, as everywhere else in this file.
L["Ctrl+C, then Esc"] = "Ctrl+C, then Esc"

-- Channel names. Auto picks the widest channel the player is actually in
-- (instance, then raid, then party, then say); Self only sends nothing at all.
L["Auto"] = "Auto"
L["Say"] = "Say"
L["Party"] = "Party"
L["Raid"] = "Raid"
L["Instance"] = "Instance"
L["Guild"] = "Guild"
L["Whisper"] = "Whisper"
L["Whisper my target"] = "Whisper my target"
L["Self only"] = "Self only"

-- The refusal, shown in red in the modal and printed by the slash verb. Both
-- buttons are asked again on click, because the restriction can switch on while
-- the modal sits open: a CSV cell is a tostring, and tostring is not one of the
-- operations permitted on a value the game is hiding.
L["Export is not available while the game restricts combat data."] =
    "Export is not available while the game restricts combat data."

-- Status lines. Every one of these is a reason nothing happened, so each says
-- which of the several possible nothings it was.
L["There is nothing to export."] = "There is nothing to export."
L["Enter a name to whisper to."] = "Enter a name to whisper to."
-- "Whisper my target" reads the recipient off the game rather than off the box,
-- so its two failures are the player's target rather than their typing.
L["You have no target to whisper to."] = "You have no target to whisper to."
L["Your target is not a player."] = "Your target is not a player."
L["No window named '%s'."] = "No window named '%s'."
L["Exported %d rows to chat."] = "Exported %d rows to chat."
-- A channel export on a client with no chat sender at all: the lines are
-- printed to the player instead, and this says so before them.
L["This client has no way to send chat messages, so the export was printed to you instead."] =
    "This client has no way to send chat messages, so the export was printed to you instead."

-- ---------------------------------------------------------------------------
-- Slash commands (/mm, /multimeters)
-- ---------------------------------------------------------------------------

L["Slash Commands"] = "Slash Commands"
L["List available commands"] = "List available commands"
L["Print the addon version"] = "Print the addon version"
L["Open the settings panel"] = "Open the settings panel"
L["Toggle placeholder data so you can position a window"] =
    "Toggle placeholder data so you can position a window"
L["Lock every window in place"] = "Lock every window in place"
L["Unlock every window for dragging"] = "Unlock every window for dragging"
L["Toggle the window lock"] = "Toggle the window lock"
L["Print what the addon is doing right now"] = "Print what the addon is doing right now"
L["List every setting and its current value"] = "List every setting and its current value"
L["Print a setting's current value"] = "Print a setting's current value"
L["Set a setting"] = "Set a setting"
L["Reset one setting to its default"] = "Reset one setting to its default"
L["Reset all settings (asks first; deletes extra windows)"] =
    "Reset all settings (asks first; deletes extra windows)"
L["Clear every recorded combat session"] = "Clear every recorded combat session"
L["Measure performance"] = "Measure performance"
L["Debug subcommands"] = "Debug subcommands"
L["Available settings"] = "Available settings"
L["Setting not found: %s"] = "Setting not found: %s"
L["Invalid value for %s"] = "Invalid value for %s"
L["Allowed values: %s"] = "Allowed values: %s"
L["Windows are locked."] = "Windows are locked."
L["Windows are unlocked \226\128\148 drag them into place."] =
    "Windows are unlocked \226\128\148 drag them into place."
L["No window is selected."] = "No window is selected."
-- `/mm enable` / `/mm disable`'s acknowledgment when the composed `enabled` row is absent
-- (settings/Slash.lua doEnabled). The live CliSet's echo is the library's own formatter.
L["enabled = %s"] = "enabled = %s"

-- The host verbs' acknowledgments (settings/Slash.lua). Whole sentences with placeholders
-- (localization-§1); the reset-positions count is two keys, one per plural form, rather
-- than a noun spliced into a sentence.
L["test mode on \226\128\148 showing placeholder rows"] =
    "test mode on \226\128\148 showing placeholder rows"
L["test mode off"] = "test mode off"
L["Moved 1 window back to the center."] = "Moved 1 window back to the center."
L["Moved %d windows back to the center."] = "Moved %d windows back to the center."
L["%d shown"] = "%d shown"
L["Usage: %s, %s, %s, %s"] = "Usage: %s, %s, %s, %s"
L["new <name>"] = "new <name>"
L["delete <name>"] = "delete <name>"
L["copy <source/id> <target>"] = "copy <source/id> <target>"
L["window management is unavailable \226\128\148 modules/WindowManager.lua did not load."] =
    "window management is unavailable \226\128\148 modules/WindowManager.lua did not load."
L["export is unavailable \226\128\148 modules/Export.lua did not load."] =
    "export is unavailable \226\128\148 modules/Export.lua did not load."
L["export is not available right now."] = "export is not available right now."
L["there is no window to export."] = "there is no window to export."

-- Every other verb's COMMANDS description (settings/Slash.lua's NS.COMMANDS): the help index and
-- the settings landing page read these (localization-§1, slash help). `skin`, `profile` and `probe`
-- carry their own blocks; `config`, `version` and `resetall` share keys declared under Slash
-- Commands above.
L["Show this help"] = "Show this help"
L["Turn the addon on"] = "Turn the addon on"
L["Turn the addon off without unloading it"] = "Turn the addon off without unloading it"
L["List every setting"] = "List every setting"
L["Read one setting: /mm get <path>"] = "Read one setting: /mm get <path>"
L["Write one setting: /mm set <path> <value>"] = "Write one setting: /mm set <path> <value>"
L["Reset one setting: /mm reset <path>"] = "Reset one setting: /mm reset <path>"
L["Console; 'on'/'off' set logging, 'diagnostics' the diagnostics report, 'tooltip' toggles the noisy tooltip channel, 'recap' the death-recap probe, 'identity' the mid-pull correlation capture, 'feign on|off' the feign recording"] =
    "Console; 'on'/'off' set logging, 'diagnostics' the diagnostics report, 'tooltip' toggles the noisy tooltip channel, 'recap' the death-recap probe, 'identity' the mid-pull correlation capture, 'feign on|off' the feign recording"
L["Write the diagnostics report to the debug console"] =
    "Write the diagnostics report to the debug console"
L["Performance capture; try /mm perf help"] = "Performance capture; try /mm perf help"
L["Lock or unlock all windows for dragging"] = "Lock or unlock all windows for dragging"
L["Toggle test mode \226\128\148 placeholder rows for positioning"] =
    "Toggle test mode \226\128\148 placeholder rows for positioning"
L["Show or hide a window by name, or all windows"] = "Show or hide a window by name, or all windows"
L["Window management \226\128\148 list, new, delete, copy"] =
    "Window management \226\128\148 list, new, delete, copy"
L["Move every window back to the center of the screen"] =
    "Move every window back to the center of the screen"
L["Export a window's segment \226\128\148 /mm export [window]"] =
    "Export a window's segment \226\128\148 /mm export [window]"
L["Simulator \226\128\148 a scripted fight through the real meter; try /mm sim"] =
    "Simulator \226\128\148 a scripted fight through the real meter; try /mm sim"

-- The `profile` verb's COMMANDS description (settings/Slash.lua). Its output lines are
-- LibKa0s-Slash-1.0's own `PROFILE_*` strings, not keys here.
L["List profiles, or switch to one: profile <name>"] =
    "List profiles, or switch to one: profile <name>"

-- The two debug channels' acknowledgments (`/mm debug feign`, `/mm debug tooltip`).
L["feign trace ON \226\128\148 run the dungeon, then `/mm debug feign`."] =
    "feign trace ON \226\128\148 run the dungeon, then `/mm debug feign`."
L["feign trace off."] = "feign trace off."
L["unknown feign argument '%s' \226\128\148 `/mm debug feign on|off`, or `/mm debug feign` to print the recording."] =
    "unknown feign argument '%s' \226\128\148 `/mm debug feign on|off`, or `/mm debug feign` to print the recording."
L["tooltip logging ON \226\128\148 mouse over a row and read the console."] =
    "tooltip logging ON \226\128\148 mouse over a row and read the console."
L["tooltip logging off."] = "tooltip logging off."

-- The `probe` verb (settings/Slash.lua): its COMMANDS description and its usage line.
L["Client probes: 'recap' the death-recap probe, 'identity' the mid-pull correlation capture, 'feign on|off' arm the feign recording, 'feign' print it"] =
    "Client probes: 'recap' the death-recap probe, 'identity' the mid-pull correlation capture, 'feign on|off' arm the feign recording, 'feign' print it"
L["probes: `/mm probe recap`, `/mm probe identity`, `/mm probe feign on|off`, `/mm probe feign`."] =
    "probes: `/mm probe recap`, `/mm probe identity`, `/mm probe feign on|off`, `/mm probe feign`."

-- The degradation stub's own lines (settings/Slash.lua, LibKa0s-Slash-1.0 absent). The first
-- `%s` is the verb (`/mm list`), the second core/CoreSetup.lua's shared cause clause.
L["%s is unavailable. %s."] = "%s is unavailable. %s."
-- The DebugLog stub's `RunDiagnostics` (core/DebugLogSetup.lua, LibKa0s-DebugLog-1.0 absent). The
-- collection's one placeholder line for the report, fixed by debug-logging-§14; `%s` is
-- `/mm diagnostics`.
L["%s is unavailable: the LibKa0s library did not load."] =
    "%s is unavailable: the LibKa0s library did not load."

-- The simulator (core/SimSetup.lua, MultiMeters#60). The first is the guarded OpenDeathRecap's line
-- while a simulation runs; the second is what the degradation stub says when LibKa0s-Sim-1.0 is absent.
L["Blizzard\226\128\153s death recap cannot open a simulated death."] =
    "Blizzard\226\128\153s death recap cannot open a simulated death."
-- Test mode's sibling (modules/DrillDown.lua's openDeathRecap): a test death's recap id is invented.
L["Blizzard\226\128\153s death recap cannot open a test-mode death."] =
    "Blizzard\226\128\153s death recap cannot open a test-mode death."
L["The simulator needs LibKa0s-Sim-1.0."] = "The simulator needs LibKa0s-Sim-1.0."
-- The Slash stub's perf-hold line (settings/Slash.lua), the library's PERF_HELD words. No refusal
-- site has words of its own: each asks NS.StandDownRefusal (slash-commands-§7).
L["Not available during a performance capture."] = "Not available during a performance capture."
L["v%s"] = "v%s"
L["v%s slash commands"] = "v%s slash commands"
L["unknown command '%s'"] = "unknown command '%s'"

-- NO ENTRY FOR THE DISABLED REFUSAL LINE, and its absence is the rule rather
-- than an omission (slash-commands-§7). That line is exactly one shape
-- collection-wide -- `<Brand> is disabled — enable it with /mm enable` -- built
-- by LibKa0s-Slash-1.0 from its own format string and this addon's `brandName`.
-- It MUST NOT be re-spelled per addon, per verb or per call site, and a locale
-- key here would be precisely that second spelling: the library's `L` override
-- deliberately does not reach it.

-- ---------------------------------------------------------------------------
-- Shared vocabulary
-- ---------------------------------------------------------------------------

L["Left"] = "Left"
L["Right"] = "Right"
L["Center"] = "Center"
L["Up"] = "Up"
L["Down"] = "Down"

L["None"] = "None"
-- A font flags row's From skin ("@skin", LibKa0s v1.82.0): the Skin tab's Font outline decides.
L["From skin"] = "From skin"
L["Outline"] = "Outline"
L["Thick outline"] = "Thick outline"
L["Monochrome"] = "Monochrome"

L["Yes"] = "Yes"
L["No"] = "No"
L["OK"] = "OK"
L["Cancel"] = "Cancel"
L["Enabled"] = "Enabled"
L["Disabled"] = "Disabled"

L["Tank"] = "Tank"
L["Healer"] = "Healer"
L["Damage dealer"] = "Damage dealer"
L["Pet"] = "Pet"

-- The death drill-down (issue #1). "Death %d" numbers a player's deaths
-- chronologically, so the newest sits at the top of a list that counts down.
-- The dash is what a death whose recap the client no longer holds shows in
-- place of a time -- the row still exists, because the count above it says so.
L["Death %d"] = "Death %d"
L["No recap stored for this death"] = "No recap stored for this death"
L["(%s overkill)"] = "(%s overkill)"
L["%ds ago"] = "%ds ago"
L["%dm ago"] = "%dm ago"
L["Melee"] = "Melee"
L["Heal"] = "Heal"
L["Time of day"] = "Time of day"
L["How long ago"] = "How long ago"
L["Death timestamps"] = "Death timestamps"
L["Maximum deaths (0 = all)"] = "Maximum deaths (0 = all)"
L["The most deaths the Deaths tooltip lists."] = "The most deaths the Deaths tooltip lists."
L["How a death is labeled in the Deaths tooltip. Also used by the death list in the window's breakdown."] = "How a death is labeled in the Deaths tooltip. Also used by the death list in the window's breakdown."

-- The simulator's host (modules/Sim.lua, MultiMeters#60): the start's refusals, the gate's line,
-- the stop lines, the started line, the status verb's extra line and the step panel's fields; and
-- the test-mode refusal while a simulation runs (modules/WindowManager.lua).
L["A simulation cannot start in an instance."] = "A simulation cannot start in an instance."
L["A simulation cannot start in combat."] = "A simulation cannot start in combat."
L["A simulation cannot start while General visibility hides every window."] =
    "A simulation cannot start while General visibility hides every window."
L["Ends"] = "Ends"
L["Leave your group before starting a simulation."] = "Leave your group before starting a simulation."
L["Multi Meters - SIM"] = "Multi Meters - SIM"
L["Plays"] = "Plays"
L["Restores"] = "Restores"
L["Saves"] = "Saves"
L["Segments held: %d, ticks pending: %d, sends: %d."] = "Segments held: %d, ticks pending: %d, sends: %d."
L["Simulation started (%s): a scripted fight through the real meter. Nothing is saved or sent; /mm sim stop ends it."] =
    "Simulation started (%s): a scripted fight through the real meter. Nothing is saved or sent; /mm sim stop ends it."
L["Simulation stopped: the addon stood down (disabled, or a performance capture)."] =
    "Simulation stopped: the addon stood down (disabled, or a performance capture)."
L["Simulation stopped: the profile changed."] = "Simulation stopped: the profile changed."
L["Simulation stopped: you entered an instance."] = "Simulation stopped: you entered an instance."
L["Simulation stopped: you entered combat."] = "Simulation stopped: you entered combat."
L["Simulation stopped: you entered the world (a loading screen)."] =
    "Simulation stopped: you entered the world (a loading screen)."
L["Simulation stopped: you joined a group."] = "Simulation stopped: you joined a group."
L["The fight is still running."] = "The fight is still running."
L["Turn test mode off before starting a simulation."] = "Turn test mode off before starting a simulation."
L["a scripted fight through the real meter"] = "a scripted fight through the real meter"
L["nothing: your roster and segment pins are not touched"] = "nothing: your roster and segment pins are not touched"
L["the simulation"] = "the simulation"
L["your live meter in every window"] = "your live meter in every window"
L["Test mode is not available while a simulation runs."] = "Test mode is not available while a simulation runs."

-- The simulator's scenarios (modules/SimScenario.lua, MultiMeters#60): the scenario labels, the step
-- labels, the step tips' words and the details a played step reports in the step panel.
L["Dungeon: pull and boss (5)"] = "Dungeon: pull and boss (5)"
L["Raid boss (20)"] = "Raid boss (20)"
L["Wipe and reset (5)"] = "Wipe and reset (5)"
L["Zone change between segments (5)"] = "Zone change between segments (5)"
L["Rank changes, joins and leaves (5)"] = "Rank changes, joins and leaves (5)"
L["Every visibility context (solo)"] = "Every visibility context (solo)"
L["Delve with a companion (solo)"] = "Delve with a companion (solo)"
L["Raid night: billions over hours (20)"] = "Raid night: billions over hours (20)"
L["Form a %d-player group"] = "Form a %d-player group"
L["Form a %d-player raid"] = "Form a %d-player raid"
L["Enter %s"] = "Enter %s"
L["Leave to %s (open world)"] = "Leave to %s (open world)"
L["Pull %s (%d s)"] = "Pull %s (%d s)"
L["%d meter ticks in %d s, a %d s fight"] = "%d meter ticks in %d s, a %d s fight"
L["Reset meter data"] = "Reset meter data"
L["A mate leaves the group"] = "A mate leaves the group"
L["A mate joins the group"] = "A mate joins the group"
L["Re-ranks"] = "Re-ranks"
L["the tank surges past the damage dealers, then falls back"] =
    "the tank surges past the damage dealers, then falls back"
L["Beside you"] = "Beside you"
L["Open Insights on the pull"] = "Open Insights on the pull"
L["a delve companion, and a guardian no one in the group owns"] =
    "a delve companion, and a guardian no one in the group owns"
L["Fires"] = "Fires"
L["Ends with"] = "Ends with"
L["World"] = "World"
L["%d members, you first"] = "%d members, you first"
L["inside %s (%s)"] = "inside %s (%s)"
L["the open world (%s)"] = "the open world (%s)"
L["a new segment, %s; %s"] = "a new segment, %s; %s"
L["everyone dies"] = "everyone dies"
L["no deaths"] = "no deaths"
L["%d deaths"] = "%d deaths"
L["one member fewer; the segments keep what they did"] = "one member fewer; the segments keep what they did"
L["one member more; they fight from the next pull"] = "one member more; they fight from the next pull"
L["no segments; Blizzard's own meter is not touched"] = "no segments; Blizzard's own meter is not touched"
L["%d members"] = "%d members"
L["segments cleared"] = "segments cleared"

-- The Insights window (issue #61): modules/Insights.lua, modules/Insights_View.lua, the `insights`
-- verb, the segment menu's entry and the dungeon, raid, wipe, delve and night scenarios' Insights steps.
L["Available after combat"] = "Available after combat"
L["Group damage per second: the damage done over the segment's length"] =
    "Group damage per second: the damage done over the segment's length"
L["Group healing per second: the healing done over the segment's length"] =
    "Group healing per second: the healing done over the segment's length"
L["The segment's length"] = "The segment's length"
L["Interrupts by the group"] = "Interrupts by the group"
L["Dispels by the group"] = "Dispels by the group"
L["Deaths in the group"] = "Deaths in the group"
L["Avoidable damage the group took"] = "Avoidable damage the group took"
L["Damage done by the group"] = "Damage done by the group"
L["Insights"] = "Insights"
L["Shares"] = "Shares"
L["Utility vs output"] = "Utility vs output"
L["Avoidable damage"] = "Avoidable damage"
L["Avoidable spells"] = "Avoidable spells"
L["Damage rank %d"] = "Damage rank %d"
L["%d int"] = "%d int"
L["%d disp"] = "%d disp"
L["%d players hit"] = "%d players hit"
L["unknown"] = "unknown"
L["%s, death %d"] = "%s, death %d"
L["Killing blow: %s"] = "Killing blow: %s"
L["The Insights charts need LibKa0s."] = "The Insights charts need LibKa0s."
L["No data for this segment."] = "No data for this segment."
L["Group DPS"] = "Group DPS"
L["Group HPS"] = "Group HPS"
L["Length"] = "Length"
L["Explain a window's segment after the pull \226\128\148 /mm insights [window]"] =
    "Explain a window's segment after the pull \226\128\148 /mm insights [window]"
L["insights is unavailable \226\128\148 modules/Insights_View.lua did not load."] =
    "insights is unavailable \226\128\148 modules/Insights_View.lua did not load."
L["Open Insights on the boss"] = "Open Insights on the boss"
L["Open Insights on the wipe"] = "Open Insights on the wipe"
L["Opens"] = "Opens"
L["the Insights window on the newest segment"] = "the Insights window on the newest segment"
L["the Insights window on Current; it stays open through what follows"] =
    "the Insights window on Current; it stays open through what follows"
L["unchanged; Insights reads the segment and stores nothing"] =
    "unchanged; Insights reads the segment and stores nothing"
L["no data"] = "no data"
L["%d players"] = "%d players"

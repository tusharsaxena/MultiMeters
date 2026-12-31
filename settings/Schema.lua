-- settings/Schema.lua
--
-- THE single source of truth for settings (architecture-§5). One ordered
-- array of rows drives three surfaces that would otherwise drift apart: the
-- options panel's widgets, the `/mm get|set|list|reset|resetall` CLI, and the
-- defaults reset. Adding a setting is one row here and nothing else.
--
-- THE ARRAY IS ALL THAT IS LEFT IN THIS FILE. At 3080 lines it was twice
-- layout-§1's cap, and issue #27 named the seam: the path machinery and the read
-- and write seams are settings/Schema_Paths.lua, and the validators and composed
-- blocks these rows are declared out of are settings/Schema_Compose.lua. The array
-- itself then reached the cap too, so its tail, the Visibility, Columns and General
-- pages and the passes over the finished array, is settings/Schema_General.lua. A
-- new setting is still one row, in whichever of the two holds its page.
--
-- ---------------------------------------------------------------------------
-- ROW SHAPE
-- ---------------------------------------------------------------------------
--
--   path      resolution path. `window.`-prefixed = active window; else profile.
--   type      "bool" | "number" | "string" | "color". This is the WIDGET
--             DISPATCH KEY — LibKa0s-Options-1.0 selects a maker from it, and
--             LibKa0s-Slash-1.0 selects a parser from the same field, which is
--             what keeps the CLI and the panel agreeing about what a row is.
--             There is deliberately no separate `widget` field: a second
--             selector is a second thing to keep in step. A `number` carrying
--             `values` is INFERRED as a dropdown by both majors; `string` with
--             `dialogControl = "EditBox"` is free text; everything else with
--             `values` is a dropdown.
--   default   the shipped value. MUST equal defaults/Profile.lua's — that
--             agreement is what NS.ValidateSchema() exists to prove.
--   page      the page key. Groups `/mm list`, feeds the panel's rowsForPage,
--             names the CONFIG_CHANGED section, and `page == "profiles"` is the
--             reset-all veto. One key, three jobs, no drift.
--   group     the TAB inside the page. RenderTabbedSchema partitions a page's
--             rows by it, in declaration order, and draws one tab per distinct
--             value -- so one tab is exactly one group and there is no second
--             field naming a tab. EVERY row carries one (options-ui-§13).
--   subgroup  a heading drawn INSIDE a tab, whenever the value changes within a
--             group (options-ui-§7). It names the KIND of control a mixed tab
--             holds, never repeats its tab's name, and must be CONTIGUOUS or its
--             heading prints twice.
--   startsLine  flush the pending line BEFORE this row, so a declared pair cannot
--             be split by an odd number of widgets above it. Every color swatch
--             carries it, which is what puts its mode beside it whatever precedes.
--   classColorSource  "player" | "unit" -- WHICH class this surface's `class`
--             mode means, DECLARED rather than inferred from the path
--             (options-ui-§17). A cell and the tooltip are about the ROW's
--             player; the window's own chrome is about the local player.
--   composed  stamped by expandBlocks on a row a LibKa0s composer emitted. Inert
--             to every reader; tests/test_degraded.lua is the one consumer.
--   label     / desc    displayed strings, localized at declaration through NS.L.
--   tail      the sentence that closes the tooltip, after the default: "Needs
--             <row label>." or "Multiplied by ..." (options-ui-§21, §32). The
--             default itself is never typed: settings/Schema_General.lua's last
--             pass stamps the row and the library says it.
--   min/max/step/fmt/isPercent   slider shape.
--   values / sorting / dialogControl   dropdown shape.
--   validate  optional predicate; a false answer refuses the write.
--   onChange  optional reaction for the few settings the CONFIG_CHANGED message
--             cannot express on its own (see "Refresh routing" in
--             settings/Schema_Compose.lua).
--   invert    display is the negation of storage (the one minimap row).
--   sessionOnly  never persisted; the row's own get/set are the whole storage.
--
-- TOC POSITION: LOAD-BEARING at both ends. After settings/Schema_Compose.lua, because
-- every member of NS.SchemaCompose is resolved at FILE SCOPE just below; before
-- settings/Schema_General.lua, which appends to the array this file declares.
--
-- Nothing here is captured across the load boundary: NS.Helpers, NS.db,
-- NS.WindowManager and NS.Visibility are all resolved at CALL time, because this
-- file loads before all four.

local _, NS = ...

local L     = NS.L
local Const = NS.Constants

-- Re-localized under the names the rows below already spell, so the array reads
-- as it did when the composers, the vocabularies and the array were one file.
-- See the note at the foot of settings/Schema_Compose.lua.
local SC = NS.SchemaCompose
local ALIGN_SORT           = SC.ALIGN_SORT
local ALIGN_VALUES         = SC.ALIGN_VALUES
local ANCHOR_SORT          = SC.ANCHOR_SORT
local ANCHOR_VALUES        = SC.ANCHOR_VALUES
local BARS_BAR_ROWS        = SC.BARS_BAR_ROWS
local BARS_BG_ROWS         = SC.BARS_BG_ROWS
local BARS_BORDER_ROWS     = SC.BARS_BORDER_ROWS
local BARS_TEXT_ROWS       = SC.BARS_TEXT_ROWS
local CHROMECOLOR_SORT     = SC.CHROMECOLOR_SORT
local CHROMECOLOR_VALUES   = SC.CHROMECOLOR_VALUES
local DEATHTIME_SORT       = SC.DEATHTIME_SORT
local DEATHTIME_VALUES     = SC.DEATHTIME_VALUES
local FRAME_BG_ROWS        = SC.FRAME_BG_ROWS
local FRAME_BORDER_ROWS    = SC.FRAME_BORDER_ROWS
local GROWTH_SORT          = SC.GROWTH_SORT
local GROWTH_VALUES        = SC.GROWTH_VALUES
local HEADER_TEXT_ROWS     = SC.HEADER_TEXT_ROWS
local NUMFMT_SORT          = SC.NUMFMT_SORT
local NUMFMT_VALUES        = SC.NUMFMT_VALUES
local OUTLINE_SORT         = SC.OUTLINE_SORT
local OUTLINE_VALUES       = SC.OUTLINE_VALUES
local SIDE_SORT            = SC.SIDE_SORT
local SIDE_VALUES          = SC.SIDE_VALUES
local SLOT_SORT            = SC.SLOT_SORT
local SLOT_VALUES          = SC.SLOT_VALUES
local STRATA_SORT          = SC.STRATA_SORT
local STRATA_TIP           = SC.STRATA_TIP
local STRATA_VALUES        = SC.STRATA_VALUES
local TEXTCOLOR_SORT       = SC.TEXTCOLOR_SORT
local TEXTCOLOR_VALUES     = SC.TEXTCOLOR_VALUES
local TIP_BARBG_ROWS       = SC.TIP_BARBG_ROWS
local TIP_BARBORDER_ROWS   = SC.TIP_BARBORDER_ROWS
local TIP_BAR_ROWS         = SC.TIP_BAR_ROWS
local TIP_TEXT_ROWS        = SC.TIP_TEXT_ROWS
local block                = SC.block
local broadcastBarTexture  = SC.broadcastBarTexture
local broadcastColorMode   = SC.broadcastColorMode
local broadcastFont        = SC.broadcastFont
local broadcastFontFromSkin    = SC.broadcastFontFromSkin
local broadcastTextureFromSkin = SC.broadcastTextureFromSkin
local broadcastOutline     = SC.broadcastOutline
local controlLabel         = SC.controlLabel
local isNumberIn           = SC.isNumberIn
local lsmValues            = SC.lsmValues
local unless              = SC.unless

-- The four orders modules/Aggregator.lua knows. `name` is what the Player
-- header chooses; `provider` and `roster` are reachable from `/mm set` alone.
local SORT_MODES = { value = true, name = true, provider = true, roster = true }

--- A sort write drops the frozen order, whoever made it (issue #50).
---
--- The frozen order is a snapshot of the OLD sort, and it would be reapplied over
--- the new one for the rest of the pull. The column-header click used to drop it
--- itself; as the rows' onChange it covers `/mm set` and a copy-from as well.
local function dropFrozenOrder()
    if NS.State and NS.State.WipeCache then NS.State.WipeCache("Aggregator") end
end

-- ---------------------------------------------------------------------------
-- THE SCHEMA
-- ---------------------------------------------------------------------------
--
-- Ordered: pages in the order the panel lists them, and rows in the order they
-- render inside a page (the flow engine pairs consecutive rows two to a line, so
-- neighbors here are neighbors on screen).
--
-- Every default below is the SAME LITERAL defaults/Profile.lua ships. It is
-- restated rather than read out of the template because the row's default is what
-- a widget shows before the db exists and what a reset restores, and because two
-- independent statements of one value are exactly what NS.ValidateSchema() can
-- check — a single shared reference would agree with itself by construction and
-- prove nothing.

NS.Schema = {
    -- ── Windows ───────────────────────────────────────────────────────
    -- The picker, the create/duplicate/delete buttons and the copy-settings-from
    -- control are BESPOKE (settings/Windows.lua): they act on the registry, not on
    -- a leaf, so they have no path. The window's NAME is a leaf and is here, in the
    -- one-row "Window" tab it shares with those bespoke buttons.
    {
        path = "window.name", type = "string", default = "Multi Meters",
        dialogControl = "EditBox", maxLetters = 32,
        page = "windows", group = L["Window"],
        label = L["Window name"], desc = L["Name shown in this picker and, optionally, in the window's own header."],
        validate = function(v) return type(v) == "string" and v ~= "" end,
    },

    -- ── Frame ──────────────────────────────────────────────
    -- The chrome itself is LibKa0s-Core-1.0's shared SKIN, which tints the title
    -- and the divider on its own, so the edge colors are not settings. What the
    -- player owns is geometry, the backdrop and the LSM border.
    --
    -- FOUR TABS: what the window IS and where it may sit (Size and position, with
    -- its Size, Position and Layer subsections), then the four "set every surface
    -- at once" meta rows (Quick style), what is drawn behind and around it
    -- (Background and border), and last the grid it draws (Rows). The title bar
    -- itself moved to the Header page, first in its own "Title bar" tab -- it is
    -- what the header strip draws, not what the frame is.
    --
    -- SIZE AND POSITION IS FIRST, and the tab that used to lead the strip -- a
    -- "General" holding the lock, the clamp and the four meta rows -- is gone
    -- (item 020, MUL-L01..L03). It mixed two subjects: where the window may sit,
    -- which now lives with its size, and the broadcasts, which are a tab of their
    -- own. That tab is SECOND rather than last: the retired end-of-strip "All
    -- surfaces" tab was the last place a player reaching for "make it all one
    -- font" would look, and second is still one click from opening the entry.

    -- ── Size and position ──────────────────────────────────────────
    -- THREE SUBSECTIONS, under options-ui-§16's own Size and position names (the
    -- 2026-12-09 settings rework, C-10): Size -- how big the window is and how it
    -- is drawn, Scale beside Opacity the way Master scale sits beside Master
    -- opacity on the General page -- then Position: whether it may be dragged and
    -- whether it may leave the screen -- then Layer: the strata it draws in. Layer
    -- is one row and stays its own heading: on a Size and position tab the Layer
    -- subsection is kept even with Frame strata alone, the one standing exception
    -- to options-ui-§7's one-row merge (options-ui-§16, strata bullet, standard
    -- v2.129.0, which settled the conflict the rework filed upstream, G-04).
    {
        path = "window.frame.width", type = "number", default = 694,
        min = 160, max = 1400, step = 10, fmt = "%d px",
        page = "frame", group = L["Size and position"], subgroup = L["Size"],
        label = L["Width (px)"], desc = L["Window width in pixels."],
    },
    {
        path = "window.frame.height", type = "number", default = 228,
        min = 60, max = 900, step = 10, fmt = "%d px",
        page = "frame", group = L["Size and position"], subgroup = L["Size"],
        label = L["Height (px)"], desc = L["Window height in pixels."],
    },
    {
        path = "window.frame.scale", type = "number", default = 1.0,
        min = 0.5, max = 2.0, step = 0.05, fmt = "%.2fx",
        page = "frame", group = L["Size and position"], subgroup = L["Size"],
        label = L["Window scale"],
        desc = L["Scale multiplier applied to the whole window."],
        tail = L["Multiplied by Master scale on the General page > Master controls."],
        validate = isNumberIn(0.5, 2.0),
    },
    {
        path = "window.frame.alpha", type = "number", default = 1.0,
        min = 0, max = 1, step = 0.01, isPercent = true,
        page = "frame", group = L["Size and position"], subgroup = L["Size"],
        label = L["Window opacity"],
        desc = L["Overall opacity of the window."],
        tail = L["Multiplied by Master opacity on the General page > Master controls."],
        validate = isNumberIn(0, 1),
    },
    {
        path = "window.frame.padding", type = "number", default = 6,
        min = 0, max = 32, step = 1, fmt = "%d px",
        page = "frame", group = L["Size and position"], subgroup = L["Size"],
        label = L["Padding (px)"], desc = L["Gap in pixels between the window edge and the rows inside it."],
    },
    -- Locking governs movement only -- dragging and resizing, on or off. It does
    -- not touch test mode (modules/WindowManager.lua's SetLocked); a player who
    -- wants a full grid to position against asks for one with Test mode.
    --
    -- NO `resizeGrip` ROW, and no setting behind it. The grip is drawn whenever
    -- the window is UNLOCKED and hidden whenever it is locked, which is the same
    -- question the lock already answers. Locking a window is how you put the
    -- grip away.
    --
    -- `frame.position` is deliberately NOT a row either. It is written by a drag,
    -- it is four values with one meaning, and -- rule R3 -- it is never read back
    -- off the live frame. A global reset reaches it the way it reaches everything
    -- else: "Reset all settings" is a PROFILE reset, and a position lives in the
    -- profile. `/mm reset-positions` is the targeted verb, and it goes to
    -- modules/WindowManager.lua, which owns re-anchoring a live frame.
    {
        path = "window.frame.locked", type = "bool", default = false,
        page = "frame", group = L["Size and position"], subgroup = L["Position"],
        label = L["Lock window"],
        desc = L["When unlocked you can drag the window to reposition it and drag its corner to resize. Nothing else changes \226\128\148 for placeholder rows use Test mode (the General page > Master controls). Lock frame there locks or unlocks every window at once."],
    },
    {
        path = "window.frame.clampToScreen", type = "bool", default = true,
        page = "frame", group = L["Size and position"], subgroup = L["Position"],
        label = L["Keep on screen"], desc = L["Prevent the window from being dragged off the edge of the screen."],
    },
    {
        path = "window.frame.strata", type = "string", default = Const.LAYERS.STRATA.HUD,
        values = STRATA_VALUES, sorting = STRATA_SORT,
        page = "frame", group = L["Size and position"], subgroup = L["Layer"],
        startsLine = true,
        label = L["Frame strata"], desc = STRATA_TIP,
    },
    -- ── Quick style ──────────────────────────────────────────────
    -- Alone on their tab, under the one "All surfaces" heading
    -- options-ui-§16's broadcast exemption requires. The heading is what stops a
    -- reader mistaking "Font (all surfaces)" for the real font group on the
    -- Header page; the tab is not called "All surfaces" because options-ui-§7
    -- forbids a subsection repeating its tab's name.
    -- THE FOUR META ROWS. Each sets several other rows at once rather than being
    -- read by anything itself (see the comment on the color-mode row below for
    -- the full argument, which applies to all four).
    --
    -- TWO OF THEM CARRY A `Ka0sMedia_*` dialogControl and are NOT a font or bar
    -- group, so a grep for `Ka0sMedia_` under settings/ finds them outside any
    -- composer call site and that is correct. options-ui-§16 fixes the shape of a
    -- GROUP: contiguous, over one surface, with a color row and its companion. A
    -- write-only setter over six surfaces has no size, no color, no flags and
    -- no second surface to be contiguous with, and a composer asked to emit one
    -- would have to emit five rows this addon must not store. The `All surfaces`
    -- subgroup heading is what stops a reader mistaking them for the real font
    -- group on the Header page. Recorded in docs/settings-panel.md under `The
    -- composed blocks`; it is a judgment about scope, not a deviation.
    --
    -- `closeButton` and the rest
    -- of the header's own controls, and the column-header strip, are edited on
    -- the Header and Columns pages now -- every one of them is still
    -- `window.frame.*` or `window.columnHeader.*` under the hood, unrenamed.
    {
        -- A META ROW: it sets six others rather than being read by anything.
        -- Every surface in a window carries its own color mode -- the bar and its
        -- background, both header strips and both of their backgrounds, and both
        -- of the tooltip's bars -- which is right when a player wants one of them
        -- different and tedious when they want them all the same, which is the
        -- usual case.
        --
        -- IT SKIPS THE TWO TEXT SURFACES, and COLOR_MODE_PATHS says why at
        -- length: text is drawn on top of a surface this row broadcasts to, so
        -- making it agree is what makes it unreadable.
        --
        -- IT STORES WHAT WAS LAST BROADCAST AND NOTHING READS IT BACK. A player
        -- who then changes one surface individually has changed one surface; the
        -- meta does not fight them for it and does not claim to describe them
        -- afterwards. Deriving it instead -- showing "mixed" when the seven
        -- disagree -- would make a control that cannot be set to the value it is
        -- displaying, which is worse than a shortcut that goes stale.
        path = "window.colorMode", type = "string", default = "custom",
        values = TEXTCOLOR_VALUES, sorting = TEXTCOLOR_SORT,
        page = "frame", group = L["Quick style"], subgroup = L["All surfaces"],
        label = L["Color mode (all surfaces)"],
        desc = L["Set the color mode of every bar and header in this window at once. Text colors are left alone — they sit on top of these surfaces and have to contrast with them. Each surface is still its own setting, so you can change one afterwards without changing the rest."],
        onChange = broadcastColorMode,
    },
    {
        path = "window.barTexture", type = "string", default = "Ka0s Default",
        values = lsmValues("statusbar"), dialogControl = "Ka0sMedia_Statusbar",
        page = "frame", group = L["Quick style"], subgroup = L["All surfaces"],
        label = L["Bar texture (all surfaces)"],
        desc = L["Set the bar texture for the grid and the tooltip at once. Each of them is still its own setting."],
        onChange = broadcastBarTexture,
    },
    {
        path = "window.font", type = "string", default = "Ka0s Prototype",
        values = lsmValues("font"), dialogControl = "Ka0sMedia_Font",
        page = "frame", group = L["Quick style"], subgroup = L["All surfaces"],
        label = L["Font (all surfaces)"],
        desc = L["Set the font for the cell text, both header strips and the tooltip at once. Each of them is still its own setting."],
        onChange = broadcastFont,
    },
    {
        path = "window.fontOutline", type = "string", default = "@skin",
        values = OUTLINE_VALUES, sorting = OUTLINE_SORT,
        page = "frame", group = L["Quick style"], subgroup = L["All surfaces"],
        label = L["Font outline (all surfaces)"],
        desc = L["Set the font outline for the cell text, both header strips and the tooltip at once. Each of them is still its own setting."],
        onChange = broadcastOutline,
    },
    -- The meta pair over the "Use the skin's ..." companions (DECISIONS D11), same bargain as the
    -- four above: each sets every surface's own companion and is read by nothing.
    {
        path = "window.barTextureFromSkin", type = "bool", default = true,
        page = "frame", group = L["Quick style"], subgroup = L["All surfaces"],
        label = L["Use the skin's texture (all surfaces)"],
        desc = L["Turn Use the skin's texture on or off for the grid and the tooltip at once. Each of them is still its own setting."],
        onChange = broadcastTextureFromSkin,
    },
    {
        path = "window.fontFromSkin", type = "bool", default = true,
        page = "frame", group = L["Quick style"], subgroup = L["All surfaces"],
        label = L["Use the skin's font (all surfaces)"],
        desc = L["Turn Use the skin's font on or off for the cell text, both header strips and the tooltip at once. Each of them is still its own setting."],
        onChange = broadcastFontFromSkin,
    },
    -- ── Background and border ────────────────────────────────────────
    -- Both the fill inside the window and the edge around it, together: they used
    -- to be split across "Size and position" and "Border style" for no reason
    -- beyond having been declared that way, and a player looking for "what color
    -- is my window" was looking under a heading that said border.
    -- THE FILL INSIDE THE WINDOW FIRST, then the edge around it, each under its
    -- own subsection heading (options-ui-§7): one tab, two kinds of control, and a
    -- player scanning it can now see where one stops. Both blocks are composed --
    -- see FRAME_BG_ROWS and FRAME_BORDER_ROWS above.
    block(FRAME_BG_ROWS),
    block(FRAME_BORDER_ROWS),
    -- ── Rows ──────────────────────────────────────────
    -- FROM THE BARS PAGE. What the first four decide -- how tall a row is, how
    -- many there are and which way they grow -- shapes every bar the window
    -- draws, so they sit with the rest of the frame's own geometry rather than
    -- with the bar's appearance. The four under them are how a row BEHAVES: who
    -- is pinned, who is highlighted, and the stripe behind every other one.
    --
    -- ONE TAB, not the two it was. "Rows" and "Row behavior" were four controls
    -- each and one subject between them, and a player deciding how their grid
    -- reads was clicking between the two to do it.
    --
    -- The PATHS stay `window.rows.*`; a row's page is where it is edited, its
    -- path is where it is stored.
    --
    -- TWO SUBSECTIONS (options-ui-§7, item 020): Grid -- the two pixel dials
    -- paired, then the count beside the direction, then the pin -- and
    -- Highlighting.
    {
        path = "window.rows.height", type = "number", default = 16,
        min = 8, max = 40, step = 1, fmt = "%d px",
        page = "frame", group = L["Rows"], subgroup = L["Grid"],
        label = L["Row height (px)"], desc = L["Height of one row in pixels."],
    },
    {
        path = "window.rows.spacing", type = "number", default = 1,
        min = 0, max = 10, step = 1, fmt = "%d px",
        page = "frame", group = L["Rows"], subgroup = L["Grid"],
        label = L["Row spacing (px)"], desc = L["Gap in pixels between adjacent rows."],
    },
    {
        path = "window.rows.columnSpacing", type = "number", default = Const.COLUMN_GAP,
        min = 0, max = 10, step = 1, fmt = "%d px",
        page = "frame", group = L["Rows"], subgroup = L["Grid"],
        label = L["Column spacing (px)"], desc = L["Gap between the columns, in pixels."],
    },
    {
        path = "window.rows.maxRows", type = "number", default = 0,
        min = 0, max = Const.MAX_ROWS, step = 1,
        page = "frame", group = L["Rows"], subgroup = L["Grid"],
        label = L["Maximum rows"],
        desc = L["Largest number of rows to draw. Set to 0 to draw as many as the window has room for."],
        validate = isNumberIn(0, Const.MAX_ROWS),
    },
    {
        path = "window.rows.growthDirection", type = "string", default = "DOWN",
        values = GROWTH_VALUES, sorting = GROWTH_SORT,
        page = "frame", group = L["Rows"], subgroup = L["Grid"],
        label = L["Growth direction"], desc = L["Whether rows stack downward from the header or upward from the bottom."],
    },
    -- `rows.alternatingBackground` joined these from Bars' "Bar background color"
    -- group. `rows.classBackground` and `rows.classBackgroundAlpha` are gone
    -- entirely, and were doing nothing before they went: the row tint is painted
    -- per CELL from `bars.bgColorMode` and `bars.bgAlpha` (modules/Row.lua's
    -- cellBackground) -- it moved there when tinting the row itself turned out to
    -- lose the separators between columns -- and these two were left behind
    -- pointing at keys nothing reads.
    {
        path = "window.rows.alwaysShowSelf", type = "bool", default = true,
        page = "frame", group = L["Rows"], subgroup = L["Grid"],
        label = L["Always show yourself"],
        desc = L["Keep your own row visible even when it would fall outside the maximum row count."],
    },
    {
        path = "window.rows.highlightSelf", type = "bool", default = false,
        page = "frame", group = L["Rows"], subgroup = L["Highlighting"],
        label = L["Highlight yourself"], desc = L["Mark your own row so it stands out at a glance."],
    },
    -- The two rows' "Use the skin's ..." companions (cause D4): a skin's look shows with the setting
    -- off, as a skin's border shows with Show border off.
    {
        path = "window.rows.highlightSelfFromSkin", type = "bool", default = true,
        page = "frame", group = L["Rows"], subgroup = L["Highlighting"],
        label = L["Use the skin's row marker"],
        desc = L["Mark your own row in a skin that draws a marker, even with Highlight yourself off. Ka0s Default draws none."],
    },
    {
        -- FROM THE ROWS PAGE, into the group that owns the other thing drawn
        -- behind a row. It is a ROW-level fact (modules/Row.lua's RowProto:Update
        -- draws it, not the cells), and its PATH says so -- but a player choosing
        -- between a class tint and a stripe was reading two pages to do it.
        path = "window.rows.alternatingBackground", type = "bool", default = false,
        page = "frame", group = L["Rows"], subgroup = L["Highlighting"],
        label = L["Alternating background"],
        desc = L["Shade every other row slightly so the grid is easier to read across. Sits behind each cell's bar background (Windows > Bars > Bar), so a strong tint there will hide it."],
    },
    {
        path = "window.rows.alternatingBackgroundFromSkin", type = "bool", default = true,
        page = "frame", group = L["Rows"], subgroup = L["Highlighting"],
        label = L["Use the skin's row stripe"],
        desc = L["Shade every other row in a skin that draws a stripe, even with Alternating background off. Ka0s Default draws none."],
    },
    -- LAST, after both skin pairs (the 2026-12-09 settings rework, C-6): declared between
    -- the two pairs it pushed Use the skin's row stripe onto a line of its own, away from
    -- the Alternating background it goes with.
    {
        path = "window.rows.mouseoverHighlight", type = "bool", default = true,
        page = "frame", group = L["Rows"], subgroup = L["Highlighting"],
        label = L["Highlight on mouseover"], desc = L["Brighten the row under the cursor."],
    },

    -- ── Header ────────────────────────────────────────────────────
    --
    -- FOUR ROWS LIVED AT THE TOP OF THIS PAGE and all four are gone, because each
    -- of them said something that was already on screen.
    --
    --   `title`            a second name for a window that already has one. The
    --                      header draws `window.name` now, always, so renaming a
    --                      window renames its header and there is no way for the
    --                      two to disagree.
    --   `showSessionName`  "Overall" written beside a window the player called
    --                      Overall.
    --   `showDuration`     the segment's own length, over a header whose segment
    --                      picker names the segment.
    --   `showTotals`       a group total, over a column holding the same figure
    --                      per player.
    --
    -- What the right-hand header line still says is in modules/Window_Header.lua's
    -- UpdateHeaderText, and it is state rather than preference: the drill-down
    -- title and the restricted notice.
    --
    -- THREE TABS: the title bar's own shape (Title bar), the face drawn on it
    -- (Text, options-ui-§16's name for a tab styling a surface's text; it was
    -- "Title text" until the 2026-12-09 settings rework, C-3), then the icon
    -- strip it carries (Controls): which buttons are shown and how they are drawn, one tab since item 020 (MUL-L08) merged
    -- Controls and Button style -- choosing and styling the buttons is one task.
    -- The column-header strip that used to sit here as a third group moved to the
    -- Columns page it labels -- see the note there.

    -- ── Title bar ────────────────────────────────────────────────
    -- Its shape: height and background. It always draws: Show title bar
    -- (`window.header.show`) is gone, the owner's ruling D3 of 2026-12-14 ("I never
    -- want the title bar to be hidden"), and migrations[29] prunes what a profile
    -- stored for it.
    -- THREE KINDS OF CONTROL ON ONE TAB, so three subsection headings
    -- (options-ui-§7): the strip's own shape, the fill behind it, and the hairline
    -- under it. The rows are re-ordered to make each block contiguous -- a heading
    -- is emitted when `subgroup` CHANGES, so an interleaved block would print one
    -- of them twice -- and nothing stored moved.
    {
        path = "window.header.height", type = "number", default = 26,
        min = 8, max = 48, step = 1, fmt = "%d px",
        page = "header", group = L["Title bar"], subgroup = L["Layout"],
        label = L["Title bar height (px)"], desc = L["Height of the title bar in pixels."],
    },
    -- THE ONE SWATCH IN THIS ADDON WITH NO COLOR MODE BESIDE IT, and the absence
    -- is argued rather than overlooked -- see the note on the column-header strip's
    -- own background on the Columns page, which keeps one for a reason this strip
    -- does not have. Neither of the two modes says anything true here: "per
    -- statistic" over ONE strip spanning the whole window could only ever mean the
    -- sort column's color, a fact already on screen twice, and the same argument
    -- took the mode off this strip's TEXT background. Recorded as a documented
    -- deviation against options-ui-§17 in docs/ARCHITECTURE.md.
    {
        path = "window.header.bgColor", type = "color",
        default = { r = 0, g = 0, b = 0, a = 0.5 },
        page = "header", group = L["Title bar"], subgroup = L["Background"],
        startsLine = true,
        label = L["Title bar background"], desc = L["Color drawn behind the title bar. The column-header strip has its own, under Windows > Columns > Column header. Not read while Use the skin's background is on."],
    },
    -- Its "Use the skin's ..." companion (MM-A1, DECISIONS D3): `title.bg` while on. The swatch is
    -- not disabled by it (options-ui-§17: a color row never is).
    {
        path = "window.header.bgColorFromSkin", type = "bool", default = true,
        page = "header", group = L["Title bar"], subgroup = L["Background"],
        label = L["Use the skin's background"], desc = L["Draw the title bar in the skin's title bar color. The color above is kept but not read while this is on."],
    },
    -- NO DIVIDER ROWS (R4-SEP, the owner's 2026-11-03 sign-off): no Ka0s window draws a line
    -- under its title, so Show divider, its thickness, color and color mode are gone, and the
    -- v25 -> v26 migration prunes what a profile stored for them.
    -- ── Text (was Title text) ────────────────────────────────────
    -- TWO MODES, NOT THREE, and the half that is missing is the interesting half.
    --
    -- NO `stat`. Per-statistic could only ever paint this the SORT column's
    -- color -- a fact already on screen twice, in that column's own header and
    -- in its arrow -- and the title bar is ONE strip over the whole window rather
    -- than a thing belonging to a column. That is the same argument that took the
    -- mode off the title bar's BACKGROUND, and it still holds, which is why this
    -- row takes the CONTROLS' pair rather than the three every cell surface answers.
    --
    -- CLASS DID NOT SURVIVE THE SAME ARGUMENT, and this note used to say it had:
    -- "class could only be the local player's, which the title bar is not about --
    -- it names the window". What settled it the other way is the rest of the
    -- strip. The controls wear a class color and so does the divider under them;
    -- a title that alone could not was the odd one out rather than the principled
    -- one, and "this header is mine" is a perfectly good thing for a player to
    -- want a window to say. It is still the LOCAL player's class, because that is
    -- the only class a window-wide strip can mean.
    -- options-ui-§16's font block, composed rather than written out here -- see
    -- HEADER_TEXT_ROWS above. The color MODE sits where the composer's boolean
    -- companion would, immediately to the swatch's right.
    block(HEADER_TEXT_ROWS),
    -- ALIGNMENT IS A PROPERTY OF THE TEXT, so it sits with the font rather than on
    -- the Title bar tab (item 020, MUL-L06). Appended AFTER the composed block on a
    -- line of its own, which is what options-ui-§16 permits: further rows of the
    -- same kind after the block, never interleaved with it.
    {
        path = "window.header.align", type = "string", default = "LEFT",
        values = ALIGN_VALUES, sorting = ALIGN_SORT,
        page = "header", group = L["Text"],
        disabledIf = "window.header.alignFromSkin",
        startsLine = true,
        label = L["Text alignment"], desc = L["Where the window's title and the fight name beside it sit horizontally."],
    },
    -- Its "Use the skin's ..." companion (cause L9): `title.align` while on.
    {
        path = "window.header.alignFromSkin", type = "bool", default = false,
        page = "header", group = L["Text"],
        label = L["Use the skin's alignment"], desc = L["Place the title where the skin places a title. The alignment above is kept but not read while this is on."],
    },
    -- ── The meter's controls (issue #6) ────────────────────────────────────
    -- ON THE HEADER PAGE, which is where a player looks for them. They were on
    -- Frame for as long as `frame.closeButton` was the only one of them, and the
    -- stored PATHS are still `window.frame.*` -- every one of these draws into the
    -- frame's title bar, and renaming the keys to `window.header.*` for symmetry
    -- would migrate every stored profile in exchange for a tidiness nobody can
    -- see. A row's page is where it is EDITED; its path is where it is STORED.
    --
    -- ONE GROUP, not the two it was. They were split by what they act on --
    -- "Window buttons" for close, minimize, lock and settings; "Meter buttons"
    -- for the segment text, the segment picker, reset and export -- which is a
    -- true distinction and a useless one to click through: they are eight
    -- toggles for eight icons in one strip, and a player turning that strip down
    -- to the four they use was reading two tabs to find them. Kept CONTIGUOUS,
    -- because a group heading is emitted only when `group` CHANGES between
    -- consecutive rows.
    --
    -- Every default here is stated a SECOND time in defaults/Profile.lua, and
    -- both statements are checked against each other -- see the note above on
    -- why the two are deliberately not factored into one shared constant.
    --
    -- DECLARED in this order: the segment line, then export, reset, the segment
    -- picker, settings, lock, minimize and close. The strip itself reads, left to
    -- right, export, reset, segment, lock, minimize, settings and close:
    -- modules/HeaderControls.lua's CONTROLS table is that set written RIGHT to
    -- left -- index 1 sits against the frame's right edge -- and AD-86-MM moved
    -- the gear there, beside the close, without moving its row here. So the
    -- rows match the strip except for settings, and neither list is the other's
    -- source.
    {
        -- THE TEXT, not the button below it, and they are deliberately two rows.
        -- The picker is a click target in the icon strip; this is the line that
        -- says which fight you are looking at. A player who keeps the strip tidy
        -- and still wants to know what the window is showing needs to be able to
        -- turn one off without the other.
        path = "window.frame.showSegmentText", type = "bool", default = true,
        page = "header", group = L["Controls"], subgroup = L["Shown"],
        label = L["Show fight name"],
        desc = L["Name the fight this window is showing, in the header to the left of the controls."],
    },
    {
        path = "window.frame.showExport", type = "bool", default = true,
        page = "header", group = L["Controls"], subgroup = L["Shown"],
        label = controlLabel("export", L["Show export"]), desc = L["Export this window's segment to CSV or to chat."],
    },
    {
        path = "window.frame.showReset", type = "bool", default = true,
        page = "header", group = L["Controls"], subgroup = L["Shown"],
        label = controlLabel("reset", L["Show reset"]), desc = L["Clear every recorded combat session. Asks first -- it wipes the game's own meter data too, not just this addon's."],
    },
    {
        path = "window.frame.showSegment", type = "bool", default = true,
        page = "header", group = L["Controls"], subgroup = L["Shown"],
        label = controlLabel("segment", L["Show segment picker"]), desc = L["Choose which fight this window shows. The fight name beside the buttons is turned on and off by Show fight name."],
    },
    {
        path = "window.frame.showSettings", type = "bool", default = true,
        page = "header", group = L["Controls"], subgroup = L["Shown"],
        label = controlLabel("settings", L["Show settings"]), desc = L["Open this addon's settings at the window you clicked."],
    },
    {
        path = "window.frame.showLock", type = "bool", default = true,
        page = "header", group = L["Controls"], subgroup = L["Shown"],
        label = controlLabel("lock", L["Show lock"]), desc = L["Lock or unlock the window for dragging."],
    },
    {
        path = "window.frame.showMinimize", type = "bool", default = true,
        page = "header", group = L["Controls"], subgroup = L["Shown"],
        label = controlLabel("minimise", L["Show minimize"]), desc = L["Collapse the window to its title bar and back."],
    },
    {
        path = "window.frame.closeButton", type = "bool", default = true,
        page = "header", group = L["Controls"], subgroup = L["Shown"],
        label = controlLabel("close", L["Show close"]), desc = L["Draw a close button in the title bar."],
    },
    -- `frame.minimized` is a HIDDEN row: it exists so the path is writable and
    -- listable, and it draws no control on the panel. It is STATE, not a
    -- preference -- the header's minimize control writes it, and a window left
    -- collapsed comes back collapsed. As a checkbox it duplicated that control on
    -- a page you have to open to reach, and read as a setting when it is a
    -- record of what you last did. `showMinimize` -- whether the control is
    -- drawn at all -- is the preference, and it stays a checkbox above. It cannot
    -- simply be DELETED the way `frame.position` is absent, and that is the
    -- whole reason `hidden` exists: NS.SetByPath refuses a path with no row, and
    -- the minimize control writes through that seam rather than poking the
    -- config table, because SetByPath is what publishes CONFIG_CHANGED. Filed
    -- with the other controls, contiguous with them, because that is the group
    -- it would draw in if it drew at all.
    {
        path = "window.frame.minimized", type = "bool", default = false, hidden = true,
        page = "header", group = L["Controls"], subgroup = L["Shown"],
        label = L["Minimized"], desc = L["Collapsed to the title bar. The window's stored height is untouched, so expanding restores it exactly."],
    },
    -- THE SORT AND THE SESSION TYPE ARE PREFERENCES, HIDDEN ONES (issue #50).
    -- A click on a column header CHOOSES the sort, and the segment menu's
    -- Current / Overall entries CHOOSE the session type. architecture-§5 reads a
    -- control that chooses a value as setting it, so these are not a remembered
    -- view: they need rows, and the controls write through NS.SetByPath with the
    -- window's own id. They were rows once, on a Data page, and were deleted
    -- because the click wrote around the seam and a CLI path beside it was a
    -- second writer. With the click on the seam there is one writer again, so
    -- the rows come back, hidden: the control that chooses each one is on the
    -- window. Filed beside `frame.minimized`, the other state a header control
    -- writes. `data.sessionID`, the pinned segment, is the fifth: the same menu
    -- chooses it, and its "none" is Constants.NO_SEGMENT (0) rather than nil, so
    -- a default can say it.
    {
        path = "window.data.sessionType", type = "number", default = Const.SESSION_TYPE.Overall,
        hidden = true, page = "header", group = L["Controls"], subgroup = L["Shown"],
        validate = function(v)
            return v == Const.SESSION_TYPE.Current or v == Const.SESSION_TYPE.Overall
        end,
        label = L["Session"], desc = L["Read the current pull, or the accumulated totals for the whole run. Chosen from the header's segment menu."],
    },
    {
        path = "window.data.sessionID", type = "number", default = Const.NO_SEGMENT,
        hidden = true, page = "header", group = L["Controls"], subgroup = L["Shown"],
        validate = function(v)
            return v == Const.NO_SEGMENT or (type(v) == "number" and v > 0 and v % 1 == 0)
        end,
        label = L["Pinned segment"], desc = L["A stored fight to read instead of the session, picked from the header's segment menu. 0 pins none."],
    },
    {
        path = "window.data.sortColumn", type = "string", default = "DamageDone",
        hidden = true, page = "header", group = L["Controls"], subgroup = L["Shown"],
        validate = function(v) return type(v) == "string" and Const.STAT_BY_KEY[v] ~= nil end,
        onChange = dropFrozenOrder,
        label = L["Sort column"], desc = L["Which column's numbers decide the row order. Chosen by clicking a column header."],
    },
    {
        path = "window.data.sortMode", type = "string", default = "value",
        hidden = true, page = "header", group = L["Controls"], subgroup = L["Shown"],
        validate = function(v) return SORT_MODES[v] == true end,
        onChange = dropFrozenOrder,
        label = L["Sort mode"], desc = L["How rows are ordered: by value, by name, in the game's order or in group order. The Player header chooses by name."],
    },
    {
        path = "window.data.sortAscending", type = "bool", default = false,
        hidden = true, page = "header", group = L["Controls"], subgroup = L["Shown"],
        validate = function(v) return type(v) == "boolean" end,
        onChange = dropFrozenOrder,
        label = L["Sort ascending"], desc = L["Put the smallest numbers at the top. Clicking the sort column's header again flips it."],
    },
    -- ── Controls: Color, Size and opacity ─────────────────────────────
    -- How every one of the eight controls above is drawn, not what any one of
    -- them does. They were a tab of their own ("Button style") until item 020
    -- merged it into Controls (MUL-L08): TWO MORE SUBSECTION HEADINGS
    -- (options-ui-§7) after "Shown" -- what colors them, then how big they are
    -- and how they fade. Size was a heading of its own over Control size alone
    -- until the 2026-12-09 settings rework (C-5): a one-row subsection SHOULD
    -- merge (options-ui-§7), so it joined Opacity, after the Color block.
    -- "Reveal controls on hover" opens its own line under the size rather than
    -- sharing one with it (MUL-L28): it is the switch between the two opacities
    -- below it, not a fact about the icon.
    --
    -- THE PAIRING CHANGED, and it is options-ui-§17 that changed it. It used to
    -- read ACROSS -- rest beside hover, down three lines of mode, color, opacity
    -- -- which put `controlColor` two rows away from the mode that governs it. A
    -- color swatch's companion goes IMMEDIATELY TO ITS RIGHT, so each state is now
    -- one line of its own (swatch, then mode) and rest against hover is read down
    -- the two lines rather than across one. The opacity pair is unaffected and
    -- still reads across, which is what it always did.
    -- Two modes rather than one, because rest and hover are two independent answers: a player who
    -- wants their class color under the pointer has not asked for the whole strip in it at rest,
    -- and a shared mode would make hover and rest the same color for anyone who chose class --
    -- the one thing a hover color must never be.
    --
    -- CLASS IS THE LOCAL PLAYER'S on both: a header control belongs to the WINDOW
    -- and not to any row in it, which is the same call modules/Window_Header.lua's
    -- headerColor makes for the title beside them.
    {
        path = "window.frame.controlColor", type = "color",
        default = { r = 0.7, g = 0.7, b = 0.72, a = 1 },
        page = "header", group = L["Controls"], subgroup = L["Color"],
        startsLine = true,
        label = L["Control color"], desc = L["Color the header controls are drawn in. Not read while the mode beside it is Skin."],
        classColorSource = "player",
    },
    {
        path = "window.frame.controlColorMode", type = "string", default = "skin",
        values = CHROMECOLOR_VALUES, sorting = CHROMECOLOR_SORT,
        page = "header", group = L["Controls"], subgroup = L["Color"],
        label = L["Control color mode"],
        classColorSource = "player",
        desc = L["What colors the header controls at rest. Skin is the skin's icon color."],
    },
    {
        path = "window.frame.controlHoverColor", type = "color",
        default = { r = 1, g = 0.82, b = 0, a = 1 },
        page = "header", group = L["Controls"], subgroup = L["Color"],
        startsLine = true,
        label = L["Control hover color"],
        desc = L["Color the control under the pointer is drawn in. Not read while the mode beside it is Skin."],
        classColorSource = "player",
    },
    {
        path = "window.frame.controlHoverColorMode", type = "string", default = "skin",
        values = CHROMECOLOR_VALUES, sorting = CHROMECOLOR_SORT,
        page = "header", group = L["Controls"], subgroup = L["Color"],
        label = L["Control hover color mode"],
        classColorSource = "player",
        desc = L["What colors a header control while the pointer is over it. Skin is the skin's hover color."],
    },
    -- THE TWO ENDS OF THE REVEAL, and they were a hardcoded 0.25 and 1 until now.
    -- Both defaults are those two numbers, so a window that never touches either
    -- slider is drawn exactly as it was.
    --
    -- `controlAlpha` IS READ ONLY WHILE THE REVEAL IS ON -- with fading off there
    -- is no faded state to have an opacity -- and it is deliberately NOT disabled
    -- on the panel when it is off, which is the same bargain `bars.customColor`
    -- gets under a non-custom color mode: setting the faded level before
    -- switching fading on is the normal order of operations, and a grayed-out
    -- slider makes that a two-visit job. See modules/HeaderControls.lua's
    -- stripAlphas.
    {
        path = "window.frame.controlSize", type = "number", default = 18,
        min = 10, max = 32, step = 1,
        page = "header", group = L["Controls"], subgroup = L["Size and opacity"],
        startsLine = true,
        label = L["Control size (px)"], desc = L["How large each header control is drawn, in pixels."],
    },
    {
        path = "window.frame.hoverReveal", type = "bool", default = false,
        page = "header", group = L["Controls"], subgroup = L["Size and opacity"],
        startsLine = true,
        label = L["Reveal controls on hover"], desc = L["Fade every control except the one under the pointer. Off keeps them all visible."],
    },
    {
        path = "window.frame.controlAlpha", type = "number", default = 0.25,
        min = 0, max = 1, step = 0.01, isPercent = true,
        page = "header", group = L["Controls"], subgroup = L["Size and opacity"],
        startsLine = true,
        label = L["Control opacity"],
        desc = L["How faint a control NOT under the pointer is drawn, while Reveal controls on hover is on. With the reveal off there is nothing faded and this is not read."],
        validate = isNumberIn(0, 1),
    },
    {
        path = "window.frame.controlHoverAlpha", type = "number", default = 1.0,
        min = 0, max = 1, step = 0.01, isPercent = true,
        page = "header", group = L["Controls"], subgroup = L["Size and opacity"],
        label = L["Control hover opacity"],
        desc = L["How opaque the control under the pointer is drawn. With Reveal controls on hover off, every control sits at this."],
        validate = isNumberIn(0, 1),
    },

    -- ── Bars ────────────────────────────────────────────────────
    -- `class` is the default because classFilename is NeverSecret: a class-colored
    -- bar is still correct at the height of a pull, when every number on the row is
    -- an opaque handle.
    --
    -- THREE TABS since item 020 (MUL-L10, L11): the bar itself (Bar, with its
    -- Fill, Background and Border subsections -- one tab per styled surface,
    -- options-ui-§16), the cell's text (Text: what it says, then how it is
    -- written), and the row icon (Icons). They were six -- a tab per composed
    -- block and two for the text -- and comparing a fill against the tint behind
    -- it meant clicking between them. Row layout and row behavior moved to the
    -- Frame page -- they shape the grid every bar here is drawn in, not the bar
    -- itself.
    -- THE BAR, WHAT SITS BEHIND IT AND ITS EDGE, in that order and one composed
    -- block each (options-ui-§16) -- see BARS_BAR_ROWS, BARS_BG_ROWS and
    -- BARS_BORDER_ROWS above. `fillDirection` is a legitimate extra and is appended
    -- AFTER the mandated four rather than interleaved with them; the background is
    -- a backdrop with no fill texture, so it is a color pair and not a bar group.
    block(BARS_BAR_ROWS),
    block(BARS_BG_ROWS),
    block(BARS_BORDER_ROWS),
    -- ── Text > Content ────────────────────────────────────────────
    -- Two slots per cell. Nothing here divides anything: `numberFormat` picks WHICH
    -- NumericRuleFormatter instance modules/Format.lua hands the value to, and the
    -- formatter does the division natively -- the only legal way to render "12.4M"
    -- from a secret (design section 4).
    --
    -- WHAT the cell says, ahead of HOW it is drawn: Content here, Style below,
    -- one tab with two subsections (item 020, MUL-L11). Death timestamps left
    -- this subsection for Tooltip > Contents > Deaths (MUL-L09): no cell reads
    -- it, the Deaths tooltip and the window's death list do.
    {
        path = "window.text.leftSlot", type = "string", default = "smart",
        values = SLOT_VALUES, sorting = SLOT_SORT,
        page = "bars", group = L["Text"], subgroup = L["Content"],
        label = L["Left text"], desc = L["What to show on the left of each cell. The two smart values both follow the column: one shows the per-second figure where there is one and the absolute figure everywhere else, the other shows both side by side and falls back to the absolute alone. None means none: the cell is left empty."],
    },
    {
        path = "window.text.rightSlot", type = "string", default = "none",
        values = SLOT_VALUES, sorting = SLOT_SORT,
        page = "bars", group = L["Text"], subgroup = L["Content"],
        label = L["Right text"],
        desc = L["What to show on the right of each cell, beside the left figure. Per-second figures exist only for Damage and Healing; a column without one renders nothing rather than substituting its total."],
    },
    {
        path = "window.text.numberFormat", type = "string", default = "abbreviated",
        values = NUMFMT_VALUES, sorting = NUMFMT_SORT,
        page = "bars", group = L["Text"], subgroup = L["Content"],
        label = L["Number format"],
        desc = L["How large numbers are written. The three abbreviated forms differ only in how many decimal places they keep; Full writes every digit. There is no thousands-separated form -- separating digits means reading them, and a meter value cannot be read while a pull is running. The tooltip's numbers use it too."],
    },
    {
        -- 15 rather than WoW's 12-character player-name limit: a group meter also
        -- shows NPC names — follower-dungeon companions, and the enemy rows the
        -- damage-taken columns are made of — and those are not bound by it. It
        -- shipped at 20, which is wider than any name in a full group of players
        -- and spent that width on the columns beside it.
        -- 0 is the explicit off switch.
        path = "window.text.maxNameLength", type = "number", default = 15,
        min = 0, max = 40, step = 1, fmt = "%d",
        page = "bars", group = L["Text"], subgroup = L["Content"],
        label = L["Maximum name length (characters)"],
        desc = L["Truncate a name past this many characters. 0 shows the whole name. The realm is always stripped."],
    },
    -- ── Text > Font (was Style) ───────────────────────────────────
    -- options-ui-§16's font block, composed -- see BARS_TEXT_ROWS above. Text
    -- opacity is this addon's own and is appended after the block's companions.
    block(BARS_TEXT_ROWS),
    -- ── Icons ────────────────────────────────────────────────────
    -- classFilename and specIconID are NeverSecret, so these render correctly even
    -- mid-pull when every number beside them is opaque.
    {
        path = "window.icons.showIcon", type = "bool", default = true,
        page = "bars", group = L["Icons"],
        label = L["Show icon"],
        desc = L["Show one icon beside each player's name: their specialization where it is known, and their class where it is not."],
    },
    {
        path = "window.icons.position", type = "string", default = "LEFT",
        values = SIDE_VALUES, sorting = SIDE_SORT,
        page = "bars", group = L["Icons"],
        label = L["Icon position"], desc = L["Which side of the player's name the icons sit on."],
    },
    {
        path = "window.icons.borderFromSkin", type = "bool", default = true,
        page = "bars", group = L["Icons"],
        label = L["Use the skin's icon border"], desc = L["Draw the skin's icon border around the icon. Off, the icon has no border."],
    },
    {
        path = "window.icons.size", type = "number", default = 14,
        min = 8, max = 32, step = 1, fmt = "%d px",
        page = "bars", group = L["Icons"],
        label = L["Icon size (px)"], desc = L["Size of the row icons in pixels."],
    },

    -- ── Tooltip ────────────────────────────────────────────────────
    -- FOUR TABS since item 020 (MUL-L12, L13): where it goes and how big it is
    -- (General), what it lists (Contents), the spell bar (Bar, with its Fill,
    -- Background and Border subsections, the same shape as Bars > Bar), and the
    -- face it is drawn in (Text). What the tooltip shows comes before how it
    -- looks, and the bar's three composed blocks share one tab rather than one
    -- each.
    -- Beside the window, never over it (AD-92-MM, standalone-windows *Tooltip
    -- placement*): the player picks only which side is tried first. See
    -- settings/Schema_Vocab.lua's ANCHOR_VALUES.
    {
        -- The row the rest of this tab needs: off, nothing below it can be seen.
        path = "window.tooltip.show", type = "bool", default = true,
        page = "tooltip", group = L["General"],
        label = L["Show tooltips"],
        desc = L["Show a tooltip when you hover a cell or a name in this window."],
    },
    {
        path = "window.tooltip.anchor", type = "string", default = "BESIDE",
        values = ANCHOR_VALUES, sorting = ANCHOR_SORT,
        page = "tooltip", group = L["General"],
        label = L["Tooltip side"],
        desc = L["The tooltip opens beside the window, so it never covers the rows. Choose which side it tries first; with no room there it opens on the other side."],
        tail = L["Needs Show tooltips."], disabledIf = unless("window.tooltip.show"),
    },
    {
        -- The tooltip's own, not the window's: a player who wants a bigger grid
        -- and a small tooltip, or the reverse, is asking two questions. Bounded
        -- rather than free -- below 0.5 the text stops being readable and above 2
        -- the tooltip stops fitting beside the window it came from.
        path = "window.tooltip.scale", type = "number", default = 1.0,
        min = 0.5, max = 2.0, step = 0.05, fmt = "%.2fx",
        page = "tooltip", group = L["General"],
        label = L["Tooltip scale"],
        desc = L["How large the tooltip is drawn. It is put back to normal when the tooltip closes, so nothing else in the interface inherits it."],
        tail = L["Needs Show tooltips."], disabledIf = unless("window.tooltip.show"),
        validate = isNumberIn(0.5, 2.0),
    },
    {
        path = "window.tooltip.offsetX", type = "number", default = 0,
        min = -400, max = 400, step = 1, fmt = "%d px",
        page = "tooltip", group = L["General"],
        label = L["X offset (px)"],
        desc = L["Nudge the tooltip sideways from where it opens beside the window. Positive moves it right, negative left. It never moves over the window: the nudge only pushes a tooltip further out on the side it points to."],
        tail = L["Needs Show tooltips."], disabledIf = unless("window.tooltip.show"),
        validate = isNumberIn(-400, 400),
    },
    {
        path = "window.tooltip.offsetY", type = "number", default = 0,
        min = -400, max = 400, step = 1, fmt = "%d px",
        page = "tooltip", group = L["General"],
        label = L["Y offset (px)"],
        desc = L["Nudge the tooltip up or down from where it opens beside the window. Positive moves it up."],
        tail = L["Needs Show tooltips."], disabledIf = unless("window.tooltip.show"),
        validate = isNumberIn(-400, 400),
    },
    -- Off by default. Nothing about a tooltip is unsafe in combat -- its numbers go
    -- through the formatter like every other -- but a tooltip under the cursor
    -- during a pull is in the way, so this is a preference rather than a guard.
    {
        path = "window.tooltip.hideInCombat", type = "bool", default = false,
        page = "tooltip", group = L["General"],
        label = L["Hide tooltips in combat"],
        desc = L["Suppress tooltips while you are in combat so nothing sits under your cursor mid-pull."],
        tail = L["Needs Show tooltips."], disabledIf = unless("window.tooltip.show"),
    },
    -- ── Contents ──────────────────────────────────────────────
    -- SECOND, after General (item 020, MUL-L13): what the tooltip shows comes
    -- before how it looks. TWO SUBSECTION HEADINGS (options-ui-§7): the breakdowns
    -- -- the cell's, then the name's on its own line -- and the Deaths list.
    {
        path = "window.tooltip.showSpells", type = "bool", default = true,
        page = "tooltip", group = L["Contents"], subgroup = L["Breakdown"],
        label = L["Show spell breakdown"], desc = L["List the individual spells behind a cell's number when you hover it."],
    },
    -- 0 is the explicit "no cap" value, the same spelling `rows.maxRows` and
    -- `text.maxNameLength` already use. It is honest rather than infinite: the
    -- collector stops at 64 rows however this is set, and the "and N more" line
    -- says so.
    {
        path = "window.tooltip.maxSpells", type = "number", default = 10,
        min = 0, max = 30, step = 1,
        page = "tooltip", group = L["Contents"], subgroup = L["Breakdown"],
        label = L["Maximum spells (0 = all)"],
        desc = L["How many spells to list in the breakdown before stopping. 0 lists every spell the breakdown found."],
        validate = isNumberIn(0, 30),
    },
    -- OFF by default, and for two reasons that are worth stating separately.
    -- It costs one provider call per enemy on a hover (modules/Targets.lua keeps
    -- built once per session), and it is a SUMMATION -- so it is absent for a pull
    -- rather than approximated. A player who wants it gets it; nobody pays for it
    -- without asking.
    {
        path = "window.tooltip.showTargets", type = "bool", default = false,
        page = "tooltip", group = L["Contents"], subgroup = L["Breakdown"],
        label = L["Show targets"],
        desc = L["On a Damage cell, list which enemies this player hit. Cross-referenced from the enemy damage taken column, so it is unavailable while a pull is in progress."],
    },
    {
        path = "window.tooltip.maxTargets", type = "number", default = 3,
        min = 1, max = 10, step = 1,
        page = "tooltip", group = L["Contents"], subgroup = L["Breakdown"],
        label = L["Maximum targets"], desc = L["How many enemies to list before stopping."],
        validate = isNumberIn(1, 10),
    },
    -- THE NAME TOOLTIP, last under Breakdown on its own line. It had a one-row "Player
    -- name" heading until the 2026-12-09 settings rework (C-5b): the label already says
    -- "on name hover", and a one-row subsection SHOULD merge (options-ui-§7).
    {
        path = "window.tooltip.showAllStatsOnName", type = "bool", default = true,
        page = "tooltip", group = L["Contents"], subgroup = L["Breakdown"],
        startsLine = true,
        label = L["Show all statistics on name hover"],
        desc = L["Hovering a player's name shows every enabled statistic for that player at once."],
    },
    -- HOW LONG THE DEATHS LIST IS. A raid night can hold more than anyone reads in a hover, and the
    -- drill-down is one click away with the whole list in it, so it ships at the 12 it always drew.
    {
        path = "window.tooltip.maxDeaths", type = "number", default = 12,
        min = 0, max = 40, step = 1,
        page = "tooltip", group = L["Contents"], subgroup = L["Deaths"],
        startsLine = true,
        label = L["Maximum deaths (0 = all)"], desc = L["The most deaths the Deaths tooltip lists."],
        validate = isNumberIn(0, 40),
    },
    -- DEATH TIMESTAMPS, moved here from Bars > Text content (item 020, MUL-L09): no
    -- cell reads it -- the Deaths tooltip (modules/Tooltip_Builders.lua) and the
    -- window's death list (modules/DrillDown.lua) do -- so it sits with the two
    -- death switches. Its PATH stays `window.text.deathTimeFormat`; only its page
    -- moved, which moves three things with it: Tooltip's Defaults now resets it,
    -- `/mm list` groups it under tooltip, and its CONFIG_CHANGED section is
    -- "tooltip" (no reactor reads the section). Copy-from still files it under
    -- "text", because WindowManager.COPY_GROUPS is keyed by stored group, and
    -- the Settings to copy label says so (settings/Windows.lua).
    {
        path = "window.text.deathTimeFormat", type = "string", default = "clock",
        values = DEATHTIME_VALUES, sorting = DEATHTIME_SORT,
        page = "tooltip", group = L["Contents"], subgroup = L["Deaths"],
        label = L["Death timestamps"],
        desc = L["How a death is labeled in the Deaths tooltip. Also used by the death list in the window's breakdown."],
    },
    -- WHAT ENDED EACH DEATH, on the death list's own line: "Death 3 | Ragnaros |
    -- Sulfuras Smash". Two switches rather than one, because the two answer
    -- different questions -- who killed me is a positioning question and what
    -- killed me is a cooldown question -- and a player who wants one of them
    -- should not have to take the other with it.
    --
    -- THE CASTER SHIPS ON AND THE SPELL SHIPS OFF, which is the split a death
    -- list is actually read for. "Death 3" alone says nothing the reader did not
    -- already know -- the count is in the cell they hovered to get here -- and
    -- one name closes that. The SECOND name is what makes the line long: a spell
    -- name is the longest thing on it, it is the half most often absent (a melee
    -- swing, an environmental kill, a client that will not resolve the id), and
    -- it answers a question a reader has after they have clicked into the recap
    -- rather than while they are scanning the list. Available to anyone who wants
    -- it, and not paid for by everyone who does not.
    --
    -- Either half goes quiet on its own terms and neither is a failure: an
    -- environmental death has no caster, a melee swing has no spell name, and a
    -- restricted pull can withhold either -- see modules/Tooltip.lua's
    -- killingBlowOf, which draws what it can read plainly and nothing else.
    {
        path = "window.tooltip.showDeathCaster", type = "bool", default = true,
        page = "tooltip", group = L["Contents"], subgroup = L["Deaths"],
        startsLine = true,
        label = L["Name the killer"],
        desc = L["Add whoever landed the killing blow to each line of the Deaths list. Left off a death with no caster to name, such as a fall or a fire."],
    },
    {
        path = "window.tooltip.showDeathSpell", type = "bool", default = false,
        page = "tooltip", group = L["Contents"], subgroup = L["Deaths"],
        label = L["Name the killing spell"],
        desc = L["Add the spell that landed the killing blow to each line of the Deaths list. A melee swing is named Melee; a spell the client cannot name is left off."],
    },
    -- ── Bar: Fill, Background, Border ──────────────────────────────────
    -- Tooltip bars are configured SEPARATELY from the grid's, rather than
    -- inherited from `window.bars`. They are a different surface at a different
    -- size -- a 14px spell line against a 90px cell -- and a texture that reads
    -- well across one often does not across the other. The fill and the backdrop
    -- each answer the same three modes every text surface answers.
    -- THE FILL AND THE BACKDROP EACH ANSWER THE SAME THREE MODES, the same three
    -- every text surface answers. The fill used to be the hovered player's class
    -- and nothing else, with no setting reaching it, and the backdrop was a
    -- hard-coded black at 0.35 that no setting reached either. Composed as
    -- options-ui-§16's bar block -- see TIP_BAR_ROWS above; bar spacing is this
    -- addon's own extra and is appended after the mandated four.
    block(TIP_BAR_ROWS),
    -- The backdrop used to be a hard-coded black at 0.35 that no setting reached.
    -- It ships at 0.1 now: the tooltip's bars sit on the tooltip's own backdrop,
    -- which is already dark, so a third of a screen of black on top of it read as
    -- a smear rather than as an unfilled bar.
    block(TIP_BARBG_ROWS),
    -- Defaults to None, and that is not timidity. Most LibSharedMedia border art
    -- carries an 8-16px corner inset, and a spell bar is 14px tall -- so on a
    -- majority of the list the corners eat the whole edge. The option is here
    -- because it was asked for; the default is the one that always looks right.
    block(TIP_BARBORDER_ROWS),
    -- ── Text ────────────────────────────────────────────────────
    -- The font reaches GameTooltip's own line FontStrings, which are SHARED with
    -- every other addon -- so modules/Tooltip.lua restores every line it touched
    -- when the tooltip hides. See that file's `releaseLines`.
    block(TIP_TEXT_ROWS),
}

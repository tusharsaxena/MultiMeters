-- defaults/Profile.lua
--
-- THE profile defaults tree, and the only place a profile default value is
-- hardcoded (savedvariables-§2). core/Database.lua owns the AceDB assembly and
-- the migration runner; this file owns the shape those migrate towards.
--
-- Load order: the TOC's `# Defaults` block sits AFTER `# Core`, so
-- core/Database.lua cannot capture this tree in a file-scope local — it reaches
-- NS.defaults at CALL time, from NS:InitDB(), which is well after every file has
-- loaded. This file itself loads after core/Constants.lua and DOES capture the
-- stat catalog at load time, which is safe in that direction.
--
-- ---------------------------------------------------------------------------
-- WHY ALMOST EVERYTHING IS PER-WINDOW
-- ---------------------------------------------------------------------------
--
-- A window is an INSTANCE, not a singleton (design §6). There are no global
-- display settings: `frame`, `header`, `rows`, `bars`, `text`, `icons`,
-- `tooltip`, `visibility`, `columns` and `data` all live inside one window's
-- config table. That is what makes multi-window and copy-settings-from cheap —
-- a copy is a deep table copy, optionally filtered to one group — and it is why
-- the profile itself is nearly empty: an array of windows, a counter, the two
-- genuinely addon-wide toggles, and the export group.
--
-- The export group is the exception that proves the rule rather than a crack in
-- it. It remembers how the player last exported — which statistic, to which
-- channel, how many lines — and an export is a one-shot ACTION rather than a
-- window's appearance, so there is no instance for it to belong to.
--
-- The debug flag is NOT here. It is session-only, in core/State.lua, and is
-- never persisted (debug-logging-§5).

local _, NS = ...

-- File-local recursive deep-copy. Deliberately independent of NS.Util — this
-- file must stay self-contained rather than depend on a load order that puts a
-- helper module ahead of it.
local function copy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, x in pairs(v) do out[k] = copy(x) end
    return out
end

local Const = NS.Constants

-- ---------------------------------------------------------------------------
-- The window template
-- ---------------------------------------------------------------------------
--
-- Written once as a private literal and deep-copied per window by
-- NS.DefaultWindow(). Never handed out directly: two windows sharing one
-- sub-table is the classic profile-aliasing bug, where editing window 2's bar
-- color silently edits window 1's.

local WINDOW_TEMPLATE = {
    -- Display name, shown in the window picker and (optionally) in the header.
    -- Every real window overwrites this: core/Database.lua's WindowName mints
    -- "Multi Meters #<n>" and both seeding and modules/WindowManager.lua hand
    -- the result to NS.DefaultWindow.
    name = "Multi Meters",

    -- The META color mode: what the Frame page's "Color mode (all surfaces)"
    -- dropdown last broadcast to the ten surfaces that each carry one of their
    -- own. NOTHING READS IT -- it is a shortcut for setting all ten, and a player
    -- who changes one of them afterwards has changed one, not overridden this.
    colorMode = "custom",
    -- The other three meta controls, same bargain: each sets its own kind of
    -- setting on every surface that has one, stores what it last broadcast, and
    -- is read by nothing.
    barTexture  = "Ka0s Default",
    font        = "Ka0s Prototype",
    -- FROM SKIN ("@skin", LibKa0s v1.82.0, ruling D-07), as every surface's own flags below: the
    -- Skin tab's Font outline decides (All text and HUD text only: OUTLINE; Off: none). It shipped
    -- NONE until then; the v22 step moved a stored NONE onto From skin once (core/Database_Migrations.lua).
    fontOutline = "@skin",
    -- The meta pair over the "Use the skin's ..." companions below, same bargain: each sets the
    -- companion of every surface that has one, stores what it last broadcast, and is read by
    -- nothing (settings/Schema_Compose.lua's broadcastFromSkin, DECISIONS D11).
    barTextureFromSkin = true,
    fontFromSkin       = true,

    -- FOLLOWING THE SKIN (skinning-§6). Every HUD media pick below has a "Use the skin's ..."
    -- companion beside it, `<key>FromSkin` (LibKa0s OptionsCompose's `fromSkin`): the four faces
    -- (`header`, `columnHeader`, `text`, `tooltip`) follow `hud.font`, the two bar textures
    -- `bar.texture`, and the two bar border styles `bar.borderStyle`. ON for every new window and
    -- every reset (DECISIONS X3), so a new window follows the skin the way an adopted one does
    -- after the v20 reset (core/Database_Migrations.lua). While a companion is on the pick beside it is kept
    -- but not read (core/SkinSetup.lua's NS.SkinMediaKey). Sizes, outlines, shadows, thicknesses
    -- and every HUD color stay the player's (X4, D12).
    --
    -- THE WINDOW'S CHROME FOLLOWS THE SKIN TOO (MM-A1, the owner's ruling R-3 over X4 for this
    -- window): the fill, the edge, the title, the two control colors each ship the `skin` color
    -- mode, and the title bar background the `header.bgColorFromSkin` companion. The v21 step put
    -- every stored window on them once.

    -- -----------------------------------------------------------------------
    -- frame — the standalone window itself
    -- -----------------------------------------------------------------------
    --
    -- The chrome is LibKa0s-Core-1.0's shared SKIN and ApplySkin (never a
    -- private lookalike), so the window's EDGE colors are not settings here: the
    -- library owns the backdrop and its border. What IS configurable is the
    -- geometry, the backdrop fill, and the border the player picks from LSM.
    --
    -- The SKIN ACCENT is a different case and is configurable, under `header`
    -- below: `frame.title` takes the header text color. The rule it honors is
    -- "never RESTATE SKIN's values" -- not "never let a player choose" -- and it
    -- copies no value out of that table. (The second accent, `frame.divider`, is
    -- gone: no Ka0s window draws a line under its title, R4-SEP.)
    frame = {
        -- Derived from the grid rather than chosen: the name column, six default
        -- stat columns at Const.COLUMN_WIDTH, the seams between them and the
        -- padding on both edges. A narrower default clipped the rightmost column
        -- the moment every stat went to one uniform width, which reads as a
        -- broken window rather than as a window that needs dragging.
        width          = 694,
        height         = 228,
        scale          = 1.0,
        alpha          = 1.0,
        strata         = "MEDIUM",     -- LOW | MEDIUM | HIGH | DIALOG
        backdropColor  = { r = 0, g = 0, b = 0, a = 0.75 },
        -- The two color MODES beside the two swatches (options-ui-§17). `skin`
        -- (shipped, MM-A1) is the skin's own fill, `win.bg`, and for the edge the
        -- skin's whole edge (style, thickness, color and inner rule, drawn by the
        -- Shell), so `borderStyle` / `borderSize` are read only under the other
        -- two. No "per statistic": a window's fill and its edge belong to the
        -- WINDOW, so it could only mean the sort column's color. `class` is the
        -- local player's, for the same reason.
        backdropColorMode = "skin",    -- skin | class | custom
        borderStyle    = "Blizzard Tooltip",  -- LSM "border" key
        borderSize     = 2,
        borderColor    = { r = 0, g = 0, b = 0, a = 1 },
        borderColorMode = "skin",      -- skin | class | custom
        padding        = 6,            -- inset from the frame edge to the rows
        -- Locked hides the drag handle and lets the mouse through to the rows
        -- for tooltips. Unlocking implies preview mode (core/State.lua), so a
        -- player positioning a window at a target dummy still sees a full grid.
        locked         = false,
        clampToScreen  = true,
        -- ── The header's controls (issue #6) ──
        --
        -- Seven keys, one per control that this addon builds. `closeButton` is
        -- the odd one out and deliberately keeps its old name: renaming it to
        -- `showClose` for symmetry would migrate every stored profile in exchange
        -- for a consistency nobody can see. It sits here rather than in `header`
        -- because what it draws is a header control.
        closeButton     = true,
        showMinimize    = true,
        showLock        = true,
        showSettings    = true,
        -- The header LINE naming the current fight, and the picker BUTTON that
        -- changes it. Two settings because they are two things: one is a click
        -- target in the strip, the other is the only place the window says which
        -- fight you are looking at.
        showSegmentText = true,
        showSegment     = true,
        showReset       = true,
        showExport      = true,
        -- Chrome fades until the pointer is over the title strip when this is on.
        -- OFF BY DEFAULT since the header was matched to Ka0s DPS Race's title
        -- bar (2026-10-24): that bar draws its controls at full strength in the
        -- rest gray, and a faded strip at 25% read as a different, dimmer color
        -- beside it. The reveal is still one checkbox away, and `controlAlpha`
        -- below keeps its old 0.25 for a player who switches it back on.
        hoverReveal     = false,
        -- STATE, not a preference, and deliberately not a settings row: the
        -- header's minimize control writes it, and a window left collapsed comes
        -- back collapsed. Persisted like every other window fact.
        minimized       = false,
        -- TWO COLORS, BECAUSE HOVER IS THE ONLY FEEDBACK A CONTROL GIVES. The
        -- art ships white and is tinted by a multiply, so the rest color is
        -- exactly the color the icons are drawn in, and they read as chrome
        -- against any header color a player picks; the pointer turns one of them
        -- the gold the rest of the header text uses. Both are pickers rather
        -- than a "match the header" switch: the strip is the only part of the
        -- window whose two states a player sees constantly, and one of them
        -- being unconfigurable was the complaint.
        -- THE REST COLOR IS THE COLLECTION'S CONTROL GRAY, 0.7 / 0.7 / 0.72 --
        -- LibKa0s-Core-1.0's close control at rest and Ka0s DPS Race's
        -- `Style.REST` -- rather than the white it shipped as until 2026-10-24,
        -- so this strip and DPS Race's title bar draw their controls alike.
        -- One color MODE each, and both ship "skin" (MM-A1: `icon.tint` at rest,
        -- `text.link` under the pointer since SR-MM, the swatches read under `custom`). Two rather than one
        -- because hover and rest are two independent answers: sharing a mode would make the pointer's color
        -- identical to the resting one for anybody who chose class, which is the
        -- one thing a hover color must never be. The LOCAL player's class, like
        -- every other header surface — the strip is about the window, not about
        -- any row in it.
        controlColorMode       = "skin",
        controlColor           = { r = 0.7, g = 0.7, b = 0.72, a = 1 },
        controlHoverColorMode  = "skin",
        controlHoverColor      = { r = 1, g = 0.82, b = 0, a = 1 },
        -- THE TWO ENDS OF THE REVEAL, which were a hardcoded 0.25 and 1 before
        -- they were settings -- so these two numbers are why a window that never
        -- touches either slider is drawn exactly as it was. `controlAlpha` is the
        -- faded level and is read only while `hoverReveal` is on: with the reveal
        -- off there is no faded state, and every control sits at the hover value.
        controlAlpha           = 0.25,
        controlHoverAlpha      = 1.0,
        -- The SLOT a control occupies -- its click target and the strip's layout
        -- pitch. The art is drawn centered inside it at 72% of it, floored.
        -- 18 IS DPS RACE'S SLOT (`Style.CONTROL`, and LibKa0s' close control's):
        -- it puts a 12px icon -- DPS Race's own art size -- in a box exactly as
        -- tall as the 12px title, on a whole-pixel inset of 3. The old 16 drew
        -- an 11px icon on a 2.5px inset, half a pixel off the title's center
        -- line, so the strip read as sitting a touch low (2026-10-24).
        controlSize     = 18,
        -- NO `resizeGrip` KEY. The grip follows the LOCK -- drawn while the
        -- window is unlocked, hidden while it is locked -- and a second setting
        -- for it was one that could disagree with the lock, and did: it was read
        -- only while the frame was being built, so unticking it changed nothing
        -- until a reload.
        -- Position is stored, never read back off the frame. Rule R3: a cell
        -- that has been handed a secret value makes its own geometry secret and
        -- propagates that to its parent, so GetPoint on a live window is not
        -- something this addon may do (design §4).
        position       = { point = "CENTER", relativePoint = "CENTER", x = 0, y = 0 },
    },

    -- -----------------------------------------------------------------------
    -- header — the strip above the rows
    -- -----------------------------------------------------------------------
    -- `title`, `showSessionName`, `showDuration` and `showTotals` LIVED HERE and
    -- are gone. Each said something already on screen: a second name for a window
    -- that has one, "Overall" beside a window called Overall, the length of a
    -- segment the header's own picker names, and a group total over a column
    -- holding the same figure per player. The header draws `window.name` now, so
    -- renaming a window renames its header.
    header = {
        font            = "Ka0s Prototype",
        fontFromSkin    = true,   -- the skin's `hud.font` (FOLLOWING THE SKIN, above)
        -- GameFontNormal, SPELLED OUT: Friz Quadrata at 12px, no outline, a 1/-1
        -- drop shadow. That is what Ka0s DPS Race's title bar draws in
        -- (`Style.FONT.TITLE`), and the two headers sit side by side. The size
        -- was already 12; what made this one read LARGER was the OUTLINE, which
        -- rings every glyph in a pixel of black and thickens the face. The
        -- header used to ship OUTLINE with no shadow (until 2026-10-24); a
        -- player who wants that back has both controls on the Header tab.
        size            = 12,
        -- From skin (D-07): the Skin tab's Font outline. Shipped NONE until v22.
        outline         = "@skin",     -- @skin | NONE | OUTLINE | THICKOUTLINE | MONOCHROME
        shadow          = true,
        shadowFromSkin  = true,   -- the skin's shadow; `mm.hudShadow` keeps it under Ka0s Default
        -- SKIN since MM-A1 (it shipped CUSTOM): the skin's title color, gold under
        -- Ka0s Default, the swatch below read under `custom`. See the note in
        -- settings/Schema.lua for why there is no `stat` here and why `class`
        -- arrived late.
        colorMode       = "skin",      -- skin | class | custom (skin: `title.text`, MM-A1)
        color           = { r = 1, g = 0.82, b = 0, a = 1 },  -- Blizzard gold
        align           = "LEFT",      -- LEFT | CENTER | RIGHT
        alignFromSkin   = false,       -- the skin's `title.align` (cause L9); OFF: the title sits LEFT (SF-MM-1)
        -- 26, so the bar a player sees -- frame top to the bar's bottom, 6 padding + 26
        -- - 2 -- is Ka0s DPS Race's 30px title bar (`Style.TITLE_BAR_H`). It
        -- shipped 18 (a 22px bar) until 2026-10-24.
        height          = 26,
        bgColor         = { r = 0, g = 0, b = 0, a = 0.5 },
        -- "Use the skin's background" (MM-A1, DECISIONS D3): `title.bg` while on,
        -- the swatch above kept but not read.
        bgColorFromSkin = true,
        -- No divider keys: the hairline between the title bar and the column
        -- labels is gone (R4-SEP, the owner's 2026-11-03 sign-off), and the
        -- v25 -> v26 migration prunes `divider`, `dividerThickness`,
        -- `dividerColorMode` and `dividerColor` from stored windows.
    },

    -- -----------------------------------------------------------------------
    -- columnHeader — the "Player | Damage | Healing" strip above the rows
    -- -----------------------------------------------------------------------
    --
    -- SEPARATE FROM BOTH NEIGHBORS, and it was not before. The column headers
    -- used to take their font PATH from `text`, their size from `text`, their
    -- outline from `header` and their color from `header` — so changing the
    -- cell font silently restyled the headers, and there was no way to make the
    -- headers differ from the numbers under them at all.
    --
    -- Every default below is the value that muddle already resolved to, so an
    -- existing window looks identical after the upgrade; what changes is that
    -- the settings are now reachable and independent.
    columnHeader = {
        font     = "Ka0s Prototype",
        fontFromSkin = true,   -- the skin's `hud.font`
        size     = 11,
        outline  = "@skin",     -- From skin (D-07; OUTLINE until v22) | NONE | OUTLINE | THICKOUTLINE | MONOCHROME
        -- Both off for the reason the header's are: a new setting must not
        -- restyle a window that already exists.
        shadow   = false,
        shadowFromSkin = true,   -- the skin's `hud.shadow`
        color    = { r = 1, g = 0.82, b = 0, a = 1 },   -- Blizzard gold
        colorFromSkin = true,    -- the skin's `hud.label`, under the `custom` mode below
        -- The local player's class, like the header's -- the strip labels the
        -- grid rather than any row in it.
        colorMode  = "custom",
        -- Transparent: the strip has never had a backdrop, and defaulting one on
        -- would change every existing window's appearance to introduce a setting.
        bgColorMode = "custom",
        bgColor  = { r = 0, g = 0, b = 0, a = 0 },
        -- The skin's `list.header.bg`, under `custom` (cause A1): a dark band under Ka0s Default, on
        -- purpose, where the transparent swatch above draws none.
        bgColorFromSkin = true,
    },

    -- -----------------------------------------------------------------------
    -- rows — one per group member
    -- -----------------------------------------------------------------------
    rows = {
        -- 0 means "as many as fit the frame". A positive value caps it, which is
        -- what a raider wants for a window pinned to the top five.
        maxRows               = 0,
        height                = 16,
        spacing               = 1,
        columnSpacing         = 2,        -- between two columns; Constants.COLUMN_GAP before it was a row
        growthDirection       = "DOWN",   -- DOWN | UP
        -- Pin the local player into view even when they fall off the bottom of
        -- a capped list. The single most-requested behavior of every meter.
        alwaysShowSelf        = true,
        -- OFF, unlike the row above it. `alwaysShowSelf` changes WHICH rows are on
        -- screen; this one paints one of them, and a meter's job is telling rows
        -- apart by their numbers. A decoration that shades a row for a reason
        -- unrelated to the numbers is one the player should ask for.
        highlightSelf         = false,
        -- The skin's edge with the setting off (cause D4): Ka0s Default has none, so this draws
        -- nothing there, as a skin's border style of None adds no border of its own.
        highlightSelfFromSkin = true,
        -- Shade every other row so the grid is easier to read across. A ROW-level
        -- fact, which is why it lives here — but it is EDITED on the Bars page,
        -- beside the per-cell tint it competes with, because choosing between the
        -- two meant reading two pages.
        --
        -- The class tint itself is `bars.bgColorMode` and lives with the bars. It
        -- was briefly a row-level texture too, and tinting the row turned out to
        -- tint the two-pixel seams between the columns and lose the separators
        -- the grid is read by; painting the cells leaves them clear.
        -- OFF for the reason highlightSelf is: it shades rows for a reason that
        -- is not the data, over a grid that is already separated by its columns.
        -- The mouseover highlight below stays ON because it answers the CURSOR
        -- rather than the numbers -- it appears where the player is pointing and
        -- leaves with them.
        alternatingBackground = false,
        -- The skin's stripe with the setting off (cause D4), none under Ka0s Default.
        alternatingBackgroundFromSkin = true,
        mouseoverHighlight    = true,
    },

    -- -----------------------------------------------------------------------
    -- bars — the StatusBar inside every cell
    -- -----------------------------------------------------------------------
    bars = {
        texture       = "Ka0s Default",        -- LSM "statusbar" key
        textureFromSkin = true,                -- the skin's `bar.texture`
        -- class  — the source's classFilename color (NeverSecret, so always
        --          available, even mid-pull)
        -- stat   — one color per column, so a glance tells you which stat
        -- custom — a single color for every bar
        colorMode     = "class",
        -- The single color `colorMode == "custom"` paints every bar with. It is
        -- a stored setting rather than a constant in modules/Row.lua because
        -- "custom" that cannot be customized is a mode with no meaning; the
        -- shipped value is the muted blue that mode used to hardcode.
        customColor   = { r = 0.35, g = 0.55, b = 0.85, a = 1 },
        -- Under Custom, the skin's `bar.fill` while this is on; off, so the swatch draws (the owner,
        -- 2026-11-23, over R-2; docs/ARCHITECTURE.md, Documented deviations).
        customColorFromSkin = false,
        -- THE ROW TINT LIVES HERE, on the cell background, rather than on the
        -- row. Painting the row tinted the two-pixel seams between columns along
        -- with the cells and lost the separators the grid is read by; painting
        -- each cell leaves them clear.
        --
        -- `class` by default, at 0.1 — a tint, not a second bar. classFilename is
        -- NeverSecret, so it keeps working mid-pull when every number is opaque.
        bgColorMode   = "class",   -- class | stat | custom | none
        bgColor       = { r = 0, g = 0, b = 0, a = 1 },
        -- Under Custom, the skin's `bar.bg` color while this is on (off: owner, 2026-11-23); bgAlpha stays.
        bgColorFromSkin = false,
        bgAlpha       = 0.15,   -- SF-MM-3: a skin never moves it
        border        = false,
        -- The outline's own thickness and color. It used to be one pixel of the
        -- library skin's edge color, which no setting could reach -- so "Bar
        -- border" was a switch with no dial and no swatch beside it.
        borderStyle     = "None",              -- LSM "border" key; None = flat
        borderStyleFromSkin = true,            -- the skin's `bar.borderStyle`
        borderThickness = 1,
        borderColor     = { r = 0, g = 0, b = 0, a = 1 },
        borderColorFromSkin = true,            -- the skin's `bar.border`, under `custom`
        -- The mode beside that swatch (options-ui-§17). `class` is the class of
        -- the ROW being drawn, exactly as the bar's own mode above is -- a cell
        -- outline belongs to the player whose cell it is.
        borderColorMode = "custom",            -- class | custom
        alpha         = 1.0,
        fillDirection = "LEFT",    -- LEFT (fills rightward) | RIGHT
        -- Slide each fill to its new length rather than snapping (issue #23). The
        -- client animates it from the interpolation argument, so it holds in combat.
        animate       = true,
        -- The row animations (issue #62, modules/Row_Anim.lua): a row slides to a
        -- new rank, fades in and out, and (off, out of combat only) a changed cell
        -- pulses.
        animateRank   = true,
        animateFade   = true,
        animatePulse  = false,
    },

    -- -----------------------------------------------------------------------
    -- text — the FontString inside every cell
    -- -----------------------------------------------------------------------
    --
    -- Two slots per cell, each rendering exactly what it is set to and nothing
    -- else — none | smart | combined | total | rate | percent, the same six in
    -- either position. `rate` is empty on a stat that has no per-second figure
    -- (Constants.STATS[].isRate), and `smart` and `combined` are what read that
    -- flag for you: one PICKS between the two figures, the other SHOWS BOTH and
    -- falls back to the absolute alone where there is no rate.
    --
    -- `numberFormat` picks which NumericRuleFormatter instance modules/Format.lua
    -- hands the value to. NOTHING here divides: abbreviating is arithmetic and
    -- arithmetic on a secret raises (design §4). The three abbreviated forms are
    -- one ladder at three fraction divisors, and there is no thousands-separated
    -- form because separating digits means reading them.
    text = {
        -- ONE FIGURE, AND IT IS THE ONE THE COLUMN IS ABOUT. `smart` is the
        -- per-second figure on a stat that has one — "who is doing the most
        -- damage right now" is what a meter is read for, and the running total
        -- answers it least well — and the absolute figure on every stat that
        -- does not, because a kick count per second is not a number. The right
        -- slot ships empty; a player who wants `12.4M  188K` sets it to `total`.
        --
        -- EVERY VALUE IS LITERAL. There is no fallback anywhere in modules/Row.lua:
        -- `none` renders nothing, `rate` on a counting stat renders nothing, and
        -- a cell whose slots both come back empty stays empty. Both slots take all
        -- six values in either position.
        leftSlot     = "smart",   -- none | smart | combined | total | rate | percent
        rightSlot    = "none",    -- none | smart | combined | total | rate | percent
        -- abbreviated | abbreviatedWhole | abbreviatedTwo | full
        numberFormat = "abbreviated",
        -- How a death is labeled in the Deaths tooltip and the death list.
        deathTimeFormat = "clock",     -- clock | ago
        -- Characters, not bytes, and 0 means "no cap". Above WoW's 12-character
        -- player-name limit because a meter also lists NPCs, which are not bound
        -- by it -- but not far above it: 20 left the name column wider than the
        -- names in it for a full group of players. The realm is stripped
        -- regardless of this number.
        maxNameLength = 15,
        -- THE HEADER'S FACE, not the monospace one.
        --
        -- A monospace grid keeps columns of digits from jittering as they tick,
        -- which is a real argument and the reason this shipped as JetBrains Mono.
        -- It is outweighed by the window not looking like the rest of the
        -- collection: this is a main window, and Loot History and Bank Ledger both
        -- draw theirs in the game's own face. The debug console is a different
        -- thing with a different job and keeps its monospace.
        --
        -- The jitter argument also lost most of its force when the numbers started
        -- abbreviating: "1.41M" is four glyphs whatever the value, where
        -- "1410000" was seven and "53571.392857143" was fifteen.
        font         = "Ka0s Prototype",
        fontFromSkin = true,   -- the skin's `hud.font`
        size         = 11,
        outline      = "@skin",     -- From skin (D-07); NONE until v22
        shadow       = true,
        shadowFromSkin = true,      -- the skin's shadow; `mm.hudShadow` keeps it under Ka0s Default
        color        = { r = 1, g = 1, b = 1, a = 1 },
        colorFromSkin = true,       -- the skin's `hud.text`, under the `custom` mode below
        -- THIS one takes the ROW's class, not the local player's: a cell is about
        -- the player whose row it is. The Player column has always been drawn
        -- that way; this extends it to the numbers. Off by default, because the
        -- numbers reading white against nine bar colors is what makes a grid
        -- scannable.
        colorMode    = "custom",
        alpha        = 1.0,
    },

    -- -----------------------------------------------------------------------
    -- icons — the class / spec / role marks in the name column
    -- -----------------------------------------------------------------------
    --
    -- classFilename and specIconID are NeverSecret, so these render correctly
    -- even at the height of a pull when every number on the row is opaque.
    icons = {
        -- ONE SLOT, ONE TOGGLE. The three separate flags let a player ask for
        -- three icons in the name column, which is three chances to push the
        -- name out of a column that has to hold a name. What the icon is for is
        -- "which unit is this row", and the spec answers that better than the
        -- class does whenever it is known — so the slot picks for itself:
        -- spec if there is one, class otherwise, and never a role.
        showIcon  = true,
        size      = 14,
        position  = "LEFT",   -- LEFT | RIGHT of the name text
        borderFromSkin = true, -- the skin's icon border around the slot (cause A1)
    },

    -- -----------------------------------------------------------------------
    -- tooltip — the cell spell breakdown
    -- -----------------------------------------------------------------------
    tooltip = {
        -- Off, no tooltip opens over this window's cells, names, breakdown rows or deaths. The title
        -- bar's buttons keep theirs.
        show               = true,
        -- BESIDE | BESIDE_LEFT: beside the window, never over its rows
        -- (AD-92-MM, standalone-windows *Tooltip placement*). BESIDE tries the
        -- right first, BESIDE_LEFT the left; the v26 -> v27 step moved every
        -- older value (the 3x3 boxes, CURSOR before them) to BESIDE.
        anchor             = "BESIDE",
        -- The TOOLTIP's scale, not the window's: a player who wants a bigger grid
        -- and a small tooltip is asking two questions. Put back to 1 when the
        -- tooltip closes, because GameTooltip is Blizzard's and shared.
        scale              = 1.0,
        -- Nudge applied on top of the placement beside the window, in pixels.
        -- modules/Tooltip.lua moves the measured rects by the pair before the
        -- placer computes the point, so nothing reads a point back off the
        -- tooltip and the result is still clamped on screen.
        offsetX            = 0,
        offsetY            = 0,
        showSpells         = true,
        -- 0 means "every spell the breakdown collected", which is
        -- modules/Tooltip.lua's COLLECT_LIMIT and not literally unbounded — the
        -- collector never pulls more than that, and the "and N more" line stays
        -- honest about anything past it.
        maxSpells          = 10,
        -- Lines a Deaths cell's tooltip lists; 0 is every death of the segment.
        maxDeaths          = 12,
        -- Hovering the NAME cell summarizes every enabled stat for that player,
        -- which is the cross-column read the whole addon exists for.
        showAllStatsOnName = true,
        -- Off by default: the tooltip is unprotected and its numbers go through
        -- the formatter like any other, so there is nothing unsafe about it in
        -- combat — but a tooltip under the cursor during a pull is in the way.
        hideInCombat       = false,

        -- The spell line's own appearance. Separate from `bars` on purpose: the
        -- tooltip is a different surface at a different size, and a texture that
        -- reads well across a 90px cell often does not across a 14px line.
        barTexture         = "Ka0s Default",       -- LSM "statusbar" key
        barTextureFromSkin = true,                 -- the skin's `bar.texture`
        barSpacing         = 1,                    -- px between tooltip lines
        -- The fill and the backdrop each carry a color, a MODE and an opacity.
        -- The fill was the hovered player's class with no setting reaching it; the
        -- backdrop was a hard-coded black at 0.35 with none either. It ships at
        -- 0.1: these bars sit on the tooltip's own dark backdrop, so a third of
        -- a screen of black over it read as a smear rather than an empty bar.
        barColor           = { r = 0.6, g = 0.6, b = 0.6, a = 1 },
        -- The skin's `bar.fill` under Custom and for a row with no class (off: owner, 2026-11-23).
        barColorFromSkin   = false,
        barColorMode       = "class",
        barAlpha           = 0.85,
        barBgColor         = { r = 0, g = 0, b = 0, a = 1 },
        barBgColorMode     = "custom",
        barBgColorFromSkin = true,                 -- `mm.tipBarBg`, color and opacity, under `custom`
        barBgAlpha         = 0.1,
        barBorderStyle     = "None",               -- LSM "border" key
        barBorderStyleFromSkin = true,             -- the skin's `bar.borderStyle`
        barBorderSize      = 1,
        barBorderColor     = { r = 0, g = 0, b = 0, a = 1 },
        barBorderColorFromSkin = true,             -- the skin's `bar.border`, under `custom`
        -- The mode beside that swatch (options-ui-§17). `class` is the HOVERED
        -- player's, like the bar's own mode two fields up.
        barBorderColorMode = "custom",             -- class | custom

        -- Applied to the addon's own number slots AND to the tooltip's line
        -- FontStrings, which are SHARED with every other addon — so every line
        -- touched is restored when the tooltip hides. See modules/Tooltip.lua.
        font               = "Ka0s Prototype",
        fontFromSkin       = true,                 -- the skin's `hud.font`
        fontSize           = 12,
        fontOutline        = "@skin",  -- From skin (D-07; NONE until v22) | NONE | OUTLINE | THICKOUTLINE | MONOCHROME
        -- Off, so the tooltip keeps the face it has always had.
        fontShadow         = false,
        fontShadowFromSkin = true,                 -- the skin's `hud.shadow`
        -- Both number slots on a spell line. The amount used to be hardcoded
        -- gold and the share hardcoded white, which read as two kinds of number
        -- when they are one row's two figures.
        textColor          = { r = 1, g = 1, b = 1, a = 1 },
        textColorFromSkin  = true,                 -- the skin's `hud.text`, under `custom`
        -- The HOVERED row's class. A tooltip is already about one player, which
        -- is what makes the question answerable here and not on the header.
        colorMode          = "custom",

        -- Which enemies this player hit, cross-referenced out of the meter's
        -- EnemyDamageTaken data by modules/Targets.lua — which is NOT a column in
        -- this addon's grid (issue #2), only a source it reads. OFF by default: it is
        -- one provider call per enemy on a hover, and it is a summation, so it is
        -- absent for the whole of a pull (see that file's header).
        showTargets        = false,
        maxTargets         = 3,

        -- WHAT ENDED EACH DEATH, on the death list's own line: "Death 3 |
        -- Ragnaros". The CASTER ships on -- "Death 3" alone says nothing the
        -- reader did not already know, since the count is in the cell they
        -- hovered to get here, and one name closes that. The SPELL ships OFF: it
        -- is the longest thing on the line, the half most often absent, and it
        -- answers a question a reader has after clicking into the recap rather
        -- than while scanning the list.
        --
        -- Two switches rather than one: who killed me is a positioning question
        -- and what killed me is a cooldown question, and a player who wants one
        -- should not have to take the other. Either half goes quiet on its own
        -- terms and neither is a failure -- an environmental death has no caster,
        -- a melee swing has no spell name, and a restricted pull can withhold
        -- either (modules/Tooltip.lua's killingBlowOf).
        showDeathCaster    = true,
        showDeathSpell     = false,
    },

    -- -----------------------------------------------------------------------
    -- visibility — where this window shows itself
    -- -----------------------------------------------------------------------
    --
    -- Refused AT THE SOURCE (performance-§6): a hidden window does not just skip
    -- its draw, it stops asking the provider for data at all.
    -- SHOW EVERYWHERE, HIDE NOWHERE. Every context ships on and every rule ships
    -- off, so a fresh profile draws the meter wherever the player is standing and
    -- nothing takes it away until they ask for it.
    --
    -- This is a deliberate reversal of the shape that shipped in 0.1.0, where the
    -- open world was off and four rules were on. That version was arguing about
    -- taste on the player's behalf — it decided a meter in the open world was
    -- noise — and the cost of being wrong was the worst failure a visibility
    -- feature has: a window that never appears, with seventeen checkboxes to read
    -- before you can work out which one did it. A default that only ever shows
    -- has no such failure. Every rule here is opt-in, and each one hides exactly
    -- one thing the player went looking for.
    --
    -- Every rule is HIDE-shaped so that a key missing from a stored window reads
    -- as "nothing objects" — see modules/Visibility.lua's ShouldShow.
    visibility = {
        dungeon      = true,
        raid         = true,
        arena        = true,
        battleground = true,
        delve        = true,
        scenario     = true,
        world        = true,

        hideWhenSolo      = false,
        hideInVehicle     = false,
        hideWhenMounted   = false,
        hideWhenSkyriding = false,
        hideOnTaxi        = false,
        hideInHousing     = false,
        hideInPetBattle   = false,
        hideWhenDead      = false,
        hideInCombat      = false,
        hideOutOfCombat   = false,
    },

    -- -----------------------------------------------------------------------
    -- columns — the ordered stat list, left to right
    -- -----------------------------------------------------------------------
    --
    -- Filled by NS.DefaultWindow from Constants.STATS -- the whole catalog, with
    -- Constants.DEFAULT_STAT_KEYS choosing which of them ship enabled -- rather than
    -- written out here, so the catalog stays the single source of truth for
    -- which stats exist and which ship enabled (core/Constants.lua).
    columns = {},

    -- -----------------------------------------------------------------------
    -- data — what this window reads and how it orders it
    -- -----------------------------------------------------------------------
    data = {
        -- OVERALL rather than Current. "Current" is empty between pulls, and a
        -- window that is blank most of the time reads as a broken addon rather
        -- than as an idle one — the "waiting for combat data" notice was the
        -- single most common thing a new install showed. Overall always has
        -- something in it, and a player who wants just this pull picks it out of
        -- the header's segment dropdown.
        sessionType = Const.SESSION_TYPE.Overall,
        -- value    — sort by the sort column's numbers. Attempted only while
        --            comparison is legal, and falls through to `provider` when
        --            it is not (design rule R2).
        -- provider — follow the order Blizzard returns combatSources in. Legal
        --            in combat because iteration needs no comparison.
        -- roster   — group order, then role, then name. Never reshuffles.
        sortMode    = "value",
        sortColumn  = "DamageDone",
        -- Largest first. Toggled by clicking the sort column's header.
        sortAscending = false,
        -- The pinned segment: a stored session the header's segment menu picked,
        -- read instead of sessionType while it is set. Constants.NO_SEGMENT (0)
        -- is "none", and Database.PinnedSegment is how everything reads it.
        sessionID   = Const.NO_SEGMENT,
        -- `mergePets` and `throttle` USED TO LIVE HERE and are now addon-wide,
        -- at `profile.data` below. Neither is a property of how a window looks,
        -- which is the test everything else in this template passes: one is a
        -- statement about what a pet's damage IS, and the other is a refresh
        -- rate. A player who wanted them to differ between two windows on the
        -- same screen would be describing two different answers to one
        -- question. core/Database_Migrations.lua's v4 -> v5 step lifts them.
    },
}

--- A brand-new window config, deep-copied so nothing is shared with the
--- template or with any existing window.
---
--- @param id number|nil    the window id to stamp (WindowManager supplies it)
--- @param name string|nil  display name; defaults to the template's
--- @return table
function NS.DefaultWindow(id, name)
    local w = copy(WINDOW_TEMPLATE)
    w.id = id
    if name then w.name = name end

    -- Columns are derived rather than literal, and THE CATALOG IS THE LIST now:
    -- every statistic gets an entry, and DEFAULT_STAT_KEYS names the prefix of it
    -- that ships ON. Adding a statistic to the catalog therefore puts it on every
    -- new window with no edit here -- ticked if it carries `defaultEnabled`,
    -- present and unticked if it does not, where before it was simply absent and
    -- had to be added by hand on a page that no longer has an add button.
    --
    -- The two loops are also what makes the enabled-first invariant true of a
    -- fresh window without a sort: everything the first emits is enabled and
    -- everything the second emits is not.
    local shipped = {}
    for _, key in ipairs(Const.DEFAULT_STAT_KEYS) do
        shipped[key] = true
        w.columns[#w.columns + 1] = { stat = key, enabled = true }
    end
    for _, stat in ipairs(Const.STATS) do
        if not shipped[stat.key] then
            w.columns[#w.columns + 1] = { stat = stat.key, enabled = false }
        end
    end

    return w
end

-- Published for tests and for the settings panel's per-group "copy from" and
-- "reset this group" actions, which need the shipped value of one group without
-- rebuilding a whole window.
NS.WINDOW_TEMPLATE = WINDOW_TEMPLATE

--- One addon-wide `master.*` setting, with the shipped value as the floor.
---
--- The three stored MASTER CONTROLS (options-ui-§15): the general visibility
--- answer, and the scale and alpha multipliers stacked on top of every window's
--- own. Lock frame stores nothing -- it is a view over every window's own
--- `frame.locked` (settings/Schema_Compose.lua). Read exactly like `data.*` below and for
--- the same reason -- modules/Window.lua and core/MultiMeters.lua both want them,
--- and each reaching into NS.db for itself is two chances to disagree about what a
--- missing db means.
---
--- @param key string  a leaf under `master.`
--- @return any
function NS.MasterSetting(key)
    local profile = NS.db and NS.db.profile
    local stored  = profile and profile.master and profile.master[key]
    if stored ~= nil then return stored end
    return NS.defaults.profile.master[key]
end

--- One addon-wide `data.*` setting, with the shipped value as the floor.
---
--- The ONE reader for `profile.data`, because three modules want these two
--- values (modules/Aggregator.lua and modules/Export.lua want `mergePets`,
--- modules/Window.lua wants `throttle`) and each reaching into `NS.db` for
--- itself is three chances to disagree about what a missing db means.
---
--- The fallback is the DEFAULTS TREE rather than a literal: this file is the
--- only place a profile default is hardcoded (savedvariables-§2), and a second
--- copy of 0.25 in a module is a value that can drift from the schema row that
--- claims to set it.
---
--- @param key string  a leaf under `data.`
--- @return any
function NS.DataSetting(key)
    local profile = NS.db and NS.db.profile
    local stored  = profile and profile.data and profile.data[key]
    if stored ~= nil then return stored end
    return NS.defaults.profile.data[key]
end

--- The shipped statistic palette, in the keyed color shape every stored color
--- in this addon uses.
---
--- BUILT FROM THE CATALOG rather than restated: a stat added to core/Constants.lua
--- with a palette entry gets a stored color and a settings row without this file
--- being touched, and one added WITHOUT a palette entry gets neither, which is
--- the honest outcome -- settings/Schema.lua's generator walks the same table.
local function statColorDefaults()
    local out = {}
    for key, c in pairs(Const.STAT_COLORS) do
        out[key] = { r = c[1], g = c[2], b = c[3], a = 1 }
    end
    return out
end

-- ---------------------------------------------------------------------------
-- The profile
-- ---------------------------------------------------------------------------

--- The AceDB defaults table. `global.schemaVersion` is addon-wide rather than
--- per-profile so a migration runs once per ACCOUNT (savedvariables-§1); see
--- core/Database_Migrations.lua's migration runner, which owns the stamp.
---
--- Its default is 0, meaning UNSTAMPED, and never the current version. AceDB's
--- logout strip removes a stored value equal to its default, so a current-version
--- default would erase the stamp at every logout; and AceDB's defaults merge
--- backfills a declared default onto a legacy account that stored no stamp, so a
--- current-version default would make that account read as already migrated. A 0
--- has neither problem: a stamp the runner advanced past it differs from it and
--- persists, and an account with no stamp reads 0 and walks every step.
---
--- `profile.windows` is deliberately EMPTY here and seeded with exactly one
--- window by NS:InitDB(). It cannot be a default: AceDB's defaults merge would
--- fold the seed window back into a profile from which the user had deleted
--- their last window, resurrecting it on every login.
NS.defaults = {
    profile = {
        -- Master enable. Off means no window draws and no provider read happens.
        enabled      = true,

        -- THE MASTER CONTROLS that are stored, and every one of them is ADDON-WIDE
        -- (options-ui-§15). The per-window scale and opacity on the Frame page are a
        -- different question and stay where they are: these three say what the addon
        -- as a whole does, those say what ONE window looks like, and conflating the
        -- two is how a control retargets silently when the window picker moves.
        master       = {
            -- always | inCombat | outOfCombat | never. NEW rather than migrated: this
            -- addon never shipped a "show only in combat" checkbox at the addon-wide
            -- level, so there is no stored boolean to lift (the per-window Visibility
            -- page has its own combat pair and keeps it). core/MultiMeters.lua's show
            -- ladder reads it -- `never` beside the master enable, the two combat
            -- answers with the context rules.
            visibility = "always",
            -- MULTIPLIERS, not replacements. modules/Window.lua multiplies each into
            -- the window's own `frame.scale` / `frame.alpha`, so a window set to 0.8
            -- under a master of 0.5 draws at 0.4 and neither control has to know
            -- about the other.
            scale      = 1.0,
            alpha      = 1.0,
            -- NO `locked`. Master controls' Lock frame is a session-only VIEW over
            -- every window's own `frame.locked` (settings/Schema_Compose.lua), so it
            -- stores nothing here. core/Database_Migrations.lua's v14 step carried a stored
            -- `master.locked` onto the windows and cleared it.
        },

        -- The window registry: an ARRAY of window config tables, in the order
        -- the picker lists them. Seeded with one window on first creation.
        windows      = {},

        -- Monotonic id source. Ids are never reused, so a deleted window's id
        -- cannot be handed to a new window and inherit a stale active-window
        -- pointer or a stale per-window schema path.
        nextWindowId = 1,

        -- How the meter is read, addon-wide. Both of these were per-window and
        -- neither described a window: `mergePets` says what a pet's damage IS,
        -- and `throttle` is a refresh rate. Two windows disagreeing about either
        -- is two answers to one question, and the settings tree was the only
        -- thing asking it twice.
        data         = {
            -- A pet gets its OWN row. Merging it into its owner is addition, and
            -- addition on two secret values raises — so the merged mode cannot do
            -- it mid-pull and drops the pet's numbers instead, leaving the owner's
            -- total quietly low for the whole fight. A separate row is exact in
            -- both states, and is what Blizzard's own meter shows.
            mergePets = false,
            -- Seconds between refreshes. The meter events fire far faster than a
            -- human reads; this coalesces them so a busy pull cannot drive one
            -- rebuild per event. Clamped to Constants.THROTTLE_MIN/MAX.
            throttle  = 0.25,
        },

        -- The simulator's pace (R3-SIM-MM): the seconds `/mm sim` waits between two steps as it
        -- plays, 0.5 to 10 in 0.5 s steps, as the other sims have it. New with a default, so AceDB
        -- merges it into every stored profile and no migration is owed for it.
        sim          = { stepDelay = 1 },

        -- THE FADE (LibKa0s#98, the General page's Window tab): every window and HUD display this
        -- addon builds fades in on show and out on hide, the library's defaults (on, 0.2 s, 0.2 s;
        -- LibKa0s-Options-1.0's FadeDefaults). The library reads these three through
        -- NS.RegisterFade (core/Namespace.lua). New keys with defaults, so AceDB merges them into
        -- every stored profile and no migration is owed for them.
        -- toolScale (LibKa0s#167, v1.148.0) sizes the library's own windows, through the same table.
        general      = { fade = true, fadeIn = 0.2, fadeOut = 0.2, toolScale = 1 },

        -- The Insights window's own scale, 0.5 to 2 (General > Window). New with a default, so AceDB
        -- merges it into every stored profile and no migration is owed for it.
        insights     = { scale = 1 },

        -- ONE COLOR PER STATISTIC, addon-wide, and the palette every surface that
        -- wears one reads through NS.StatColor. Per-window would be the wrong
        -- shape twice over: the palette's whole job is telling one column from
        -- another AT A GLANCE, and two windows disagreeing about what green means
        -- is the one thing that breaks; and the tooltip's "All statistics" block
        -- lists every stat whether the hovered window has a column for it or not,
        -- so there is no window to read the color off in the first place.
        --
        -- SEEDED FROM core/Constants.lua's STAT_COLORS, which stays the shipped
        -- palette and the fallback for a key the profile has never stored. The
        -- constant is not retired: it is what "Defaults" restores to and what a
        -- degraded install with no database still draws.
        statColors   = statColorDefaults(),

        -- What the export surface remembers between uses. ADDON-WIDE rather
        -- than per-window, and that is the one deliberate exception to the rule
        -- the header above states: these four describe an ACTION the player
        -- takes, not how a window looks. "I print the top five to party" is a
        -- habit, and making them re-state it for every window they own would be
        -- the settings tree being tidy at the player's expense.
        --
        -- `channel` ships as SELF — printed to nobody but the player — because
        -- the export surface is a glyph in a title bar and a misclick must not
        -- be able to put someone's numbers in front of a raid.
        export       = {
            -- The first entry of core/Constants.lua's STATS catalog — a real stat,
            -- not a sentinel. Export.Open reseeds this from the invoking window's
            -- sort column on every open, so this value is only ever seen on a
            -- profile whose export modal has never been opened.
            metric    = Const.STATS[1].key,
            channel   = "SELF",        -- a Constants.EXPORT_CHANNELS key
            whisperTo = "",            -- meaningful only while channel is WHISPER
            lines     = 5,             -- ranked lines per chat export, 1..MAX_ROWS
        },

        -- THE SKIN THIS ADDON WEARS (skinning-§2: per addon, per profile), applied through
        -- core/SkinSetup.lua and written only through NS.SetByPath. `source` is where the look comes
        -- from ("ka0s", the Ka0s skins, or "eui", EllesmereUI's) and `skin` which Ka0s skin, by
        -- default NS.DEFAULT_SKIN (core/SkinSetup.lua: Skin:DefaultSkin(), Ka0s Default, "ka0s", on
        -- Retail; never the literal, skinning-§2). The Scope's two exceptions: leave the settings
        -- panel the client's (on for a new profile, the owner's 2026-10-27 call LootHistory set),
        -- leave every font the client's. The two overrides: an LSM key each, "" for the skin's own. `pickerSeen`:
        -- the first-run skin picker was closed on this profile, false on every profile old and new
        -- (owner ruling O3). New keys with defaults, so AceDB merges them into every stored profile
        -- and no migration is owed for them.
        skin         = {
            source      = "ka0s",
            skin        = NS.DEFAULT_SKIN,
            ignorePanel = true,
            ignoreFonts = false,
            font        = "",
            texture     = "",
            -- The Font outline (LibKa0s v1.82.0, Skin minor 9, ruling D-06): "hud" text only (the
            -- library's OUTLINE_DEFAULT since v1.83.0, Skin minor 10), "all" text, or "off". New with a
            -- default, so AceDB merges it into every profile; a stored mode is never migrated.
            outline     = "hud",
            pickerSeen  = false,
            -- The record of the one move onto the skin (LibKa0s Skin.FollowOnce, FS-MM-FLIP): true once
            -- this profile took it. NO SCHEMA ROW, KickCD's convention: nothing draws or sets it but the
            -- step, so no Defaults button can put it back and run the step again over a companion the
            -- player turned off. A profile reset does, against defaults that show nothing new.
            fullSkinReset = false,
        },
    },
    global = {
        schemaVersion = 0,   -- unstamped; never the current version (see above)

        -- The minimap / DataBroker button. LibDBIcon-1.0 OWNS THE SHAPE of this
        -- table -- `hide` is its key, not ours, and it also writes `minimapPos`
        -- (and a lock / free-position pair if the player drags the button off the
        -- minimap) as the player moves it. So only `hide` is declared: the addon
        -- must never enumerate the table or normalize keys out of it, or a dragged
        -- button snaps back on the next login. `minimapPos` is named non-setting
        -- state in docs/ARCHITECTURE.md (architecture-§5: a vendored library's own
        -- writes), and this declaration is what MATERIALIZES the table the
        -- `global.minimap.shown` row reads and writes (inverted: the row says
        -- shown, this key says hidden, and no `shown` key is ever stored).
        --
        -- GLOBAL RATHER THAN PROFILE, and that is launcher-§3's decision rather
        -- than where the neighboring settings happen to live. A minimap button
        -- belongs to the INSTALLATION: a profile is how a player configures what
        -- the addon DRAWS, while the ring of buttons around the minimap is
        -- furniture they arranged once, and profile-scoped it would appear and
        -- vanish on a switch made for an unrelated reason. It also keeps
        -- options-ui-§12's *Reset all settings* -- a PROFILE reset by definition --
        -- from un-hiding a button the player deliberately hid. It lived under
        -- `profile` until schemaVersion 15, whose step carries `hide` and
        -- `minimapPos` across (core/Database.lua).
        minimap = { hide = false },
        -- The remembered roster: who was in the group while the meter's current
        -- data was being collected, and whose pet was whose.
        --
        -- PERSISTED, and it has to be. It began as session-only state, and a
        -- `/reload` after leaving a dungeon emptied the window right back down to
        -- one row — the meter's data survives a reload, so the map of who those
        -- GUIDs belong to has to survive it too or the filter throws the data
        -- away all over again.
        --
        -- Global rather than per-profile: it describes the CLIENT's meter data,
        -- which one AceDB profile does not own and a profile swap does not
        -- change. Cleared when C_DamageMeter resets, which is the moment the
        -- numbers those GUIDs belonged to stop existing, and pruned to the live
        -- group past 4 * MAX_ROWS members (modules/Roster.lua). Its `count` is
        -- deliberately NOT declared here: see remembered() there.
        roster = { byGuid = {}, pets = {} },
    },
}

-- The collection's short alias for the defaults tree, so a reader who learned
-- `NS.C` in a sibling addon finds the same thing here.
NS.C = NS.defaults.profile

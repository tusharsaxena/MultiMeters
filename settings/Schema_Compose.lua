-- settings/Schema_Compose.lua
--
-- WHAT settings/Schema.lua's ARRAY IS DECLARED OUT OF, and nothing else: the
-- refresh routing a row's `onChange` reaches for, the common validators, and the
-- LibKa0s-Options-1.0 composers together with every canonical block composed out
-- of them. The dropdown vocabularies its `values` point at are
-- settings/Schema_Vocab.lua's, re-published here.
--
-- A SEPARATE FILE because settings/Schema.lua was 3080 lines against layout-§1's
-- 1500-line cap (issue #27). The seam that issue names is the schema array out of
-- the machinery, and the arithmetic needs three files rather than two: the path
-- machinery and the seams went to settings/Schema_Paths.lua, the array stayed in
-- settings/Schema.lua, and this is what the array is built from. It holds no row
-- of its own -- every row it produces is composed, and the composers decide which
-- rows there are while settings/Schema.lua decides where they sit.
--
-- EVERYTHING BELOW WAS A FILE-LOCAL when this was one file, and the array reads
-- all of it at FILE SCOPE. It is therefore published, once, as NS.SchemaCompose
-- at the foot of this file -- the one thing this peel changed that is not a pure
-- move. See the note there.
--
-- TOC POSITION: right after settings/Schema_Vocab.lua, and LOAD-BEARING: every member
-- of NS.SchemaCompose is resolved at FILE SCOPE by settings/Schema.lua as it
-- declares the array, so this must load before it.
--
-- Nothing here is captured across the load boundary: NS.Helpers, NS.db,
-- NS.WindowManager and NS.Visibility are all resolved at CALL time, because this
-- file loads before all four.

local addonName, NS = ...

local L = NS.L

-- The vocabularies, resolved at file scope from settings/Schema_Vocab.lua.
local Vocab = NS.SchemaVocab
local ALIGN_SORT          = Vocab.ALIGN_SORT
local ALIGN_VALUES        = Vocab.ALIGN_VALUES
local ANCHOR_SORT         = Vocab.ANCHOR_SORT
local ANCHOR_VALUES       = Vocab.ANCHOR_VALUES
local BARBG_SORT          = Vocab.BARBG_SORT
local BARBG_VALUES        = Vocab.BARBG_VALUES
local BARCOLOR_SORT       = Vocab.BARCOLOR_SORT
local BARCOLOR_VALUES     = Vocab.BARCOLOR_VALUES
local CHANNEL_SORT        = Vocab.CHANNEL_SORT
local CHANNEL_VALUES      = Vocab.CHANNEL_VALUES
local CHROMECOLOR_SORT    = Vocab.CHROMECOLOR_SORT
local CHROMECOLOR_VALUES  = Vocab.CHROMECOLOR_VALUES
local CONTROLCOLOR_SORT   = Vocab.CONTROLCOLOR_SORT
local CONTROLCOLOR_VALUES = Vocab.CONTROLCOLOR_VALUES
local DEATHTIME_SORT      = Vocab.DEATHTIME_SORT
local DEATHTIME_VALUES    = Vocab.DEATHTIME_VALUES
local GROWTH_SORT         = Vocab.GROWTH_SORT
local GROWTH_VALUES       = Vocab.GROWTH_VALUES
local NUMFMT_SORT         = Vocab.NUMFMT_SORT
local NUMFMT_VALUES       = Vocab.NUMFMT_VALUES
local OUTLINE_SORT        = Vocab.OUTLINE_SORT
local OUTLINE_VALUES      = Vocab.OUTLINE_VALUES
local SIDE_SORT           = Vocab.SIDE_SORT
local SIDE_VALUES         = Vocab.SIDE_VALUES
local SLOT_SORT           = Vocab.SLOT_SORT
local SLOT_VALUES         = Vocab.SLOT_VALUES
local STRATA_SORT         = Vocab.STRATA_SORT
local STRATA_VALUES       = Vocab.STRATA_VALUES
local TEXTCOLOR_SORT      = Vocab.TEXTCOLOR_SORT
local TEXTCOLOR_VALUES    = Vocab.TEXTCOLOR_VALUES

-- ---------------------------------------------------------------------------
-- Refresh routing
-- ---------------------------------------------------------------------------
--
-- The DEFAULT refresh for every row is the CONFIG_CHANGED message that SetByPath
-- sends, and there is exactly ONE sender of it (architecture-§4) --
-- settings/Schema_Paths.lua, which took SetByPath when this file was peeled off
-- settings/Schema.lua for layout-§1. The sentence used to say "this file", and it
-- was true of the file all three were carved out of. Windows subscribe and
-- re-read their upvalues; the panel re-reads its scalars. A direct call from here
-- into modules/ would be the cross-module reach the standard forbids, and it would
-- also be a second refresh path for anything that already subscribes.
--
-- `onChange` therefore exists only for the handful of settings whose effect the
-- message genuinely cannot express — a decision that is not "this window's config
-- moved" but "the show/hide ladder has to be re-run", or "a Blizzard-side object
-- outside our config tree has to be told". Each resolves its target through NS at
-- CALL time, because every one of them loads after this file.

--- Re-run the visibility ladder for every window. Used by the master enable and by
--- the per-context rules, whose effect is a window appearing or disappearing
--- rather than a window redrawing.
local function refreshVisibility()
    local V = NS.Visibility or (NS.GetModule and NS:GetModule("Visibility", true))
    if V and V.Refresh then V:Refresh() end
end

-- Every color-mode dropdown in one window, in the order a player meets them.
-- The META ROW on the Frame page writes this whole list; each of them is also
-- still its own row, and setting one individually afterwards is expected rather
-- than an override to defend against.
--
-- WRITTEN THROUGH NS.SetByPath, ONE AT A TIME, and not by poking the config
-- table: each target then gets its own validation, its own debug line and its own
-- CONFIG_CHANGED, which is what makes a broadcast indistinguishable from the
-- player having set all nine by hand. A fan-out that wrote the tree directly
-- would be a second write seam, and the windows would not repaint.
-- THE THREE OTHER THINGS EVERY SURFACE STATES SEPARATELY, and the meta rows that
-- set each of them everywhere at once. Same bargain as the color mode below: the
-- individual rows all still exist, the meta stores what it last broadcast, and
-- nothing reads it back.
--
-- The tooltip's keys carry a `font` prefix of their own (`fontOutline`, not
-- `outline`), which is why these are lists of PATHS rather than a group list and
-- a suffix assumed to be shared.
local BAR_TEXTURE_PATHS = {
    "window.bars.texture",
    "window.tooltip.barTexture",
}

local FONT_PATHS = {
    "window.text.font",
    "window.header.font",
    "window.columnHeader.font",
    "window.tooltip.font",
}

local OUTLINE_PATHS = {
    "window.text.outline",
    "window.header.outline",
    "window.columnHeader.outline",
    "window.tooltip.fontOutline",
}

-- TWO TEXT SURFACES ARE DELIBERATELY ABSENT: `window.text.colorMode`, the
-- numbers in the grid, and `window.tooltip.colorMode`, the tooltip's own text.
--
-- Both of them are drawn ON TOP OF a surface this list DOES broadcast to. Sending
-- "per statistic" to the whole window therefore painted the Damage number in the
-- Damage color over a Damage-colored bar, and the tooltip's text in the sorted
-- stat's color over bars carrying that same color -- the one place where making
-- every surface agree makes the text stop being readable at all.
--
-- Foreground text is the surface whose color has to CONTRAST with the broadcast,
-- not match it, so it stays an explicit choice. Both remain their own rows on
-- their own pages, so a player who wants the match can still ask for it; what
-- they no longer get is it happening to them from a control labeled "all
-- surfaces".
local COLOR_MODE_PATHS = {
    "window.bars.colorMode",
    "window.bars.bgColorMode",
    "window.columnHeader.colorMode",
    "window.columnHeader.bgColorMode",
    "window.tooltip.barColorMode",
    "window.tooltip.barBgColorMode",
}

--- Broadcast one color mode to every surface of the window.
---
--- THE META ROW IS A SHORTCUT, NOT A SOURCE OF TRUTH. It stores what was last
--- broadcast and nothing reads it back: every surface keeps its own mode, and a
--- player who then changes one individually has changed one, not "overridden" the
--- meta. The alternative -- deriving the meta from the nine and showing "mixed"
--- when they disagree -- makes a control that cannot be set to the thing it is
--- showing, which is worse than a shortcut that goes stale.
---
--- The meta's own path is deliberately absent from the list above, so this cannot
--- re-enter.
---
--- NOT DURING A RESET. "Restore this page's defaults" on the Frame page walks
--- every row of that page through NS.ApplyDefault, and a meta row that broadcast
--- from there would make the Frame page's Defaults button silently reset ten
--- settings on three other pages -- a button reaching past its own page, which is
--- the one thing a per-page reset must not do. The flag is set for exactly the
--- length of that call and is the narrowest way to say "this write is a restore,
--- not a click".
---
--- @param paths table   the surfaces to write
--- @param value any      the value to write to each
local function broadcast(paths, value)
    if NS.__restoring then return end
    if value == nil or value == "" then return end
    for _, path in ipairs(paths) do
        NS.SetByPath(path, value)
    end
end

--- @param value string  "class" | "stat" | "custom"
local function broadcastColorMode(value) broadcast(COLOR_MODE_PATHS, value) end

--- @param value string  an LSM statusbar key
local function broadcastBarTexture(value) broadcast(BAR_TEXTURE_PATHS, value) end

--- @param value string  an LSM font key
local function broadcastFont(value) broadcast(FONT_PATHS, value) end

--- @param value string  @skin | NONE | OUTLINE | THICKOUTLINE | MONOCHROME
local function broadcastOutline(value) broadcast(OUTLINE_PATHS, value) end

-- The meta pair over the "Use the skin's ..." companions (DECISIONS D11): every surface's own
-- companion, each written through the seam like the picks above. The border companions have no
-- meta, as the border styles never had one.
local TEXTURE_FROM_SKIN_PATHS = { "window.bars.textureFromSkin", "window.tooltip.barTextureFromSkin" }
local FONT_FROM_SKIN_PATHS = {
    "window.text.fontFromSkin", "window.header.fontFromSkin",
    "window.columnHeader.fontFromSkin", "window.tooltip.fontFromSkin",
}

--- @param value boolean
local function broadcastTextureFromSkin(value) broadcast(TEXTURE_FROM_SKIN_PATHS, value) end

--- @param value boolean
local function broadcastFontFromSkin(value) broadcast(FONT_FROM_SKIN_PATHS, value) end

--- One header-control label with that control's own icon in front of it.
---
--- THE STRIP IS THE INDEX INTO THIS TAB. Eight checkboxes named "Show close",
--- "Show lock", "Show segment picker" ask a player to translate a word back into
--- the glyph they were actually looking at, and the two that draw a padlock and a
--- gear were the two hardest to name. Putting the icon in the label removes the
--- translation: the tick, the picture, the words.
---
--- BAKED INTO `label` because that is the only string the library draws --
--- LibKa0s' makeCheckbox reads `row.label` and nothing else, so an `icon` field
--- beside it would be a field with no renderer. The texture escape is a PREFIX,
--- never a replacement: tests/test_schema.lua's localization case strips it and
--- checks the rest is still a locale key, so a row cannot lose its translation by
--- gaining a picture.
---
--- NIL IS A REAL ANSWER from NS.Icon -- a degraded install has no art payload at
--- all (core/MediaSetup.lua) -- and it degrades to the plain label, which is what
--- this tab drew before. The size is the shipped `controlSize` default rather
--- than the player's, because a schema row is declared once at load and a label
--- that tracked the setting would need re-declaring every time it changed.
---
--- @param art string   an entry of the library's ICONS catalog
--- @param text string   the localized label
--- @return string
local function controlLabel(art, text)
    local path = NS.Icon and NS.Icon(art)
    if not path then return text end
    return string.format("|T%s:14:14:0:0|t %s", path, text)
end

--- A DEFERRED LibSharedMedia list, pulled at render and at parse time.
---
--- Deferred is load-bearing twice over here. First for the usual reason — the
--- addons that register media have not run when a schema row is declared, so a
--- snapshot would freeze the list at whatever loaded first. Second because this
--- file loads BEFORE settings/OptionsSetup.lua, so NS.Helpers does not exist yet
--- and the library's own LSMValues cannot be called at declaration at all.
---
--- The library's closure is CONSUMED, never reimplemented: it owns the
--- never-answer-empty rule (a dropdown with no options cannot be opened, and the
--- CLI would then refuse even the value already stored), and a private copy here
--- would be the copy that goes stale.
local function lsmValues(mediaType)
    return function()
        local H = NS.Helpers
        local maker = H and H.LSMValues
        if not maker then return {} end
        local list = maker(mediaType)
        return (type(list) == "function" and list()) or list or {}
    end
end

-- ---------------------------------------------------------------------------
-- Common validators
-- ---------------------------------------------------------------------------

local function isNumberIn(minimum, maximum)
    return function(v)
        return type(v) == "number" and v >= minimum and v <= maximum
    end
end

-- ---------------------------------------------------------------------------
-- The composers
-- ---------------------------------------------------------------------------
--
-- options-ui-§15, §16 and §17's canonical blocks -- the master controls, and every
-- font, border and bar group -- are EMITTED by LibKa0s-Options-1.0 rather than
-- written out below (anti-patterns #73). Nine addons hand-writing the same six
-- font rows in six different orders is the drift the composers exist to end, and a
-- tenth copy here would be the drift.
--
-- REACHED OFF A TABLE OF THIS FILE'S OWN rather than off NS.Helpers, and the
-- reason is load order. `lib.__AttachCompose` is what `lib:New` calls to hang the
-- composers on an instance, and settings/OptionsSetup.lua does not build one until
-- after this file has run -- so `NS.Helpers.FontGroup` does not exist at the
-- moment these rows are declared. Every composer is a PURE FUNCTION that reads no
-- state and creates no widget, so a bare table is a complete home for them --
-- given the two members they forward through, below.
--
-- LSMValues IS SUPPLIED AS THE FACTORY ITSELF, NOT AS A CALLER OF IT. The
-- composer emits its media rows as `values = O.LSMValues(kind)` and reads this
-- member ONCE, at row-declaration time, assigning whatever comes back straight
-- into `values` -- because the flow engine's `enumList` unwraps a row's `values`
-- exactly once. So the member has to answer a FUNCTION: the deferred reader that
-- the dropdown calls when it opens. `lsmValues` is exactly that factory, so it is
-- handed over bare.
--
-- IT USED TO BE WRAPPED, and the wrapper was right at the time. Up to LibKa0s
-- v1.25.0 the composer declared `values = function() return O.LSMValues(kind) end`
-- and so called this member at RENDER time, one unwrap later -- where answering a
-- function would have reached enumList as a function and drawn an empty dropdown.
-- v1.26.0 moved the read to declaration time, which inverts the requirement: the
-- old wrapper now hands the composer a table built before any media addon has
-- registered anything, and a list frozen at file load raises nothing, warns
-- nothing and reddens no case. It is the failure the deferral exists to prevent.
-- The wrapper and the vendored payload therefore move in the same commit; neither
-- is correct against the other's version.
--
-- WITH NO LIBRARY THERE ARE NO COMPOSERS and every block below is EMPTY. That is
-- the deliberate cost of composing rather than copying, and it costs nothing a
-- player can reach: a degraded install has no settings panel
-- (settings/OptionsSetup.lua) and no schema CLI (settings/Slash.lua), so the rows
-- those two surfaces are made of have no reader left. Recorded as a documented
-- deviation in docs/ARCHITECTURE.md.
--
-- TWO INSTANCE MEMBERS ARE FORWARDED ONTO IT, and they are the whole of what the
-- composers reach for. `LSMValues` is read once, as a media row is declared;
-- `InlineButtonPair` is called by the ONE composer product that is not a pure
-- function -- MasterControls' `afterGroup` hook, which draws the tab's closing
-- button pair and therefore has to touch a widget. Both forward to NS.Helpers at
-- CALL time, which is long after settings/OptionsSetup.lua has built it.
local C = {}
do
    local optlib = LibStub and LibStub("LibKa0s-Options-1.0", true)
    if optlib and optlib.__AttachCompose then
        C.LSMValues = lsmValues
        C.InlineButtonPair = function(ctx, left, right)
            local H = NS.Helpers
            if H and H.InlineButtonPair then return H.InlineButtonPair(ctx, left, right) end
        end
        -- A COMPOSE DESCRIPTOR, and the composers read two fields off it and nothing
        -- else: `resetProfile` and `profilesPage`, to word the Reset all settings
        -- tooltip (OptionsCompose.lua's resetAllTooltip, LibKa0s-Options-1.0 minor
        -- 18). They read it when MasterControls runs, which is this file's load,
        -- before settings/OptionsSetup.lua builds the real descriptor. So the two are
        -- declared here: this addon ships the Profiles page, and its global reset IS
        -- a profile reset (options-ui-§12). `resetProfile` is not a second reset: it
        -- forwards at call time to the real descriptor's, published as
        -- NS.OptionsDescriptor, so the tooltip and the act cannot disagree. `addonName` and
        -- `get` are what a companion row reads at render (OptionsCompose's skinValue and
        -- companionOn), the real descriptor's two: without them a picker shows no skin value
        -- and a bar border's rows stay live under a real style in a skin.
        optlib.__AttachCompose(C, {
            addonName = addonName,
            get = function(path) return NS.GetSetting and NS.GetSetting(path) end,
            profilesPage = true,
            resetProfile = function(...)
                local d = NS.OptionsDescriptor
                if d and d.resetProfile then return d.resetProfile(...) end
                return false
            end,
        })
    end
end

-- THE FRAME STRATA ROW'S TOOLTIP is the library's (frame-layering-§1, options-ui-§16):
-- O.StrataTooltip over the row's own values, which offer Dialog, so it carries the
-- sentence saying what a Dialog-strata window can cover. The values themselves stay
-- as shipped (CALL-04). A degraded load with no compose layer keeps the old line.
local STRATA_TIP = C.StrataTooltip and C.StrataTooltip(STRATA_VALUES)
    or L["Which layer the window sits in relative to the rest of your interface."]

--- Compose one canonical block, or nothing at all when there is no library.
---
--- @param name string  the composer's member name
--- @param spec table   its declaration
--- @return table rows, function|nil afterGroup
local function compose(name, spec)
    local maker = C[name]
    if not maker then return {} end
    return maker(spec)
end

--- Compose a block whose rows in `paths` need another setting on, and say so (options-ui-§21).
---
--- The tail is the composer's own `needs` (anti-patterns #106), which it puts on EVERY row of a block.
--- Where only some rows are governed, the block is composed twice and those rows are taken from the copy
--- that has it. A composer is a pure function of its spec, so the two copies differ in nothing else.
---
--- @param name string   the composer's member name
--- @param spec table    its declaration
--- @param label string  the governing row's exact label, or what it has to be set to
--- @param paths table   the governed rows' paths
--- @return table rows
local function composeNeeding(name, spec, label, paths)
    local needing = { needs = label }
    for k, v in pairs(spec) do needing[k] = v end
    local rows, governed = compose(name, spec), {}
    for _, path in ipairs(paths) do governed[path] = true end
    for i, row in ipairs(compose(name, needing)) do
        if governed[row.path] then rows[i] = row end
    end
    return rows
end

--- Re-dress composed rows with this addon's own shipped ranges and sentences.
---
--- The composers take `keys`, `defaults` and `labels`, so a block can be composed
--- without moving a stored path, a shipped value or a row name. They take nothing
--- for the REST of a row -- the slider bounds, the `%d px` suffix, the validator,
--- the stored value SET behind a dropdown, and the sentence in the tooltip -- and
--- every one of those is already a shipped promise here. A `fontFlags` row that
--- arrived carrying the library's own flag vocabulary would refuse this addon's
--- stored `"NONE"`; a `borderSize` slider that stopped at 16 would put a stored 24
--- out of reach. So the composer decides WHICH rows there are and in what order,
--- and this restores what each of them already was.
---
--- Keyed by PATH, which is the one name a composed row and this file agree on.
--- `desc` is set rather than `tooltip` because the flow engine reads
--- `row.tooltip or row.desc` and this addon's rows have always spelled it `desc`;
--- the composer's English sentence is cleared with it. The library puts a composed row's
--- "Default: <value>." right after the words in `defaultAfter` (LibKa0s#168), so that stamp
--- moves to the new sentence too.
---
--- @param rows table    the composed block
--- @param byPath table  path -> a table of fields to write onto that row
--- @return table rows
local function dress(rows, byPath)
    for _, row in ipairs(rows) do
        local fields = byPath[row.path]
        if fields then
            for k, v in pairs(fields) do row[k] = v end
            if fields.desc ~= nil then
                row.tooltip = nil
                if row.defaultAfter ~= nil then row.defaultAfter = fields.desc end
            end
        end
    end
    return rows
end

--- Put this addon's color-MODE row where the composer's boolean companion was.
---
--- options-ui-§17 names a color-mode dropdown whose value set includes `class` as
--- the RICHER form of the same control, and forbids converting one back: this
--- addon migrated its `classColor` booleans into three- and four-value modes on
--- purpose (core/Database_Migrations.lua's v10 and v13 steps), and `stat`, `skin` and `none`
--- are answers a checkbox cannot give. So every composed block omits the boolean
--- companion and this splices the mode into the slot it vacated -- immediately
--- after the swatch, which is where the companion goes and what puts it to the
--- swatch's right.
---
--- @param rows table   the composed block
--- @param after string the swatch's path; the mode lands directly behind it
--- @param modeRow table
--- @return table rows
local function withMode(rows, after, modeRow)
    -- HAND-WRITTEN, and stamped so, even though it lands inside a composed block:
    -- it is declared here in full and it survives a load with no library, which is
    -- exactly what `composed` is read to mean (see expandBlocks).
    modeRow.composed = false
    for i, row in ipairs(rows) do
        if row.path == after then
            table.insert(rows, i + 1, modeRow)
            return rows
        end
    end
    -- No swatch means no library and no block at all; the mode row still has to
    -- exist, because it is a stored path the CLI and the validator both know.
    rows[#rows + 1] = modeRow
    return rows
end

-- FOLLOWING THE SKIN (skinning-§6). Every HUD media picker takes the composer's `fromSkin`
-- companion, `<picker path>FromSkin`, on a line of its own after the block's canonical rows: while
-- it is on, the picker is disabled and shows the skin's value, and the surface draws the skin's
-- token (core/SkinSetup.lua's NS.SkinMediaKey), except a face while the owner ignores fonts: the
-- picker then shows the stored pick and the surface draws it (LibKa0s-Skin-1.0 minor 8's Resolve).
-- Default ON (DECISIONS X3), as the template declares; the v23 step (core/Database_Migrations.lua) put every
-- stored window on it once. No size row is governed. The window's own edge has none (FRAME_BORDER_ROWS):
-- it follows the skin through `frame.borderColorMode = "skin"` instead, the Shell drawing the
-- skin's whole edge (MM-A1).
-- Since FS-MM-FLIP the colors and shadows have companions too (FOLLOW_ROW, below), and every border
-- block is on the bar family, so its companion governs the thickness as well.
local FROM_SKIN_ROWS = {
    font    = { leaf = "fontFromSkin", label = L["Use the skin's font"],
        tip = L["Draw this text in the skin's font. The font picker is kept but not read while this is on, unless Ignore fonts is ticked on the Skin tab."] },
    texture = { leaf = "barTextureFromSkin", label = L["Use the skin's texture"],
        tip = L["Draw these bars in the skin's texture. The texture picker is kept but not read while this is on."] },
    border  = { leaf = "borderStyleFromSkin", label = L["Use the skin's border"],
        tip = L["Draw this border in the skin's border style and thickness. Both are kept but not read while this is on."] },
}

--- One color's or shadow's companion row, for a block's `extra` (LibKa0s Options doc, Moving to this
--- version, section 3). A bool of its own, with its full path; the swatch stays live and keeps its
--- value (options-ui-§17), which is why no `disabledIf` goes on the pair.
local function followRow(path, label, tip)
    return { path = path, type = "bool", default = true, label = label, desc = tip }
end

--- `spec` with the `fromSkin` companion of `kind` asked for, labeled, worded and defaulted on.
local function followsSkin(kind, spec)
    local f = FROM_SKIN_ROWS[kind]
    spec.fromSkin = (kind == "border") and "bar" or true
    spec.labels, spec.defaults, spec.tooltips = spec.labels or {}, spec.defaults or {}, spec.tooltips or {}
    spec.labels[f.leaf], spec.defaults[f.leaf], spec.tooltips[f.leaf] = f.label, true, f.tip
    return spec
end

--- A `disabledIf` for a row that does nothing while the switch at `path` is off: gray while it is. Read
--- at each repaint, so the row follows its parent whichever route wrote it. The row's own words say
--- "Needs <label>." as well (options-ui-§21): `tail` on a hand-written row, `needs` on a composed one.
--- @param path string  the parent bool's path
--- @return function
local function unless(path)
    return function() return not NS.GetSetting(path) end
end

--- Gray `paths` as well while no border shows. Shown is the Show border row's answer: its stored value,
--- or yes while the skin draws a border of its own, when the library holds that row on (its
--- `skinValue`, OptionsCompose minor 18). What the library already grays them for still does.
--- @param rows table      a composed border block with its Show border row
--- @param showPath string  that row's path
--- @param paths table     the rows that draw nothing without a border
local function needShownBorder(rows, showPath, paths)
    local byPath = {}
    for _, row in ipairs(rows) do byPath[row.path] = row end
    local show = byPath[showPath]
    if not show then return end
    local function hidden()
        return not (NS.GetSetting(showPath) or (show.skinValue and show.skinValue(show)))
    end
    for _, path in ipairs(paths) do
        local row, already = byPath[path], byPath[path].disabledIf
        row.disabledIf = function(self)
            return hidden() or (type(already) == "function" and already(self)) or false
        end
    end
end

--- Mark a composed block for expansion where it sits. See expandBlocks below.
---
--- A Lua table literal cannot splice an array into itself, and these blocks sit in
--- the MIDDLE of their pages rather than at the end -- a tab's position in the
--- strip is its group's first appearance in declaration order, so appending them
--- would reorder the strip. The literal therefore holds the block whole, at the
--- place it belongs, and one pass afterwards unpacks it.
local function block(rows) return { __block = rows } end

--- Flatten every composed block into the array around it, in place.
---
--- Every row that comes out of a block is stamped `composed`. It is inert to every
--- reader of the schema and it is not decoration: it is the ONE thing that tells a
--- library-emitted row from a hand-written one, and tests/test_degraded.lua reads
--- it to say exactly which rows a library-less install is allowed to be missing.
--- Without it that case can only compare two totals and cannot name what went.
local function expandBlocks(schema)
    local i = 1
    while i <= #schema do
        local entry = schema[i]
        if entry.__block then
            local rows = entry.__block
            table.remove(schema, i)
            for k = #rows, 1, -1 do
                -- `== nil` rather than a plain assignment: withMode's color-mode
                -- rows sit inside these blocks and have already said they are not
                -- the library's.
                if rows[k].composed == nil then rows[k].composed = true end
                table.insert(schema, i, rows[k])
            end
            i = i + #rows
        else
            i = i + 1
        end
    end
    return schema
end

-- The four general-visibility answers, in this addon's own strings. The KEYS are
-- the library's -- `always`, `inCombat`, `outOfCombat`, `never` -- because they are
-- what is stored and what `/mm set master.visibility` accepts; only the display
-- side is ours.
local MASTERVIS_VALUES = {
    always      = L["Always"],
    inCombat    = L["Only in combat"],
    outOfCombat = L["Only out of combat"],
    never       = L["Never"],
}
local MASTERVIS_SORT = { "always", "inCombat", "outOfCombat", "never" }

-- ── Master controls (options-ui-§15) ────────────────────────────────────────
--
-- THE FIRST TAB OF THE GENERAL PAGE, and the canonical set in the canonical
-- order: enable, general visibility, master scale, master alpha, lock frame,
-- debug console, test mode, then the two resets as the tab's closing button pair.
--
-- WHAT IS NOT HERE, DELIBERATELY. `window.frame.locked`, `window.frame.scale` and
-- `window.frame.alpha` stay under Windows > Frame. They are PER-WINDOW, they are
-- reached through the window band, and promoting one of them here would give the
-- General page -- which draws no banner -- a control that silently retargeted
-- whenever the picker moved two pages away. `master.scale` and `master.alpha` are
-- the addon-wide answers the per-window pair does not have, and modules/Window.lua
-- multiplies each pair rather than choosing between them (options-ui-§15's
-- per-instance clause). `master.locked` is NOT a third such answer: it is a view
-- over every window's own lock -- see its dress entry below, and the deviation
-- docs/ARCHITECTURE.md records against that clause.
--
-- `enabled` and `state.debugConsole` MOVED here from the old General tab and are
-- declared nowhere else; their stored paths did not change, because a `group` is
-- not a stored path.
local MASTER_ROWS, MASTER_TAIL = compose("MasterControls", {
    page             = "general",
    group            = L["Master controls"],
    addonName        = "Multi Meters",
    -- VERBATIM and unprefixed: session state lives outside the block's own prefix,
    -- and this is the path the row this addon already had was stored under.
    debugConsolePath = "state.debugConsole",
    -- The minimap button (options-ui-§15, launcher-§3, compose minor 7): the composer's
    -- own STORED row, and the one that OPENS the fourth line -- every addon has a button
    -- and only some have a test mode, so the always-present row takes column 1 and the
    -- optional one pairs beside it.
    --
    -- THE PATH IS VERBATIM AND IT NAMES ITS STORE, which no other path in this schema
    -- does -- and it reads in the row's own SHOWN sense (`global.minimap.shown`,
    -- launcher-§3 v2.65.0) while the stored key stays LibDBIcon's `hide`. LibDBIcon's `minimap` table lives in the GLOBAL store, outside the block's
    -- profile prefix, because a minimap button belongs to the INSTALLATION: a profile
    -- switch must not move the player's buttons. That no RESET may move them either is a
    -- separate PROPERTY of the setting rather than a consequence of the store, and its one
    -- exemption lives in settings/OptionsSetup.lua (launcher-§3, standard v2.54.0).
    --
    -- NO `onChange`. The row's boolean says SHOWN while LibDBIcon's key says HIDDEN, and
    -- both the inversion and the call that moves the button live in the row's own get/set
    -- pair (its decor, below), which the single write seam hands every write, so `/mm set`
    -- reaches them too. This row used to be hand-written here with a `refreshMinimap` reactor
    -- that called LibDBIcon directly; the composer owns the row now and its `set` owns the act.
    minimapPath      = "global.minimap.shown",
    -- Test mode (options-ui-§15, preview-mode, standard v2.47.0): the composer's
    -- own session-only row, directly after the console on a line of its own. The
    -- path is taken VERBATIM, like the console's, and it is the one `/mm set
    -- state.testMode` has always used. Its `default = false` is the composer's own
    -- (OptionsComposeMaster minor 2, LibKa0s v1.130.0), which is what lets Reset all
    -- settings end the mode; this spec handed it in until then. The console's is
    -- still handed in, because the composer emits none for it: NS.ApplyDefault
    -- restores nothing for a row with no default (it answers false, which `/mm reset`
    -- prints as NO_DEFAULT), and Reset all settings has always closed the console --
    -- it used to by writing nil.
    testModePath     = "state.testMode",
    defaults         = { debugConsole = false },
    -- Sim mode (R6-SIM, LibKa0s compose minor 19, options-ui-§15): the composer's own session-only
    -- row, straight after Test mode, at its default path `state.sim`. The hooks are the SAME two
    -- functions the launcher's Sim mode entry carries (core/LauncherSetup.lua, which loads before
    -- this file), so ticking runs `/mm sim`'s own act -- the bare verb's status and step panel, from
    -- which the fight starts. The box reads ticked while the step panel is shown or a sim runs
    -- (R7-SIM), so the tick stays, and unticking stops a running sim and closes the panel. The row's
    -- get / set are the composer's, built from the pair: it stores nothing, and its set toggles only
    -- when the value differs from the live state, so Reset all settings (default false) stops a
    -- running sim, closes the panel and never starts one. modules/Sim.lua's listener and its hooks
    -- on the panel's OnShow / OnHide repaint the box when the sim or the panel moves elsewhere.
    isSimMode        = NS.IsSimMode,
    toggleSim        = NS.ToggleSim,
    -- The four new addon-wide settings live under `master.` rather than at the
    -- profile root, which is where every other grouped answer in this addon lives
    -- (`data.`, `minimap.`, `export.`) and what keeps `master.scale` from reading
    -- like a synonym for `window.frame.scale` on the CLI. `enabled` keeps the root
    -- path it has always had.
    keys = {
        visibility = "master.visibility",
        scale      = "master.scale",
        alpha      = "master.alpha",
        locked     = "master.locked",
    },
    -- THE WORDS ARE THE COMPOSER'S (options-ui-§15, MUST; anti-pattern #106). No
    -- `labels`, and no desc or tooltip dressed on below: what the canonical tooltip
    -- cannot say about this addon follows it as ONE sentence per leaf, here.
    notes = {
        enabled      = L["When off, every event it registered is unregistered and every timer is canceled, not merely ignored."],
        visibility   = L["It is read above each window's own Windows > Visibility > Rules, and Test mode still forces a window on."],
        scale        = L["It multiplies into each window's own Window scale under Windows > Frame > Size and position."],
        alpha        = L["It multiplies into each window's own Window opacity under Windows > Frame > Size and position."],
        locked       = L["It locks or unlocks every window at once, the same as /mm lock, and reads ticked only while every window is locked."],
        debugConsole = L["It does not turn debug logging on."],
        minimap      = L["Shared by every profile, because the button belongs to the installation rather than to one character's layout."],
        testMode     = L["Combat ends it, and /mm test does the same."],
        simMode      = L["Ticking it is /mm sim and opens the sim panel; combat, a group, an instance or a reload ends a fight."],
    },
    -- The one canonical text that has to name this addon's frames: Reset position is
    -- PER-WINDOW here, and the General page draws no banner to say which window.
    resetPositionTooltip = L["Move the window selected on the Windows page back to where it started."],
    -- Resolved at CALL time, both of them. The popup is declared by
    -- settings/General.lua, which loads after this file. The registry is
    -- modules/WindowManager.lua's, which loads BEFORE it (TOC), but only a click
    -- reaches it, and a call-time read keeps a partial install from freezing a nil in.
    --
    -- RESET POSITION KEEPS ITS PER-WINDOW MEANING. It is reached from the General
    -- page, which draws no banner, so what it moves is the window the Windows page
    -- has selected -- see the note beside the pair in settings/General.lua, which
    -- is where that sentence can still be said on screen.
    onResetPosition = function()
        local M = NS.WindowManager
        if M and M.ResetPosition then
            M:ResetPosition(NS.State and NS.State.activeWindowId)
        end
    end,
    -- options-ui-§12's global reset, through the confirmation this addon has always
    -- asked first: it DELETES the extra windows, which "reset settings" does not
    -- sound like. The same opener `/mm resetall` calls (settings/General.lua).
    onResetAll = function()
        if NS.ShowResetAll then NS.ShowResetAll() end
    end,
})

-- BEHAVIOR ONLY: onChange, get / set, values and validators. Never a desc, tooltip or label --
-- those are the composer's, with this addon's one sentence in `notes` above (options-ui-§15).
dress(MASTER_ROWS, {
    ["enabled"] = {
        -- THE LATCH, not a repaint (slash-commands-§7). This row used to call
        -- refreshVisibility, which is the DRAW GATE in one line: the frames went
        -- away and all twenty-one game-event registrations stayed live. The
        -- checkbox, `/mm enable`, `/mm disable` and `/mm set enabled false` all
        -- reach this one onChange, so this is the single place the stored switch
        -- becomes a stand-down. NS.SyncEnabledHold re-reads the path through the
        -- read seam rather than trusting the value handed in, so the latch and
        -- the store can never disagree.
        onChange = function()
            if NS.SyncEnabledHold then NS.SyncEnabledHold() end
        end,
    },
    ["master.visibility"] = {
        values = MASTERVIS_VALUES, sorting = MASTERVIS_SORT,
        onChange = refreshVisibility,
    },
    ["master.scale"] = {
        fmt = "%.2fx",
        validate = isNumberIn(0.5, 2.0),
    },
    ["master.alpha"] = {
        validate = isNumberIn(0, 1),
    },
    -- LOCK FRAME IS A VIEW, NOT A LOCK OF ITS OWN (docs/ARCHITECTURE.md's deviation
    -- register, against options-ui-§15). It reads ticked only while every window's
    -- own `frame.locked` is on, and writing it locks or unlocks every window
    -- through WindowManager:SetLocked -- the switch `/mm lock` uses, which writes
    -- each window's row through the seam and re-applies the window. `sessionOnly`
    -- because the value is derived: the persistence is those per-window rows. The
    -- composer's default (false) is what the General page's Defaults and Reset all
    -- settings write, and writing it unlocks every window, which is what a fresh
    -- profile ships. The registry is reached through NS at CALL time, as
    -- onResetPosition reaches it: only a runtime click or read wants it, and a
    -- partial install then answers unticked rather than freezing a nil in.
    ["master.locked"] = {
        sessionOnly = true,
        get = function()
            local M = NS.WindowManager
            return M ~= nil and M.IsLocked ~= nil and M:IsLocked() or false
        end,
        set = function(v)
            local M = NS.WindowManager
            if M and M.SetLocked then M:SetLocked(v) end
        end,
    },
    -- The console WINDOW's visibility, NOT the logging flag: logging runs with the
    -- console closed so a bug can be reproduced first and the log read afterwards,
    -- and the flag itself is session-only state that `/mm debug on|off` owns
    -- (debug-logging section 5). The composer marks the row `sessionOnly`; the two
    -- accessors below ARE its whole storage.
    ["state.debugConsole"] = {
        get = function() return NS.DebugLog ~= nil and NS.DebugLog:IsShown() end,
        set = function(v)
            local D = NS.DebugLog
            if not D then return end
            if v then D:Show() else D:Hide() end
        end,
    },
    -- THE ONLY ROW IN THIS SCHEMA WHOSE STORE IS NOT THE PROFILE, and the only one whose
    -- boolean is the negation of what it stores. Its PATH says `shown`, in the row's own sense;
    -- the key it stores is LibDBIcon's `db.global.minimap.hide`, which never moved, so the path
    -- names no storage key and no `shown` key is ever written. Both facts are this row's own get/set pair
    -- (settings/Schema_Paths.lua, "The minimap row"): the settings runtime hands a row that
    -- carries `set` its value and stores nothing itself, so `/mm set`, the checkbox and
    -- `/mm reset` all reach the inversion by this one route.
    --
    --   THE SCOPE. launcher-§3 fixes LibDBIcon's `minimap` table at `db.global.minimap` -- a
    --   button belongs to the installation, so a profile switch must not move it. Resolved at
    --   CALL time: this file loads long before NS:InitDB() has built the store.
    --
    --   THE SENSE. The row says SHOWN; LibDBIcon's key says HIDDEN. A checkbox labeled with a
    --   negative is the classic double-negative everyone mis-clicks once, and a second
    --   `minimap.show` key beside the library's own would be two records of one state
    --   (anti-pattern #81). So `get` answers `not hide` -- `true` before the store exists,
    --   because the button ships shown -- and `set` stores `hide = not v`.
    --
    --   THE BUTTON MOVES NOW. `set` also calls NS.Launcher:SetShown, so the button follows the
    --   checkbox immediately rather than at the next reload. Answering `false` is the normal
    --   state of a build with no broker library, so nothing reads the result.
    ["global.minimap.shown"] = {
        get = function()
            local t = NS.db and NS.db.global and NS.db.global.minimap
            return not (t and t.hide)
        end,
        set = function(v)
            local t = NS.db and NS.db.global and NS.db.global.minimap
            if t then t.hide = not v end
            if NS.Launcher and NS.Launcher.SetShown then NS.Launcher:SetShown(v) end
        end,
    },
    -- Test mode's box, bound to the one flag and the one switch. Through the
    -- registry when it is up -- WindowManager:SetTestMode is also what `/mm test`
    -- and the combat ending call, and it repaints the panel so this box follows
    -- them -- and through the state writer otherwise, which is the sole sender of
    -- TEST_MODE_CHANGED either way.
    ["state.testMode"] = {
        get = function() return NS.State ~= nil and NS.State.testMode == true end,
        set = function(v)
            local M = NS.WindowManager
            if M and M.SetTestMode then M:SetTestMode(v) return end
            if NS.State then NS.State.SetTestMode(v) end
        end,
    },
})

-- Published for settings/General.lua, which wires it as the Master controls
-- group's `afterGroup` hook. The GROUP NAME IS THE HOOK KEY, so the two have to be
-- the same string and both are `L["Master controls"]`.
NS.MasterControlsAfterGroup = MASTER_TAIL

-- ── Frame > Background and border (options-ui-§7's subsection headings) ─────
--
-- THE MERGE STAYS. The fill inside the window and the edge around it spent a
-- release split across "Size and position" and "Border style", and a player
-- looking for "what color is my window" found it under neither. What
-- options-ui-§7 adds is the two headings that say where one stops and the next
-- starts, not a second tab.
local FRAME_BG_ROWS = compose("ColorPair", {
    prefix = "window.frame.",
    page = "frame", group = L["Background and border"], subgroup = L["Background"],
    key = "backdropColor", label = L["Background color"],
    omit = { useClassColorBackdropColor = true },
    -- No "Use the skin's color" (compose minor 20's default): the mode beside the swatch already
    -- has a Skin answer, the default (R-3 / MM-A1), and a bool would be a second control for it.
    colorFromSkin = false,
    defaults = { backdropColor = { r = 0, g = 0, b = 0, a = 0.75 } },
    -- The window's chrome is about the WINDOW, so the only class it can mean is
    -- the local player's (modules/Window_Header.lua's headerColor makes the same call for
    -- the strip above it).
    classColor = { source = "player" },
})
dress(FRAME_BG_ROWS, {
    ["window.frame.backdropColor"] = { desc = L["Color drawn behind the rows. Not read while the mode beside it is Skin."] },
})
withMode(FRAME_BG_ROWS, "window.frame.backdropColor", {
    path = "window.frame.backdropColorMode", type = "string", default = "skin",
    values = CHROMECOLOR_VALUES, sorting = CHROMECOLOR_SORT,
    page = "frame", group = L["Background and border"], subgroup = L["Background"],
    label = L["Background color mode"],
    classColorSource = "player",
    desc = L["What colors the fill inside the window. Skin is the skin's own window fill. Class color is your own class."],
})

--- Gray while the window's edge is the skin's own, which reads neither of the rows below.
local function edgeIsSkins() return NS.GetSetting("window.frame.borderColorMode") == "skin" end

local FRAME_BORDER_ROWS = composeNeeding("BorderGroup", {
    prefix = "window.frame.",
    page = "frame", group = L["Background and border"], subgroup = L["Border"],
    omit = { useClassColorBorder = true },
    -- No companions (compose minor 20 emits them by default): the window's edge follows the skin
    -- through `borderColorMode = "skin"`, the Shell drawing the skin's whole edge (MM-A1), and the
    -- style, thickness and color here are read only under Class or Custom.
    fromSkin = false,
    labels = {
        borderStyle = L["Border style"], borderColor = L["Border color"],
    },
    defaults = {
        borderStyle = "Blizzard Tooltip", borderSize = 2,
        borderColor = { r = 0, g = 0, b = 0, a = 1 },
    },
    tooltips = {
        borderStyle = L["Border texture drawn around the window."],
        borderSize = L["Thickness of the window's border, in pixels."],
    },
    classColor = { source = "player" },
}, L["Border color mode set to Class color or Custom color"], { "window.frame.borderStyle", "window.frame.borderSize" })
dress(FRAME_BORDER_ROWS, {
    ["window.frame.borderStyle"] = {
        values = lsmValues("border"), disabledIf = edgeIsSkins,
    },
    ["window.frame.borderSize"] = {
        min = 0, max = 32, step = 1, fmt = "%d px", disabledIf = edgeIsSkins,
    },
    ["window.frame.borderColor"] = { desc = L["Color of the window border. Not read while the mode beside it is Skin."] },
})
withMode(FRAME_BORDER_ROWS, "window.frame.borderColor", {
    path = "window.frame.borderColorMode", type = "string", default = "skin",
    values = CHROMECOLOR_VALUES, sorting = CHROMECOLOR_SORT,
    page = "frame", group = L["Background and border"], subgroup = L["Border"],
    label = L["Border color mode"],
    classColorSource = "player",
    desc = L["What draws the edge around the window. Skin is the skin's own edge, with its style, thickness and color. Class color is your own class."],
})

-- ── Header > Text (options-ui-§16's font block; "Title text" until the 2026-12-09 rework) ──
local HEADER_TEXT_ROWS = compose("FontGroup", followsSkin("font", {
    prefix = "window.header.",
    page = "header", group = L["Text"],
    keys = { fontSize = "size", fontColor = "color", fontFlags = "outline", fontShadow = "shadow" },
    omit = { useClassColorFont = true },
    defaults = {
        fontSize = 12,
        fontColor = { r = 1, g = 0.82, b = 0, a = 1 },
        fontFlags = "@skin", fontShadow = true,
    },
    tooltips = {
        fontSize = L["Height of the text, in points."],
    },
    flagsFromSkin = true,
    -- The color mode's Skin answer (its default) is this title's companion, so no bool (minor 20).
    colorFromSkin = false,
    classColor = { source = "player" },
    extra = { followRow("window.header.shadowFromSkin", L["Use the skin's shadow"],
        L["Draw the title in the skin's text shadow. Font shadow is kept but not read while this is on."]) },
}))
dress(HEADER_TEXT_ROWS, {
    ["window.header.font"] = {
        values = lsmValues("font"),
        desc = L["Font for the window's title and the fight name beside it."],
    },
    ["window.header.size"] = { fmt = "%d pt" },
    ["window.header.color"] = { desc = L["Color of the window's title and the fight name beside it. Not read while the mode beside it is Skin."] },
    ["window.header.outline"] = {
        values = OUTLINE_VALUES, sorting = OUTLINE_SORT,
        desc = L["Outline and monochrome flags applied to the text. From skin follows the Font outline on the Skin tab."],
    },
    ["window.header.shadow"] = {
        desc = L["Draw a drop shadow behind the header text so it stays readable over a bright backdrop."],
    },
})
withMode(HEADER_TEXT_ROWS, "window.header.color", {
    path = "window.header.colorMode", type = "string", default = "skin",
    values = CHROMECOLOR_VALUES, sorting = CHROMECOLOR_SORT,
    page = "header", group = L["Text"],
    label = L["Font color mode"],
    classColorSource = "player",
    desc = L["What colors the window's title and the fight name beside it. Skin is the skin's title color. Class color is your own class."],
})

-- ── Bars > Bar: Fill, Background and Border (options-ui-§16) ────────────────
--
-- ONE TAB, "Bar", with a subsection per composed block (item 020, MUL-L10): one
-- tab per styled surface, which is options-ui-§16's own shape. Only `group` and
-- `subgroup` changed; the composed order is untouched.
local BARS_BAR_ROWS = compose("BarGroup", followsSkin("texture", {
    prefix = "window.bars.",
    page = "bars", group = L["Bar"], subgroup = L["Fill"],
    keys = { barTexture = "texture", barAlpha = "alpha", barColor = "customColor" },
    omit = { useClassColorBar = true },
    labels = {
        barTexture = L["Bar texture"], barAlpha = L["Bar opacity"], barColor = L["Bar color"],
    },
    defaults = {
        barAlpha = 1.0,
        barColor = { r = 0.35, g = 0.55, b = 0.85, a = 1 },
    },
    -- A CELL IS ABOUT THE ROW IT IS DRAWN ON, so `class` here is the class of the
    -- player that row belongs to and never the local player's -- modules/Row.lua's
    -- ApplyEntryTextColor is where that is decided, off the entry's own
    -- classFilename. There is no unit TOKEN to name: a meter row is identified by
    -- the GUID and class the provider hands over, and half a raid has no token.
    classColor = { source = "unit" },
    extra = { {
        path = "window.bars.fillDirection", type = "string", default = "LEFT",
        values = SIDE_VALUES, sorting = SIDE_SORT,
        label = L["Fill direction"], desc = L["Which edge of the cell each bar grows from."],
    }, {
        -- ON BY DEFAULT (issue #23). The client draws the slide itself, from the
        -- interpolation argument modules/Row.lua passes both setters, so it is
        -- legal on a secret and adds no update of its own. Off is the snap.
        path = "window.bars.animate", type = "bool", default = true,
        label = L["Animate bar fills"],
        desc = L["Slide each bar to its new length between refreshes instead of jumping. It works in combat."],
    }, {
        -- The row animations (issue #62, modules/Row_Anim.lua), each its own
        -- switch beside the fill slide. The rank slide and the fades are on by
        -- default; the pulse compares two values, so it works out of combat
        -- only and is off.
        path = "window.bars.animateRank", type = "bool", default = true,
        label = L["Slide rows to new ranks"],
        desc = L["When the order changes, each row glides from its old place to its new one instead of jumping. In combat a row is followed by class and spec, so two players of the same class and spec do not slide. Watch it with /mm sim start ranks."],
    }, {
        path = "window.bars.animateFade", type = "bool", default = true,
        label = L["Fade rows in and out"],
        desc = L["A player who joins the list fades in, and one who leaves it fades out. Watch it with /mm sim start ranks."],
    }, {
        path = "window.bars.animatePulse", type = "bool", default = false,
        label = L["Flash changed values"],
        desc = L["Briefly light up a cell when its number changes. Out of combat only: in combat the game hides the numbers from addons, so nothing can tell that one changed. Watch it with /mm sim start ranks."],
    } },
}))
dress(BARS_BAR_ROWS, {
    ["window.bars.texture"] = {
        values = lsmValues("statusbar"),
        desc = L["LibSharedMedia statusbar texture used for every cell's bar."],
    },
    ["window.bars.alpha"] = {
        step = 0.01, desc = L["Opacity of the filled part of each bar."],
        validate = isNumberIn(0, 1),
    },
    ["window.bars.customColor"] = {
        desc = L["Fill color used when the color mode is set to Custom color."],
    },
    -- The swatch's companion, compose minor 20's own row (R-2, SD-SK-MM.2): on, Custom draws the
    -- skin's bar fill and the swatch is kept, not read.
    ["window.bars.customColorFromSkin"] = {
        default = false,   -- the owner, 2026-11-23, over R-2 (defaults/Profile.lua)
        label = L["Use the skin's color"],
        desc = L["Draw the bars in the skin's bar fill color while the mode is Custom. The bar color is kept but not read while this is on."],
    },
})
withMode(BARS_BAR_ROWS, "window.bars.customColor", {
    path = "window.bars.colorMode", type = "string", default = "class",
    values = BARCOLOR_VALUES, sorting = BARCOLOR_SORT,
    page = "bars", group = L["Bar"], subgroup = L["Fill"],
    label = L["Bar color mode"],
    classColorSource = "unit",
    desc = L["Color bars by the player's class, by which statistic the column shows, or with one color everywhere."],
})

-- A GROUP OVER A BACKGROUND IS NOT A BAR GROUP (options-ui-§16): the tint behind a
-- bar has no fill texture of its own, so it takes the swatch and its mode and
-- nothing else. Inventing a texture picker here would be a control wired to
-- nothing.
local BARS_BG_ROWS = compose("ColorPair", {
    prefix = "window.bars.",
    page = "bars", group = L["Bar"], subgroup = L["Background"],
    key = "bgColor", label = L["Bar background color"],
    omit = { useClassColorBgColor = true },
    defaults = { bgColor = { r = 0, g = 0, b = 0, a = 1 } },
    classColor = { source = "unit" },
    extra = { {
        path = "window.bars.bgAlpha", type = "number", default = 0.15,
        min = 0, max = 1, step = 0.01, isPercent = true,
        label = L["Bar background opacity"],
        desc = L["Opacity of the unfilled part of each bar."],
        validate = isNumberIn(0, 1),
    } },
})
dress(BARS_BG_ROWS, {
    ["window.bars.bgColor"] = { desc = L["Color drawn behind the unfilled part of each bar."] },
    ["window.bars.bgColorFromSkin"] = {
        default = false,   -- the owner, 2026-11-23, over R-2 (defaults/Profile.lua)
        label = L["Use the skin's color"],
        desc = L["Draw the unfilled part in the skin's bar background color while the mode is Custom. The background color is kept but not read while this is on; the opacity stays yours."],
    },
})
withMode(BARS_BG_ROWS, "window.bars.bgColor", {
    path = "window.bars.bgColorMode", type = "string", default = "class",
    values = BARBG_VALUES, sorting = BARBG_SORT,
    page = "bars", group = L["Bar"], subgroup = L["Background"],
    label = L["Bar background color mode"],
    classColorSource = "unit",
    desc = L["What colors the tint behind each bar. Class color works in combat too."],
})

local BARS_BORDER_ROWS = composeNeeding("BorderGroup", followsSkin("border", {
    prefix = "window.bars.",
    page = "bars", group = L["Bar"], subgroup = L["Border"],
    -- The group's own "Show border" toggle, which options-ui-§16 allows to lead the
    -- block and is the only thing that may.
    show = true,
    keys = { borderShow = "border", borderSize = "borderThickness" },
    omit = { useClassColorBorder = true },
    labels = {
        borderShow = L["Show border"], borderStyle = L["Border style"],
        borderColor = L["Border color"],
    },
    defaults = {
        borderShow = false, borderStyle = "None", borderSize = 1,
        borderColor = { r = 0, g = 0, b = 0, a = 1 },
    },
    tooltips = {
        borderStyle = L["Border texture drawn around each bar. None is a flat outline in the border color."],
        borderSize = L["Thickness of the border around each bar, in pixels."],
    },
    classColor = { source = "unit" },
    extra = { followRow("window.bars.borderColorFromSkin", L["Use the skin's color"],
        L["Draw the outline in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on."]) },
}), L["Show border"], { "window.bars.borderStyle", "window.bars.borderThickness", "window.bars.borderStyleFromSkin" })
dress(BARS_BORDER_ROWS, {
    ["window.bars.border"] = { desc = L["Draw an outline around each bar."] },
    ["window.bars.borderStyle"] = {
        values = lsmValues("border"),
        -- "None" IS A CHOICE, NOT A MISSING VALUE, and modules/Row.lua's borderEdge
        -- treats it as one -- it is what keeps the cheap four-texture outline as the
        -- default and puts a backdrop on a cell only for a player who has actually
        -- asked for edge art.
    },
    ["window.bars.borderThickness"] = {
        min = 1, max = 8, step = 1, fmt = "%d px",
        validate = isNumberIn(1, 8),
    },
    ["window.bars.borderColor"] = {
        desc = L["Color of the border around each bar."],
    },
})
needShownBorder(BARS_BORDER_ROWS, "window.bars.border", {
    "window.bars.borderStyle", "window.bars.borderThickness", "window.bars.borderStyleFromSkin" })
withMode(BARS_BORDER_ROWS, "window.bars.borderColor", {
    path = "window.bars.borderColorMode", type = "string", default = "custom",
    values = CONTROLCOLOR_VALUES, sorting = CONTROLCOLOR_SORT,
    page = "bars", group = L["Bar"], subgroup = L["Border"],
    label = L["Border color mode"],
    classColorSource = "unit",
    desc = L["What colors the border around each bar. Class color is the class of the player in the row."],
})

-- ── Bars > Text > Font (options-ui-§16's font block) ────────────────────────
local BARS_TEXT_ROWS = compose("FontGroup", followsSkin("font", {
    prefix = "window.text.",
    page = "bars", group = L["Text"], subgroup = L["Font"],
    keys = { fontSize = "size", fontColor = "color", fontFlags = "outline", fontShadow = "shadow" },
    omit = { useClassColorFont = true },
    defaults = {
        fontSize = 11,
        fontColor = { r = 1, g = 1, b = 1, a = 1 },
        fontFlags = "@skin", fontShadow = true,
    },
    tooltips = {
        fontSize = L["Height of the text, in points."],
    },
    flagsFromSkin = true,
    classColor = { source = "unit" },
    -- The two companions first, so the three "Use the skin's ..." rows sit together after the
    -- block, then Text opacity last (the 2026-12-09 settings rework, C-7). It was declared
    -- first and wedged itself between the composer's font companion and these two.
    extra = {
    followRow("window.text.colorFromSkin", L["Use the skin's color"],
        L["Draw the numbers in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on."]),
    followRow("window.text.shadowFromSkin", L["Use the skin's shadow"],
        L["Draw the numbers and names in the skin's text shadow. Font shadow is kept but not read while this is on."]),
    {
        path = "window.text.alpha", type = "number", default = 1.0,
        min = 0, max = 1, step = 0.01, isPercent = true,
        label = L["Text opacity"], desc = L["Opacity of the numbers and names."],
        validate = isNumberIn(0, 1),
    },
    },
}))
dress(BARS_TEXT_ROWS, {
    ["window.text.font"] = {
        values = lsmValues("font"),
        desc = L["Font used for every number in the grid. A monospace font such as JetBrains Mono keeps columns from shifting as the numbers change; the default matches the window header."],
    },
    ["window.text.size"] = { fmt = "%d pt" },
    ["window.text.color"] = { desc = L["Color of the numbers and names."] },
    ["window.text.outline"] = {
        values = OUTLINE_VALUES, sorting = OUTLINE_SORT,
        desc = L["Outline and monochrome flags applied to the text. From skin follows the Font outline on the Skin tab."],
    },
    ["window.text.shadow"] = {
        desc = L["Draw a drop shadow behind the text so it stays readable over a bright bar."],
    },
})
withMode(BARS_TEXT_ROWS, "window.text.color", {
    path = "window.text.colorMode", type = "string", default = "custom",
    values = TEXTCOLOR_VALUES, sorting = TEXTCOLOR_SORT,
    page = "bars", group = L["Text"], subgroup = L["Font"],
    label = L["Font color mode"],
    classColorSource = "unit",
    desc = L["What colors the numbers and names. Class is the class of the row being drawn; Per-statistic is the color of the column each cell sits in."],
})

-- ── Tooltip > Bar (Fill, Background, Border) and Text ────────────────────────
--
-- The Bar tab has the same shape as Bars > Bar (item 020, MUL-L12), and the rows
-- read alike: the subsection heading carries the "Bar" the labels used to repeat.
local TIP_BAR_ROWS = compose("BarGroup", followsSkin("texture", {
    prefix = "window.tooltip.",
    page = "tooltip", group = L["Bar"], subgroup = L["Fill"],
    omit = { useClassColorBar = true },
    labels = {
        barTexture = L["Bar texture"], barAlpha = L["Bar opacity"], barColor = L["Bar color"],
    },
    defaults = {
        barAlpha = 0.85,
        barColor = { r = 0.6, g = 0.6, b = 0.6, a = 1 },
    },
    -- The hovered PLAYER's class, not the local player's: a tooltip is opened over
    -- one row and is about that row (modules/Tooltip.lua's modeColor).
    classColor = { source = "unit" },
    extra = { {
        path = "window.tooltip.barSpacing", type = "number", default = 1,
        min = 0, max = 12, step = 1, fmt = "%d px",
        label = L["Line spacing (px)"], desc = L["Gap between the tooltip's lines, in pixels."],
        validate = isNumberIn(0, 12),
    } },
}))
dress(TIP_BAR_ROWS, {
    ["window.tooltip.barTexture"] = {
        values = lsmValues("statusbar"),
        desc = L["LibSharedMedia statusbar texture drawn behind each spell line."],
    },
    ["window.tooltip.barAlpha"] = {
        step = 0.01, desc = L["Opacity of the filled part of each tooltip bar."],
        validate = isNumberIn(0, 1),
    },
    ["window.tooltip.barColor"] = {
        desc = L["Color of the filled part, when the mode beside it is Custom."],
    },
    ["window.tooltip.barColorFromSkin"] = {
        default = false,   -- the owner, 2026-11-23, over R-2 (defaults/Profile.lua)
        label = L["Use the skin's color"],
        desc = L["Draw the filled part in the skin's bar fill color while the mode is Custom, and for a row with no class. The bar color is kept but not read while this is on."],
    },
})
withMode(TIP_BAR_ROWS, "window.tooltip.barColor", {
    path = "window.tooltip.barColorMode", type = "string", default = "class",
    values = TEXTCOLOR_VALUES, sorting = TEXTCOLOR_SORT,
    page = "tooltip", group = L["Bar"], subgroup = L["Fill"],
    label = L["Bar color mode"],
    classColorSource = "unit",
    desc = L["What colors the filled part of each tooltip bar. Class is the player you are hovering; Per-statistic is the color of the column the grid is sorted by."],
})

local TIP_BARBG_ROWS = compose("ColorPair", {
    prefix = "window.tooltip.",
    page = "tooltip", group = L["Bar"], subgroup = L["Background"],
    key = "barBgColor", label = L["Background color"],
    omit = { useClassColorBarBgColor = true },
    defaults = { barBgColor = { r = 0, g = 0, b = 0, a = 1 } },
    classColor = { source = "unit" },
    -- The companion before the opacity, as Bars > Bar > Background has them (the 2026-12-09
    -- settings rework, C-8): the two tabs were built to mirror each other.
    extra = {
    followRow("window.tooltip.barBgColorFromSkin", L["Use the skin's color"],
        L["Draw the unfilled part in the skin's bar background while the mode is Custom. The background color and opacity are kept but not read while this is on."]),
    {
        path = "window.tooltip.barBgAlpha", type = "number", default = 0.1,
        min = 0, max = 1, step = 0.01, isPercent = true,
        label = L["Background opacity"],
        desc = L["Opacity of the unfilled part of each tooltip bar."],
        validate = isNumberIn(0, 1),
    },
    },
})
dress(TIP_BARBG_ROWS, {
    ["window.tooltip.barBgColor"] = {
        desc = L["Color of the unfilled part, when the mode beside it is Custom."],
    },
})
withMode(TIP_BARBG_ROWS, "window.tooltip.barBgColor", {
    path = "window.tooltip.barBgColorMode", type = "string", default = "custom",
    values = TEXTCOLOR_VALUES, sorting = TEXTCOLOR_SORT,
    page = "tooltip", group = L["Bar"], subgroup = L["Background"],
    label = L["Background color mode"],
    classColorSource = "unit",
    desc = L["What colors the unfilled part of each tooltip bar."],
})

local TIP_BARBORDER_ROWS = compose("BorderGroup", followsSkin("border", {
    prefix = "window.tooltip.",
    page = "tooltip", group = L["Bar"], subgroup = L["Border"],
    keys = { borderStyle = "barBorderStyle", borderSize = "barBorderSize", borderColor = "barBorderColor" },
    omit = { useClassColorBorder = true },
    labels = {
        borderStyle = L["Border style"], borderColor = L["Border color"],
    },
    defaults = {
        borderStyle = "None", borderSize = 1,
        borderColor = { r = 0, g = 0, b = 0, a = 1 },
    },
    tooltips = {
        borderStyle = L["Border texture drawn around each spell bar. Most border textures are made for windows and look heavy on a bar."],
        borderSize = L["Thickness of the border around each spell bar, in pixels."],
    },
    classColor = { source = "unit" },
    extra = { followRow("window.tooltip.barBorderColorFromSkin", L["Use the skin's color"],
        L["Draw the border in the skin's bar border color while the mode is Custom. The border color is kept but not read while this is on."]) },
}))
dress(TIP_BARBORDER_ROWS, {
    ["window.tooltip.barBorderStyle"] = {
        values = lsmValues("border"),
    },
    ["window.tooltip.barBorderSize"] = {
        min = 0, max = 16, step = 1, fmt = "%d px",
        validate = isNumberIn(0, 16),
    },
    ["window.tooltip.barBorderColor"] = {
        desc = L["Color of the border around each spell bar."],
    },
})
withMode(TIP_BARBORDER_ROWS, "window.tooltip.barBorderColor", {
    path = "window.tooltip.barBorderColorMode", type = "string", default = "custom",
    values = CONTROLCOLOR_VALUES, sorting = CONTROLCOLOR_SORT,
    page = "tooltip", group = L["Bar"], subgroup = L["Border"],
    label = L["Border color mode"],
    classColorSource = "unit",
    desc = L["What colors the border around each spell bar. Class is the player you are hovering."],
})

local TIP_TEXT_ROWS = compose("FontGroup", followsSkin("font", {
    prefix = "window.tooltip.",
    page = "tooltip", group = L["Text"],
    keys = { fontColor = "textColor", fontFlags = "fontOutline" },
    omit = { useClassColorFont = true },
    defaults = {
        fontSize = 12,
        fontColor = { r = 1, g = 1, b = 1, a = 1 },
        fontFlags = "@skin", fontShadow = false,
    },
    tooltips = {
        fontSize = L["Height of the text, in points."],
    },
    flagsFromSkin = true,
    classColor = { source = "unit" },
    extra = {
        followRow("window.tooltip.textColorFromSkin", L["Use the skin's color"],
            L["Draw the tooltip's text in the skin's HUD text color while the mode is Custom. The font color is kept but not read while this is on."]),
        followRow("window.tooltip.fontShadowFromSkin", L["Use the skin's shadow"],
            L["Draw the tooltip's text in the skin's text shadow. Font shadow is kept but not read while this is on."]),
    },
}))
dress(TIP_TEXT_ROWS, {
    ["window.tooltip.font"] = {
        values = lsmValues("font"),
        desc = L["Font used for the tooltip's spell names and numbers."],
    },
    ["window.tooltip.fontSize"] = {
        min = 6, max = 32, step = 1, fmt = "%d pt",
        validate = isNumberIn(6, 32),
    },
    ["window.tooltip.textColor"] = {
        desc = L["Color of the amount and percentage on each tooltip line."],
    },
    ["window.tooltip.fontOutline"] = {
        values = OUTLINE_VALUES, sorting = OUTLINE_SORT,
        desc = L["Outline and monochrome flags applied to the tooltip text. From skin follows the Font outline on the Skin tab."],
    },
    ["window.tooltip.fontShadow"] = {
        desc = L["Draw a drop shadow behind the tooltip text so it stays readable over a bright bar."],
    },
})
withMode(TIP_TEXT_ROWS, "window.tooltip.textColor", {
    path = "window.tooltip.colorMode", type = "string", default = "custom",
    values = TEXTCOLOR_VALUES, sorting = TEXTCOLOR_SORT,
    page = "tooltip", group = L["Text"],
    label = L["Font color mode"],
    classColorSource = "unit",
    desc = L["What colors the tooltip's text. Class is the class of the player you are hovering; Per-statistic is the color of the column the grid is sorted by."],
})

-- ── Columns > Column header: Font and Background ────────────────────────────
local COLHEAD_TEXT_ROWS = compose("FontGroup", followsSkin("font", {
    prefix = "window.columnHeader.",
    page = "columns", group = L["Column header"], subgroup = L["Font"],
    keys = { fontSize = "size", fontColor = "color", fontFlags = "outline", fontShadow = "shadow" },
    omit = { useClassColorFont = true },
    defaults = {
        fontSize = 11,
        fontColor = { r = 1, g = 0.82, b = 0, a = 1 },
        fontFlags = "@skin", fontShadow = false,
    },
    flagsFromSkin = true,
    -- One strip across the whole window, so `class` can only be the local player's,
    -- exactly as it is for the title bar above it.
    classColor = { source = "player" },
    extra = {
        followRow("window.columnHeader.colorFromSkin", L["Use the skin's color"],
            L["Draw the column labels in the skin's HUD label color while the mode is Custom. The font color is kept but not read while this is on."]),
        followRow("window.columnHeader.shadowFromSkin", L["Use the skin's shadow"],
            L["Draw the column labels in the skin's text shadow. Draw shadow is kept but not read while this is on."]),
    },
}))
dress(COLHEAD_TEXT_ROWS, {
    ["window.columnHeader.font"] = {
        values = lsmValues("font"),
        desc = L["Font used for the column header strip above the rows."],
    },
    ["window.columnHeader.size"] = {
        fmt = "%d px", desc = L["Column header text size in pixels."],
        validate = isNumberIn(6, 32),
    },
    ["window.columnHeader.color"] = { desc = L["Color of the column header labels."] },
    ["window.columnHeader.outline"] = {
        values = OUTLINE_VALUES, sorting = OUTLINE_SORT,
        desc = L["Outline and monochrome flags applied to the column headers. From skin follows the Font outline on the Skin tab."],
    },
    ["window.columnHeader.shadow"] = {
        desc = L["Draw a drop shadow behind the column labels so they stay readable over a bright backdrop."],
    },
})
withMode(COLHEAD_TEXT_ROWS, "window.columnHeader.color", {
    path = "window.columnHeader.colorMode", type = "string", default = "custom",
    values = TEXTCOLOR_VALUES, sorting = TEXTCOLOR_SORT,
    page = "columns", group = L["Column header"], subgroup = L["Font"],
    label = L["Font color mode"],
    classColorSource = "player",
    desc = L["What colors the column labels. Per-statistic gives each label its own column's color, which is the one surface where that is literally per column."],
})

local COLHEAD_BG_ROWS = compose("ColorPair", {
    prefix = "window.columnHeader.",
    page = "columns", group = L["Column header"], subgroup = L["Background"],
    key = "bgColor", label = L["Background color"],
    omit = { useClassColorBgColor = true },
    defaults = { bgColor = { r = 0, g = 0, b = 0, a = 0 } },
    classColor = { source = "player" },
    extra = { followRow("window.columnHeader.bgColorFromSkin", L["Use the skin's color"],
        L["Draw the strip in the skin's list header color while the mode is Custom. The background color is kept but not read while this is on."]) },
})
dress(COLHEAD_BG_ROWS, {
    ["window.columnHeader.bgColor"] = {
        desc = L["Color drawn behind the column header strip. Transparent by default \226\128\148 the strip has never had a backdrop."],
    },
})
-- NO `bgColorMode` on the title bar's own background, but this strip keeps one: it
-- labels the COLUMNS, so "per statistic" tints each label with its own column's
-- color and means something, where the same mode on the title bar -- one strip
-- over the whole window -- could only ever mean the sort column's color.
withMode(COLHEAD_BG_ROWS, "window.columnHeader.bgColor", {
    path = "window.columnHeader.bgColorMode", type = "string", default = "custom",
    values = TEXTCOLOR_VALUES, sorting = TEXTCOLOR_SORT,
    page = "columns", group = L["Column header"], subgroup = L["Background"],
    label = L["Background color mode"],
    classColorSource = "player",
    desc = L["What colors the strip behind the column labels. Per-statistic tints each label's own cell with that column's color, which is the one surface where that is literally per column."],
})

-- ---------------------------------------------------------------------------
-- Published to settings/Schema.lua
-- ---------------------------------------------------------------------------
--
-- ONE table rather than fifty fields on NS, so the peel adds a single name to the
-- namespace, and so the array file can re-localize each member under the name its
-- rows already spell -- which is what lets the array read exactly as it did when
-- all of this was one file. Nothing outside settings/Schema.lua reads this table,
-- and a member is here because the array names it, not because it is public.
--
-- `MASTER_TAIL` is not in the list: it is already published on its own, as
-- NS.MasterControlsAfterGroup above, because settings/General.lua is its reader.
NS.SchemaCompose = {
    ALIGN_SORT           = ALIGN_SORT,
    ALIGN_VALUES         = ALIGN_VALUES,
    ANCHOR_SORT          = ANCHOR_SORT,
    ANCHOR_VALUES        = ANCHOR_VALUES,
    BARS_BAR_ROWS        = BARS_BAR_ROWS,
    BARS_BG_ROWS         = BARS_BG_ROWS,
    BARS_BORDER_ROWS     = BARS_BORDER_ROWS,
    BARS_TEXT_ROWS       = BARS_TEXT_ROWS,
    CHANNEL_SORT         = CHANNEL_SORT,
    CHANNEL_VALUES       = CHANNEL_VALUES,
    COLHEAD_BG_ROWS      = COLHEAD_BG_ROWS,
    COLHEAD_TEXT_ROWS    = COLHEAD_TEXT_ROWS,
    CONTROLCOLOR_SORT    = CONTROLCOLOR_SORT,
    CONTROLCOLOR_VALUES  = CONTROLCOLOR_VALUES,
    CHROMECOLOR_SORT     = CHROMECOLOR_SORT,
    CHROMECOLOR_VALUES   = CHROMECOLOR_VALUES,
    DEATHTIME_SORT       = DEATHTIME_SORT,
    DEATHTIME_VALUES     = DEATHTIME_VALUES,
    FRAME_BG_ROWS        = FRAME_BG_ROWS,
    FRAME_BORDER_ROWS    = FRAME_BORDER_ROWS,
    GROWTH_SORT          = GROWTH_SORT,
    GROWTH_VALUES        = GROWTH_VALUES,
    HEADER_TEXT_ROWS     = HEADER_TEXT_ROWS,
    MASTER_ROWS          = MASTER_ROWS,
    NUMFMT_SORT          = NUMFMT_SORT,
    NUMFMT_VALUES        = NUMFMT_VALUES,
    OUTLINE_SORT         = OUTLINE_SORT,
    OUTLINE_VALUES       = OUTLINE_VALUES,
    SIDE_SORT            = SIDE_SORT,
    SIDE_VALUES          = SIDE_VALUES,
    SLOT_SORT            = SLOT_SORT,
    SLOT_VALUES          = SLOT_VALUES,
    STRATA_SORT          = STRATA_SORT,
    STRATA_TIP           = STRATA_TIP,
    STRATA_VALUES        = STRATA_VALUES,
    TEXTCOLOR_SORT       = TEXTCOLOR_SORT,
    TEXTCOLOR_VALUES     = TEXTCOLOR_VALUES,
    TIP_BARBG_ROWS       = TIP_BARBG_ROWS,
    TIP_BARBORDER_ROWS   = TIP_BARBORDER_ROWS,
    TIP_BAR_ROWS         = TIP_BAR_ROWS,
    TIP_TEXT_ROWS        = TIP_TEXT_ROWS,
    block                = block,
    broadcastBarTexture  = broadcastBarTexture,
    broadcastColorMode   = broadcastColorMode,
    broadcastFont        = broadcastFont,
    broadcastFontFromSkin = broadcastFontFromSkin,
    broadcastTextureFromSkin = broadcastTextureFromSkin,
    broadcastOutline     = broadcastOutline,
    controlLabel         = controlLabel,
    expandBlocks         = expandBlocks,
    isNumberIn           = isNumberIn,
    lsmValues            = lsmValues,
    refreshVisibility    = refreshVisibility,
    unless               = unless,
}

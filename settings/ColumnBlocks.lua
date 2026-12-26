-- settings/ColumnBlocks.lua
--
-- One block per statistic: a drag handle, a state glyph, a label, and a rule
-- where the enabled ones stop.
--
-- ---------------------------------------------------------------------------
-- WHAT THIS FILE STILL DOES, NOW THAT LibKa0s OWNS THE DRAG AND THE ROWS
-- ---------------------------------------------------------------------------
--
-- The list is `LibKa0s-Widgets-1.0`'s `ReorderPool` (WidgetsReorderPool minor 1,
-- LibKa0s#161): the rows themselves, made once and bound again on every repaint,
-- with the handle, its 30px gutter at the row's far left, the BOUNDED BOX behind
-- every row, the copy carried under the cursor, the insertion line, the index
-- arithmetic and the clamp at the rule. It moved from `ReorderList`, a controller
-- for one render that took rows this file built per render, at IR-R-MultiMeters.
--
-- What is left is the ROW's CONTENTS, which the library deliberately owns none of:
-- the tick-or-cross glyph and what clicking it means, the statistic's name, the
-- gray it goes when a column is not shown, and the rule under the last enabled
-- block. `create` builds them once per row; `bind` points them at an item and
-- answers the row's spec (draggable, dimmed, the carried copy's furniture).
--
-- ---------------------------------------------------------------------------
-- WHY THE LIST IS PARKED BEFORE EVERY CLEAR
-- ---------------------------------------------------------------------------
--
-- H.ClearScroll calls AceGUI's ReleaseChildren, which pools the SimpleGroups.
-- The list's frame is a CreateFrame child of one of them, not an AceGUI widget,
-- so AceGUI neither hides nor knows about it -- and a released SimpleGroup goes to
-- whatever asks for one next: on an options page that is almost everything, a
-- spacer, a section heading, a grid row. So NS.CancelReorder, which the page's
-- renderer calls BEFORE the clear, ends a drag in flight and parks the list's frame
-- off the page, hidden; the next render puts it on that render's own SimpleGroup
-- and binds it again. Every script reads `row.mmIndex` at FIRE time, since a pooled
-- row serves whatever index it is bound to.

local _, NS = ...

local L = NS.L
local H = NS.Helpers or {}

-- The height of one block and the distance from one block's top to the next's.
-- The stride is what the library does its arithmetic on, and it is published
-- because settings/Columns.lua's suite computes drop distances from it -- a test
-- carrying its own copy is a test that passes while blocks land in the wrong
-- place.
NS.BLOCK_HEIGHT = 30
NS.BLOCK_STRIDE = NS.BLOCK_HEIGHT + 4

-- The client's art, which the glyph wears while the owner ignores its settings panel, the panel
-- being stock by default: the deviation docs/ARCHITECTURE.md's register carries. With the Scope
-- cleared it is a Ka0s mark in the skin's tint (markGlyph, cause L6).
local ENABLED_TEX  = "Interface\\RaidFrame\\ReadyCheck-Ready"
local DISABLED_TEX = "Interface\\RaidFrame\\ReadyCheck-NotReady"
local HANDLE_ICON  = "segment"

-- A block's label is on the settings panel: given back while the owner ignores it (cause L4).
local PANEL_TEXT = { panel = true }

--- The glyph's mark, through S.Mark: replayed on a skin switch and given back to the client's art
--- while the owner ignores its panel. The tick and the cross mean something, so `sem.*`, not a tint.
local function markGlyph(tex, enabled)
    if not (tex and NS.Skin and NS.Skin.Mark) then return end
    local stock = enabled and ENABLED_TEX or DISABLED_TEX
    NS.Skin.Mark(tex, {
        art = NS.Icon and NS.Icon(enabled and "confirm" or "close"),
        token = enabled and "sem.good" or "sem.bad",
        panel = true,
        stock = function(t) t:SetTexture(stock) end,
    })
end

--- The glyph as the drag's carried copy draws it: the same mark in the same tint, the client's art
--- while the panel is stock. The library's ghost takes a path and a color, so S.Mark cannot reach it.
--- @return string path, table|nil color  nil leaves the ghost its own tint
local function ghostGlyph(enabled)
    local mark = not NS.SkinPanelStock() and NS.Icon and NS.Icon(enabled and "confirm" or "close")
    if not mark then return enabled and ENABLED_TEX or DISABLED_TEX, nil end
    return mark, { NS.SkinPanelColor(enabled and "sem.good" or "sem.bad") }
end

NS.ColumnBlocksInternals = { markGlyph = markGlyph, ghostGlyph = ghostGlyph }

--- The library, or nil on an install without it.
local function widgets()
    return LibStub and LibStub("LibKa0s-Widgets-1.0", true)
end

-- ── the list ───────────────────────────────────────────────────────────────

local listAttic

--- The frame a parked list waits on: hidden, off every AceGUI frame.
local function attic()
    if not listAttic then
        listAttic = CreateFrame("Frame", nil, UIParent)
        listAttic:Hide()
    end
    return listAttic
end

--- Build one row's contents, once, when the pool makes the row.
---
--- The glyph's two scripts read the row at FIRE time: the pool re-binds a row to
--- whatever index it now holds, and a closure over an index made the visible glyph
--- toggle a different statistic than the one clicked.
local function createRow(row)
    local glyph = CreateFrame("Button", nil, row)
    glyph:SetSize(18, 18)
    glyph:SetPoint("LEFT", row, "LEFT", 42, 0)
    glyph:EnableMouse(true)
    glyph:SetScript("OnClick", function()
        local spec = row.mmSpec
        if spec and spec.onToggle and row.mmIndex then spec.onToggle(row.mmIndex) end
    end)
    -- WHAT THE CLICK WILL DO, not what the glyph currently means. A tick that
    -- said "shown" would be describing the thing you are already looking at; the
    -- question a player has over a control is what happens if they press it.
    -- Read off the row at HOVER time, like every other script here, so a
    -- re-bound row never offers last render's promise.
    --
    -- PLACED LIKE THE DRAG HANDLE BESIDE IT (AD-92-MM). This page is on the Settings
    -- canvas, which standalone-windows *Tooltip placement* does not bind, but the
    -- glyph shares its row with LibKa0s' reorder handle, whose tooltip
    -- LibKa0s-Tooltip-1.0 places beside the group; a corner offset off the glyph
    -- would make one row open its two tooltips in two places. LibKa0s-Tooltip-1.0's
    -- ShowLines owns, fills, shows and places it (PlaceOr's body chain: beside, then
    -- attached, then above the glyph). The color is passed explicitly, not as a skin
    -- owner, so NS.SkinPanelColor's Ignore-panel fallback still decides it. Leaving
    -- hides it only while the glyph still owns it (HideFor). Without the library the
    -- tooltip attaches above the glyph and is hidden outright.
    glyph:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        local words = row.mmEnabled and L["Click to hide this column"] or L["Click to show this column"]
        local Tip = LibStub and LibStub("LibKa0s-Tooltip-1.0", true)
        if Tip and type(Tip.ShowLines) == "function" then
            Tip.ShowLines(self, nil, {
                { left = words, color = { NS.SkinPanelColor("gtip.value") }, wrap = false },
            }, "body")
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:AddLine(words, NS.SkinPanelColor("gtip.value"))
        GameTooltip:Show()
        GameTooltip:ClearAllPoints()
        GameTooltip:SetPoint("BOTTOM", self, "TOP", 0, 2)
    end)
    glyph:SetScript("OnLeave", function(self)
        local Tip = LibStub and LibStub("LibKa0s-Tooltip-1.0", true)
        if Tip and type(Tip.HideFor) == "function" then Tip.HideFor(GameTooltip, self)
        elseif GameTooltip then GameTooltip:Hide() end
    end)
    row.mmGlyph = glyph

    row.mmLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.mmLabel:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    row.mmLabel:SetJustifyH("RIGHT")

    -- THE RULE where the shown columns stop: one line in the gap under a row (the
    -- stride's 4 px past the block), shown on the last enabled row only. It is the
    -- row's own, because the pool's rows are one stack at one stride: a widget of
    -- the page's own between two rows would sit outside the arithmetic the drop
    -- target is computed on.
    local rule = row:CreateTexture(nil, "ARTWORK")
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT", row, "BOTTOMLEFT", 0, -math.floor((NS.BLOCK_STRIDE - NS.BLOCK_HEIGHT) / 2))
    rule:SetPoint("TOPRIGHT", row, "BOTTOMRIGHT", 0, -math.floor((NS.BLOCK_STRIDE - NS.BLOCK_HEIGHT) / 2))
    rule:Hide()
    row.mmRule = rule
end

--- Paint a bound row's label: its text, face and color for the item's state.
---
--- Grayed rather than hidden: a label you cannot read is a block you cannot
--- aim at, and aiming at it is how you turn the column back on.
--- The skin's accent and disabled text (Ka0s Default: the gold and the 0.5 gray this drew),
--- read on every bind, so a skin switch's re-render repaints it; the stock pair while the
--- owner ignores its settings panel (NS.SkinPanelColor, D-03), as the library's list beside it.
--- S.Text first, for the face (cause L4); it gives the string back while the panel is ignored.
local function paintLabel(row, item)
    local token = item.enabled and "text.accent" or "text.disabled"
    row.mmLabel:SetText(item.label or "")
    if NS.Skin and NS.Skin.Text then
        NS.Skin.Text(row.mmLabel, token, PANEL_TEXT)
    end
    row.mmLabel:SetTextColor(NS.SkinPanelColor(token))
end

--- Show the rule under the last enabled block, and only when there is a divide to
--- mark: a list with nothing disabled (boundary == count) or nothing enabled
--- (boundary == 0) has none. In the skin's divider, read on every bind (the panel's
--- stock gray while the owner ignores its settings panel).
local function paintRule(row, index, state)
    local ruled = index == state.boundary and state.boundary < #state.items
    if ruled then row.mmRule:SetColorTexture(NS.SkinPanelColor("divider")) end
    row.mmRule:SetShown(ruled)
end

--- Point one row at the item now sitting at `index`, and answer its spec.
---
--- The ghost's furniture comes off the same item the row was bound from --
--- `row.mmGlyphTexture` and its color are what this just set, not a re-derivation,
--- so the copy under the cursor says what the row says.
local function bindRow(row, index, item, state)
    row.mmIndex   = index
    row.mmSpec    = state.spec
    -- Read by the glyph's tooltip at HOVER time, so a re-bound row never offers
    -- last render's promise.
    row.mmEnabled = item.enabled and true or false

    row.mmGlyphTexture, row.mmGlyphColor = ghostGlyph(row.mmEnabled)
    row.mmGlyph:SetNormalTexture(item.enabled and ENABLED_TEX or DISABLED_TEX)
    markGlyph(row.mmGlyph.GetNormalTexture and row.mmGlyph:GetNormalTexture(), row.mmEnabled)

    paintLabel(row, item)
    paintRule(row, index, state)
    -- A row the library faded for a drag comes back at full alpha on its next bind.
    row:SetAlpha(1)

    -- A HIDDEN COLUMN IS NOT DRAGGABLE. The order of the hidden group is real -- it is
    -- where a column lands when you tick it back on -- but nothing reads it, so dragging
    -- one was a gesture that appeared to do something and did nothing. It is still a ROW
    -- of the list, because it still counts for indices and still anchors the line: a
    -- shown column dragged down must stop at the rule, and the rule is under the last
    -- shown row. A disabled block is DIMMER but still a block: the muted fill and edge are
    -- the library's `ROW_BOX.*_DIM` pair, so every list in the collection dims the same way.
    return {
        draggable      = item.enabled and true or false,
        dimmed         = not item.enabled,
        ghostText      = item.label,
        ghostIcon      = row.mmGlyphTexture,
        ghostIconColor = row.mmGlyphColor,
        ghostTextColor = { NS.SkinPanelColor(item.enabled and "text.accent" or "text.disabled") },
    }
end

--- Park the list off the page: a drag in flight ended with no move, the frame hidden
--- and taken off the AceGUI frame it sat on.
---
--- SEPARATE FROM ReorderableBlocks, AND CALLED BEFORE H.ClearScroll, which is the
--- whole point of it being its own function. ClearScroll hands every SimpleGroup the
--- page drew back to AceGUI's process-wide pool, where the next thing to ask for one
--- gets it with the list still sitting on it. That is how drag handles turned up on
--- rows that were not lists.
function NS.CancelReorder(ctx)
    local state = ctx and ctx.mmPool
    if not (state and state.list) then return end
    local list = state.list
    list:Cancel()
    if list.frame:GetParent() == attic() then return end
    list.frame:Hide()
    list.frame:ClearAllPoints()
    list.frame:SetParent(attic())
    if NS.State and NS.State.debug and NS.Debug then
        NS.Debug("Blocks", "parked the list (%d rows)", #state.items)
    end
end

--- How many of `items` are shown. The rule goes under this many blocks.
---
--- A COUNT, NOT A SCAN. Stopping at the first disabled item agrees with this on
--- every normalized list and diverges on an unsorted one -- and the ordering is
--- normalizeColumns' guarantee rather than something arranged here, so the count
--- is the contract.
local function countEnabled(items)
    local boundary = 0
    for _, item in ipairs(items) do
        if item.enabled then boundary = boundary + 1 end
    end
    return boundary
end

--- The library's pooled list for this page, built once and kept on the ctx, or nil
--- without the library. Every option reads the ctx's state at call time, so the one
--- list serves every render: a window switch, a tick, a drop.
--- @return table|nil list, boolean fresh  whether it was made (and bound) by this call
local function ensureList(state, parent)
    if state.list then return state.list, false end
    local W = widgets()
    if not (W and type(W.ReorderPool) == "function") then return nil, false end

    state.list = W.ReorderPool(parent, {
        stride     = NS.BLOCK_STRIDE,
        rowHeight  = NS.BLOCK_HEIGHT,
        count      = function() return #state.items end,
        -- The one list in the collection with two groups. A shown column may not
        -- be dragged among the hidden ones: the tick is what moves a block
        -- between them, and a drag that crossed would have to silently turn a
        -- column off -- a state change from a gesture that means "move".
        boundary   = function() return state.boundary end,
        create     = createRow,
        bind       = function(row, index) return bindRow(row, index, state.items[index], state) end,
        handleIcon = NS.Icon and NS.Icon(HANDLE_ICON) or nil,
        -- NO handleSize. The gutter is `Widgets.ROW_BOX.HANDLE_W` -- 30 -- and it
        -- is the library's default, so restating it here would be a host copy of a
        -- pinned constant that goes stale the day the collection retunes it
        -- (options-ui-§8).
        handleTooltip = NS.L and NS.L["Drag to reorder"] or nil,
        onMove     = function(from, to)
            local onMove = state.spec and state.spec.onMove
            if onMove then onMove(from, to) end
        end,
        -- The skin owner (LibKa0s-Widgets-1.0 16, skinning-§1): the drop line and the ghost follow
        -- this addon's skin, read again on every Refresh. No `panel`: a list is panel-scoped by
        -- default, so while the owner ignores its settings panel it draws as the client would.
        owner      = NS.name,
        -- The flag read at FIRE time: this list lives for the session, so a flag read
        -- here at construction would hold whatever it was on the first visit.
        debug      = function(fmt, ...)
            if NS.State and NS.State.debug and NS.Debug then NS.Debug("Blocks", fmt, ...) end
        end,
    })
    return state.list, true
end

--- Render `spec.items` as blocks into `ctx`'s scroll.
---
--- One AceGUI SimpleGroup holds the whole list: the group is what the ScrollFrame
--- lays out, at the list's height; the rows inside it are the library's. Going
--- through AceGUI for the LAYOUT and no further is what keeps the list flowing with
--- the rest of the page without asking AceGUI for a widget it does not have.
---
--- @param ctx table   an options page context (H.CreatePanel's return)
--- @param spec table  { items, onToggle, onMove }
--- @return table blocks  the row frames, in order
function NS.ReorderableBlocks(ctx, spec)
    local scroll = H.EnsureScroll and H.EnsureScroll(ctx)
    local AceGUI = NS.AceGUI
    -- ABOVE THE ctx WRITES BELOW, AND IT STAYS THERE: a refusal leaves the page's
    -- list and its state exactly as the last render left them.
    if not (scroll and AceGUI and type(spec) == "table") then return {} end

    local state = ctx.mmPool or {}
    ctx.mmPool = state
    state.spec  = spec
    state.items = spec.items or {}
    state.boundary = countEnabled(state.items)

    local slot = AceGUI:Create("SimpleGroup")
    NS.SkinPaintAce(slot)   -- for this addon's skin (core/SkinSetup.lua)
    slot:SetLayout(nil)
    slot:SetFullWidth(true)
    -- One stride a block: the list's height, plus the stride's gap under the last
    -- row, so whatever the page draws next sits a block's gap below it, as it always
    -- did. Set before AddChild, so the scroll lays the group out at it.
    slot:SetHeight(math.max(#state.items * NS.BLOCK_STRIDE, 1))
    scroll:AddChild(slot)
    local parent = slot.content or slot.frame

    local list, fresh = ensureList(state, parent)
    if not list then return {} end
    if list.frame:GetParent() ~= parent then
        list.frame:SetParent(parent)
        list.frame:ClearAllPoints()
        list.frame:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
        list.frame:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    end
    list.frame:Show()
    -- A list just made was bound by its constructor; every later render binds it again.
    if not fresh then list:Refresh() end

    local blocks = {}
    for i = 1, #state.items do blocks[i] = list:RowFor(i) end
    return blocks
end

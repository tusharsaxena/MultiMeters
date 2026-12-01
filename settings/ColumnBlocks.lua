-- settings/ColumnBlocks.lua
--
-- One block per statistic: a drag handle, a state glyph, a label, and a rule
-- where the enabled ones stop.
--
-- ---------------------------------------------------------------------------
-- WHAT THIS FILE STILL DOES, NOW THAT LibKa0s OWNS THE DRAG
-- ---------------------------------------------------------------------------
--
-- The gesture is `LibKa0s-Widgets-1.0`'s `ReorderList` (minor 9): the handle, its
-- 30px gutter at the row's far left, the BOUNDED BOX behind every row, the copy
-- carried under the cursor, the insertion line, the index arithmetic and the clamp
-- at the rule. This file kept none of it.
--
-- THE BOX WAS OURS AND IS NOT ANY MORE. This file drew a `block.bg` texture at
-- `1,1,1, enabled and 0.06 or 0.03` -- the exact values options-ui-§8 now pins and
-- minor 9 draws for every list in the collection -- so keeping it would have
-- painted two fills over each other, the darker one twice. It went in the same
-- change as the re-vendor, which is the only way that does not ship a release with
-- double chrome. What is left of the dimming is one word: `dimmed` on the row's
-- spec, which picks the library's muted pair.
--
-- What is left is the ROW's CONTENTS, which the library deliberately owns none of:
-- the tick-or-cross glyph and what clicking it means, the statistic's name, the
-- gray it goes when a column is not shown, and the rule drawn under the last
-- enabled block. That split is the whole reason the library member exists in the
-- shape it does -- ConsumableMaster's priority list draws a completely different
-- row and shares the identical gesture.
--
-- ---------------------------------------------------------------------------
-- WHY THIS FILE POOLS ITS OWN BLOCKS
-- ---------------------------------------------------------------------------
--
-- H.ClearScroll calls AceGUI's ReleaseChildren, which pools the SimpleGroups.
-- The blocks are CreateFrame children, not AceGUI widgets, so AceGUI neither
-- hides nor knows about them -- they ride a released container into whatever
-- asks for a SimpleGroup next, and on an options page that is almost everything:
-- a spacer, a section heading, a grid row.
--
-- So the blocks are pooled HERE and released on the next render, and every
-- script reads `block.mmIndex` at FIRE time rather than from an upvalue captured
-- when it was wired -- a closure over the index made the visible glyph toggle a
-- different statistic than the one clicked.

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

-- ── the block pool ─────────────────────────────────────────────────────────
--
-- THIS FILE OWNS ITS BLOCKS. It does not cache them on the AceGUI frames it is
-- handed, and the reason is a bug that survived two attempts to fix it.
--
-- Caching on `slot.frame` looked right, because H.ClearScroll releases the slot
-- and the next render gets the same one back. But AceGUI's pool is PROCESS-WIDE
-- and keyed only by widget type, and a SimpleGroup is what almost everything on
-- an options page is made of -- H.AddSpacer creates one, H.Section creates one,
-- H.RenderGrid creates one. So a slot this file released was handed straight to
-- the SPACER between the page's intro line and the first block, arriving with a
-- live block still parented to it and still shown. Which is precisely where the
-- ghost label kept appearing: over row one, every time.
--
-- Same lesson the drag handles learned one layer down: a frame's identity is not
-- ours to borrow. Blocks come from a free list here and are RELEASED on the next
-- render -- hidden, unanchored and reparented off the AceGUI frame in one step --
-- so a block can only ever be visible on a frame this file put it on, during a
-- render it is live for.

local blockPool, blockAttic = {}, nil

local function attic()
    if not blockAttic then
        blockAttic = CreateFrame("Frame", nil, UIParent)
        blockAttic:Hide()
    end
    return blockAttic
end

--- Give every block from the previous render back to the free list.
local function releaseBlocks(ctx)
    local live = ctx and ctx.mmBlocks
    if not live then return 0 end

    local n = #live
    for i = n, 1, -1 do
        local block = live[i]
        live[i] = nil
        block.mmSpec  = nil
        block.mmIndex = nil
        block:Hide()
        block:ClearAllPoints()
        block:SetParent(attic())
        blockPool[#blockPool + 1] = block
    end
    return n
end

--- A block, from the free list or newly built, parented to `parent`.
local function acquireBlock(parent)
    local block = tremove(blockPool)
    if block then
        block:SetParent(parent)
        block:ClearAllPoints()
        block:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
        block:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
        return block
    end

    block = CreateFrame("Frame", nil, parent)
    block:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    block:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    block:SetHeight(NS.BLOCK_HEIGHT)

    local glyph = CreateFrame("Button", nil, block)
    glyph:SetSize(18, 18)
    glyph:SetPoint("LEFT", block, "LEFT", 42, 0)
    glyph:EnableMouse(true)
    glyph:SetScript("OnClick", function()
        local spec = block.mmSpec
        if spec and spec.onToggle then spec.onToggle(block.mmIndex) end
    end)
    -- WHAT THE CLICK WILL DO, not what the glyph currently means. A tick that
    -- said "shown" would be describing the thing you are already looking at; the
    -- question a player has over a control is what happens if they press it.
    -- Read off the block at HOVER time, like every other script here, so a
    -- re-pointed block never offers last render's promise.
    --
    -- PLACED LIKE THE DRAG HANDLE BESIDE IT (AD-92-MM). This page is on the Settings
    -- canvas, which standalone-windows *Tooltip placement* does not bind, but the
    -- glyph shares its row with LibKa0s' ReorderList handle, whose tooltip
    -- LibKa0s-Tooltip-1.0 places beside the group; a corner offset off the glyph
    -- would make one row open its two tooltips in two places. LibKa0s-Tooltip-1.0's
    -- ShowLines owns, fills, shows and places it (PlaceOr's body chain: beside, then
    -- attached, then above the glyph). The color is passed explicitly, not as a skin
    -- owner, so NS.SkinPanelColor's Ignore-panel fallback still decides it. Leaving
    -- hides it only while the glyph still owns it (HideFor). Without the library the
    -- tooltip attaches above the glyph and is hidden outright.
    glyph:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        local words = block.mmEnabled and L["Click to hide this column"] or L["Click to show this column"]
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
    block.mmGlyph = glyph

    block.mmLabel = block:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    block.mmLabel:SetPoint("RIGHT", block, "RIGHT", -12, 0)
    block.mmLabel:SetJustifyH("RIGHT")

    return block
end

--- Re-point one block at the item now sitting at `index`.
local function applyBlock(block, index, item, spec)
    block.mmIndex   = index
    block.mmSpec    = spec
    -- Read by the glyph's tooltip at HOVER time, so a re-pointed block never offers
    -- last render's promise.
    block.mmEnabled = item.enabled and true or false

    block.mmGlyphTexture, block.mmGlyphColor = ghostGlyph(block.mmEnabled)
    block.mmGlyph:SetNormalTexture(item.enabled and ENABLED_TEX or DISABLED_TEX)
    markGlyph(block.mmGlyph.GetNormalTexture and block.mmGlyph:GetNormalTexture(), block.mmEnabled)

    block.mmLabel:SetText(item.label or "")
    -- Grayed rather than hidden: a label you cannot read is a block you cannot
    -- aim at, and aiming at it is how you turn the column back on.
    -- The skin's accent and disabled text (Ka0s Default: the gold and the 0.5 gray this drew),
    -- read on every apply, so a skin switch's re-render repaints it; the stock pair while the
    -- owner ignores its settings panel (NS.SkinPanelColor, D-03), as the library's list beside it.
    -- S.Text first, for the face (cause L4); it gives the string back while the panel is ignored.
    if NS.Skin and NS.Skin.Text then
        NS.Skin.Text(block.mmLabel, item.enabled and "text.accent" or "text.disabled", PANEL_TEXT)
    end
    block.mmLabel:SetTextColor(NS.SkinPanelColor(item.enabled and "text.accent" or "text.disabled"))

    block:SetAlpha(1)
    block:Show()
end

--- Stop the previous render's drag and give its handles back.
---
--- SEPARATE FROM ReorderableBlocks, AND CALLED BEFORE H.ClearScroll, which is the
--- whole point of it being its own function. Releasing a handle is what takes it
--- off the AceGUI frame it was parented to -- and ClearScroll hands every one of
--- those frames back to AceGUI's process-wide pool, where the next thing to ask
--- for a SimpleGroup gets one with a live handle still sitting on it. That is how
--- drag handles turned up on rows that were not lists.
function NS.CancelReorder(ctx)
    if ctx and ctx.mmReorder then
        ctx.mmReorder:Cancel()
        ctx.mmReorder = nil
    end

    local n = releaseBlocks(ctx)
    if n > 0 and NS.State and NS.State.debug and NS.Debug then
        NS.Debug("Blocks", "released %d blocks", n)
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

--- The library's drag controller for this render, or nil without the library.
local function newReorderList(spec, boundary)
    local W = widgets()
    if not W then return nil end

    return W.ReorderList({
        stride     = NS.BLOCK_STRIDE,
        -- The one list in the collection with two groups. A shown column may not
        -- be dragged among the hidden ones: the tick is what moves a block
        -- between them, and a drag that crossed would have to silently turn a
        -- column off -- a state change from a gesture that means "move".
        boundary   = boundary,
        handleIcon = NS.Icon and NS.Icon(HANDLE_ICON) or nil,
        -- NO handleSize. The gutter is `Widgets.ROW_BOX.HANDLE_W` -- 30 -- and it
        -- is the library's default, so restating it here would be a host copy of a
        -- pinned constant that goes stale the day the collection retunes it
        -- (options-ui-§8).
        handleTooltip = NS.L and NS.L["Drag to reorder"] or nil,
        onMove     = spec.onMove,
        -- The skin owner (LibKa0s-Widgets-1.0 16, skinning-§1): the drop line and the ghost follow
        -- this addon's skin. No `panel`: a list is panel-scoped by default (WidgetsReorder minor 3), so
        -- while the owner ignores its settings panel it draws as the client would, as this page does.
        owner      = NS.name,
        debug      = (NS.State and NS.State.debug and NS.Debug)
            and function(fmt, ...) NS.Debug("Blocks", fmt, ...) end or nil,
    })
end

--- One slot in the scroll, holding one live block pointed at `item`.
local function drawBlock(AceGUI, scroll, i, item, spec)
    -- One AceGUI SimpleGroup per block, holding one raw frame. The group is
    -- what the ScrollFrame lays out; the frame inside it is what this file
    -- draws. Going through AceGUI for the LAYOUT and no further is what keeps
    -- the blocks flowing with the rest of the page without asking AceGUI for
    -- a widget it does not have.
    local slot = AceGUI:Create("SimpleGroup")
    NS.SkinPaintAce(slot)   -- for this addon's skin (core/SkinSetup.lua)
    slot:SetLayout(nil)
    slot:SetFullWidth(true)
    slot:SetHeight(NS.BLOCK_STRIDE)
    scroll:AddChild(slot)

    local block = acquireBlock(slot.frame or slot.content)
    applyBlock(block, i, item, spec)
    return block
end

--- Hand one block to the library as a row, and record its handle on the block.
---
--- The ghost's furniture comes off the same item the block was applied from --
--- `block.mmGlyphTexture` and its color are what applyBlock just set, not a re-derivation,
--- so the copy under the cursor says what the row says.
local function registerRow(list, block, item)
    -- A HIDDEN COLUMN IS NOT DRAGGABLE. The order of the hidden group is real -- it is
    -- where a column lands when you tick it back on -- but nothing reads it, so dragging
    -- one was a gesture that appeared to do something and did nothing. It is still
    -- REGISTERED, because the row still counts for indices and still anchors the line: a
    -- shown column dragged down must stop at the rule, and the rule is the first hidden
    -- row's top edge.
    block.mmHandle = list:AddRow(block, {
        draggable      = item.enabled and true or false,
        -- A disabled block is DIMMER but still a block: it cannot be
        -- dragged, and it is what you click to bring the column back. The
        -- muted fill and edge are the library's `ROW_BOX.*_DIM` pair, so
        -- every list in the collection dims the same way.
        dimmed         = not item.enabled,
        ghostText      = item.label,
        ghostIcon      = block.mmGlyphTexture,
        ghostIconColor = block.mmGlyphColor,
        ghostTextColor = { NS.SkinPanelColor(item.enabled and "text.accent" or "text.disabled") },
        height         = NS.BLOCK_HEIGHT,
    })
end

--- The rule under the last enabled block, when there is a divide to mark.
---
--- Drawn from INSIDE the walk, immediately after block `boundary`'s slot: appended
--- after the loop it would sit under the last block rather than the last enabled
--- one. Nothing above it is disabled and nothing below it is enabled, which is a
--- property normalizeColumns guarantees rather than one this file arranges -- and a
--- list with nothing disabled has no boundary to mark, so it gets no rule.
local function addBoundaryRule(AceGUI, scroll, i, boundary, count)
    if i ~= boundary or boundary >= count then return end

    local rule = AceGUI:Create("Heading")
    NS.SkinPaintAce(rule)   -- the rule in the skin's divider, as every Heading on the page
    rule:SetText("")
    rule:SetFullWidth(true)
    rule:SetHeight(12)
    scroll:AddChild(rule)
end

--- Render `spec.items` as blocks into `ctx`'s scroll.
---
--- @param ctx table   an options page context (H.CreatePanel's return)
--- @param spec table  { items, onToggle, onMove }
--- @return table blocks  the block frames, in order
function NS.ReorderableBlocks(ctx, spec)
    local scroll = H.EnsureScroll and H.EnsureScroll(ctx)
    local AceGUI = NS.AceGUI
    -- ABOVE THE ctx WRITES BELOW, AND IT STAYS THERE. A refusal that had already
    -- overwritten ctx.mmBlocks would strand the previous render's blocks on AceGUI
    -- SimpleGroups the page is free to hand out again, with nothing left holding a
    -- reference to release them -- the ghost label, arriving through the bad-input door.
    if not (scroll and AceGUI and type(spec) == "table") then return {} end

    local items = spec.items or {}
    local count = #items
    local boundary = countEnabled(items)

    local list = newReorderList(spec, boundary)
    ctx.mmReorder = list

    -- Parked on the ctx so the NEXT render can hand them back. Held here rather
    -- than in a file-local because two panels could each be showing a list.
    local blocks, live = {}, {}
    ctx.mmBlocks = live

    for i, item in ipairs(items) do
        local block = drawBlock(AceGUI, scroll, i, item, spec)
        blocks[i] = block
        live[i] = block

        if list then registerRow(list, block, item) end

        addBoundaryRule(AceGUI, scroll, i, boundary, count)
    end

    -- The insertion line lives on the scroll's content, which is what every block
    -- shares as an ancestor. Unconditional while there is a list, empty item list
    -- included: the ctx must end every render owning a live controller, because
    -- that is what the next repaint calls Cancel on.
    if list then list:Finish(scroll.content or scroll.frame) end

    return blocks
end
